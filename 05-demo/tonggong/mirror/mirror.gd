extends Node3D
## One GPU texture of the remembered scene. Only a pose or a change of viewpoint
## invalidates it. Waves, rain and the advancing light are evaluated on the pond.
const Hall := preload("res://museum/hall.gd")
const Canopy := preload("res://museum/canopy.gd")
const Worker := preload("res://mirror/mason.gd")
const GLAZE := preload("res://museum/memory.gdshader")
const LAKE := preload("res://mirror/lake.gdshader")
const SKY := preload("res://art/dawn.png")
const SHORE := 2.52
const SURFACE := -.035
const RINGS := 10
const TOUCHES := 7
const LIFETIME := 2.2

var _capture: SubViewport
var _camera: Camera3D
var _water := ShaderMaterial.new()
var _mason: Worker
var _events := PackedVector4Array()
var _strike: float = 10.0
var _time: float = 0.0
var _amount: float = 0.0
var _bow: float = 0.0
var _last: float = -4.0
var _touch: int = 0
var _knock: int = 0
var _azimuth: float = 0
var _dirty: bool = true

func _ready() -> void:
	_events.resize(RINGS)
	_events.fill(Vector4(0,0,-5,0))
	_capture = SubViewport.new()
	_camera = Camera3D.new()
	_mason = Worker.new()
	_capture.name = "ReflectedWorld"
	_capture.size = Vector2i(1344,560)
	_capture.own_world_3d = true
	_capture.transparent_bg = true
	_capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_capture.gui_disable_input = true
	_capture.physics_object_picking = false
	add_child(_capture)
	_prepare_capture()
	_water.shader = LAKE
	_water.set_shader_parameter(&"pavilion",_capture.get_texture())
	_water.set_shader_parameter(&"hills",SKY)
	_water.set_shader_parameter(&"rings",_events)
	var pond := MeshInstance3D.new()
	pond.name = "Water"
	var plane := PlaneMesh.new()
	plane.size = Vector2(14.0,10.0-SHORE)
	pond.mesh = plane
	pond.position = Vector3(0,SURFACE,(10.0+SHORE)*.5)
	pond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pond.material_override = _water
	add_child(pond)
	RenderingServer.frame_post_draw.connect(_freeze)

func _freeze() -> void:
	if _capture.render_target_update_mode==SubViewport.UPDATE_ONCE:
		_capture.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_freeze):
		RenderingServer.frame_post_draw.disconnect(_freeze)

func _prepare_capture() -> void:
	_capture.add_child(_camera)
	_camera.fov = 23.0
	_camera.far = 24.0
	_aim(0.0)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0,0,0,0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bbd1dd")
	env.ambient_light_energy = .36
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_camera.environment = env
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-36,-44,0)
	sun.light_color = Color("ffdfaf")
	sun.light_energy = .84
	_capture.add_child(sun)
	var glaze := ShaderMaterial.new()
	glaze.shader = GLAZE
	glaze.set_shader_parameter(&"amount",1.0)
	for mesh: ArrayMesh in [Hall.new().make(),Canopy.new().make()]:
		var model := MeshInstance3D.new()
		model.mesh = mesh
		model.material_override = glaze
		model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_capture.add_child(model)
	_capture.add_child(_mason)

func _aim(angle: float) -> void:
	_azimuth = angle
	var focus := Vector3(0,2.04,-1.30)
	_camera.position = focus+Vector3(0,1.11,12.3).rotated(Vector3.UP,angle)
	_camera.look_at(focus)

func reflect(amount: float, rain: float, cam: Camera3D) -> void:
	_amount = clampf(amount,0.0,1.0)
	_water.set_shader_parameter(&"memory",_amount)
	_water.set_shader_parameter(&"rain",clampf(rain,0.0,1.0))
	if _amount>0.0 and is_instance_valid(cam):
		var eye: Vector3 = cam.global_position
		var angle: float = clampf(atan2(eye.x,eye.z+1.3),-.35,.35)
		if absf(_azimuth-angle)>.0015:
			_aim(angle)
			_dirty = true
	if _dirty and _amount>0.0:
		_capture.render_target_update_mode = SubViewport.UPDATE_ONCE
		_dirty = false

func ripple(world: Vector3, strike: bool) -> void:
	# Reserve three entries so dragging never replaces the three call-and-response taps.
	var slot: int = _touch
	if strike:
		slot = TOUCHES+_knock
		_knock = (_knock+1)%(RINGS-TOUCHES)
		_strike = 0
		_pose()
	else:
		var previous: Vector4 = _events[(_touch+TOUCHES-1)%TOUCHES]
		if _time-previous.z < .045 and Vector2(previous.x-world.x,previous.y-world.z).length_squared()<.013:
			return
		_touch = (_touch+1)%TOUCHES
	_events[slot] = Vector4(world.x,world.z,_time,1.0 if strike else .0)
	_water.set_shader_parameter(&"rings",_events)
	_water.set_shader_parameter(&"active_rings",true)
	_last = _time

func bow(v: float) -> void:
	var value: float = clampf(v,0.0,1.0)
	if not is_equal_approx(value,_bow):
		_bow = value
		_pose()

func _pose() -> void:
	_mason.pose(_strike,_bow)
	_dirty = true
	if _amount>0.0:
		_capture.render_target_update_mode = SubViewport.UPDATE_ONCE
		_dirty = false

func _process(delta: float) -> void:
	var had_rings: bool = _time-_last <= LIFETIME
	_time += delta
	_water.set_shader_parameter(&"clock",_time)
	if had_rings and _time-_last>LIFETIME:
		_water.set_shader_parameter(&"active_rings",false)
	if _strike<.53:
		_strike += delta
		_pose()
