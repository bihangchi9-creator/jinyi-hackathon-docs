extends "res://tests/journey.gd"
## From tonggong, on macOS, run in a fresh, isolated save directory.
## d=$(mktemp -d "$PWD/dev/choice-home.XXXXXX")
## HOME="$d" CFFIXED_USER_HOME="$d" godot --headless --path . --script res://tests/choices.gd
## Inherit the 45 s wall-clock watchdog and the camera-projected viewport input helpers.

var rhythm: Array[float] = []

func snap(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var frame: Image = root.get_texture().get_image()
	if frame.save_png("res://dev/choice-" + label + ".png") != OK:
		failed = true
		push_error("CHOICES failed to save " + label)
		quit(1)
	shots += 1

func place(source: String, target: String) -> void:
	await act(source)
	await until("picked " + source, func() -> bool: return game.hold == source and not game.down)
	await act(target)
	await until("released " + source, func() -> bool: return game.hold == "" and not game.down)

func partial_lamp() -> void:
	var phase: int = game.phase
	await act("lamp", "", Vector2(0, 86))
	await create_timer(0.12).timeout
	await until("lamp stays halfway", func() -> bool:
		return game.phase == phase and game.next_phase == -1 and not game.down \
			and game.lamp_down > 0.42 and game.lamp_down < 0.54)

func old_stone() -> void:
	await stage("open", 0.65)
	for i: int in range(3):
		await act("pad")
		await until("knock " + str(i+1), func() -> bool: return game.knocks.size() == i+1)
		if i < 2:
			await create_timer(0.19 if i == 0 else 0.34).timeout
	rhythm = game.knocks.duplicate()
	await stage("reveal")
	await partial_lamp()
	await act("lamp")
	await stage("clean")
	await act("record")
	await until("photo", func() -> bool: return game.record_seen)
	for i: int in range(3):
		await place("brush", "stone")
		if game.dust <= 0.01:
			break
	await stage("seat")
	var errors: int = game.errors
	await place("stone", "right")
	await until("wrong orientation rejected", func() -> bool:
		return game.seated == "right" and not game.turned and game.leak.visible \
			and game.errors == errors+1 and game.next_phase == -1)
	snap("backwards")
	key(KEY_SPACE)
	await until("turned in place", func() -> bool: return game.turned and not game.leak.visible)
	await stage("join", 1.32)
	await act("rule")
	await until("rule released", func() -> bool: return game.pulled >= 0.94)

func reject_tag(tag: String, tile: String) -> void:
	var origin: Vector3 = game.item[tag].position
	var before: int = game.errors
	await place(tag, tile)
	await until("rejected " + tag + " on " + tile, func() -> bool:
		return game.errors == before+1 and not game.kept and not game.checked \
			and game.item[tag].position.distance_to(origin) < 0.05 and game.next_phase == -1)

func tiles() -> void:
	await stage("tiles")
	await place("tile_c", "store")
	await until("stored first", func() -> bool: return game.stored and not game.sealed)
	# Try the seal and book positions while both are gated. The book may overlap a tile.
	await act("seal")
	await act("book")
	await until("early seal blocked", func() -> bool:
		return not game.sealed and not game.stamp.visible and game.hold != "seal" \
			and game.phase == PHASES.find("tiles") and game.next_phase == -1)
	key(KEY_ESCAPE)
	await place("glass", "tile_b")
	await until("B first", func() -> bool: return game.diagnosed == 2 and game.clay.visible)
	await act("glass")
	await until("lifted glass", func() -> bool: return game.selected == "" and not game.clay.visible)
	await place("glass", "tile_a")
	await until("A intact", func() -> bool: return game.diagnosed == 3 and not game.clay.visible)
	await act("glass")
	await reject_tag("check", "tile_a")
	await reject_tag("keep", "tile_b")
	await place("check", "tile_b")
	await place("keep", "tile_a")
	await until("tags corrected", func() -> bool: return game.kept and game.checked and game.stored)

func screen() -> void:
	await stage("robe")
	await act("bar")
	await until("screen gated", func() -> bool: return not game.compared and game.fabric == 0.0)
	await act("hunt")
	await act("portrait")
	await act("robe")
	await until("portraits then robe", func() -> bool: return game.album == 3 and game.portrait == 2)
	await act("bar")
	await until("open", func() -> bool: return game.fabric > 0.81 and game.item.visitor.visible)
	await act("bar")
	await until("closed", func() -> bool:
		return game.fabric < 0.1 and not game.item.visitor.visible and game.item.visitor.collision_layer == 0)
	snap("closed")
	await act("bar")
	await until("open again", func() -> bool: return game.fabric > 0.81 and game.item.visitor.visible)
	await act("visitor")

func resume_saved_scene() -> void:
	await until("checkpoint", func() -> bool:
		return game.phase == PHASES.find("newstone") and FileAccess.file_exists(game.checkpoint), 4200)
	var previous: int = game.get_instance_id()
	key(KEY_R)
	await until("restart", func() -> bool:
		return is_instance_valid(current_scene) and current_scene.get_instance_id() != previous \
			and current_scene.is_node_ready(), 3200)
	game = current_scene as Node3D
	await until("fresh opening", func() -> bool: return game.phase == 0 and game.knocks.is_empty())
	key(KEY_C)
	await stage("newstone")
	await until("C restored choices", func() -> bool:
		return game.seated == "right" and game.kept and game.checked and game.stored \
			and not game.returned and not game.sealed and game.knocks.size() == 3)
	for i: int in range(3):
		await until("restored beat " + str(i), func() -> bool: return is_equal_approx(game.knocks[i], rhythm[i]))

func preserve_gap() -> void:
	var tray: Vector3 = game.item.sample.position
	var errors: int = game.errors
	await act("archive")
	await until("early archive blocked", func() -> bool:
		return game.errors == errors+1 and not game.returned and game.next_phase == -1)
	await act("sample")
	await until("mark without fitting", func() -> bool: return game.inspected and not game.fitted and game.hold == "")
	await act("archive")
	await until("still needs screen", func() -> bool: return game.errors == errors+2 and not game.returned)
	await act("rail")
	await until("comparison", func() -> bool: return game.compared and game.fabric > 0.81)
	await act("archive")
	await until("archived untouched sample", func() -> bool:
		return game.returned and not game.fitted and game.item.sample.position.is_equal_approx(tray))
	await stage("sign")
	await act("book")
	await until("book alone cannot stamp", func() -> bool: return not game.sealed and game.next_phase == -1)
	await place("seal", "book")
	await until("stamped", func() -> bool: return game.sealed and game.stamp.visible)

func finish() -> void:
	await stage("pond")
	await partial_lamp()
	await act("water")
	await until("early ripple only", func() -> bool: return game.water_taps == 1 and game.tapped_at < 0.0)
	await act("lamp")
	await act("water")
	await until("second tap starts echo", func() -> bool: return game.water_taps == 2 and game.tapped_at >= 0.0)
	await until("echo", func() -> bool: return game.phase == PHASES.find("echo"), 2500)
	await stage("end", 0.1)
	await until("checkpoint cleared", func() -> bool:
		return not FileAccess.file_exists(game.checkpoint) and game.echoes == 3 and heard.size() == 3)
	for i: int in [1, 2]:
		if absf((heard[i]-heard[i-1]) - (rhythm[i]-rhythm[i-1])) > 0.12:
			fail("resumed echo interval " + str(i))
			return
	print("CHOICES beats=", rhythm, " heard=", heard)

func run() -> void:
	if not OS.get_user_data_dir().begins_with(ProjectSettings.globalize_path("res://dev/choice")):
		fail("use isolated HOME and CFFIXED_USER_HOME per header")
		return
	if change_scene_to_file("res://Main.tscn") != OK:
		fail("scene unavailable")
		return
	await scene_changed
	game = current_scene as Node3D
	await old_stone()
	await tiles()
	await screen()
	await resume_saved_scene()
	await preserve_gap()
	await finish()
	if not failed:
		print("CHOICES PASS ms=", Time.get_ticks_msec()-began, " shots=", shots)
		quit()
