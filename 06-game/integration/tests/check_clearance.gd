extends SceneTree
## Offline space audit. Only the world enters the tree. No gameplay actor moves.
## Reuse the shipped capsule, its layer mask and each doorway's local axes.
const WORLD = preload("res://world/World.tscn")
const PLAYER = preload("res://player/Player.tscn")
const Land = preload("res://world/terrain/land.gd")
var query := PhysicsShapeQueryParameters3D.new()
var space: PhysicsDirectSpaceState3D
var body_offset: Vector3
var up_limit: float
var failures := 0

func _initialize() -> void:
	create_timer(45.).timeout.connect(func(): quit(2))
	_audit.call_deferred()

func _audit() -> void:
	var world := WORLD.instantiate() as Node3D
	root.add_child(world)
	var actor := PLAYER.instantiate() as CharacterBody3D
	var body := actor.get_node("Body") as CollisionShape3D
	query.shape = body.shape
	query.collision_mask = actor.collision_mask
	query.margin = actor.safe_margin
	up_limit = cos(actor.floor_max_angle)
	body_offset = body.position
	actor.free()
	for i in 3:
		await physics_frame
	space = world.get_world_3d().direct_space_state
	# Walkable centre offsets (metres). Depth spans both faces of each door.
	var gate := world.get_node("Court/Gate") as Node3D
	_check_portal("Centre",gate,0.,2.13,1.75)
	_check_portal("East",gate,-6.75,2.13,1.14)
	_check_portal("West",gate,6.75,2.13,1.14)
	_check_portal("Forest",world.get_node("Court/WestGate"),0.,1.44,1.42)
	_check_portal("Moon",world.get_node("Court/Gallery"),0.,.85,.65)
	_check_portal("South",world.get_node("Threshold"),0.,1.18,1.35)
	# Negative control. A collider removal or invalid mask must not pass silently.
	var pier := gate.global_transform*Vector3(3.8,.06,-2.1)
	if _fits(pier,gate.global_basis.z*4.2):
		_fail("Capsule unexpectedly passed through an entrance pier.")
	_check_clear_area(world.get_node("PlayArea"))
	_check_trails(world.get_node("Shallows/Crossing"))
	print("Clearance / failures ",failures)
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)

func _fail(why: String) -> void:
	failures += 1
	push_error(why)

func _fits(feet: Vector3, motion := Vector3.ZERO) -> bool:
	query.transform = Transform3D(Basis.IDENTITY,feet+body_offset)
	query.motion = Vector3.ZERO
	if not space.intersect_shape(query,1).is_empty():
		return false
	if motion.is_zero_approx():
		return true
	query.motion = motion
	var travel := space.cast_motion(query)
	return travel.size()==2 and travel[0]>.9999

func _check_portal(label: String, gate: Node3D, axis: float, depth: float, side: float) -> void:
	for direction in [-1.,1.]:
		for n in range(-5,6):
			# The southern arch straddles a hill. The gate apron starts on a
			# grade and ends on a landing. Follow the physical floor throughout.
			var at := gate.global_transform*Vector3(axis+side*n/5.,0.,-depth*direction)
			var end := gate.global_transform*Vector3(axis+side*n/5.,0.,depth*direction)
			var a := _floor_at(at)
			var segments := ceili(2.*depth/.125)
			for j in range(1,segments+1):
				var sample := at.lerp(end,float(j)/segments)
				var b := _floor_at(sample)
				if not a.is_finite() or not b.is_finite() or not _fits(a+Vector3.UP*.035,b-a):
					_fail("Obstruction in %s near %s" % [label,sample])
					return
				a = b
	print("Clearance / %s / 22 sweeps, centre offsets +/- %.2f m" % [label,side])

func _floor_at(at: Vector3) -> Vector3:
	var ray := PhysicsRayQueryParameters3D.create(at+Vector3.UP*.45,at-Vector3.UP*.4,1)
	var hit := space.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y < up_limit:
		return Vector3.INF
	return hit.position

func _check_clear_area(area: Marker3D) -> void:
	var reserve := CylinderShape3D.new()
	reserve.radius = 2.
	reserve.height = 2.1
	var fit := PhysicsShapeQueryParameters3D.new()
	fit.collision_mask = query.collision_mask
	fit.shape = reserve
	fit.transform.origin = area.global_position + Vector3.UP*(reserve.height*.5+.06)
	if not space.intersect_shape(fit,1).is_empty():
		_fail("Static world intrudes on the PlayArea reserve.")
	else:
		print("Clearance / PlayArea / 4 m diameter, 2.1 m clear above 6 cm")

func _check_trails(bridge: Node3D) -> void:
	var trails := {"forest":Land.WEST_PATH,"east":Land.EAST_PATH,"north":Land.RETURN_PATH,
		"spring":Land.GLEN_PATH,"gallery":Land.NORTH_PATH}
	for key in trails:
		var tested := 0
		var blocked := 0
		var first := Vector3.ZERO
		var path: Array = trails[key]
		for k in range(1,path.size()):
			var a: Vector2 = path[k-1]
			var b: Vector2 = path[k]
			var count := ceili(a.distance_to(b)/.25)
			for i in range(int(k>1),count+1):
				var p := a.lerp(b,float(i)/count)
				var y := Land.floor_height(p.x,p.y)
				if key=="east" and absf(p.y-bridge.position.z)<.01 and absf(p.x-bridge.position.x)<=bridge.HALF:
					y = bridge.position.y + bridge.deck(p.x-bridge.position.x)
				# The lower hemisphere rises on steep triangles. Lift this static
				# obstruction probe above the ground, not above posts or barriers.
				var ground := Vector3(p.x,y,p.y)
				if not _fits(ground+Vector3.UP*.21):
					if blocked == 0:
						first = ground
					blocked += 1
				tested += 1
		print("Clearance / ",key," / ",tested," stations, ",blocked," blocked")
		if blocked:
			_fail("Check "+str(key)+" near "+str(first))
