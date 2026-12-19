extends SceneTree
## Exercise the active player lens, input bindings and motor, including braking.
## No fixture writes to the camera, character transforms or puzzle state.
var game: Node
var memory: Node3D
var player: CharacterBody3D
var eye: Camera3D
var orbit: Node3D
var failures := 0
var snaps := OS.get_environment("TIANYI_CAPTURES")
var travel := 0.
var last := Vector3.ZERO
var screen: SubViewport
var held: Dictionary = {}

func _initialize() -> void:
	root.unfocusable = true
	screen = SubViewport.new()
	screen.size = Vector2i(1920,1080)
	screen.own_world_3d = true
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(screen)
	_start.call_deferred()

func _start() -> void:
	game = load("res://Main.tscn").instantiate()
	screen.add_child(game)
	memory = game.memory
	player = game.get_node("Player")
	eye = screen.get_camera_3d()
	orbit = player.get_node("Orbit")
	create_timer(390.).timeout.connect(func(): push_error("Route timed out"); quit(2))
	await frames(24)
	await route()
	print("ROUTE / ",snappedf(travel,.01)," m / failures ",failures)
	quit(1 if failures else 0)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		var d := last.distance_to(player.position)
		if d < .20:
			travel += d
		last = player.position

func expect(value: bool, label: String) -> void:
	if not value:
		failures += 1
		push_error("At "+str(player.position)+" / "+label)

func key(code: Key, down: bool) -> void:
	if held.get(code,false)==down:
		return
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	held[code] = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func mouse(down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func capture(label: String) -> void:
	print(label," ",player.position," eye ",eye.rotation," sight ",orbit.yaw," ",orbit.pitch)
	if snaps.is_empty() or DisplayServer.get_name()=="headless":
		return
	screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# Render a sample without advancing play time or relying on an unobscured OS window.
	for i in 8:
		RenderingServer.force_draw(false)
	var frame := screen.get_texture().get_image()
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	expect(frame.save_jpg(snaps.path_join(label+".jpg"),.95)==OK,"save "+label)

func walk(x: float,z: float) -> void:
	var goal := memory.to_global(Vector3(x,0,z))
	var grounded := true
	for i in 430:
		var delta := goal-player.position
		delta.y = 0.
		var brake := player.velocity*player.velocity.length()/60.
		var stick := (delta-brake).rotated(Vector3.UP,-orbit.yaw)
		if delta.length()<.105 or (stick.length()<.045 and delta.length()<.16):
			break
		var axis := stick.normalized()
		key(KEY_W,axis.z<-.38)
		key(KEY_S,axis.z>.38)
		key(KEY_A,axis.x<-.38)
		key(KEY_D,axis.x>.38)
		await frames(1)
		grounded = grounded and player.is_on_floor()
	for code in [KEY_W,KEY_A,KEY_S,KEY_D]:
		key(code,false)
	await frames(8)
	expect(grounded,"lost ground")
	expect(player.position.distance_to(goal)<.21,"blocked en route to "+str(goal))

func look(target: Vector3) -> void:
	var direction := eye.global_position.direction_to(target)
	var heading := atan2(-direction.x,-direction.z)
	var pitch := asin(direction.y)
	for i in 220:
		var dx: float = angle_difference(orbit.yaw,heading)-(-orbit.key_rate.x*absf(orbit.key_rate.x)*1.81/11.)
		var dy: float = pitch-orbit.pitch+orbit.key_rate.y*absf(orbit.key_rate.y)*1.04/11.
		key(KEY_LEFT,dx>.019)
		key(KEY_RIGHT,dx<-.019)
		key(KEY_UP,dy>.011)
		key(KEY_DOWN,dy<-.011)
		if absf(dx)<.02 and absf(dy)<.012 and orbit.key_rate.length()<.1:
			break
		await frames(1)
	for code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		key(code,false)
	await frames(12)
	expect(-eye.global_basis.z.dot(direction)>.995,"missed aim "+str(target))

func route() -> void:
	expect(orbit.first_person and eye.current and game.prop==null,"first person and no ring")
	await capture("D")
	for code in [KEY_V,KEY_E,KEY_SPACE]:
		key(code,true)
		await frames(6)
		expect(player.is_on_floor() and orbit.first_person,"input collision")
		key(code,false)
		await frames(12)
	await walk(0,3.06)
	await walk(-3.4,2.99)
	await walk(-3.36,.58)
	await look(memory.at("B")+Vector3.UP)
	await capture("B")
	await walk(-3.4,2.99)
	await walk(3.42,2.99)
	await walk(3.4,.58)
	await look(memory.at("C")+Vector3.UP)
	await capture("C")
	await walk(3.42,2.99)
	await walk(0,3.04)
	await look(memory.at("Threshold")+Vector3.UP*1.2)
	await capture("A")
	await walk(0,7.65)
	expect(game.find_children("*","Camera3D",true,false).size()==1,"single eye")
