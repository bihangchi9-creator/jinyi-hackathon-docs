extends CharacterBody3D

signal footfall(at: Vector3, speed: float, landed: bool)
signal recovered
const Land=preload("res://world/terrain/land.gd")
const WALK := 3.1
const RUN := 6.4
var home := Vector3.ZERO
var phase := 0.0
var grace := 0.0
var jump_buffer := 0.0
var visual: Node3D
var movement_scale := 1.0
var story := false
var anchored := false
var walk_speed := 2.05
var quick_speed := 3.9
var passage := Vector3.INF
var swimming:=false
var stroke:=.0
var swing:=-1.
var climbing:=false
var climb_velocity:=Vector3.ZERO
var climb_heading:=.0
var climb_phase:=.0
var people:Array[Vector4]=[]

func _ready() -> void:
	visual = $Visual
	home = global_position
	$Orbit.reset(home)

func set_spawn(at: Vector3) -> void:
	home = at
	swimming=false
	swing=-1.
	stroke=.0
	global_position = at+Vector3.UP*0.08
	velocity = Vector3.ZERO
	grace = 0.
	jump_buffer = 0.
	phase = 0.
	visual.basis = Basis.IDENTITY
	if story: visual.hide()
	$Orbit.reset(global_position)
	reset_physics_interpolation()

func replace_visual(scene: PackedScene) -> void:
	var replacement := scene.instantiate() as Node3D
	replacement.rotation.y = visual.rotation.y
	remove_child(visual)
	visual.queue_free()
	visual = replacement
	add_child(replacement)

func takeoff() -> void:
	if not (climbing or anchored or swimming or swing>=0.):
		jump_buffer=.16

func shadowbox() -> bool:
	if climbing or anchored or swimming or swing>=0. or not is_on_floor(): return false
	# Keep an arm's length from passers-by, walls and nearby props.
	for person in people:
		if global_position.distance_to(Vector3(person.x,person.y,person.z))<1.71: return false
	var from:=global_position+Vector3.UP*1.34
	var ray:=PhysicsRayQueryParameters3D.create(from,from+Vector3.FORWARD.rotated(Vector3.UP,$Orbit.yaw)*1.04,5,[get_rid()])
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): return false
	swing=0.
	jump_buffer=0.
	return true

func _water(dt:float) -> void:
	var p:=global_position
	var submersion:=Land.WATER-p.y
	var prior:=swimming
	swimming=story and submersion>(.81 if prior else .955) and Land.basin(p.x,p.z)<1.
	if not swimming: return
	if not prior:
		swing=-1.
		stroke=.0
		footfall.emit(p,velocity.length(),velocity.y< -3.1)
	# The capsule stays vertical under the swimmer. A dry bridge deck never
	# passes the submersion test, even over the deepest part of the pond.
	jump_buffer=0.
	grace=0.
	velocity.y=clampf((submersion-1.16)*7.5,-2.4,4.7)
	var speed:=Vector2(velocity.x,velocity.z).length()
	stroke+=dt*clampf(.55+.38*speed,.55,1.7)
	if stroke>=2.1:
		stroke-=2.1
		if speed>.33: footfall.emit(p+Vector3.FORWARD.rotated(Vector3.UP,visual.rotation.y)*.42,speed,false)

func _physics_process(dt: float) -> void:
	if (not story and Input.is_action_just_pressed("recover")) or position.y < -12.0:
		set_spawn(home)
		recovered.emit()
		return
	if climbing:
		velocity=climb_velocity
		move_and_slide()
		visual.rotation.y=lerp_angle(visual.rotation.y,climb_heading,1.-exp(-dt*14.))
		if visual.has_method("hold_trunk"): visual.hold_trunk(true,climb_phase,dt)
		$Orbit.follow(dt,global_position,.0,Vector3.ZERO)
		visual.visible=not $Orbit.story and $Orbit.arm>.82
		return
	if visual.has_method("hold_trunk"): visual.hold_trunk(false,climb_phase,dt)
	_water(dt)
	if swing>=0.:
		swing+=dt
		if swing>.64 or anchored: swing=-1.
	var stick := Input.get_vector("move_left","move_right","move_forward","move_back")
	if anchored:
		stick = Vector2.ZERO
	var wish := Vector3(stick.x,0,stick.y).rotated(Vector3.UP,$Orbit.yaw)
	var speed_limit := (RUN if Input.is_action_pressed("sprint") else WALK)*movement_scale
	if story:
		speed_limit = (quick_speed if Input.is_action_pressed("sprint") else walk_speed)*movement_scale
	if swimming: speed_limit*=1.14
	var floor_before := is_on_floor() and not swimming
	var lateral := Vector3(velocity.x,0,velocity.z)
	var force := (30.0 if stick.is_zero_approx() else 23.5) if floor_before else (10.4 if swimming else 8.0)
	# When brushing past a jamb, accelerate along its open side. Spending
	# most of the acceleration budget inside a wall makes a diagonal walk
	# feel stuck. A dead-on push must never choose a direction for us.
	if story and floor_before and not stick.is_zero_approx():
		for i in get_slide_collision_count():
			var normal := get_slide_collision(i).get_normal()
			if absf(normal.y)>.14 or normal.dot(wish)>-.18: continue
			var along := wish.slide(normal)
			along.y=0.
			if along.length()>.135:
				wish=along.normalized()*minf(1.,along.length()*1.34+.138)
	lateral = lateral.move_toward(wish*speed_limit,dt*force)
	if passage.is_finite():
		lateral = passage
	elif not anchored:
		# Keep a shoulder's width even if a moving NPC steps into a
		# stationary visitor. At a head-on meeting, walk around the sleeve.
		for person:Vector4 in people:
			var away:=global_position-Vector3(person.x,person.y,person.z)
			if absf(away.y)>1.37: continue
			away.y=.0
			var dist:=away.length()
			if dist>person.w+.45: continue
			var normal:=away/dist if dist>.003 else Vector3.RIGHT
			var ahead:=lateral.dot(normal)
			var pressure:=1.-smoothstep(person.w+.05,person.w+.36,dist)
			if ahead<-.062:
				var tangent:=Vector3.UP.cross(normal)
				var side:=1. if lateral.dot(tangent)>=-.021 else -1.
				lateral+=tangent*side*minf(-ahead*.85,1.98)*pressure
				lateral-=normal*ahead*pressure
			var margin:=minf(2.14,maxf(0.,person.w-dist)*16.)
			if dist<person.w and lateral.dot(normal)<margin:
				lateral+=normal*(margin-lateral.dot(normal))
	velocity.x = lateral.x
	velocity.z = lateral.z
	grace = 0.105 if floor_before else maxf(0.0,grace-dt)
	jump_buffer = 0.125 if not story and Input.is_action_just_pressed("jump") else maxf(0.0,jump_buffer-dt)
	if anchored: jump_buffer=0.
	if jump_buffer > 0.0 and grace > 0.0:
		velocity.y = 5.5
		jump_buffer = 0
		grace = 0
	elif not floor_before and not swimming:
		velocity.y = maxf(-28, velocity.y-16.8*dt)
	var old := global_position
	var falling := velocity.y
	move_and_slide()
	var moved := global_position-old
	var speed := Vector2(moved.x,moved.z).length()/dt
	var turn := 0.0
	if lateral.length_squared() > 0.09 or $Orbit.first_person or swing>=0.:
		var target: float = $Orbit.yaw if $Orbit.first_person or swing>=0. else atan2(-lateral.x,-lateral.z)
		var facing := visual.rotation.y
		var next := lerp_angle(facing,target,1.0-exp(-15.0*dt))
		turn = angle_difference(facing,next)/dt
		visual.basis = Basis(Vector3.UP,next)
	if is_on_floor() and not swimming:
		var stride := lerpf(1.75,3.30,smoothstep(WALK,RUN,speed))
		var upcoming := phase+TAU*moved.length()/stride
		var landed := not floor_before and falling < -2.4
		if landed or (speed > 0.3 and floori(upcoming/PI) != floori(phase/PI)):
			var contact := global_position
			if not landed:
				var side := -1. if fposmod(upcoming,TAU)<PI else 1.
				contact += visual.global_basis.x*.104*side - visual.global_basis.z*.086
			footfall.emit(contact,speed,landed)
		phase = fposmod(upcoming,TAU)
	if not $Orbit.story and visual.has_method("pose"):
		if visual.has_method("outdoors"): visual.outdoors(dt,swimming,speed,swing)
		if not swimming: visual.pose(dt,speed,velocity.y,is_on_floor(),phase,turn)
	$Orbit.follow(dt,global_position,speed,get_floor_normal() if is_on_floor() else Vector3.ZERO)
	visual.visible = not $Orbit.story and $Orbit.arm > 0.82
