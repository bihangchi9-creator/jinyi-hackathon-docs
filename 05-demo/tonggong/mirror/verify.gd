extends SceneTree
## godot --windowed --resolution 1600x900 --script res://mirror/verify.gd
const Mirror := preload("res://mirror/mirror.gd")
const Stage := preload("res://museum/stage.gd")
const Rain := preload("res://code/rain.gd")
var _camera := Camera3D.new()
var _mirror := Mirror.new()
var _bad: int = 0
var _debug_shots: bool = OS.get_cmdline_user_args().has("--inspect")

func _init() -> void:
	call_deferred("run")
	create_timer(40.0).timeout.connect(func() -> void: quit(2))

func run() -> void:
	root.add_child(Stage.new())
	var rain := Rain.new()
	root.add_child(rain)
	rain.climate(0,1,0,0)
	root.add_child(_camera)
	_camera.position = Vector3(0,4.1,9)
	_camera.look_at(Vector3(0,0,1.85))
	_camera.fov = 36
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("46565c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b6c7d1")
	env.ambient_light_energy = .43
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.ssao_enabled = true
	_camera.environment = env
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-29,-44,0)
	key.light_color = Color("ffefda")
	key.light_energy = 1.05
	key.shadow_enabled = true
	root.add_child(key)
	await process_frame
	await process_frame
	var hooks: int = RenderingServer.frame_post_draw.get_connections().size()
	var start: int = Time.get_ticks_msec()
	root.add_child(_mirror)
	print("Build ms ",Time.get_ticks_msec()-start)
	var capture: SubViewport = _mirror.get_node("ReflectedWorld")
	var water: MeshInstance3D = _mirror.get_node("Water")
	var bounds: AABB = water.transform*water.get_aabb()
	require(bounds.position.is_equal_approx(Vector3(-7,-.035,2.52)) and bounds.end.is_equal_approx(Vector3(7,-.035,10)))
	require(capture.world_3d!=root.world_3d and capture.own_world_3d)
	require(root.get_camera_3d()==_camera and capture.get_camera_3d()!=_camera)
	var texture_id: RID = capture.get_texture().get_rid()
	var screen: bool = DisplayServer.get_name()!="headless"
	await hold(0.0,1.0,6)
	require(capture.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	await detail("rain")
	await hold(.57,.38,6)
	await detail("half")
	await hold(1.0,0.0,20)
	if screen:
		await RenderingServer.frame_post_draw
		require(capture.render_target_update_mode==SubViewport.UPDATE_DISABLED)
		var image: Image = root.get_texture().get_image()
		require(image.save_png("res://dev/reflection.png")==OK)
		print("Captured ",image.get_size())
		if _debug_shots:
			require(capture.get_texture().get_image().save_png("res://mirror/.view.png")==OK)
	if screen:
		print("Reflected draw calls ",capture.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	var count: int = capture.find_children("*","",true,false).size()
	for i: int in 500:
		_mirror.reflect(1.0,0.0,_camera)
		_mirror.bow(0.0)
	require(count==capture.find_children("*","",true,false).size())
	require(texture_id==capture.get_texture().get_rid())
	print("500 calls, stable texture RID, subscene nodes ", count)
	for i: int in 3:
		_mirror.ripple(Vector3(.59,-.035,3.02),true)
		require(capture.render_target_update_mode==SubViewport.UPDATE_ONCE)
		await hold(1.0,0.0,10)
	await detail("strike")
	for i: int in 11:
		_mirror.ripple(Vector3(-1.71+i*.221,-.035,3.85),false)
		await hold(1.0,0.0,2)
	await detail("stroke")
	await hold(1.0,0.0,100)
	for i: int in 61:
		_mirror.bow(i/60.0)
		await hold(1.0,0.0,1)
		if i==24 or i==39:
			await detail("bow%d" % i)
	await hold(1.0,0.0,7)
	if screen:
		require(capture.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	await detail("rest")
	_camera.position.x += .19
	_mirror.reflect(1.0,0.0,_camera)
	require(capture.render_target_update_mode==SubViewport.UPDATE_ONCE)
	await hold(1.0,0.0,2)
	require(count==capture.find_children("*","",true,false).size())
	require(texture_id==capture.get_texture().get_rid())
	_mirror.queue_free()
	await process_frame
	await process_frame
	require(not is_instance_valid(capture))
	require(hooks==RenderingServer.frame_post_draw.get_connections().size())
	print("SubViewport and post-draw hook released")
	print("Mirror failures ",_bad)
	quit(1 if _bad else 0)

func hold(amount: float, rain: float, frames: int) -> void:
	for i: int in frames:
		_mirror.reflect(amount,rain,_camera)
		await process_frame

func detail(tag: String) -> void:
	if _debug_shots and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image: Image = root.get_texture().get_image()
		var part: Image = image.get_region(Rect2i(0,494,1600,406))
		require(part.save_png("res://mirror/.%s.png" % tag)==OK)

func require(value: bool) -> void:
	if not value:
		push_error("Reflection invariant failed")
		_bad += 1
