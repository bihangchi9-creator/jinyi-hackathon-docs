extends Node3D
## A single instrumented rehearsal, mounted on the original hall's unrotated slot.
var game: Node
var player: CharacterBody3D
var orbit: Node3D
var eye: Camera3D
var feedback: CanvasLayer
const K = preload("res://world/architecture/study.gd")
const Wrist = preload("res://player/wrist.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const Rig = preload("res://integration/doorway/rigging.gd")
var rig: Rig
const Rehearsal = preload("res://integration/doorway/rehearsal.gd")
var prologue: Rehearsal
const Foley = preload("res://integration/doorway/foley.gd")
const ThreadPath = preload("res://integration/doorway/thread.gd")
var thread_path: ThreadPath
var foley: Foley
var tap_count := 0
var drawing_count := 0
var fire_beat := 0.
const Eras = preload("res://world/sky/eras.gd")
var eras: Eras
var relic: Wrist
var rise := 0.
const Restoration = preload("res://integration/doorway/restoration.gd")
var restoration: Restoration
const Paper = preload("res://integration/doorway/paper.gd")
const Motif = preload("res://integration/doorway/fire_pattern.gd")
var desk: Paper
var attentive := false
var weaver: Figure
var carpenter: Figure
var hand: Wrist
var sleeve: MeshInstance3D
var guard: Figure
var echo: Wrist
var echo_material: ShaderMaterial
var echo_sleeve: MeshInstance3D
var blocker: StaticBody3D
var stage := &"retract"
var age := 0.
var clock := 0.
var lift := 0.
var ringing := 5.
var pulling := false
var raising := false
var locked := true
var pull := 0.
var duration := 0.
var joined := 0.
var seen := false
var watched := false
var previous := &""
var route_only := false
var origin := Vector3.ZERO
var light: OmniLight3D
var place_time := 0.
var hand_weight := 0.
var tied := 0.
var knot_light := 0.
var fixing := 0.
var assistance := false
const Waypoints = preload("res://integration/doorway/waypoints.gd")
var waypoints: Waypoints

func bind_world(main: Node, _slot: Node3D, actor: CharacterBody3D) -> void:
	game = main
	player = actor
	orbit = player.get_node("Orbit")
	eye = orbit.get_node("Eye")
	feedback = game.get_node("Feedback")
	route_only = "--route" in OS.get_cmdline_user_args()
	process_physics_priority = 5
	if not route_only:
		eras = Eras.new()
		add_child(eras)
		eras.build(game.get_node("World"),$Marks)
		desk = Paper.new()
		add_child(desk)
		desk.position = $Marks/P.position
		desk.build()
		_build_hands()
		restoration = Restoration.new(self)
		prologue = Rehearsal.new()
		prologue.build(self)
		thread_path = ThreadPath.new()
		add_child(thread_path)
		thread_path.build(self)
		waypoints = Waypoints.new(self)
		if not game.audio_scene and DisplayServer.get_name()!="headless":
			foley = Foley.new()
			foley.name = "RehearsalSound"
			add_child(foley)
			foley.build()
			game.cue.connect(foley.sound)
			game.mute_changed.connect(foley.mute)
			game.footstep.connect(foley.footsteps)
	player.recovered.connect(recover)
	restart()
	if waypoints and "--continue" in OS.get_cmdline_user_args():
		waypoints.resume()

func at(id: String) -> Vector3:
	return $Marks.get_node(id).global_position

func place(id: String, heading := 0., tilt := -.106) -> void:
	player.set_spawn(at(id))
	orbit.set_sight(heading,tilt)
	player.visual.visible = false

func restart() -> void:
	if foley:
		foley.reset()
	ringing = 5.
	feedback.life = 0.
	hand_weight = 0.
	fixing = 0.
	knot_light = 0.
	tied = 0
	rise = 0.
	seen = false
	pull = 0.
	lift = 0.
	stage = &"retract"
	age = 0.
	game.get_node("World/Atmosphere").set_hour(0)
	if not route_only:
		orbit.lens = 67.
		waypoints.elapsed = 0.
		waypoints.running = false
		waypoints.new_run = true
		restoration.reset()
		thread_path.reset()
		prologue.activate(false)
		prologue.first = false
		prologue.second = false
		prologue.retracing = false
		weaver.position = Rehearsal.OUT
		carpenter.position = Rehearsal.SAFE
		weaver.rotation.y = PI-.31
		carpenter.rotation.y = -PI+.31
		weaver.bag.show()
		light.light_energy = 1.24
		weaver.scale = Vector3.ONE*.91
		hand.untying = 0.
		desk.activate(false)
		desk.reset()
		attentive = false
		eras.present(1)
		eras.reveal(1.,true)
		rig.show_fixture(true)
		rig.beam.position.y = 4.88
		rig.beam.rotation.z = 0.
		feedback.fade.color.a = 0.
		relic.hide()
		light.show()
		weaver.show()
		carpenter.show()
		hand.show()
		sleeve.show()
		rig.set_load(1.,1.,Vector3.ZERO)
		rig.steer(1.,1.)
		guard.show()
		blocker.collision_layer = 4
	recover()
	if not route_only:
		if "--today" in OS.get_cmdline_user_args():
			_today()
		elif not "--door" in OS.get_cmdline_user_args():
			prologue.begin()

func recover() -> void:
	interrupt()
	if stage in Rehearsal.FIRST:
		prologue.retry()
	elif stage==&"last":
		place("A",PI,-.15)
	elif stage in [&"today",&"end"]:
		place("D",0.,-.39)
	else:
		place("D",0.,-.36 if stage==&"ashes" else -.106)

func interrupt() -> void:
	if prologue:
		prologue.reset_grasp()
	player.anchored = false
	orbit.steering = false
	locked = true
	raising = false
	pulling = false
	duration = 0.
	watched = false
	joined = 0.
	game.pace = 1.
	if stage==&"retract":
		pull = 0.
	if stage==&"ashes":
		rise = 0.

func observe() -> void:
	if thread_path:
		thread_path.show_clue()

func _build_hands() -> void:
	relic = Wrist.new()
	add_child(relic)
	relic.build()
	relic.position = $Marks/A.position+Vector3(.11,.074,.21)
	relic.rotation.y = PI*.27
	for part in relic.get_children():
		part.visible = not (str(part.name).begins_with("Finger") or part.name in [&"Palm",&"Thumb"])
	relic.pose(0.,0.,4.)
	rig = Rig.new()
	rig.name = "Hoist"
	add_child(rig)
	rig.construct()
	weaver = Figure.new()
	carpenter = Figure.new()
	for actor in [weaver,carpenter]:
		add_child(actor)
		actor.name = "Weaver" if actor==weaver else "Carpenter"
		actor.build(actor.name)
		actor.rotation.y = PI-.31 if actor==weaver else -PI+.31
		actor.position = Vector3(-1.03 if actor==weaver else 1.05,0,6.51)
	Motif.outline(weaver.bag,.192,Color("a52115"),.008,.31).position.z = .117
	for flank in [false,true]:
		Motif.stitch(weaver.bag,.192,flank).position.z = .119
	hand = Wrist.new()
	eye.add_child(hand)
	hand.name = "Foreground"
	hand.build()
	sleeve = Wrist.sleeve(eye,Wrist.CLOTH)
	for mesh in hand.find_children("*","MeshInstance3D",true,false)+[sleeve]:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	guard = Figure.new()
	add_child(guard)
	guard.name = "Keeper"
	guard.position = $Marks/A.position
	guard.build("Guard")
	blocker = K.hitbox(guard,"Body",Vector3(0,.8,0),Vector3(.41,1.6,.38))
	echo = Wrist.new()
	add_child(echo)
	echo.name = "Past"
	echo.build(false,true)
	echo_sleeve = Wrist.sleeve(self,Wrist.CLOTH)
	echo_material = ShaderMaterial.new()
	echo_material.shader = preload("res://integration/doorway/echo.gdshader")
	for mesh in echo.find_children("*","MeshInstance3D",true,false)+[echo_sleeve]:
		mesh.material_override = echo_material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light = OmniLight3D.new()
	add_child(light)
	light.position = Vector3(-.4,1.83,2.)
	light.light_color = Color("ffac5d")
	light.light_energy = 1.24
	light.light_specular = .26
	light.light_volumetric_fog_energy = .34
	light.omni_range = 5.6

func _clue() -> String:
	if stage in Rehearsal.FIRST:
		return prologue.clue()
	match stage:
		&"retract": return "走到两人身后，按住左键，收回绳尾的金线"
		&"sync": return "举着手走近他，看两根红线" if seen else "看着他，按住空格，再松开"
		&"last": return "松开这只手"
		&"ashes": return "看向石上的裂铃，按住左键，直到殿顶合拢"
		&"today": return "走近孩子，看看笔尖下方。空格摇铃"
		&"end": return "Esc 暂停后按 R 重新开始"
	return ""

func _visible_at(point: Vector3, degrees: float, distance: float, owner_body: Node3D = null) -> bool:
	var offset := point-eye.global_position
	if offset.length()>distance or -eye.global_basis.z.dot(offset.normalized())<cos(deg_to_rad(degrees)):
		return false
	var space := player.get_world_3d().direct_space_state
	var result := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye.global_position,point,5))
	return result.is_empty() or result.collider==owner_body

func _watching_wrist() -> bool:
	if _visible_at(guard.right.global_position,27.,5.8):
		return true
	# When close to the chest, the wrist moves through a large angle on
	# the way up. Allow watching the face if the hand remains in frame.
	var palm: Vector3 = guard.right.global_position
	var offset := eye.global_position.direction_to(palm)
	return -eye.global_basis.z.dot(offset)>.38 and eye.is_position_in_frustum(palm) and (
		_visible_at(guard.head.to_global(Vector3(0,.11,.1)),23.,2.5,blocker))

func _change(next: StringName) -> void:
	thread_path.reset()
	previous = stage
	stage = next
	age = 0.
	interrupt()
	feedback.guide("",false,false)
	game.state_changed.emit(next,1.)
	# The third morning replays the earlier crossing, but already has two knots.
	if not (prologue.retracing and next==&"leave"):
		waypoints.record(next)
	if next==&"knock":
		waypoints.record(&"repeat")
	if next==&"outside":
		waypoints.record(&"third")
	match next:
		&"weave",&"carry",&"playback",&"pass":
			sound(&"string",at("B"),.73)
		&"flame",&"warning",&"fall",&"again":
			sound(&"fall",at("A")+Vector3.UP*2.,.83)
		&"cross",&"leave",&"sync",&"last",&"outside":
			sound(&"catch",eye.global_position,.57)
		&"end":
			sound(&"final",desk.global_position+Vector3.UP,.93)

func sound(id: StringName, point: Vector3, level: float) -> void:
	game.cue.emit(id,point,level)

func _physics_process(dt: float) -> void:
	if not game or route_only:
		return
	clock += dt
	waypoints.tick(dt,stage)
	eras.tick(dt,clock)
	if foley:
		foley.tick(dt,eras.intensity,pulling)
	age += dt
	ringing += dt
	feedback.line.text = ""
	var rewind := Input.is_action_pressed("rewind")
	var wrist := Input.is_action_pressed("wrist")
	var press := Input.is_action_just_pressed("rewind")
	var shake := Input.is_action_just_pressed("wrist")
	if locked:
		if not rewind and not wrist and not press and not shake:
			locked = false
		press = false
		shake = false
	if not pulling and not locked and shake and stage in [&"retract",&"sync",&"today",&"weave",&"morning",&"repeat",&"third",&"flame",&"hoist",&"switch",&"outside",&"carry",&"knock"]:
		raising = true
		duration = 0.
		watched = stage==&"sync" and _watching_wrist()
		attentive = stage==&"today" and _visible_at(desk.pen.global_position,24.,2.38)
	if raising:
		duration += dt
		if not wrist:
			raising = false
			ringing = 0.
			if watched and stage==&"sync" and _watching_wrist():
				seen = true
				waypoints.record(&"seen")
			if attentive and stage==&"today" and _visible_at(desk.pen.global_position,24.,2.38):
				desk.chime()
			sound(&"bell",hand.global_position,.54)
			game.state_changed.emit(&"bell",1.)
	lift = move_toward(lift,1. if raising or ringing<maxf(0.,.18-duration) else 0.,dt*5.8)
	guard.animate(clock,dt,0.,lift if stage==&"sync" else 0.,ringing if stage==&"sync" else 5.)
	var can_press := press and not raising and not wrist and lift<.1
	if stage in Rehearsal.FIRST:
		prologue.tick(dt,can_press,rewind)
	else:
		for actor in [weaver,carpenter]:
			actor.animate(clock,dt,0.,0.,5.)
			if stage in [&"retract",&"sync",&"last",&"fall"]:
				var gaze: Vector3 = to_local(at("A"))-actor.position
				actor.rotation.y = rotate_toward(actor.rotation.y,atan2(gaze.x,gaze.z),dt*3.2)
				actor.head.rotation.x = .058-.081*lift+.23*minf(age,1.) if stage==&"fall" else .065-.083*lift
		_door(dt,can_press,rewind)
	_hands(dt)
	_knots(dt)
	thread_path.tick(dt)

func _knots(dt: float) -> void:
	var knots := 2 if prologue.second or stage not in Rehearsal.FIRST else (1 if prologue.first else 0)
	if knots!=tied:
		tied = knots
		knot_light = 1.
		game.state_changed.emit(&"wrist_knots",knots)
		if knots>0:
			sound(&"catch",hand.global_position,.63)
	knot_light = maxf(0.,knot_light-dt*1.22)
	var open: bool = stage not in Rehearsal.FIRST and stage!=&"retract"
	hand.remember(tied,open,sin(knot_light*PI))
	guard.right.remember(tied,open,sin(knot_light*PI))
	relic.remember(2,true,0.)
	# The third stitch is the same point in all three mornings. The actor
	# breaks contact if the player already stepped away or turned their wrist.
	var thumb := hand.to_global(Vector3(.016,.038,-.009))
	hand.thread_tug = 0.
	if fixing>.02 and weaver.visible and thumb.distance_to(weaver.global_position+Vector3.UP*1.22)<.72:
		hand.thread_tug = fixing
		var tool := weaver.to_local(thumb)
		var approach := Vector3(0,.038,-.128)
		var pose := Basis.looking_at((tool-Vector3(-.18,1.37,0)).normalized(),Vector3.UP)
		var wrist := tool+pose*approach*-1.
		weaver.reach(weaver.right.position.lerp(wrist,fixing),.74,5.)
		weaver.right.quaternion = weaver.right.quaternion.slerp(pose.get_rotation_quaternion(),fixing)
		weaver.head.rotation.x = .31*fixing

func _door(dt: float, press: bool, rewind: bool) -> void:
	var spot := at("Grip_R")
	var dist := player.position.distance_to(at("A"))
	var near := player.position.distance_to(at("T"))<1.5 and player.is_on_floor() and rig.bearing
	match stage:
		&"retract":
			var in_view := _visible_at(spot,14.,5.9) or _visible_at(at("T"),21.,2.54)
			orbit.lens = 67.-12.*smoothstep(.0,.79,pull)
			feedback.fade.color.a = 1.-smoothstep(0.,.65,age) if previous==&"again" else 0.
			if press and near and in_view:
				pulling = true
				origin = player.position
			var tracing := _visible_at(spot,35.,6.) or _visible_at(at("T"),48.,2.7)
			if pulling and (not near or not tracing or origin.distance_to(player.position)>.55):
				interrupt()
			if pulling and not rewind:
				pulling = false
				if pull>=1.:
					_change(&"sync")
			if stage==&"retract":
				pull = move_toward(pull,1. if pulling else 0.,dt*(.81 if pulling else 2.3))
			feedback.guide(("松开" if pull>=1. else ("按住左键　收回" if not pulling else "")) if near and in_view else (_clue() if age>10 else ""),near and in_view,not pulling)
		&"sync":
			var aimed := _visible_at(guard.right.global_position,26.,5.5)
			orbit.lens = lerpf(67.,56.,smoothstep(1.3,3.6,dist)) if aimed else 67.
			var front := player.position.z>at("A").z+.5 and absf(player.position.x-at("A").x)<.51
			var match_pose := seen and aimed and front and raising and lift>.94 and dist<.97
			joined = move_toward(joined,1. if match_pose else 0.,dt*1.51)
			game.pace = .32 if dist<1.95 and aimed else .79
			if match_pose:
				player.anchored = true
			else:
				player.anchored = false
			var hint := ""
			if age>6. and joined==0.:
				if not seen:
					hint = ("松开，再抬起" if raising else "空格　抬腕") if _watching_wrist() else "看看门里那只手"
				elif dist<1.12 and (not front or not aimed):
					hint = "退半步，看着他的红绳" if not front else "看着他的红绳"
				elif not raising:
					hint = _clue()
			feedback.guide(hint,false,dist>1.6 and not raising)
			if joined>=1.:
				_change(&"last")
				place("A",PI,-.15)
				guard.hide()
				blocker.collision_layer = 0
			else:
				feedback.fade.color.a = smoothstep(.68,1.,joined)
		&"last":
			orbit.lens = 67.
			feedback.fade.color.a = 1.-smoothstep(0.,.34,age)
			player.anchored = true
			if age>.5 and age<5.:
				feedback.line.text = "守陵的大哥，快出来！"
			var holding_point := spot+Vector3(.184,.127,.06)
			var close := _visible_at(holding_point,26.,1.45)
			if press and close and age>.39:
				pulling = true
			if pulling and not _visible_at(holding_point,46.,1.56):
				interrupt()
			feedback.guide((("松开" if pulling else "按住左键　接住这只手") if close else "看看手里的绳子") if age>1.45 else "",false,false)
			if pulling and not rewind:
				_change(&"fall")
		&"fall":
			player.anchored = true
			if (age>=.98 and age-dt<.98) or (age>=1.68 and age-dt<1.68):
				sound(&"bell",weaver.global_position+Vector3.UP, .64 if age<1.4 else .46)
			rig.beam.position.y = 4.88-3.91*pow(minf(1.,age/.94),2.)
			rig.beam.rotation.z = -.237*minf(1.,age)
			feedback.fade.color.a = smoothstep(.62,.79,age)
			if age>2.34:
				_ashes()
		&"ashes":
			restoration.ashes(dt,press,rewind)
		&"pass":
			restoration.passage(dt)
		&"today":
			feedback.fade.color.a = .82*(1.-smoothstep(0.,.68,age)) if previous==&"pass" else 0.
			desk.tick(dt,clock)
			if desk.approach>0. and drawing_count==0:
				sound(&"paper",desk.board.global_position,.59)
				drawing_count = 1
			if desk.stroke*11.>drawing_count:
				drawing_count += 1
				sound(&"paper",desk.pen.global_position,.17)
			if tap_count!=desk.replies:
				tap_count = desk.replies
				sound(&"shuttle",desk.pen.global_position,.61)
			var watching := _visible_at(desk.pen.global_position,24.,2.38)
			if not desk.begun:
				eras.reveal(.065 if rewind and not locked else 0.,false)
				feedback.guide(("空格　摇铃" if watching else _clue()) if age>7. else "",watching)
			else:
				eras.reveal(0.,false)
				feedback.guide("",false,false)
				if desk.time>.55 and desk.time<5.64:
					feedback.line.text = "画在纸上吧。石头留给下一个来看的人。"
			orbit.lens = 42. if watching and dist<4.25 and desk.begun else 67.
			if desk.finished and desk.pen_touched and watching:
				_change(&"end")
				game.resolved.emit(&"paper",true)
		&"end":
			orbit.lens = 67.
			hand.untying = smoothstep(.15,2.,age)
			feedback.guide("Enter　重看今日　　 Esc　暂停" if age>6. else "",false,false)
			feedback.line.text = "天 衣 · 昨 日\n今天，也是未来的前一天。" if age>1.4 else ""

func _ashes() -> void:
	_change(&"ashes")
	place("D",0.,-.36)
	eras.present(2)
	eras.reveal(0.,false)
	rig.show_fixture(false)
	weaver.hide()
	carpenter.hide()
	guard.hide()
	blocker.collision_layer = 0
	relic.show()
	light.hide()
	hand.hide()
	sleeve.hide()

func _today() -> void:
	_change(&"today")
	orbit.lens = 67.
	place("D",0.,-.39)
	eras.present(3)
	eras.reveal(0.,false)
	rig.show_fixture(false)
	guard.hide()
	blocker.collision_layer = 0
	light.hide()
	weaver.hide()
	carpenter.hide()
	relic.hide()
	hand.show()
	sleeve.show()
	hand.untying = 0.
	desk.activate(true)
	desk.reset()
	tap_count = 0
	drawing_count = 0
	feedback.fade.color.a = .82 if previous==&"pass" else 0.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and prologue and prologue.steering:
		prologue.move_ring(event.screen_relative.x)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ENTER and stage==&"end":
			_today()

func _reach() -> Vector3:
	match prologue.grasp:
		&"cup": return prologue.tea.point()+Vector3(.06,.0,.027)
		&"shuttle": return prologue.loom.shuttle.to_global(Vector3(.103,0.,.015))
		&"fire": return weaver.bag.to_global(Vector3(.105,-.049,.107))
		&"hoist",&"switch": return rig.ring.to_global(Vector3(.0,-.128,-.026))
		&"rack": return prologue.rack.target.global_position
	return Vector3.INF

func _hands(dt: float) -> void:
	var blend := smoothstep(0.,1.,lift)
	var at_rest := Vector3(.228,-.278,-.393)
	var up := Vector3(.198,-.081,-.385)
	var target := at_rest.lerp(up,blend)
	var grip := .28-.22*blend
	var angle := Vector3(.28+.52*blend,.37+.09*blend,.18)
	var dawn := age if stage in [&"morning",&"repeat",&"third"] else -1.
	fixing = smoothstep(.06,.94,dawn)*(1.-smoothstep(1.62,2.28,dawn))*(1.-blend)
	if fixing>0.:
		target = target.lerp(Vector3(-.012,-.132,-.467),fixing)
		angle = angle.lerp(Vector3(.15,.63,-.22),fixing)
	elif knot_light>.0 or (tied>0 and dawn>2. and orbit.pitch<-.4):
		var amount := maxf(sin(knot_light*PI),smoothstep(.42,.85,-orbit.pitch))*(1.-blend)
		target = target.lerp(Vector3(.042,-.103,-.35),amount)
		angle = angle.lerp(Vector3(.22,.85,-.1),amount)
	if (pulling and prologue.grasp!=&"knots") or stage in [&"last",&"warning",&"opening"]:
		target = Vector3(.098,-.123,-.397)
		grip = .92 if pulling or stage==&"warning" else .39
		angle = Vector3(.62,.38,.18)
	var point := _reach()
	if point.is_finite():
		# Project the pinch onto the actual grip along the current view ray.
		# Arm length stays bounded even at the outer reach of a prop.
		var local := eye.to_local(point)
		angle = Vector3(.36,.64,.19) if prologue.grasp==&"shuttle" else Vector3(.61,.39,.16)
		var palm := Basis.from_euler(angle)*Vector3(-.019,-.026,-.117)
		var span := .634 if prologue.grasp==&"shuttle" else .57
		target = local*minf(.91,span/maxf(.1,-local.z))-palm
		grip = .51 if prologue.grasp==&"fire" else .77
	hand_weight = move_toward(hand_weight,1. if pulling else .0,dt*9.)
	if pulling and stage!=&"last":
		grip *= .29+.71*hand_weight
	if stage==&"sync" and seen and lift>.1:
		var there := eye.to_local(guard.right.global_position)
		if there.z<-.14 and there.normalized().dot(Vector3.FORWARD)>.76:
			var amount := (1.-smoothstep(.78,2.03,player.position.distance_to(at("A"))))*blend
			var reach := there*minf(1.,.418/absf(there.z))
			var aligned := smoothstep(.0,.67,joined)
			target = target.lerp(reach,amount).lerp(there+Vector3.BACK*.021,aligned)
			angle = angle.lerp(Vector3(1.37,.012,.045),aligned)
	target.y += sin(player.phase*2.)*.005*minf(1.,player.velocity.length())*(1.-blend)
	hand.position = hand.position.lerp(target,1.-exp(-dt*26.)) if hand.position.length()>.1 else target
	hand.quaternion = hand.quaternion.slerp(Quaternion.from_euler(angle),1.-exp(-dt*26.))
	hand.pose(lift,grip,ringing)
	if stage in [&"retract",&"sync",&"last",&"fall"]:
		var grip_end := to_local(at("Grip_R")).lerp(Vector3(-.02,.04,3.93),lift if stage==&"sync" else 0.)
		rig.strand(grip_end,pull,true,to_local(hand.to_global(Vector3(-.017,-.034,-.101))))
		rig.steer(1.,1.-smoothstep(.58,.97,pull))
	rig.hold_at(to_local(hand.to_global(Vector3(.012,-.034,-.112))),stage in [&"opening",&"warning",&"last"])
	K.stretch(sleeve,Vector3(.342,-.357,-.116),hand.position)
	sleeve.visible = hand.visible
	echo.visible = (stage in [&"retract",&"outside",&"again"] and pull<1.) or prologue.old_hand
	echo_sleeve.visible = echo.visible
	if echo.visible:
		var retreat := smoothstep(.37,1.,pull)
		echo.position = to_local(guard.right.global_position)+Vector3(-.023,.035,.061)+Vector3(-.076,.16,.098)*retreat
		echo.basis = guard.right.global_basis*Basis(Vector3.RIGHT,.22+.58*retreat)
		if prologue.old_hand:
			echo.position = rig.ring.position+Vector3(.016,-.09,-.121)
			echo.basis = Basis.from_euler(Vector3(.59,PI,.34))
			if stage==&"repeat":
				echo.global_position = prologue.loom.shuttle.global_position+Vector3(.09,-.033,.098)
				echo.basis = Basis.from_euler(Vector3(.43,.5,.23))
		echo.pose(0.,(.86 if prologue.old_hand else .51)*(1.-retreat),5.)
		var elbow := Vector3(-.036,-.227,.22 if prologue.old_hand and stage==&"repeat" else -.22)
		if not prologue.old_hand:
			elbow = Vector3(.026,-.23,-.152)
		K.stretch(echo_sleeve,echo.position+elbow,echo.position,1.17 if not prologue.old_hand else 1.)
		var replay := 1.14 if not prologue.old_hand else .94
		if prologue.grasp==&"switch":
			replay *= 1.-smoothstep(.0,.78,prologue.work)
		echo_material.set_shader_parameter("clock",clock)
		echo_material.set_shader_parameter("cuff",echo.global_position)
		echo_material.set_shader_parameter("axis",Vector3(.0,.784,.621) if not prologue.old_hand else -echo.global_basis.z)
		echo_material.set_shader_parameter("peel",retreat)
		echo_material.set_shader_parameter("amount",replay*(1.-smoothstep(.78,1.,retreat)))
