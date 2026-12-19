extends MultiMeshInstance3D
## F briefly traces a path of gold stitches. Sweeps use the same spaces as the
## player. The last section only points from a safe stance up to the fitting.
const K = preload("res://world/architecture/study.gd")
const ANCHORS := [
	Vector3(.1,0,2.91),Vector3(-3.37,0,2.97),Vector3(-3.37,0,.64),
	Vector3(3.38,0,2.97),Vector3(3.38,0,.61),Vector3(-.55,0,3.97),
	Vector3(-.56,0,5.02),Vector3(.02,0,7.61),Vector3(.85,0,2.69),
	Vector3(0.,0,-.61),Vector3(-3.,0,-1.46),Vector3(3.,0,-1.47),
	Vector3(-3.8,0,3.44),Vector3(-3.8,0,5.46),Vector3(3.8,0,3.44),Vector3(3.8,0,5.46)]
const MAX := 115
var dye := ShaderMaterial.new()
var query := PhysicsShapeQueryParameters3D.new()
var path := PackedVector3Array()
var age := 0.
var next := 12.
var life := 0.
var last := Vector3.INF
var m: Node3D
var asked := false

func build(owner_node: Node3D) -> void:
	m = owner_node
	name = "ThreadToFollow"
	var bead := K.new()
	bead.oval(Vector3.ZERO,Vector3(.012,.053,.012),Color.WHITE,Basis.IDENTITY,6)
	dye.shader = preload("res://integration/doorway/stitch.gdshader")
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = bead.mesh(dye)
	multimesh.instance_count = MAX
	multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var hull := CapsuleShape3D.new()
	hull.height = 1.69
	hull.radius = .31
	query.shape = hull
	query.collision_mask = 5
	reset()

func reset() -> void:
	hide()
	next = 14.
	life = 0.
	age = 0.
	last = Vector3.INF
	asked = false
	path.clear()

func _clear(a: Vector3,b: Vector3) -> bool:
	if a.distance_squared_to(b)<.003:
		return true
	query.transform = Transform3D(Basis.IDENTITY,to_global(a+Vector3.UP*.89))
	query.motion = b-a
	return get_world_3d().direct_space_state.cast_motion(query)[0]>.999

func _trace(start: Vector3, goal: Vector3) -> PackedVector3Array:
	if _clear(start,goal):
		return PackedVector3Array([start,goal])
	var network := AStar3D.new()
	network.add_point(0,start)
	network.add_point(1,goal)
	for p in ANCHORS:
		var idx := network.get_point_count()
		network.add_point(idx,p)
		for j in idx:
			var other := network.get_point_position(j)
			if _clear(other,p):
				network.connect_points(idx,j)
	return network.get_point_path(0,1)

func _goal() -> Array:
	var r: RefCounted = m.prologue
	match m.stage:
		&"morning",&"weave":
			return [ANCHORS[2],r.loom.to_global(r.loom.HEART)]
		&"carry":
			return [Vector3(-.45,0,2.59),m.at("A")+Vector3.UP]
		&"flame":
			return [Vector3(-.48,0,2.03),m.weaver.bag.to_global(Vector3(0,0,.116))]
		&"knock":
			return [ANCHORS[3],r.rack.target.global_position]
		&"repeat":
			if r.loom.row<2 and not r.observed:
				return [ANCHORS[1],r.loom.to_global(r.loom.HEART)]
			return [ANCHORS[4],r.rack.target.global_position]
		&"hoist",&"switch":
			if m.stage==&"switch" and r.hook==1:
				return [ANCHORS[4],r.rack.target.global_position]
			return [ANCHORS[8],r.rig.ring.global_position]
		&"outside",&"retract":
			return [ANCHORS[7],m.at("Grip_R")]
		&"ashes":
			return [ANCHORS[7],m.relic.global_position]
		&"today":
			return [Vector3(.28,0,6.52),m.desk.pen.global_position]
	return []

func _stitch() -> void:
	var count := 0
	var offset := .06
	var length := 0.
	for i in range(1,path.size()):
		length += path[i].distance_to(path[i-1])
	if length<.08:
		hide()
		return
	var spacing := maxf(.15,length/(MAX-1))
	var progress := .0
	for i in range(1,path.size()):
		var p := path[i-1]
		var axis := p.direction_to(path[i])
		var d := p.distance_to(path[i])
		while offset<d and count<MAX:
			var a := (offset+progress)/length
			var pos := p+axis*offset
			pos.y += .011*sin(a*26.)
			var basis := Basis(Quaternion(Vector3.UP,axis))
			multimesh.set_instance_transform(count,Transform3D(basis,pos))
			multimesh.set_instance_custom_data(count,Color(a,0.,0.,1.))
			count += 1
			offset += spacing
		offset -= d
		progress += d
	multimesh.visible_instance_count = count
	visible = count>0

func _plan(from: Vector3) -> void:
	var goal := _goal()
	var waypoint: Vector3 = goal[0]
	var item: Vector3 = to_local(goal[1])
	path = _trace(from,waypoint)
	if path.is_empty():
		hide()
		return
	for j in path.size():
		path[j].y = .045
	# Do not send the player back through the doorway they just walked out of.
	if m.stage not in [&"outside",&"retract"] or from.distance_to(waypoint)<1.21:
		path.append(item)
	_stitch()
	last = from

func _side(from: Vector3) -> String:
	if path.size()<2:
		return ""
	var p := path[1]
	if from.distance_to(p)<.72:
		p = path[-1]
	var dir: Vector3 = m.eye.global_basis.inverse()*(p-from)
	if dir.z>.1:
		return "在左后方" if dir.x<0 else "在右后方"
	if absf(dir.x)>absf(dir.z)*.76:
		return "往左看" if dir.x<0 else "往右看"
	return ""

func show_clue() -> void:
	asked = true

func tick(dt: float) -> void:
	if not m.feedback.enabled or m.pulling or m.raising:
		hide()
		life = 0.
		next = maxf(next,m.age+9.)
		asked = false
		return
	var request: bool = asked or (m.age>next and not m.feedback.targeting and not m.feedback.hint.text.is_empty())
	if not request and life<=0.:
		return
	var from := to_local(m.player.global_position)
	var outside := absf(from.x)>8.3 or from.z< -3.85 or from.z>10.5 or absf(from.y)>.29
	from.y = 0.
	if request:
		age = 0.
		next = m.age+18.
		life = 5.2 if asked else 4.4
		last = Vector3.INF
	if outside or _goal().is_empty():
		if asked:
			m.feedback.message("R　回到本段起点" if outside else m._clue())
		life = 0.
		asked = false
		hide()
		return
	if not last.is_finite() or from.distance_to(last)>.62:
		_plan(from)
	if asked:
		var side := _side(from)
		m.feedback.message((side+"　　" if not side.is_empty() else "")+m._clue())
		m.feedback.life = 4.35
		asked = false
	life = maxf(0.,life-dt)
	age += dt
	dye.set_shader_parameter("age",age)
	dye.set_shader_parameter("fade",smoothstep(.0,.55,life))
	if life<=.0:
		hide()
