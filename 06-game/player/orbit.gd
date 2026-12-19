extends Node3D
## One viewer. Sweeping the eye's near-plane footprint keeps it on the player's side of a wall.
const Land = preload("res://world/terrain/land.gd")
const EYE_MASK := 1 | 4 | 8
const SENSITIVITY := 0.00225
var yaw := 0.0
var pitch := -0.071
var first_person := false
var story := false
var steering := false
var turn_id := 0
var lens := 67.0
var distance := 4.34
var arm := 4.34
var aim := Vector3.ZERO
var key_rate := Vector2.ZERO
var interest: Node3D
var framing := 0.0
var last_focus := Vector3.ZERO
var shoulder := 1.0
var descent := 0.
var inclination := 0.
var probe := PhysicsRayQueryParameters3D.new()
var query := PhysicsShapeQueryParameters3D.new()

func _ready() -> void:
	var hull := SphereShape3D.new()
	hull.radius = 0.19
	probe.collision_mask = 1
	query.shape = hull
	query.collision_mask = EYE_MASK

func _unhandled_input(event: InputEvent) -> void:
	if steering:
		return
	if event.is_action_pressed("viewpoint"):
		if not story:
			first_person = not first_person
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		if event.screen_relative.length_squared()>1.:
			turn_id += 1
		var rate: float = SENSITIVITY * ($Eye.fov/67.0 if story else 1.0)
		yaw = wrapf(yaw-event.screen_relative.x*rate,-PI,PI)
		pitch = clampf(pitch-event.screen_relative.y*rate,-1.48 if story else -1.23,1.15 if story else 1.03)
	if story:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(5.8, distance+0.35)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(1.65, distance-0.35)

func frame_prop(obj: Node3D) -> void:
	interest = obj
	if obj:
		last_focus = obj.contact_position() if obj.has_method("contact_position") else obj.global_position
		shoulder = -1.0 if (last_focus-aim).dot(global_basis.x)<-.08 else 1.0

func reset(at: Vector3) -> void:
	aim = at+Vector3.UP*1.49
	yaw = 0.0
	pitch = -0.071
	basis = Basis.from_euler(Vector3(pitch,yaw,0))
	descent = 0.
	inclination = 0.
	arm = distance
	global_position = aim
	$Eye.position = Vector3(0.58,0,arm)
	key_rate = Vector2.ZERO
	first_person = story
	framing = 0.0
	$Eye.basis = Basis.IDENTITY
	if story:
		set_sight(0.,-.106)

func set_sight(heading: float, tilt: float) -> void:
	yaw = heading
	pitch = tilt
	key_rate = Vector2.ZERO
	arm = 0.
	aim = get_parent().global_position+Vector3.UP*1.61
	global_transform = Transform3D(Basis.from_euler(Vector3(pitch,yaw,0)),aim)
	$Eye.transform = Transform3D.IDENTITY
	$Eye.fov = lens
	$Eye.near = .035
	reset_physics_interpolation()

# Read the approach and the ground under the trailing arm. Ignore drops,
# ledges and vertical obstacles. The player's input angles stay independent.
func _grade(world: PhysicsDirectSpaceState3D, at: Vector3, offset: Vector3) -> float:
	var reach := offset.length()
	probe.from = at+offset+Vector3.UP*(reach+.24)
	probe.to = at+offset-Vector3.UP*(reach+.24)
	var hit := world.intersect_ray(probe)
	if hit.is_empty() or hit.normal.y < .62:
		return 0.
	var drop: float = (at.y-hit.position.y)/reach
	if absf(drop)>1.02:
		return 0.
	return drop

func _descent(dt: float, at: Vector3, normal: Vector3, boom: float) -> float:
	var desired := 0.
	if not first_person and normal.y>.6 and absf(pitch)<.66:
		var forward := Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var space := get_world_3d().direct_space_state
		var ahead := _grade(space,at,forward*1.6)
		var behind := -_grade(space,at,-forward*minf(3.25,boom*.87))
		var center := forward.dot(normal)/normal.y
		# A single rock or a ledge must not tip the horizon.
		var grade := clampf(.26*ahead+.54*behind+.2*center,0.,.85)
		grade = minf(grade,maxf(center,minf(ahead,behind))+.18)
		desired = .44*smoothstep(.11,.63,grade)
		desired *= (1.-smoothstep(-.075,.30,pitch))*smoothstep(-.72,-.09,pitch)
		desired *= 1.-framing
	inclination = lerpf(inclination,desired,1.-exp(-dt*9.))
	descent = lerpf(descent,inclination,1.-exp(-dt*8.))
	return 0. if first_person else descent

func follow(dt: float, at: Vector3, speed: float, floor_normal: Vector3) -> void:
	var direction := Input.get_vector("look_left","look_right","look_up","look_down")
	if steering:
		direction = Vector2.ZERO
		key_rate = Vector2.ZERO
	if not direction.is_zero_approx():
		turn_id += 1
	key_rate = key_rate.move_toward(direction,dt*5.5)
	yaw = wrapf(yaw-key_rate.x*1.81*dt,-PI,PI)
	pitch = clampf(pitch-key_rate.y*1.04*dt,-1.48 if story else -1.23,1.15 if story else 1.03)
	var focus := at+Vector3.UP*(1.61 if first_person or story else 1.49)
	aim = aim.lerp(focus,1.0-exp(-18.0*dt))
	aim.x = focus.x
	aim.z = focus.z
	global_position = aim
	if story:
		# The eye is inside the capsule. Never run the trailing camera sweep here.
		global_basis = Basis.from_euler(Vector3(pitch,yaw,0))
		$Eye.fov = lerpf($Eye.fov,lens,1.-exp(-8.*dt))
		return
	var boom := distance+smoothstep(3.1,6.4,speed)*0.32
	var tilt := _descent(dt,at,floor_normal,boom)
	basis = Basis.from_euler(Vector3(maxf(-1.23,pitch-tilt),yaw,0))
	query.transform = Transform3D(Basis.IDENTITY,aim)
	# Shift over the shoulder while inspecting a nearby object. Input yaw stays player-relative.
	var requested := 0.0
	if is_instance_valid(interest) and not first_person:
		last_focus = interest.contact_position() if interest.has_method("contact_position") else interest.global_position
		requested = 1.0-smoothstep(.55,2.6,speed)
	framing = lerpf(framing,requested,1.0-exp(-4.72*dt))
	var inspection := global_basis.z*1.78+global_basis.x*shoulder*1.72+Vector3.UP*.45
	var visiting:bool=get_parent().story
	var offset := lerpf(.39 if visiting else .58,2.33,smoothstep(.22,.99,pitch))
	query.motion = (global_basis.z*boom+global_basis.x*offset).lerp(inspection,framing)
	# Limit the sweep just above the water. A submerged third-person eye would
	# otherwise see the underside of the refraction shader while looking up.
	var end := aim+query.motion
	if end.y<Land.WATER+.19 and aim.y>Land.WATER+.19 and query.motion.y<-.01:
		var cut := (Land.WATER+.19-aim.y)/query.motion.y
		var crossing := aim+query.motion*cut
		if Land.basin(crossing.x,crossing.z)<1.13:
			query.motion *= cut
	var world := get_world_3d().direct_space_state
	var safe := world.cast_motion(query)[0]*query.motion.length()
	var ray := PhysicsRayQueryParameters3D.create(aim,aim+query.motion,EYE_MASK)
	var hit := world.intersect_ray(ray)
	if not hit.is_empty():
		safe = minf(safe,aim.distance_to(hit.position)-0.18)
	safe = maxf(0.05,safe-0.015)
	var goal := 0.0 if first_person else safe
	arm = minf(safe,lerpf(arm,goal,1.0-exp(-dt*(16. if first_person else 8.5))))
	$Eye.global_position = aim+query.motion.normalized()*arm
	# Build a new unit basis from the input angles each tick. Decomposing a
	# previous rotation can accumulate scale error on a long walk.
	var gaze := global_basis.orthonormalized()
	if framing > .001 and not first_person:
		var point := aim.lerp(last_focus,.65)
		var sight: Vector3 = $Eye.global_position.direction_to(point)
		if absf(sight.y)<.97:
			gaze = gaze.slerp(Basis.looking_at(sight),framing)
	$Eye.global_basis = gaze
	var field := 67.0 if first_person else (64. if visiting else 53.0)
	$Eye.fov = lerpf($Eye.fov,field+smoothstep(3.4,6.4,speed)*4,1.0-exp(-5.0*dt))
