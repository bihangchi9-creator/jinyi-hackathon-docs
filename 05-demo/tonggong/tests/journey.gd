extends SceneTree
const PHASES: Array[String] = [
	"open", "reveal", "clean", "seat", "join", "tiles", "robe", "newstone", "sign", "pond", "echo", "end"]
var game: Node3D
var began: int
var step: String = "load Main"
var cursor: Vector2 = Vector2.ZERO
var shots: int = 0
var failed: bool = false
var heard: Array[float] = []

func _initialize() -> void:
	began = Time.get_ticks_msec()
	run.call_deferred()

func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() - began >= 45000:
		fail("45s watchdog")
	if is_instance_valid(game) and game.echoes > heard.size():
		heard.append(Time.get_ticks_usec() / 1000000.0)
	return false
func fail(reason: String) -> void:
	if failed: return
	failed = true
	if is_instance_valid(game):
		print("phase=", game.phase, " lock=", game.lock, " hovered=", game.hovered,
			" hold=", game.hold, " mouse=", cursor, " hint=", game.hint)
		snap("failure")
	push_error("JOURNEY FAIL at %s (%s)" % [step, reason])
	quit(1)

func snap(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var frame: Image = root.get_texture().get_image()
	if frame.save_png("res://dev/journey-" + label + ".png") != OK:
		push_error("JOURNEY screenshot failed " + label)
		quit(1)
	shots += 1

func until(label: String, predicate: Callable, timeout: int = 1000) -> void:
	step = label
	var deadline: int = Time.get_ticks_msec() + timeout
	while not predicate.call():
		if Time.get_ticks_msec() > deadline:
			fail("condition timeout")
			await process_frame
		await process_frame
	print("JOURNEY %5dms  %s" % [Time.get_ticks_msec() - began, label])

func stage(label: String, settle: float = 1.04) -> void:
	var phase: int = PHASES.find(label)
	await until(label, func() -> bool: return game.phase == phase and game.lock <= 0.0 and game.elapsed >= settle, 5500)
	snap(label)

func pos(id: String) -> Vector2:
	var cam: Camera3D = game.cam
	var body: StaticBody3D = game.item[id]
	var point: Vector3 = body.global_position
	# Aim on the near half of the actual pool, in front of the shoreline.
	if id == "water":
		point.z -= 2.6
	var pixel: Vector2 = cam.unproject_position(point)
	if cam.is_position_behind(point) or not root.get_visible_rect().has_point(pixel):
		fail("offscreen " + id + " " + str(pixel))
	return pixel

func move(to: Vector2, held: bool) -> void:
	var e: InputEventMouseMotion = InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	e.position = to
	e.global_position = to
	e.relative = to - cursor
	cursor = to
	root.push_input(e, true)

func button(pressed: bool) -> void:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.position = cursor
	e.global_position = cursor
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.pressed = pressed
	root.push_input(e, true)

func act(id: String, target: String = "", delta: Vector2 = Vector2.ZERO) -> void:
	step = id + " -> " + target
	var start: Vector2 = pos(id)
	var end: Vector2 = pos(target) if target != "" else start + delta
	end = end.clamp(Vector2.ONE, root.get_visible_rect().end - Vector2.ONE)
	move(start, false)
	button(true)
	print("input ", step, " at ", start, " picked=", game.hovered)
	if end != start:
		for i: int in range(1, 3):
			await process_frame
			move(start.lerp(end, i / 2.0), true)
	button(false)
	await physics_frame
	await process_frame

func key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		root.push_input(e, true)

func run() -> void:
	if FileAccess.file_exists("user://rain.save") and not OS.get_user_data_dir().contains("journey-sandbox"):
		fail("existing save, use isolated HOME as shown in the header")
		return
	if change_scene_to_file("res://Main.tscn") != OK:
		fail("scene unavailable")
		return
	await scene_changed
	game = current_scene as Node3D
	await stage("open")
	for i: int in range(3):
		await act("pad")
		await until("knock " + str(i+1), func() -> bool: return game.knocks.size() == i + 1)
		if i < 2:
			await create_timer(0.26 if i == 0 else 0.53).timeout
	var rhythm: Array[float] = game.knocks.duplicate()
	await stage("reveal")
	await act("lamp", "", Vector2(0, 195))
	await until("lamp lowered", func() -> bool: return game.lamp_down > 0.91)
	await stage("clean")
	for i: int in range(3):
		await act("brush", "stone")
		if game.dust <= 0.01:
			break
	await until("cleaned", func() -> bool: return game.dust <= 0.01)
	await stage("seat")
	await act("stone", "left")
	await until("wrong seat", func() -> bool: return game.seated == "left" and game.leak.visible and game.errors > 0)
	snap("gap")
	key(KEY_SPACE)
	await until("turned", func() -> bool: return game.turned)
	await act("stone", "right")
	await until("matched", func() -> bool: return game.seated == "right" and not game.leak.visible)
	await stage("join",1.42)
	await act("rule", "", Vector2(0, 155))
	await until("rule removed", func() -> bool: return game.pulled >= 0.94)
	await stage("tiles")
	await act("glass", "tile_a")
	await until("intact", func() -> bool: return game.diagnosed == 1 and not game.clay.visible)
	await act("glass", "tile_b")
	await until("cracked", func() -> bool: return game.diagnosed == 3 and game.clay.visible)
	snap("crack")
	await act("keep", "tile_a")
	await act("check", "tile_b")
	await act("tile_c", "store")
	await until("tags and tray", func() -> bool: return game.kept and game.checked and game.stored)
	await stage("robe")
	await act("portrait")
	await act("hunt")
	await until("both portraits", func() -> bool: return game.album == 3)
	await act("robe")
	await until("robe shown", func() -> bool: return game.portrait == 2)
	await act("bar", "", Vector2(280, 0))
	await until("visitor exposed", func() -> bool: return game.compared and game.fabric > 0.81)
	snap("visitor")
	await act("visitor")
	await stage("newstone")
	await act("sample", "left")
	await until("sample fitted", func() -> bool: return game.fitted)
	await act("rail", "", Vector2(280, 0))
	await until("screen moved", func() -> bool: return game.compared and game.fabric > 0.81)
	key(KEY_SPACE)
	await until("side mark", func() -> bool: return game.inspected)
	await act("sample", "return")
	await until("sample returned", func() -> bool: return game.returned and not game.fitted)
	await act("archive")
	await stage("sign")
	await act("seal", "book")
	await until("sealed", func() -> bool: return game.sealed and game.stamp.visible)
	await stage("pond")
	await act("lamp", "", Vector2(0, 195))
	await until("water lit", func() -> bool: return game.lamp_down > 0.91)
	await act("water")
	await until("water tapped", func() -> bool: return game.water_taps == 1)
	await until("echo", func() -> bool: return game.phase == PHASES.find("echo"), 2500)
	snap("reflection")
	await stage("end", 0.1)
	await until("three echoes", func() -> bool: return game.echoes == 3 and heard.size() == 3)
	print("knocks=", rhythm, " observed echoes=", heard, " trace=", game.trace_times)
	for i: int in [1, 2]:
		if absf((heard[i] - heard[i-1]) - (rhythm[i] - rhythm[i-1])) > 0.12:
			fail("echo interval " + str(i))
			return
	var previous: int = game.get_instance_id()
	key(KEY_R)
	await until("reload", func() -> bool: return is_instance_valid(current_scene) and current_scene.get_instance_id() != previous, 3500)
	game = current_scene as Node3D
	await until("reset", func() -> bool: return game.phase == 0 and game.knocks.is_empty() and game.echoes == 0)
	if failed: return
	print("JOURNEY PASS  ms=", Time.get_ticks_msec() - began, " screenshots=", shots)
	quit()
