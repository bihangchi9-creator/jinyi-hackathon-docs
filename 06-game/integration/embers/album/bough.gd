extends RefCounted
## Follow the main leader of the real tree. Every displacement
## (including the approach and dismount) still goes through move_and_slide.
var m:Node3D
var stems:Array[Vector4]=[]
var forest:Node
var trees:Array[CollisionShape3D]=[]
var leader:=PackedVector4Array()
var root_at:=Vector3.ZERO
var outward:=Vector3.ZERO
var active:=false
var index:=-1
var direction:=0
var top:=.0
var contact:=Vector3.ZERO
var angle:=.0
var base:=Vector3.ZERO
var phase:=.0
var age:=.0
var last:=.0
var stuck:=.0
var rest:=.0
var pause:=.0
var release:=false
var count:=-1

func mount(host:Node3D) -> void:
	m=host
	forest=m.game.get_node("World/Grove")
	for child in forest.get_children():
		if child is CollisionShape3D and child.shape is CylinderShape3D:
			var trunk:CylinderShape3D=child.shape
			if trunk.height<3.47 and not (child.position.x< -20. and absf(child.position.z+37.3)<.1): continue
			var root:=m.to_local(child.global_position)-Vector3.UP*(.5*trunk.height-.51)
			if absf(root.x)>65. or root.z< -41. or root.z>134.: continue
			stems.append(Vector4(root.x,root.y,root.z,trunk.radius))
			trees.append(child)

func nearby(at:Vector3) -> String:
	if active: return "tree"
	index=-1
	if not m.album.available() or m.day.backward or m.day.frozen or m.day.key!="" or pause>0.: return ""
	var xz:=Vector2(at.x,at.z)
	var look:=Vector2.UP.rotated(-m.orbit.yaw)
	for j in stems.size():
		var trunk:=stems[j]
		if absf(at.x-trunk.x)>2.45 or absf(at.z-trunk.z)>2.45 or absf(at.y-trunk.y)>1.36: continue
		var delta:=Vector2(trunk.x,trunk.z)-xz
		if delta.length()>trunk.w+1.34 or delta.normalized().dot(look)<.48: continue
		var source:Vector3=m.player.global_position+Vector3.UP*1.35
		var end:=m.to_global(Vector3(trunk.x,at.y+1.35,trunk.z))
		var hit:=m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(source,end,5))
		if not hit.is_empty() and hit.collider!=m.game.get_node("World/Grove"): continue
		index=j
		return "tree"
	return ""

func _seat(elevation:float) -> Vector3:
	# Keep the chest on the bark above the simple ground-level collider.
	# Low down, leave enough clearance to slide back onto the same roots.
	var h:=elevation+base.y-root_at.y+.99
	var segment:=1
	while segment<leader.size()-1 and leader[segment].y<h: segment+=1
	var a:=leader[segment-1]
	var b:=leader[segment]
	var p:=a.lerp(b,clampf(inverse_lerp(a.y,b.y,h),.0,1.))
	var ideal:=Vector3(p.x,0.,p.z)+outward*(p.w+.447)
	var edge:=stems[index].w+.437
	var release_radius:float=trees[index].shape.height-.51
	var reach:=1.-smoothstep(release_radius,release_radius+.83,h-.99)
	var corrected:=ideal+outward*maxf(.0,edge-ideal.dot(outward))*reach
	return root_at+corrected

func toggle() -> void:
	if active:
		if direction>=0: direction=-1
		return
	if index<0 or not m.player.is_on_floor(): return
	var trunk:=stems[index]
	base=m.player.global_position
	var center:=m.to_global(Vector3(trunk.x,trunk.y,trunk.z))
	var radius:=base-center
	radius.y=0.
	radius=radius.normalized()
	angle=atan2(radius.x,radius.z)
	outward=radius
	root_at=center
	leader=forest.leader(trees[index])
	contact=_seat(.0)
	top=clampf(leader[-1].y*.739-1.14,4.89,11.36)
	forest.green.set_shader_parameter(&"climber",Vector4(base.x,base.y,base.z,1.))
	age=0.
	stuck=0.
	count=-1
	last=base.y
	active=true
	release=false
	direction=1
	rest=0.
	m.player.climbing=true
	m.player.climb_heading=angle
	m.player.velocity=Vector3.ZERO
	m.day.reach_time=-1.
	m.cue(&"silk",.32)

func stop() -> void:
	if not active: return
	active=false
	direction=0
	m.player.climbing=false
	forest.green.set_shader_parameter(&"climber",Vector4.ZERO)
	m.player.climb_velocity=Vector3.ZERO
	m.player.velocity=Vector3.ZERO
	pause=.47
	m.route.last=Vector2.INF
	m.cue(&"knock",.18)

func tick(dt:float) -> void:
	pause=maxf(.0,pause-dt)
	if not active: return
	age+=dt
	var feet:Vector3=m.player.global_position
	var dy:=feet.y-base.y
	phase=dy*TAU/1.31
	m.player.climb_phase=phase
	var passed:=floori(dy/.51)
	if passed!=count:
		count=passed
		m.cue(&"silk" if passed%2 else &"knock",.17)
	if direction>0 and dy>=top-.028: direction=0
	if direction<0 and dy<.06 and (m.player.is_on_floor() or dy<.01): release=true
	contact=_seat(dy+.103*direction)
	var outlook:=1.+2.07*(1.-smoothstep(.12,1.13,m.orbit.arm))
	forest.green.set_shader_parameter(&"climber",Vector4(feet.x,feet.y+1.19,feet.z,outlook))
	var goal:=base if release else contact
	var lateral:=Vector3(goal.x-feet.x,0.,goal.z-feet.z)
	var rise:=0.
	if age>.31 and direction>0: rise=clampf((top-dy)*10.,.0,1.96)*(.92+.167*cos(phase*2.))
	if direction<0: rise=-2.54 if not release else -.53
	var stalled:=absf(feet.y-last)<dt*.075 and absf(rise)>.12
	stuck=stuck+dt if stalled else .0
	if stuck>.31:
		stuck=.0
		if direction>0: direction=-1
		else: release=true
	last=feet.y
	if release: rest+=dt
	if release and (lateral.length()<.04 or dy<-.39 or m.player.is_on_floor() or rest>.39):
		stop()
		return
	m.player.climb_velocity=(lateral*13.).limit_length(2.19)+Vector3.UP*rise
