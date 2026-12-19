extends RefCounted
## Move the existing vessel with its wick, socket and pool of light. Search
## for a real resting surface below the hand before committing the replay.
const K=preload("res://world/architecture/study.gd")
var m:Node3D
var o:Node3D
var anchor:=Vector3.INF
var source:=Vector3.ZERO
var begin_eye:=Vector3.ZERO
var begin_axis:=Vector3.FORWARD
var support:MeshInstance3D
var shell:=PhysicsShapeQueryParameters3D.new()
var bowl:=PhysicsShapeQueryParameters3D.new()
var near_wall:=false
var carried:=0.
var previous:=Vector3.ZERO
var lag:=Vector3.ZERO

func build(host:Node3D,offering:Node3D) -> void:
	m=host
	o=offering
	var rim:=K.new()
	for i in 4:
		rim.ring(Vector3.ZERO,.117,.0048,Color("ffd17e"),Basis(Vector3.RIGHT,PI*.5),9,i*PI*.5+.092,1.342)
	support=rim.attach(o,"Rest",K.finish(.92))
	support.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	support.hide()
	var vessel:=CylinderShape3D.new()
	vessel.height=.278
	vessel.radius=.154
	bowl.shape=vessel
	bowl.collision_mask=5
	var sphere:=SphereShape3D.new()
	sphere.radius=.188
	shell.shape=sphere
	shell.collision_mask=5

func start() -> void:
	source=o.lamp.global_position
	lag=Vector3.ZERO
	carried=0.
	previous=m.player.global_position
	m.tip=""

func _surface(front:Vector3,right:Vector3) -> Vector3:
	var foot:Vector3=m.player.global_position
	var space:PhysicsDirectSpaceState3D=m.player.get_world_3d().direct_space_state
	for dir in [Vector2(.85,.22),Vector2(.74,-.15),Vector2(.514,.279),Vector2(.455,-.254),Vector2(.32,0.)]:
		var p:Vector3=foot+front*dir.x+right*dir.y
		var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.2,p-Vector3.UP*.537,5)
		var ground:=space.intersect_ray(ray)
		if ground.is_empty() or ground.normal.y<.979: continue
		var at:Vector3=ground.position
		# Avoid returning the flame to the timber's falling envelope.
		var relative:Vector3=m.to_local(at)
		if relative.y>.38 and relative.y<1.16 and absf(relative.x-2.91)<.975 and absf(relative.z-.21)<.565: continue
		bowl.transform=Transform3D(Basis.IDENTITY,at+Vector3.UP*.182)
		if not space.intersect_shape(bowl,1).is_empty(): continue
		var valid:=true
		for k in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			var edge:Vector3=at+k*.103
			ray.from=edge+Vector3.UP*.096
			ray.to=edge-Vector3.UP*.071
			if space.intersect_ray(ray).is_empty():
				valid=false
				break
		if valid: return at
	return Vector3.INF

func _reach_eye() -> Vector3:
	if m.touring and not m.orbit.first_person:
		return m.player.global_position+Vector3.UP*1.61
	return m.to_global(m.start_position)

func _socket() -> Vector3:
	var flat:=Basis(Vector3.UP,m.orbit.yaw)
	var eye:Vector3=_reach_eye() if m.state=="lifting" else m.eye.global_position
	var stride:=sin(m.player.phase)*minf(1.,m.player.velocity.length()*.29)
	# Keep the flame vertical even when the viewer looks down.
	var local:=Vector3(.161+.011*stride,-.31+clampf(sin(m.orbit.pitch)*.491,-.397,.093)+.009*stride,-.589+.071*smoothstep(.219,1.11,-m.orbit.pitch))
	var start_at:=eye-Vector3.UP*.26
	var space:PhysicsDirectSpaceState3D=m.player.get_world_3d().direct_space_state
	shell.transform=Transform3D(Basis.IDENTITY,start_at)
	var best:=-10.
	var seat:=start_at
	# When the rim meets a post, bring it across the chest towards the
	# clear hand instead of retracting the vessel through the near plane.
	for i in 5:
		var reach:Vector3=local-Vector3.RIGHT*.118*[0.,1.,-1.,2.,-2.][i]
		var wish:Vector3=eye+flat*reach+Vector3.UP*.157
		shell.motion=wish-start_at
		var limits:=space.cast_motion(shell)
		var ratio:=limits[0] if limits.size()==2 else 1.
		var quality:=ratio-.063*i
		if quality>best:
			best=quality
			near_wall=ratio<.54
			seat=start_at.lerp(wish,ratio)
			if ratio<.84: seat.y+=.098*(1.-ratio)
		if ratio>.98: break
	return seat-Vector3.UP*.157

func request() -> void:
	if m.state!="bearing": return
	# Query the collision space on the next physics tick, not during input.
	m.handoff=true

func update(dt:float) -> void:
	support.hide()
	if m.state not in ["lifting","bearing"]: return
	var flat:=Basis(Vector3.UP,m.orbit.yaw)
	var feet:Vector3=m.player.global_position
	carried+=feet.distance_to(previous)
	previous=feet
	var dest:=_socket()
	lag=lag.lerp(m.player.velocity*.012,1.-exp(-dt*9.))
	var u:=smoothstep(.098,.649,m.age) if m.state=="lifting" else 1.
	o.lamp.global_position=source.lerp(dest-lag,u)+Vector3.UP*.098*sin(PI*u)
	o.lamp.rotation.z=sin(.53+m.player.phase)*.013+sin(PI*u)*.044
	o.wick.show()
	o.pool.show()
	o.lamp.show()
	o.contact.hide()
	o.pool.light_energy=.89
	o.pool.omni_range=2.56
	if m.state=="lifting": return
	var target:=_surface(-flat.z,flat.x)
	if target.is_finite() and not near_wall:
		support.global_position=target+Vector3.UP*.027
		support.visible=true
	if not m.handoff: return
	m.handoff=false
	if not target.is_finite() or near_wall or not m.player.is_on_floor():
		var ramp:bool=m.player.is_on_floor() and m.player.get_floor_normal().y<.98
		m.tell("灯还在手里。走到石阶上方或下方的平地再放。" if ramp else "灯还在手里。后退一步，等地上出现金圈再放。",4.)
		m.cue(&"knock",.194)
		return
	anchor=target
	source=o.lamp.global_position
	begin_eye=m.eye.global_position
	begin_axis=-m.eye.global_basis.z
	m.enter("setting")

func lean(t:float) -> void:
	var eye:=_reach_eye()
	var shoulder:=eye-Vector3.UP*.238
	var reach:=source+Vector3.UP*.137-shoulder
	var forward:=reach.normalized()*clampf(reach.length()-.694,.0,.519)
	var weight:=smoothstep(.0,.237,t)*(1.-smoothstep(.238,.677,t))
	if m.hud.reduce: weight*=.22
	var move_in:float=smoothstep(.0,.295,t) if m.touring and not m.orbit.first_person and not m.hud.reduce else 1.
	m.studio.base.global_position=m.to_global(m.start_position).lerp(eye+forward*weight,move_in)
	m.studio.base.global_basis=m.start_basis
	m.eye.fov=lerpf(m.start_fov,m.orbit.lens,move_in)-4.4*weight

func setting(t:float) -> void:
	var u:=smoothstep(.03,.813,t)
	var p:=source.lerp(anchor,u)
	p.y+=.046*sin(PI*u)
	o.lamp.global_position=p
	o.contact.visible=u>.938
	o.contact.global_position=anchor+Vector3.UP*.022
	o.contact.scale=Vector3.ONE*o.Kiln.SIZE*maxf(.01,smoothstep(.91,1.,u))
	o.pool.light_energy=.86
	var ease_back:=smoothstep(.876,1.328,t)
	var at:=begin_eye-Vector3.UP*(.746*u*(1.-ease_back))
	at+=Vector3(.123,0,-.272).rotated(Vector3.UP,m.orbit.yaw)*u*(1.-ease_back)
	var dir:=begin_axis.slerp(at.direction_to(p+Vector3.UP*.226),smoothstep(0.,.59,t)*(1.-ease_back))
	m.studio.aim(m.to_local(at),m.to_local(at+dir),66.)

func placed() -> void:
	o.lamp.show()
	o.lamp.global_position=anchor
	o.lamp.basis=Basis.IDENTITY.scaled(Vector3.ONE*o.Kiln.SIZE)
	o.shards.hide()
	o.contact.show()
	o.contact.global_position=anchor+Vector3.UP*.022
	o.contact.scale=Vector3.ONE*o.Kiln.SIZE
	o.wick.show()
	o.flame_mat.set_shader_parameter("life",1.)
	o.pool.show()
	o.pool.omni_range=2.62
	o.pool.light_energy=.937+.054*sin(m.studio.scene_time*22.)
