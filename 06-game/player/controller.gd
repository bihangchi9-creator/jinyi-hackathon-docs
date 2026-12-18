extends CharacterBody3D

signal footfall(at: Vector3, speed: float, landed: bool)
signal recovered
const WALK := 3.1
const RUN := 6.4
var home := Vector3.ZERO
var phase := 0.0
var grace := 0.0
var jump_buffer := 0.0
var visual: Node3D
var movement_scale := 1.0

func _ready() -> void:
	visual = $Visual
	home = global_position
	$Orbit.reset(home)

func set_spawn(at: Vector3) -> void:
	home = at
	global_position = at+Vector3.UP*0.08
	velocity = Vector3.ZERO
	grace = 0.
	jump_buffer = 0.
	phase = 0.
	visual.basis = Basis.IDENTITY
	$Orbit.reset(global_position)
	reset_physics_interpolation()

func replace_visual(scene: PackedScene) -> void:
	var replacement := scene.instantiate() as Node3D
	replacement.rotation.y = visual.rotation.y
	remove_child(visual)
	visual.queue_free()
	visual = replacement
	add_child(replacement)

func _physics_process(dt: float) -> void:
	if Input.is_action_just_pressed("recover") or position.y < -12.0:
		set_spawn(home)
		recovered.emit()
		return
	var stick := Input.get_vector("move_left","move_right","move_forward","move_back")
	var wish := Vector3(stick.x,0,stick.y).rotated(Vector3.UP,$Orbit.yaw)
	var speed_limit := (RUN if Input.is_action_pressed("sprint") else WALK)*movement_scale
	var floor_before := is_on_floor()
	var lateral := Vector3(velocity.x,0,velocity.z)
	var force := (30.0 if stick.is_zero_approx() else 23.5) if floor_before else 8.0
	lateral = lateral.move_toward(wish*speed_limit,dt*force)
	velocity.x = lateral.x
	velocity.z = lateral.z
	grace = 0.105 if floor_before else maxf(0.0,grace-dt)
	jump_buffer = 0.125 if Input.is_action_just_pressed("jump") else maxf(0.0,jump_buffer-dt)
	if jump_buffer > 0.0 and grace > 0.0:
		velocity.y = 5.5
		jump_buffer = 0
		grace = 0
	elif not floor_before:
		velocity.y = maxf(-28, velocity.y-16.8*dt)
	var old := global_position
	var falling := velocity.y
	move_and_slide()
	var moved := global_position-old
	var speed := Vector2(moved.x,moved.z).length()/dt
	var turn := 0.0
	if lateral.length_squared() > 0.09 or $Orbit.first_person:
		var target: float = $Orbit.yaw if $Orbit.first_person else atan2(-lateral.x,-lateral.z)
		var facing := visual.rotation.y
		var next := lerp_angle(facing,target,1.0-exp(-15.0*dt))
		turn = angle_difference(facing,next)/dt
		visual.basis = Basis(Vector3.UP,next)
	if is_on_floor():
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
	if visual.has_method("pose"):
		visual.pose(dt,speed,velocity.y,is_on_floor(),phase,turn)
	$Orbit.follow(dt,global_position,speed,get_floor_normal() if is_on_floor() else Vector3.ZERO)
	visual.visible = $Orbit.arm > 0.82
