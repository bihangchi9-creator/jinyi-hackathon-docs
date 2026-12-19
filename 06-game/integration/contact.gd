extends Node
## One consumer for the interact action. Both body and eye must have a clear approach.
signal focus_changed(target: Node3D)
signal operation(target: Node3D, phase: StringName, strength: float)

const REACH := 1.55
var targets: Array[Node3D] = []
var focus: Node3D
var active: Node3D

func register_target(target: Node3D) -> void:
	if target.has_method("operate") and not targets.has(target):
		targets.append(target)
		target.tree_exiting.connect(remove_target.bind(target),CONNECT_ONE_SHOT)

func remove_target(target: Node3D) -> void:
	if focus == target:
		clear()
	targets.erase(target)

func _approach(player: CharacterBody3D, forward: Vector3, camera: Camera3D) -> Node3D:
	var chest := player.global_position+Vector3.UP*1.17
	var chosen: Node3D
	var best := REACH
	var world := player.get_world_3d().direct_space_state
	for obj in targets:
		var spot: Vector3 = obj.contact_position() if obj.has_method("contact_position") else obj.global_position
		var offset := spot-chest
		var length := offset.length()
		if length>best or absf(offset.y)>1.23:
			continue
		offset.y = 0.0
		if forward.dot(offset.normalized())<.47:
			continue
		# Turning away must break contact even while the close-up is visually centred.
		var shoulder := camera.get_parent_node_3d()
		if shoulder and (-shoulder.global_basis.z).dot(offset.normalized()) < .38:
			continue
		var gaze := camera.global_position.direction_to(spot)
		if -camera.global_basis.z.dot(gaze)<.80:
			continue
		if _occluded(world,chest,spot,obj) or _occluded(world,camera.global_position,spot,obj):
			continue
		chosen = obj
		best = length
	return chosen

func _occluded(space: PhysicsDirectSpaceState3D, origin: Vector3, spot: Vector3, obj: Node3D) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(origin,spot,5)
	var result := space.intersect_ray(ray)
	return not result.is_empty() and result.collider != obj and not obj.is_ancestor_of(result.collider)

func _send(phase: StringName, value: float, dt: float) -> void:
	if not is_instance_valid(active):
		return
	var receiver := active
	if phase in [&"released",&"canceled"]:
		active = null
	receiver.operate(phase,value,dt)
	operation.emit(receiver,phase,value)

func clear() -> void:
	# Lost sight, changed target, pause and recovery cannot commit a release.
	_send(&"canceled",0.,0.)
	if focus:
		if focus.has_method("highlight"):
			focus.highlight(false)
		focus = null
		focus_changed.emit(null)

func tick(player: CharacterBody3D, forward: Vector3, camera: Camera3D, dt: float) -> void:
	var closest: Node3D
	if player.is_on_floor():
		closest = _approach(player,forward,camera)
	if closest != focus:
		clear()
		focus = closest
		if focus:
			if focus.has_method("highlight"):
				focus.highlight(true)
			focus_changed.emit(focus)
	if focus and Input.is_action_just_pressed("interact"):
		active = focus
		_send(&"pressed",Input.get_action_strength("interact"),dt)
	if active:
		if Input.is_action_pressed("interact"):
			_send(&"held",Input.get_action_strength("interact"),dt)
		else:
			_send(&"released",0.,dt)
