extends "res://integration/tests/walk.gd"
## Act only through viewport input. No writes to a timeline, camera transform,
## save or story state. --headless checks logic, Metal also checks actual frames.
var m: Node3D
var logbook: RefCounted
var stage: Node3D
var metal := DisplayServer.get_name()!="headless"

func _start() -> void:
	game = load("res://Main.tscn").instantiate()
	screen.add_child(game)
	m = game.investigation
	memory = m
	logbook = m.ledger
	stage = m.studio
	player = game.get_node("Player")
	eye = screen.get_camera_3d()
	orbit = player.get_node("Orbit")
	create_timer(910. if "--linger" in OS.get_cmdline_user_args() else 600.,true).timeout.connect(func(): push_error("Investigation timed out"); quit(2))
	await frames(21)
	await route()
	print("CASE / ",m.state," / ",logbook.data.n," mornings / ",logbook.data.notes.size()," memories / ",snappedf(travel,.01)," m / failures ",failures)
	# Let the mixer retire voices after the last frame (the final page is
	# paused and a fixed-step run can finish inside one audio buffer).
	screen.queue_free()
	paused=false
	for tick in 10:
		await process_frame
		OS.delay_msec(14)
	quit(1 if failures else 0)

func pump() -> void:
	if metal:
		screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		RenderingServer.force_draw(false)
		RenderingServer.force_draw(false)
		screen.render_target_update_mode = SubViewport.UPDATE_DISABLED

func send(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	screen.push_input(event,true)

func press(code: Key) -> void:
	await frames(2)
	send(code,true)
	pump()
	await frames(3)
	send(code,false)
	await frames(3)

func pick(pos: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.position = pos
	ev.global_position = pos
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	screen.push_input(ev,true)

func swipe(point: int) -> void:
	var r: Rect2 = m.hud.RAIL
	# The strand lives in the 1080p composition. Input events live in the
	# viewport, including any offset introduced by narrower or wider screens.
	r = Rect2(m.hud.origin+r.position*m.hud.zoom,r.size*m.hud.zoom)
	pick(Vector2(r.position.x+r.size.x*m.frame_at*.001,r.get_center().y),true)
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(r.position.x+r.size.x*point*.001,r.get_center().y)
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	screen.push_input(motion,true)
	pick(motion.position,false)
	await frames(8)
	expect(m.frame_at==point,"slider "+str(point)+" got "+str(m.frame_at))

func until(s: String,limit := 480) -> void:
	for i in limit:
		if m.state==s:
			break
		await frames(1)
	print("ENTER ",m.state," ",Engine.get_physics_frames()," / ",m.modal)
	if m.state!=s:
		expect(false,"wanted "+s+", got "+m.state+" "+m.modal+" "+m.tip)
		await capture("stuck-"+s)
		quit(1)

func route() -> void:
	await oil()
	await capture("16-search")

func oil() -> void:
	expect(game.memory==null and game.prop==null and m.state=="title","one story")
	await capture("00-cover")
	await press(KEY_ENTER)
	await until("wake",22)
	await frames(91)
	await capture("01-morning")
	await until("opening")
	await frames(97)
	await capture("02-blame")
	await until("kill")
	await frames(72)
	await capture("03-crash")
	await frames(24)
	await capture("03b-beam")
	await unwind()
	await until("oil",580)
	await frames(26)
	expect(logbook.data.n==2 and stage.offering.shards.visible,"lamp has broken")
	await capture("05-shards")
	await swipe(224)
	await press(KEY_ENTER)
	expect(logbook.data.photos.is_empty() and "太早" in m.tip,"premature photo")
	await capture("06-before")
	await swipe(715)
	await press(KEY_ENTER)
	expect(logbook.data.photos.is_empty() and "太迟" in m.tip,"late threshold")
	await swipe(500)
	await capture("07-oil")
	expect(stage.offering.flame.fuel>.93 and stage.offering.lamp.visible and not stage.offering.shards.visible,"one frame proves order")
	await press(KEY_ENTER)
	expect(m.modal=="oil" and logbook.data.photos.size()==1,"frozen proof")
	if metal:
		expect(logbook.pictures.size()==1,"rendered evidence")
	await capture("08-leaf")
	await press(KEY_1)
	expect(m.state=="oil" and m.modal=="" and not logbook.data.verified[0],"false inference")
	await capture("09-denied")
	await press(KEY_ENTER)
	expect(logbook.data.photos.size()==1,"same frame deduplicated")
	await press(KEY_2)
	await until("trial",38)
	await frames(229)
	expect(not stage.offering.lamp.visible and not stage.offering.shards.visible and stage.offering.flame.fuel>.95,"causal re-test")
	await capture("10-removed")
	await until("confirmed")
	await frames(28)
	expect(logbook.data.verified[0],"verified once")
	await capture("11-result")
	await until("search",1030)
	await frames(65)
	expect(logbook.chapter()==1 and logbook.data.n==3 and logbook.data.photos.size()==1,"proof survived")

func unwind() -> void:
	await until("rewind")
	await frames(57)
	await capture("04a-frozen")
	var beam: float = stage.beam.position.y
	send(KEY_E,true)
	await frames(73)
	await capture("04b-lintel")
	expect(stage.beam.position.y>beam+1. and stage.beam.visible,"beam returns")
	await frames(110)
	send(KEY_E,false)
	await frames(17)
	var point: Vector3 = stage.offering.fragments[6].position
	var t: float = stage.offering.flame.moment
	await capture("04c-midair")
	await frames(63)
	expect(point.is_equal_approx(stage.offering.fragments[6].position) and is_equal_approx(stage.offering.flame.moment,t),"freeze metal, ceramic and smoke")
	pick(Vector2(928,331),true)
	await frames(54)
	pick(Vector2(928,331),false)
	await frames(15)
	await capture("04d-gather")
	await press(KEY_ENTER)
	expect(m.state=="rewind" and stage.offering.lamp.visible,"unfinished memory waits")
	send(KEY_RIGHT,true)
	await frames(54)
	send(KEY_RIGHT,false)
	await frames(12)
	expect(point.distance_to(stage.offering.fragments[6].position)<.0005 and absf(stage.offering.flame.moment-t)<.0003,"reverse the same event twice")
	send(KEY_E,true)
	await frames(103)
	await capture("04e-upright")
	await frames(67)
	await capture("04f-cooling")
	await frames(69)
	await capture("04g-quiet")
	await frames(83)
	send(KEY_E,false)
	await frames(22)
	await capture("04h-tea")
	expect(m.rebuild==1. and stage.offering.lamp.visible and not stage.eras.active.visible and stage.offering.flame.fuel==0.,"fire withdrawn")
	await press(KEY_ENTER)
	await until("wake",19)
