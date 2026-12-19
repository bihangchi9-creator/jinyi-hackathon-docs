extends Node3D
## Xueyu’s story, played through five returns to a single, living courtyard.
const Ledger = preload("res://integration/embers/ledger.gd")
const Stage = preload("res://integration/embers/stage.gd")
const SceneText=preload("res://integration/embers/ui/returning.gd")
const Surface = preload("res://integration/embers/surface.gd")
const Sound = preload("res://integration/embers/grounds/soundscape.gd")
const Inquiry = preload("res://integration/embers/inquiry.gd")
const Paths=preload("res://integration/embers/grounds/paths.gd")
var route: Paths
var inquiry: Inquiry
const Day=preload("res://integration/embers/grounds/day.gd")
const Footing=preload("res://integration/embers/grounds/footholds.gd")
const WALK:=["opening","day","bearing","after"]
const END_LINE:=1.37
const EPILOGUE:=["today"]
var coda:=preload("res://integration/embers/archive/coda.gd").new()
const NEAR:=["sip","brocade","thread","book","print","beam","restore"]
var footing:Footing
var reading:=false
var grove:=preload("res://integration/embers/album/bough.gd").new()
var album:=preload("res://integration/embers/album/chapters.gd").new()
var stitches:=preload("res://integration/embers/brocade/memory.gd").new()
var day:Day
var game:Node
var player:CharacterBody3D
var orbit:Node3D
var eye:Camera3D
var studio:Stage
var ledger:Ledger
var hud:Surface
var sequence:=preload("res://integration/embers/jiashen/passage.gd").new()
var audio:Sound
var cast:=preload("res://integration/embers/jiashen/voices.gd").new()
var state:="title"
var modal:=""
var age:=0.
var clock:=0.
var last_moment:=-1.
var jolt:=0.
var fade:=0.
var rebuild:=0.
var held:=0.
var grip:=""
var line:=""
var line_time:=0.
var tip:=""
var lifetime:=0.
var assist:=true
var tutorial:=true
var touring:=false
var bounce:OmniLight3D
var sim:=0
var lift:=0.
var focus:=""
var controls:={}
var reverse_speed:=0.
var minimal:=false
var handoff:=false
var coming:=0
var first_hold:=""
var return_to:=""
var start_position:=Vector3.ZERO
var start_basis:=Basis.IDENTITY
var start_fov:=67.
var day_age:=0.
var linger:=0.
var left:=0.
var parting:=Vector3.ZERO
var part:=preload("res://integration/embers/jiashen/farewell.gd").new(self)
var kneel:=0.
var last_way:=""
var touched:=false
var bridged:bool:
	get: return ledger.data.crossed
var pinned:bool:
	get: return ledger.data.pinned

func bind_world(main: Node, _slot: Node3D, actor: CharacterBody3D) -> void:
	game = main
	player = actor
	player.walk_speed = 3.58
	player.quick_speed = 5.
	orbit = player.get_node("Orbit")
	eye = orbit.get_node("Eye")
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 6
	var args := OS.get_cmdline_user_args()
	var normally := get_viewport() is Window and DisplayServer.get_name()!="headless"
	ledger = Ledger.new(normally and "--no-save" not in args)
	day = Day.new(self)
	studio = Stage.new()
	add_child(studio)
	studio.build(self)
	inquiry = Inquiry.new(self)
	route=Paths.new(self)
	footing=Footing.new(self)
	var layer := CanvasLayer.new()
	layer.layer = 18
	add_child(layer)
	hud = Surface.new()
	layer.add_child(hud)
	hud.mount(self)
	stitches.mount(self)
	album.mount(self)
	grove.mount(self)
	add_child(sequence)
	sequence.install()
	add_child(cast)
	cast.setup(self)
	game.mute_changed.connect(cast.mute)
	if not game.audio_scene and DisplayServer.get_name()!="headless":
		audio = Sound.new()
		add_child(audio)
		audio.build()
		game.cue.connect(audio.sound)
		game.mute_changed.connect(audio.mute)
		game.footstep.connect(audio.footsteps)
	place(Stage.START,Vector3(-.57,1.06,.79))
	enter("title")
	if "--continue" in args and ledger.saved:
		begin(true)
	studio.update(0.)

func sound(id: StringName, point: Vector3, strength := .52) -> void:
	game.cue.emit(id,point,strength)

func cue(id: StringName, volume := .56) -> void:
	sound(id,eye.global_position,volume)

func exploring() -> bool:
	return state in WALK

func west_lens() -> bool:
	return day.time>=Day.FIRE and to_local(player.global_position).x<-5.

func say(text: String, seconds := 3.3) -> void:
	line = text
	line_time = maxf(seconds,cast.speak(text))

func tell(text: String, seconds := 3.1) -> void:
	tip = text
	lifetime = seconds

func place(spot: Vector3, look: Vector3) -> void:
	footing.reset()
	player.set_spawn(to_global(spot))
	face(look)

func face(look: Vector3) -> void:
	var dir := (to_local(player.global_position)+Vector3.UP*1.61).direction_to(look)
	orbit.set_sight(atan2(-dir.x,-dir.z),asin(dir.y))

# A soft return from the pale paving. Limit it to the player's cloth
# so it cannot illuminate the floor, a wall or the indoor fire scene.
func _tour_light() -> void:
	if bounce: return
	const COAT:=1<<18
	for part:MeshInstance3D in player.visual.find_children("*","MeshInstance3D",true,false):
		part.layers|=COAT
	bounce=OmniLight3D.new()
	bounce.light_cull_mask=COAT
	bounce.light_color=Color("ffedce")
	bounce.light_energy=.96
	bounce.omni_range=3.68
	bounce.omni_attenuation=1.36
	bounce.light_specular=.16
	bounce.light_volumetric_fog_energy=.0
	bounce.position=Vector3(-1.16,1.89,1.47)
	player.visual.add_child(bounce)

func tour() -> void:
	if state!="title" or touring: return
	touring=true
	_tour_light()
	ledger.open_court()
	_reset_session()
	day.begin(false)
	day.time=12.62
	day_age=.0
	lift=.0
	studio.court.reset()
	studio.court.opened_once=true
	studio.court.turn=1.
	studio.cup.tasted=false
	inquiry.reset()
	place(Vector3(-.41,-3.162,20.98),Vector3(-.4,4.11,.0))
	orbit.first_person=false
	orbit.distance=4.24
	orbit.arm=4.24
	enter("day")
	fade=.84

func _home() -> void:
	grove.stop()
	if touring:
		touring=false
		ledger.close_court()
		orbit.story=true
		orbit.first_person=true
		orbit.set_sight(.0,-.106)
		player.visual.visible=false
		studio.carrying.anchor=Vector3.INF
		studio.shop.loom.cancel()
		studio.court.reset()
		stitches.reset()
		cast.clear()
		hud.field.reset()
		hud.compass.weight=.0
	else: checkpoint()
	overlay("")
	enter("title")

func _reset_session() -> void:
	grove.stop()
	if modal!="": overlay("")
	if audio: audio.reset()
	cast.clear(state=="title" and not game.muted)
	day.interrupt()
	hud.field.reset()
	hud.seen_move=false
	hud.field.studied=false
	hud.field.first_turn=false
	hud.field.asked=false
	minimal=false
	rebuild=0.
	studio.carrying.anchor=Vector3.INF
	stitches.reset()
	studio.silk.reset()
	studio.shop.loom.cancel()
	say("")
	tell("")
	coming=0
	hud.compass.weight=.0

func begin(resume:bool) -> void:
	if touring or (resume and not ledger.saved): return
	if not resume: ledger.fresh()
	_reset_session()
	if ledger.data.n==0:
		place(Vector3(-3.376,0.,3.37),Vector3(-3.88,1.19,-.62))
		day.begin(false)
		enter("history")
	elif ledger.data.modern>0:
		place(Vector3(0.,-3.162,19.42),Vector3(-.16,2.02,3.22))
		arrive(ledger.data.modern)
	else:
		dawn(ledger.data.n,true)

func checkpoint(closing:=false) -> void:
	if state=="title" or touring: return
	ledger.data.day=day.time
	ledger.save(closing)

func dawn(n:int,resume:=false) -> void:
	var by_bell:=state in ["rewind","unwind"]
	if not resume: ledger.morning(n)
	day.begin(resume)
	coming=0
	day_age=.0
	rebuild=.0
	lift=1. if bridged else 0.
	studio.carrying.anchor=Vector3.INF
	if ledger.data.moved and ledger.data.lamp_place.size()==3:
		var q:Array=ledger.data.lamp_place
		studio.carrying.anchor=to_global(Vector3(q[0],q[1],q[2]))
	studio.court.reset()
	studio.cup.tasted=ledger.known("warm")
	inquiry.reset()
	hud.field.reset()
	hud.seen_move=ledger.known("walk")
	place(Stage.START,Vector3(-.57,1.06,.79))
	say("")
	tell("")
	enter("day")
	if by_bell:
		fade=.0
		day.dawn_line=n!=5
		if n==1: sound(&"lamp",studio.offering.lamp.global_position,.55)
	elif resume: fade=1.
	if n==2 and ledger.data.woven and not resume:
		day.lamp_delay=15.
	if n==3 and (ledger.data.shutter or ledger.data.brazier) and not resume:
		day.lamp_delay=16.

func remember_view() -> void:
	start_position=to_local(eye.global_position)
	start_basis=eye.global_basis
	start_fov=eye.fov

func _exit_tree() -> void:
	coda.close()

func enter(s:String) -> void:
	remember_view()
	var was:=state
	if was=="today" and s!=was: coda.close()
	state=s
	age=0.
	sim=0
	held=0.
	grip=""
	handoff=false
	touched=false
	focus=""
	linger=0.
	reverse_speed=0.
	if s not in ["day","bearing"]: tip=""
	studio.returning=(s=="day" and was in ["brocade","thread"] and not hud.reduce)
	if touring and was=="day" and s in ["brocade","thread","lifting","sip"]:
		# Store the actual trailing view above, then free the child camera
		# for the close shot. The hand and vessel live at the actor's reach.
		orbit.set_sight(orbit.yaw,orbit.pitch)
	if s in WALK and was not in WALK:
		orbit.set_sight(orbit.yaw,orbit.pitch)
		if touring and s=="day" and was=="sip" and not orbit.first_person:
			orbit.arm=orbit.distance
	match s:
		"history":
			fade=1.
			ledger.save()
		"opening":
			face(Vector3(-3.637,1.056,-.65))
			sound(&"beam",to_global(Vector3(-2.,5.,.4)),.91)
			fade=0.
		"collapse":
			first_hold=""
			say("")
			day.interrupt()
			sound(&"fall",to_global(Vector3(.24,2.,2.46)),1.)
			cue(&"beam",.56)
			jolt=.3
		"rewind":
			rebuild=0.
			cue(&"bell",.7)
			say("再给我一次机会。",3.4)
		"lifting":
			studio.carrying.start()
			cue(&"lamp",.45)
		"thread": inquiry.sit()
		"brocade": studio.silk.start()
		"sip": studio.cup.begin()
		"trace":
			cast.clear()
			controls.clear()
			say("")
			tell("")
			cue(&"bell",.32)
		"siege":
			say("")
			tell("")
			day.interrupt()
			sound(&"beam_short",to_global(Vector3(-4.,2.,7.)),.92)
			ledger.remember("jiashen","窗纸没破。工匠走出了西间。墙外，整片天都红了。")
		"truth":
			say("「别回去了，里面已经没人了！」",3.85)
			cue(&"knock",.47)
		"restore":
			parting=to_local(player.global_position)
			part.begin()
			line=""
			day.interrupt()
		"letgo":
			# Only a deliberate release gets here. From now on the player
			# can resume without ever having to rebuild the hall again.
			ledger.data.modern=1
			checkpoint()
			cue(&"silk_long",.27)
			line=""
		"end": line=""
		"title":
			controls.clear()
			say("")
			rebuild=0.
			fade=0.
	if s in NEAR: day.interrupt()
	mode()
	hud.changed()
	game.state_changed.emit(StringName(s),ledger.data.n)

func mode() -> void:
	orbit.story=not (touring and state=="day")
	if orbit.story: player.visual.visible=false
	player.anchored=not exploring() or modal!=""
	orbit.steering=player.anchored
	if get_viewport() is Window and not get_window().unfocusable:
		var pointing:=reading or modal!="" or state in ["title","end","brocade"]
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if pointing else Input.MOUSE_MODE_CAPTURED

func abort_grip() -> void:
	reading=false
	first_hold=""
	grip=""
	held=0.
	handoff=false
	reverse_speed=0.
	controls.clear()
	day.interrupt()
	if state=="restore": part.interrupt()
	if state=="brocade": studio.silk.stop()
	if state=="thread": studio.shop.loom.cancel()

func overlay(name_:String) -> void:
	if name_!="":
		abort_grip()
		if state not in ["title","end"]: checkpoint()
	modal=name_
	if name_!="": stitches.loose.hide()
	get_tree().paused=modal!=""
	# Resuming the scene automatically unpauses all streams, even ones
	# the player muted before opening settings. Restore this world's mix.
	if modal=="" and game.muted:
		cast.mute(true)
		if audio: audio.mute(true)
	mode()
	hud.changed()

func suspend() -> void:
	if not hud: return
	hud.pressed=""
	hud.hover=""
	if modal=="" and state not in ["title","end"]: overlay("pause")
	else: abort_grip()

func return_walk() -> void:
	var was:=state
	abort_grip()
	tip=""
	line=""
	enter("day")
	if was=="restore":
		face(Vector3(.1,5.22,.31))
		rebuild=0.
	if was in ["thread","brocade"]: studio.shop.loom.cancel()
	if was=="beam" and not bridged: lift=0.

func act(cmd:String) -> void:
	match cmd:
		"tour": tour()
		"start":
			if ledger.saved: overlay("restart")
			else: begin(false)
		"new": begin(false)
		"continue": begin(true)
		"previous":
			if ledger.import_previous(): begin(true)
			else:
				ledger.previous=false
				tell("没有读到旧记忆。原文件仍在。",6.)
		"pause": overlay("pause")
		"home": _home()
		"unstick":
			if footing.available():
				grove.stop()
				overlay("")
				footing.requested=true
		"back":
			if modal=="credits": overlay(hud.menu_back)
			elif modal!="" : overlay("")
			elif state in NEAR: return_walk()
			elif state=="day" and day.frozen:
				day.interrupt()
				day.frozen=false
				tip=""
				cue(&"catch",.24)
			elif state!="end": overlay("pause")
		"quality":
			game.set_economy(not game.economy)
			studio.eras.present(studio.eras.era)
		"assist": assist=not assist
		"lesson": tutorial=not tutorial
		"recall":
			if state!="title":
				overlay("")
				if state not in EPILOGUE: hud.field.help()
		"mute": game.set_muted(not game.muted)
		"detail": studio.silk.close_up=not studio.silk.close_up
		"watch":
			overlay("")
			enter("after")
			studio.echoes.unveil()
			face(Stage.LAMP)
		"again":
			overlay("")
			enter("end")
		"plan","book","album":
			if exploring() and state!="opening":
				overlay(cmd if modal!=cmd else "")
		"help":
			hud.field.help()

# A player can reach for the bell as the timber falls, before the
# picture returns. Only the very first collapse can take that gesture.
func _before_dawn(id:String,down:bool) -> bool:
	if state!="collapse" or coming!=1: return false
	if down and modal=="" and age>=1.27: first_hold=id
	elif not down and first_hold==id: first_hold=""
	return true

func _time(id:String,down:bool) -> void:
	if touring: return
	if _before_dawn(id,down): return
	if state in ["rewind","restore"]:
		if down: inquiry.start_grip(id)
		else: inquiry.release(id)
	elif state=="day":
		if ledger.data.n==5:
			if down and inquiry.on_square():
				enter("restore")
				inquiry.start_grip(id)
			elif down: tell("想留住今天，就到正阶下回望大殿。",3.2)
		elif down: day.press(id)
		else: day.release(id)
	elif state=="after" and down:
		studio.echoes.unveil()

func _stroll() -> bool:
	return touring and state=="day" and modal=="" and not reading and grip=="" and not grove.active and day.reach_time<0.

func handle(event:InputEvent) -> void:
	if not hud: return
	if state=="end" and modal=="" and age<END_LINE: return
	if event is InputEventMouseButton or event is InputEventMouseMotion:
		if modal!="" or state in ["title","end"]:
			hud.pointer(event)
			return
		if state in EPILOGUE: return
		if state=="brocade" and studio.silk.mouse(event): return
		if reading:
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
				album.click(event.position)
			return
		if grove.active and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT: return
		if event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_RIGHT:
				_time("right",event.pressed)
			elif event.button_index==MOUSE_BUTTON_LEFT:
				if _before_dawn("mouse",event.pressed): return
				if event.pressed and not minimal and grip=="" and focus=="":
					if album.rack() and album.pick_age>.42 and album.pick_age<5.44:
						album.open_card(album.picked)
						return
					if hud.vow.note(self):
						hud.vow.note_age=99.
						act("book")
						return
				if event.pressed and _stroll() and focus=="":
					if player.shadowbox(): cue(&"silk",.51)
					return
				if event.pressed: inquiry.start_grip("mouse")
				else: inquiry.release("mouse")
		return
	if not event is InputEventKey or event.echo: return
	var key:int=event.physical_keycode if event.physical_keycode else event.keycode
	if key==KEY_ALT and (reading or modal=="" and state=="day" and not minimal and grip=="" and not album.recent.is_empty()):
		reading=event.pressed
		mode()
		return
	if grove.active and modal=="" and event.pressed and key in [KEY_ESCAPE,KEY_S,KEY_Q,KEY_H]:
		if key==KEY_H: tell("按 E 或 S 回到树下。")
		elif key!=KEY_Q: grove.toggle()
		return
	if key==KEY_E and _before_dawn("E",event.pressed) and modal=="": return
	if not event.pressed:
		controls.erase(key)
		if key==KEY_E: inquiry.release("E")
		if key==KEY_Q: _time("Q",false)
		return
	if key==KEY_F11:
		hud.run("fullscreen")
		return
	if modal!="" or state in ["title","end"]:
		hud.navigate(key)
		return
	if state=="today" and key in [KEY_SPACE,KEY_ENTER] and age>coda.turn+1. and age<coda.cues[3]:
		age=coda.cues[3]
		return
	if state in EPILOGUE and key not in [KEY_ESCAPE,KEY_M,KEY_F2]: return
	if key in [KEY_ENTER,KEY_SPACE] and (state=="unwind" and age>1.28 or state=="rewind" and rebuild>=1. and linger>1.46):
		cast.clear()
		dawn(1 if state=="rewind" else coming)
		return
	controls[key]=true
	match key:
		KEY_ESCAPE: act("back")
		KEY_E: inquiry.start_grip("E")
		KEY_Q: _time("Q",true)
		KEY_H: act("help")
		KEY_TAB,KEY_F: act("plan")
		KEY_C: act("album")
		KEY_M: act("mute")
		KEY_F2:
			minimal=not minimal
			hud.field.record_help=.0
			hud.field.dwell=.0
		KEY_SPACE,KEY_ENTER:
			if key==KEY_SPACE and _stroll(): player.takeoff()
			elif state=="brocade": act("detail")
			elif state=="history": enter("opening")
			elif state=="after": act("again")
		KEY_W,KEY_A,KEY_S,KEY_D:
			if exploring():
				hud.seen_move=true
				if state=="day": ledger.visit("walk")

func _rewind(dt:float) -> void:
	reverse_speed=move_toward(reverse_speed,1. if grip!="" else 0.,dt*5.3)
	var old:=rebuild
	if grip!="": rebuild=minf(1.,rebuild+dt*.195*reverse_speed)
	if old<.12 and rebuild>=.12: cue(&"stake",.42)
	var contact:=Stage.Reverse.contact()
	if old<contact and rebuild>=contact: sound(&"gather",studio.offering.shards.global_position,.64)
	if old<.83 and rebuild>=.83: cue(&"tea",.38)
	if old<.736 and rebuild>=.736: say("这一次，我一定能守住它。",2.27)
	if old<1. and rebuild>=1.:
		hud.returning.begin(1)
		cue(&"bell",.45)
	if rebuild>=1.:
		linger+=dt
		if linger>=hud.returning.span+.25: dawn(1)
	if sim==0 and rebuild>.02:
		sim=1
		line=""

# Later returns are the same physical event as the first, played back
# by the cracked bell. They never consume a time key or a new player action.
func _bell_return(n:int) -> void:
	coming=n
	day.interrupt()
	day.wait_scene=false
	cast.clear()
	say("")
	tell("")
	hud.returning.begin(n)
	enter("unwind")
	rebuild=.0
	cue(&"bell",.67)

func _unwind() -> void:
	# The scene settles under black before the final line clears.
	rebuild=smoothstep(.0,1.24,age)
	reverse_speed=.0
	if age>=hud.returning.span: dawn(coming)

func arrive(index:int) -> void:
	# Both earlier intermediate saves have already released the hall.
	# Keep that choice. Only finished saves start in the walkable ruins.
	ledger.data.modern=index
	say("")
	tell("")
	studio.echoes.enter()
	if index==3:
		enter("after")
		studio.echoes.unveil()
	else:
		coda.begin()
		enter("today")
	checkpoint()

func _tick(dt:float) -> void:
	match state:
		"history":
			if age>=SceneText.INTRO: enter("opening")
		"opening":
			if age>.2 and sim==0:
				sim=1
				say("「守陵的！快带人出去！」",3.1)
			if age>2.94 and sim==1:
				sim=2
				say("「那儿！她手里有火！」",2.77)
				sound(&"beam_short",studio.woman.global_position,.89)
			if age>=4.74 and sim==2:
				sim=3
				sound(&"backcall",to_global(Vector3(1.225,1.54,9.22)),.62)
			if age*Stage.Incident.URGENCY+Stage.Incident.OPEN_AT>=Stage.Incident.IMPACT and sim==3:
				sim=4
				sound(&"porcelain",studio.offering.shards.global_position,1.)
				jolt=.26
			if age>=Stage.Incident.OPEN_DURATION:
				coming=1
				enter("collapse")
		"collapse":
			if age>1.37 and sim==0:
				sim=1
				jolt=.93
				sound(&"tenon",studio.beam.global_position,.94)
			if coming==1:
				fade=smoothstep(1.455,1.874,age)
				if age>=2.76:
					enter("rewind")
					if first_hold!="":
						inquiry.start_grip(first_hold)
						first_hold=""
			else:
				fade=(.76 if start_position.distance_to(Stage.START)>5.4 else .42)*smoothstep(1.44,1.79,age)
				if age>=1.79: _bell_return(coming)
		"rewind": _rewind(dt)
		"unwind": _unwind()
		"day":
			day_age+=dt
			if touring:
				day.time=minf(72.,day.time+dt*(1. if day.time<39. else .155))
			else:
				day.tick(dt)
				if state=="day": day.observe(dt)
		"sip": studio.cup.tick(dt)
		"lifting":
			if age>=.71: enter("bearing")
		"bearing":
			day_age+=dt
			if not touring: day.carry(dt)
		"setting":
			if age>1.325:
				var p:=to_local(studio.carrying.anchor)
				ledger.data.lamp_place=[p.x,p.y,p.z]
				ledger.data.moved=true
				enter("day")
				if touring: cue(&"lamp",.45)
				else:
					ledger.remember("moved","供灯被我端走了。空桌上还留着一圈油印。")
					day.after_lamp()
				checkpoint()
		"thread","beam": inquiry.work(dt)
		"print","book":
			if age>3.72: return_walk()
		"siege":
			if age>=11.19 and sim==0:
				sim=1
				cue(&"tenon",.71)
			if age>=11.96: _bell_return(4)
		"trace":
			# The worn heel, the turn and the climb run in one shot.
			# No matching gesture, aim, or follow-up interaction.
			day.retrace=clampf((age-1.21)*1.073,.0,6.49)
			if age>=.54 and sim==0:
				sim=1
				say("我记得这一级台阶。那天，我已经走到这儿了。",3.68)
			if age>=4.39 and sim==1:
				sim=2
				sound(&"bell",studio.remnants.keeper.global_position,.34)
				say("转身回去的那个人，是我。",3.41)
			if age>=7.91:
				ledger.remember("identity","我已经走到了石阶下。那行折回去的脚印，是我的。")
				enter("truth")
		"truth":
			if age>=3.91 and sim==0:
				sim=1
				say("可殿还在烧。",3.7)
				sound(&"fall",studio.remnants.keeper.global_position,.93)
			if age>=17.79 and sim==1:
				sim=2
				cue(&"bell",.73)
			if age>=18.97 and sim==2:
				sim=3
				sound(&"tenon",studio.beam.global_position,.87)
				jolt=.9
			fade=.68*smoothstep(18.97,19.37,age)
			if age>=19.51:
				ledger.data.truth=true
				ledger.remember("returned","我走回了大殿。那一回，没能再走出来。")
				_bell_return(5)
		"restore": part.tick(dt)
		"letgo":
			if age>.58 and sim==0:
				sim=1
				cue(&"bell",.266)
			rebuild=1.-smoothstep(.39,6.42,age)
			if age>7.35:
				studio.eras.sky.set_process(true)
				face(Vector3(-.12,1.37,3.25))
				arrive(1)
		"today": coda.tick(self)
		"end":
			if age>=END_LINE and ledger.data.modern<3:
				ledger.data.modern=3
				checkpoint()

func _physics_process(dt:float) -> void:
	if not game or modal!="": return
	if state not in ["title","end"]: ledger.elapsed+=dt
	clock+=dt
	age+=dt
	line_time-=dt
	lifetime-=dt
	if line_time<=0.: line=""
	if lifetime<=0.: tip=""
	jolt=maxf(0.,jolt-dt*2.)
	fade=maxf(0.,fade-dt*1.52)
	if grip!="": held+=dt
	if not grove.active: _tick(dt)
	grove.tick(dt)
	if not grove.active: footing.tick(dt)
	if reading and (not album.available() or minimal):
		reading=false
		mode()
	studio.update(dt)
	stitches.tick(dt)
	album.tick(dt)
	hud.vow.tick(self,dt)
	sequence.sample(state,age,hud.reduce)
	hud.returning.expose()
	cast.tick(dt)
	inquiry.tick()
	if audio:
		var still:bool=(state=="rewind" or state=="day" and day.frozen) and is_equal_approx(last_moment,studio.scene_time)
		var burn:=maxf(studio.offering.flame.fuel,studio.eras.intensity)
		if west_lens(): burn=maxf(burn,studio.west.flame.fuel)
		if studio.rafter.visible: burn=maxf(burn,studio.rafter.floor_fire.fuel)
		audio.tick(dt,burn if studio.room.visible else 0.,grip!="" or state=="unwind" and rebuild<.82,still)
		last_moment=studio.scene_time
	hud.queue_redraw()
