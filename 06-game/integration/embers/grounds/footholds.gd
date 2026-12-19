extends RefCounted
## Remember only places reached on foot, on this morning and on this side
## of the last moving door. Test them again before standing up there.
var m:Node3D
var body:=PhysicsShapeQueryParameters3D.new()
var steps:Array[Vector3]=[]
var requested:=false
var elapsed:=0.

func _init(host:Node3D) -> void:
	m=host
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.369
	capsule.height=1.73
	body.shape=capsule
	body.collision_mask=5
	m.player.recovered.connect(_fallen)

func reset() -> void:
	requested=false
	elapsed=0.
	steps.clear()

func available() -> bool:
	return m.exploring() or m.state=="bearing"

func _fallen() -> void:
	if not steps.is_empty() and (available()):
		requested=true
	else:
		m.tell("已回到上一个落脚处。",3.)

func safe(at:Vector3) -> bool:
	var space:=m.get_world_3d().direct_space_state
	var floor_test:=PhysicsRayQueryParameters3D.create(at+Vector3.UP*.26,at-Vector3.UP*.27,5)
	var hit:=space.intersect_ray(floor_test)
	if hit.is_empty() or hit.normal.y<.968: return false
	body.transform=Transform3D(Basis.IDENTITY,at+Vector3.UP*.93)
	return space.intersect_shape(body,1).is_empty()

func return_on_foot() -> void:
	requested=false
	var p:CharacterBody3D=m.player
	var stood:=p.global_position
	var where:Vector3=p.home
	for i in range(steps.size()-1,-1,-1):
		var at:=steps[i]
		if at.distance_to(stood)<.65 or not safe(at): continue
		where=at
		if at.distance_to(stood)>2.15: break
	# Preserve this dawn's anchor. A later fall should never lead back
	# to a moving door or inside yesterday's vanished scenery.
	var anchor:Vector3=p.home
	var yaw:float=m.orbit.yaw
	var pitch:float=m.orbit.pitch
	p.set_spawn(where)
	p.home=anchor
	m.orbit.set_sight(yaw,pitch)
	if steps.has(where): steps.resize(steps.find(where)+1)
	else: steps.clear()
	m.route.last=Vector2.INF
	if m.state=="bearing":
		m.studio.carrying.previous=p.global_position
		m.handoff=false
	m.tell("沿来路退了几步。灯还在手里。" if m.state=="bearing" else "已回到安全处。记忆还在。",3.28)

func tick(dt:float) -> void:
	if not available(): return
	if requested:
		return_on_foot()
		return
	elapsed+=dt
	if elapsed<.16: return
	elapsed=0.
	if not m.player.is_on_floor(): return
	var p:Vector3=m.player.global_position
	if not steps.is_empty() and steps[-1].distance_squared_to(p)<.52: return
	if safe(p):
		if steps.size()>=24: steps.pop_front()
		steps.append(p)
