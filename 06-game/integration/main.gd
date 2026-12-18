extends Node

signal footstep(at: Vector3, surface: StringName, speed: float, landed: bool)
signal state_changed(id: StringName, value: float)
signal resolved(id: StringName, success: bool)
signal startled(at: Vector3, count: int)

@export var character_scene: PackedScene
@export var landmark_scene: PackedScene
@export var prop_scene: PackedScene = preload("res://integration/TestRing.tscn")
@export var trial_scene: PackedScene
@export var audio_scene: PackedScene
@export var detail_scene: PackedScene

var prop: Node3D
var trial: Node
var economy := false
var _before_pause := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$World.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Player.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Modules.process_mode = Node.PROCESS_MODE_PAUSABLE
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
	if prop_scene:
		prop = prop_scene.instantiate() as Node3D
		$World/PlayArea.add_child(prop)
		register_interactable(prop)
	if trial_scene:
		trial = _mount(trial_scene,true)
	if audio_scene:
		_mount(audio_scene)
	if detail_scene:
		_mount(detail_scene)
	if "--lite" in OS.get_cmdline_user_args():
		set_economy(true)
	# An embedded preview does not own the host application's pointer or focus.
	if get_viewport() is Window:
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

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo or not event.pressed:
		return
	for i in 3:
		if event.is_action_pressed(["light_a","light_b","light_c"][i]):
			$World/Atmosphere.set_hour(i)
	if event.is_action_pressed("pause"):
		_pause(not get_tree().paused)
	if event.is_action_pressed("quality"):
		set_economy(not economy)
		$Feedback.message("轻量画质" if economy else "完整画质")
	if event.is_action_pressed("hints"):
		$Feedback.enabled = not $Feedback.enabled
		$Feedback.set_paused(get_tree().paused)

func _pause(on: bool) -> void:
	if on:
		$Contact.clear()
	get_tree().paused = on
	if get_viewport() is Window:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
		# Keep the menu responsive while leaving the GPU available for the editor.
		if on and _before_pause < 0:
			_before_pause = Engine.max_fps
			Engine.max_fps = mini(15, _before_pause) if _before_pause > 0 else 15
		elif not on:
			_restore_rate()
	$Feedback.set_paused(on)

func _restore_rate() -> void:
	if _before_pause >= 0:
		Engine.max_fps = _before_pause
		_before_pause = -1

func _exit_tree() -> void:
	_restore_rate()

func _notification(what: int) -> void:
	if not is_inside_tree() or not get_viewport() is Window:
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not get_window().unfocusable:
		_pause(true)
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func set_economy(on: bool) -> void:
	economy = on
	var view := get_viewport()
	view.msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_2X
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if on else Viewport.SCREEN_SPACE_AA_DISABLED
	view.scaling_3d_scale = .82 if on else 1.
	$World/Atmosphere.set_economy(on)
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
	$Player.movement_scale = 0.64 if $World.ground_material(at) == &"water" else 1.0
	$Contact.tick($Player,-$Player.visual.global_basis.z,$Player/Orbit/Eye,dt)

func _gesture(obj: Node3D,_phase: StringName, strength: float) -> void:
	var model: Node3D = $Player.visual
	if model.has_method("set_reach"):
		model.set_reach(obj.contact_position() if obj.has_method("contact_position") else obj.global_position,strength)
