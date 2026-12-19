extends SceneTree
## Run after import with --headless --script res://integration/tests/check_world.gd.
## Verifies physical openings, slots and optional scenes. Movement and interaction need a playthrough.
const MAIN = preload("res://Main.tscn")
const Land = preload("res://world/terrain/land.gd")
const NorthSteps = preload("res://world/terrain/north_steps.gd")
var failures := 0

class Listener extends Node:
	var bound := false

	func bind_world(game: Node, zone: Marker3D, actor: CharacterBody3D) -> void:
		bound = zone == game.get_node("World/PlayArea") and actor == game.get_node("Player")

func _initialize() -> void:
	create_timer(45.).timeout.connect(_timeout)
	_run.call_deferred()

func _timeout() -> void:
	push_error("World checks stopped before completing both scenes.")
	quit(2)

func _expect(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error("World check: "+what)

func _scene(model: Node) -> PackedScene:
	var scene := PackedScene.new()
	_expect(scene.pack(model) == OK,"could not pack interface fixture")
	model.free()
	return scene

# Test the actual triangles used by Jolt. Sampling only each path's waypoint
# heights misses single steep faces that are passable downhill but block ascent.
func _check_slopes(earth: MeshInstance3D, limit: float) -> void:
	var faces := earth.mesh.get_faces()
	var centers := PackedVector2Array()
	var angles := PackedFloat32Array()
	for i in range(0,faces.size(),3):
		var a := faces[i]
		var b := faces[i+1]
		var c := faces[i+2]
		var center := (a+b+c)/3.
		centers.append(Vector2(center.x,center.z))
		var normal := (b-a).cross(c-a).normalized()
		angles.append(acos(clampf(absf(normal.y),0.,1.)))
	var trails := {"north":Land.RETURN_PATH,"east":Land.EAST_PATH,"west":Land.WEST_PATH,"spring":Land.GLEN_PATH}
	for label in trails:
		var path: Array = trails[label]
		var peak := 0.
		var where := Vector2.ZERO
		for j in range(1,path.size()):
			var a: Vector2 = path[j-1]
			var b: Vector2 = path[j]
			var bounds := Rect2(a,b-a).abs().grow(1.35)
			for k in centers.size():
				var p := centers[k]
				if angles[k] <= peak or not bounds.has_point(p):
					continue
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b)) <= 1.35:
					peak = angles[k]
					where = p
		print("Trail %s / max %.1f degrees near %s" % [label,rad_to_deg(peak),where])
		_expect(peak<limit, "unclimbable "+label+" trail near "+str(where))

func _check_steps(world: Node3D, space: PhysicsDirectSpaceState3D) -> void:
	var stair: NorthSteps = world.get_node("Valley").steps
	var hits := 0
	for i in NorthSteps.COUNT:
		var s := NorthSteps.FIRST+(float(i)+.5)*NorthSteps.DEPTH
		var p: Vector3 = Vector3(NorthSteps.ORIGIN.x,0,NorthSteps.ORIGIN.y)+stair.uphill*s
		p.y = Land.floor_height(p.x,p.z)
		_expect(world.ground_material(p)==&"stone","incorrect footstep on tread "+str(i))
		# Foot probes use layer 16. Try both sides of a possible central joint.
		for offset in [-.22,.22]:
			var q: Vector3 = p+stair.right*offset
			var ray := PhysicsRayQueryParameters3D.create(q+Vector3.UP*.35,q-Vector3.UP*.1,16)
			var hit := space.intersect_ray(ray)
			if not hit.is_empty() and hit.normal.y>.65:
				hits+=1
				break
	print("North tread probes ",hits," / ",NorthSteps.COUNT)
	_expect(hits==NorthSteps.COUNT,"missing north foot supports")

func _run() -> void:
	var game := MAIN.instantiate()
	game.story_mode = false
	root.add_child(game)
	for frame in 18:
		await physics_frame
	var world: Node3D = game.get_node("World")
	var player: CharacterBody3D = game.get_node("Player")
	var space := world.get_world_3d().direct_space_state
	_expect(player.is_on_floor(),"spawn did not settle")
	_expect(player.global_position.distance_to(world.get_node("Spawn").global_position)<.08,"spawn origin")
	_expect(game.find_children("*","Camera3D",true,false).size()==1,"one player lens required")
	_expect(root.get_camera_3d()==player.get_node("Orbit/Eye"),"inactive player lens")
	for name in ["Spawn","LandmarkSlot","PlayArea"]:
		var marker := world.get_node(name) as Marker3D
		_expect(marker!=null and marker.global_basis.get_scale().is_equal_approx(Vector3.ONE),name)
	for action in [&"move_forward",&"move_left",&"move_back",&"move_right",&"jump",&"sprint",&"interact",&"pause",&"recover"]:
		_expect(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(),str(action))
	_expect(game.prop!=null and game.prop.value==0.,"test ring at rest")
	_expect(game.get_node("Contact").targets.size()==1,"duplicate or missing sample target")
	_expect(game.trial==null,"implicit mission dependency")
	_expect(game.economy==("--lite" in OS.get_cmdline_user_args()),"wrong startup quality")
	var gates := [Vector3(0,5.18,-16),Vector3(6.75,5.18,-16),Vector3(-6.75,5.18,-16),
		Vector3(-27,5.18,-33),Vector3(0,5.18,-62),Vector3(0,1.6,70)]
	for p in gates:
		var a := Vector3.RIGHT*3. if p.x==-27. else Vector3.BACK*2.7
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p-a,p+a,1))
		_expect(hit.is_empty(),"blocked opening "+str(p))
	for x in [-3.8,3.8,11.8]:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x,5.,-12),Vector3(x,5.,-19),1)
		_expect(not space.intersect_ray(ray).is_empty(),"missing wall "+str(x))
	for p in [Vector3(0,.03,62),Vector3(0,7.2,-43),Vector3(6,4,-23),Vector3(30,4.14,30),Vector3(49,26.15,-43)]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.6,p-Vector3.UP*.4,1))
		_expect(not hit.is_empty() and absf(hit.position.y-p.y)<.06,"floor "+str(p))
	_expect(world.ground_material(Vector3(30,4.14,30))==&"wood","bridge material")
	_expect(world.ground_material(Vector3(28,1.,18))==&"water","pool material")
	_expect(world.ground_material(Vector3(-9.,1.,83))==&"water","spring material")
	_expect(world.ground_material(Vector3(0,4.,-67))==&"soil","north trail")
	_check_slopes(world.get_node("Valley/Earth"),player.floor_max_angle)
	_check_steps(world,space)
	var grove := world.get_node("Grove")
	var roots: PackedVector3Array = grove.tree_positions()
	var hit_count := 0
	for r in roots:
		var aim := r+Vector3.UP*1.14
		for side in [Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD]:
			var ray := PhysicsRayQueryParameters3D.create(aim+side*1.26,aim,1)
			var hit := space.intersect_ray(ray)
			if hit.get("collider") == grove:
				hit_count += 1
				break
	_expect(hit_count==roots.size() and hit_count>0,"trunk hits %d/%d" % [hit_count,roots.size()])
	print("World / ",hit_count," stems, ",world.get_node("Outcrops").total," rocks, ",gates.size()," openings")
	game.queue_free()
	await process_frame
	await process_frame
	var second := MAIN.instantiate()
	second.story_mode = false
	second.prop_scene = null
	second.character_scene = _scene(Node3D.new())
	second.landmark_scene = _scene(Node3D.new())
	second.trial_scene = _scene(Listener.new())
	second.audio_scene = _scene(Listener.new())
	second.detail_scene = _scene(Listener.new())
	root.add_child(second)
	for frame in 6:
		await physics_frame
	var area := second.get_node("World/PlayArea")
	var hall := second.get_node("World/LandmarkSlot/Hall") as Node3D
	_expect(area.get_child_count()==0 and second.get_node("Contact").targets.is_empty(),"residual test target")
	_expect(second.get_node("Modules").get_child_count()==3,"module count")
	for listener in second.get_node("Modules").get_children():
		_expect(listener.bound,"unbound module")
	_expect(hall.position.is_zero_approx() and hall.global_basis.z.dot(Vector3.FORWARD)>.999,"replacement hall axes")
	_expect(second.get_node("Player").visual.get_parent()==second.get_node("Player"),"replacement avatar")
	_expect(root.get_camera_3d()==second.get_node("Player/Orbit/Eye"),"restarted lens")
	print("World / optional modules, empty prop and model replacement / failures ",failures)
	quit(0 if failures==0 else 1)
