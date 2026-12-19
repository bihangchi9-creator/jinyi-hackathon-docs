extends Node

signal footstep(at: Vector3, surface: StringName, speed: float, landed: bool)
signal state_changed(id: StringName, value: float)
signal resolved(id: StringName, success: bool)
signal startled(at: Vector3, count: int)
signal cue(id: StringName, at: Vector3, strength: float)
signal mute_changed(muted: bool)

@export var character_scene: PackedScene
@export var landmark_scene: PackedScene
@export var prop_scene: PackedScene = preload("res://integration/TestRing.tscn")
@export var trial_scene: PackedScene
@export var audio_scene: PackedScene
@export var detail_scene: PackedScene
@export var story_mode := true
@export var case_scene: PackedScene = preload("res://integration/embers/Case.tscn")
@export var memory_scene: PackedScene = preload("res://integration/doorway/Memory.tscn")

var prop: Node3D
var trial: Node
var memory: Node3D
var investigation: Node3D
var pace := 1.
var muted := false
var economy := false
var _before_pause := -1
var _closing := false
var _owns_close := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$World.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Player.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Modules.process_mode = Node.PROCESS_MODE_PAUSABLE
	story_mode = story_mode and not "--valley" in OS.get_cmdline_user_args()
	$Player.story = story_mode
	$Player/Orbit.story = story_mode
	$Player.set_spawn($World/Spawn.global_position)
	$Player.footfall.connect(_footfall)
	$Player.recovered.connect($Contact.clear)
	$Contact.focus_changed.connect($Feedback.focus)
	$Contact.focus_changed.connect($Player/Orbit.frame_prop)
	$Contact.operation.connect(_gesture)
	$World/Flock.startled.connect(startled.emit)
	if character_scene:
		$Player.replace_visual(character_scene)
	if landmark_scene:
		$World.replace_landmark(landmark_scene)
	if prop_scene and not story_mode:
		prop = prop_scene.instantiate() as Node3D
		$World/PlayArea.add_child(prop)
		register_interactable(prop)
	if story_mode:
		$Feedback.configure_story()
		var args := OS.get_cmdline_user_args()
		var previous := "--rehearsal" in args or "--route" in args or "--door" in args or "--today" in args
		if not trial_scene and case_scene and not previous:
			investigation = case_scene.instantiate()
			$World/LandmarkSlot.add_child(investigation)
			$Feedback.hide()
			investigation.bind_world(self,$World/LandmarkSlot,$Player)
		if investigation:
			# Only the standalone player owns the window. Embedded worlds
			# keep the host's original quit handler.
			if get_viewport()==get_tree().root and investigation.audio and get_tree().auto_accept_quit:
				get_tree().auto_accept_quit=false
				_owns_close=true
				# Keep the inspection lens and pointer co-ordinates in the
				# same 16:9 frame. A Retina full screen mustn't turn a
				# 1080p capture into a supersampled 4K render.
				var window:=get_window()
				window.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_KEEP
				window.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
		elif not trial_scene and memory_scene:
			memory = memory_scene.instantiate()
			$World/LandmarkSlot.add_child(memory)
			memory.bind_world(self, $World/LandmarkSlot, $Player)
		else:
			var marks := preload("res://integration/doorway/DoorMarks.tscn").instantiate()
			$World/LandmarkSlot.add_child(marks)
			$Player.set_spawn(marks.get_node("A").global_position)
			$Player/Orbit.set_sight(PI,-.15)
	if trial_scene:
		trial = _mount(trial_scene,true)
	if audio_scene:
		_mount(audio_scene)
	if detail_scene:
		_mount(detail_scene)
	set_muted("--silent" in OS.get_cmdline_user_args())
	if "--lite" in OS.get_cmdline_user_args():
		set_economy(true)
	# An embedded preview does not own the host application's pointer or focus.
	if not investigation and get_viewport() is Window and not get_window().unfocusable:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _mount(scene: PackedScene, is_trial := false) -> Node:
	var instance := scene.instantiate()
	if is_trial and instance.has_signal("resolved"):
		instance.connect("resolved",resolved.emit)
	$Modules.add_child(instance)
	if instance.has_method("bind_world"):
		instance.bind_world(self,$World/PlayArea,$Player)
	return instance

func register_interactable(obj: Node3D) -> void:
	$Contact.register_target(obj)
	if obj.has_signal("state_changed") and not obj.is_connected("state_changed",state_changed.emit):
		obj.connect("state_changed",state_changed.emit)

func set_muted(on: bool) -> void:
	muted = on
	mute_changed.emit(on)

func _input(event: InputEvent) -> void:
	if investigation:
		investigation.handle(event)

func _unhandled_input(event: InputEvent) -> void:
	if investigation:
		return
	if not event is InputEventKey or event.echo or not event.pressed:
		return
	if not story_mode:
		for i in 3:
			if event.is_action_pressed(["light_a","light_b","light_c"][i]):
				$World/Atmosphere.set_hour(i)
	elif memory and event.is_action_pressed("recover"):
		if get_tree().paused:
			_pause(false)
			memory.restart()
		else:
			memory.recover()
	elif memory and event.is_action_pressed("observe") and not get_tree().paused:
		memory.observe()
	elif memory and memory.waypoints and get_tree().paused and event.physical_keycode==KEY_C:
		if memory.waypoints.resume():
			_pause(false)
	elif memory and memory.waypoints and event.physical_keycode==KEY_G:
		memory.assistance = not memory.assistance
		$Feedback.message("辅助开启　梭尖会停在色界" if memory.assistance else "辅助关闭　自由回梭")
	elif event.physical_keycode==KEY_M:
		set_muted(not muted)
		$Feedback.message("静音" if muted else "声音开启")
	if event.is_action_pressed("pause"):
		_pause(not get_tree().paused)
	if event.is_action_pressed("quality"):
		set_economy(not economy)
		$Feedback.message("轻量画质" if economy else "完整画质")
	if event.is_action_pressed("hints"):
		$Feedback.enabled = not $Feedback.enabled
		$Feedback.set_paused(get_tree().paused)
	if event.physical_keycode==KEY_F11 and get_viewport() is Window:
		var window := get_window()
		window.mode = Window.MODE_WINDOWED if window.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if get_tree().paused:
		_update_menu()

func _pause(on: bool) -> void:
	if on:
		$Contact.clear()
		if memory:
			memory.interrupt()
		if trial and trial.has_method("interrupt"):
			trial.interrupt()
	get_tree().paused = on
	if get_viewport() is Window and not get_window().unfocusable:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
		# Keep the menu responsive while leaving the GPU available for the editor.
		if on and _before_pause < 0:
			_before_pause = Engine.max_fps
			Engine.max_fps = mini(15, _before_pause) if _before_pause > 0 else 15
		elif not on:
			_restore_rate()
	$Feedback.set_paused(on)
	if on:
		_update_menu()

func _update_menu() -> void:
	if memory and memory.waypoints:
		$Feedback.story_menu(economy,muted,memory.assistance,memory.waypoints.describe())

func _restore_rate() -> void:
	if _before_pause >= 0:
		Engine.max_fps = _before_pause
		_before_pause = -1

func _exit_tree() -> void:
	if _owns_close: get_tree().auto_accept_quit=true
	_restore_rate()

func _notification(what: int) -> void:
	if not is_inside_tree() or not get_viewport() is Window:
		return
	if not _closing and what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready() and not get_window().unfocusable:
		if investigation:
			investigation.suspend()
			if _owns_close and _before_pause<0:
				_before_pause=Engine.max_fps
				Engine.max_fps=mini(12,_before_pause) if _before_pause>0 else 12
		else:
			_pause(true)
	if _owns_close and what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_WM_WINDOW_FOCUS_IN,NOTIFICATION_WM_CLOSE_REQUEST]:
		_restore_rate()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not _closing:
		if investigation and investigation.ledger and investigation.ledger.saved:
			investigation.checkpoint(true)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if _owns_close: _close_player()

func _close_player() -> void:
	_closing=true
	set_process_input(false)
	set_process_unhandled_input(false)
	investigation.set_physics_process(false)
	investigation.hud.noise.stop()
	investigation.cast.clear()
	investigation.audio.silence()
	# Stop menu sounds too. The mixer runs on wall time even if the
	# game is paused or its physics ticks are running at a fixed rate.
	var drain:=clampf(AudioServer.get_output_latency()+.108,.135,.24)
	var deadline:=Time.get_ticks_usec()+ceili(drain*1000000.)
	while Time.get_ticks_usec()<deadline:
		await get_tree().process_frame
	get_tree().quit()

func set_economy(on: bool) -> void:
	economy = on
	var view := get_viewport()
	view.msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_2X
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if on else Viewport.SCREEN_SPACE_AA_DISABLED
	view.scaling_3d_scale = .82 if on else 1.
	$World/Atmosphere.set_economy(on)
	if memory and memory.eras:
		memory.eras.present(memory.eras.era)
	$World/Shallows.waves.set_shader_parameter("high",not on)

func _footfall(at: Vector3,speed: float,landed: bool) -> void:
	var surface: StringName = $World.ground_material(at)
	if surface == &"water":
		$World/Shallows.disturb(at,speed,landed)
	elif surface != &"wood":
		var heading: Vector3 = $Player.velocity
		heading.y = .0
		$World/Drift.stir(at,speed,heading.normalized(),landed)
	footstep.emit(at,surface,speed,landed)

func _physics_process(dt: float) -> void:
	if get_tree().paused:
		return
	var at: Vector3 = $Player.global_position
	$World/Understory.track(at)
	$World/Flock.track(at)
	$Player.movement_scale = pace*(0.64 if $World.ground_material(at) == &"water" else 1.0)
	if not story_mode or trial_scene:
		$Contact.tick($Player,-$Player.visual.global_basis.z,$Player/Orbit/Eye,dt)

func _gesture(obj: Node3D,_phase: StringName, strength: float) -> void:
	var model: Node3D = $Player.visual
	if model.has_method("set_reach"):
		model.set_reach(obj.contact_position() if obj.has_method("contact_position") else obj.global_position,strength)
