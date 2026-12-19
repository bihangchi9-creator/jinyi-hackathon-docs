extends Node
## Two perspectives on a line. We hear a voice at its source in the room
## and, for a distant call, a little of its reflection at the listener.
const Lines=preload("res://integration/embers/jiashen/speech.gd")
const ROOT:="res://integration/embers/jiashen/voices/"
const CALLS:=["way","save","help","blame","there","south","stop","watch","locked","hurry","through","alive","press","stay","tenoned","worry"]
const MUSIC:={"siege":"ashes","truth":"vow"}
var m:Node3D
var speaker:=AudioStreamPlayer3D.new()
var memory:=AudioStreamPlayer.new()
var echo:=AudioStreamPlayer.new()
var horses:=AudioStreamPlayer3D.new()
var shouts:=AudioStreamPlayer3D.new()
var score:=AudioStreamPlayer.new()
var window_qin:=AudioStreamPlayer.new()
var first_steps:=false
var duck:=.0
var cue_db:=-11.
var window_mix:=.0
var files:={}
var actor:=""
var role:=""
var phrase:=""
var last:=""
var pulse:=.0
var rest:=.0
var wet:=.0
var last_hoof:=-30.
var last_crowd:=-30.
var return_started:=false
var muting:=false

func setup(host:Node3D) -> void:
	m=host
	process_mode=Node.PROCESS_MODE_PAUSABLE
	for player in [speaker,memory,echo,horses,shouts,score,window_qin]:
		add_child(player)
	for source in [speaker,horses,shouts]:
		source.doppler_tracking=AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		source.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		source.attenuation_filter_cutoff_hz=8700.
		source.max_distance=91.
		source.unit_size=8.
		source.max_db=-4.6
		source.panning_strength=.693
	speaker.max_db=-1.62
	speaker.unit_size=6.01
	horses.max_distance=110.
	horses.unit_size=26.8
	horses.max_db=-2.1
	shouts.unit_size=18.
	horses.stream=_clip("gallop")
	shouts.stream=_clip("valley")
	window_qin.stream=_clip("still_water")
	window_qin.volume_db=-68.

func _clip(key:String) -> AudioStreamOggVorbis:
	if not files.has(key): files[key]=load(ROOT+key+".ogg")
	return files[key]

func clear(keep_window:=false) -> void:
	if not keep_window: window_qin.stop()
	for stem in [memory,echo,speaker,horses,shouts,score]: stem.stop()
	phrase=""
	last=""
	role=""
	rest=0.
	wet=0.
	pulse=.0
	last_hoof=-30.
	last_crowd=-30.
	return_started=false
	first_steps=false
	duck=.0

func _exit_tree() -> void:
	clear()
	for stem in [memory,echo,speaker,horses,shouts,score,window_qin]:
		stem.stream=null
	files.clear()

func mute(off:bool) -> void:
	muting=off
	for stem in [memory,echo,speaker,horses,shouts,score,window_qin]:
		stem.stream_paused=off
	if not off and m.state=="title" and m.audio and not window_qin.playing: window_qin.play()
	if off:
		for stem in [memory,echo,speaker]: stem.stop()
		rest=.0

func _spot() -> Vector3:
	if m.state=="restore" and phrase=="rain": return m.studio.woman.global_position+Vector3.UP*1.49
	if phrase=="stop": return m.to_global(Vector3(1.225,1.54,9.22))
	match actor:
		"w": return m.studio.woman.global_position+Vector3.UP*1.506
		"f": return m.studio.worker.global_position+Vector3.UP*1.502
		"b": return m.studio.company.courier.global_position+Vector3.UP*1.51
	return m.to_global(Vector3(1.23,1.52,3.73))

func speak(line:String) -> float:
	if muting or line=="": return 0.
	var take:Array=Lines.TAKES.get(Lines.label(line),[])
	if take.is_empty(): return .0
	var id:String=take[0]
	if phrase==id and rest>.01: return rest
	phrase=id
	role=take[1]
	var sample:=_clip(phrase)
	if not sample: return .0
	rest=sample.get_length()
	pulse=.0
	if role=="g":
		wet=.0
		echo.stop()
		speaker.stop()
		memory.stop()
		memory.stream=sample
		memory.volume_db=-2.61 if phrase not in ["yesterday","fire","again"] else -1.39
		memory.play()
		return rest
	memory.stop()
	speaker.stop()
	echo.stop()
	actor=role
	var dist:float=_spot().distance_to(m.eye.global_position)
	var call:bool=phrase in CALLS
	speaker.unit_size=8.3 if call else 4.34
	speaker.stream=sample
	speaker.global_position=_spot()
	speaker.volume_db=-3.7 if call else -3.39
	speaker.max_db=-2.31
	if m.state=="restore": speaker.volume_db=-8.
	speaker.play()
	wet=.057
	echo.stream=sample
	echo.volume_db=lerpf(-21.,-5.74,smoothstep(3.,15.,dist))
	if m.state=="restore": echo.volume_db=-12.27
	return rest

func _play(id:String,db:float) -> void:
	score.stop()
	score.stream=_clip(id)
	cue_db=db
	score.volume_db=db
	if not muting: score.play()

func change(state:String) -> void:
	if state=="title":
		clear()
		window_mix=.0
		# Let an installed audio scene own the menu and leave silent hosts silent.
		if m.audio and not muting: window_qin.play()
	elif state=="history":
		clear(true)
	elif state=="day":
		if m.touring or m.ledger.data.n!=5:
			if last in ["truth","siege","collapse"]: score.stop()
		elif not return_started:
			return_started=true
			_play("return",-10.8)
	elif MUSIC.has(state):
		_play(MUSIC[state],-9.6 if state=="siege" else -10.6)
	elif state=="letgo":
		memory.stop()
		rest=.0
	elif state=="rewind":
		horses.stop()
		shouts.stop()
	last=state

func _distant(dt:float) -> void:
	var third:bool=m.ledger.data.n==3 and m.state in ["day","siege","beam"]
	var war:float=m.studio.siege.strength
	var passing:bool=m.state=="siege"
	var noise:=.0
	if third: noise=war
	elif m.state=="truth": noise=smoothstep(4.1,6.08,m.age)*(1.-smoothstep(12.1,16.9,m.age))
	elif m.state in ["opening","collapse"]: noise=.59*(1.-smoothstep(.4,2.58,m.age)) if m.state=="collapse" else .86
	var stopped:bool=m.state=="day" and m.day.frozen
	var echoing:=noise>.04 and not stopped
	if echoing and not shouts.playing and m.clock-last_crowd>14.5:
		shouts.play()
		last_crowd=m.clock
	if third and echoing and not horses.playing and m.clock-last_hoof>16. and (m.day.time<134.6 or passing):
		horses.play()
		last_hoof=m.clock
	var distance:float=m.clock-last_hoof
	horses.global_position=m.to_global(Vector3(-17.3+fposmod(distance*2.46,39.),-.786,30.39))
	shouts.global_position=m.to_global(Vector3(-8.31,.0,22.7) if third else Vector3(-3.4,1.31,8.41))
	if m.state=="opening":
		shouts.unit_size=4.03
	else: shouts.unit_size=19.73
	var away:=smoothstep(8.2,11.96,m.age) if passing else .0
	horses.volume_db=linear_to_db(maxf(.00008,noise*(1.-away)*float(third)*(.803 if passing else .91)))
	shouts.volume_db=linear_to_db(maxf(.00009,noise*(1.-away)*(.58 if passing else .311)))
	for sound in [horses,shouts]:
		if sound.playing: sound.stream_paused=stopped
		if noise<.003 and sound.playing: sound.stop()
	if passing and distance>16.: horses.stop()

func _music(dt:float) -> void:
	# The window stays audible as the first note dies away. Leave space
	# for the pottery and for speech, and never loop a cut guqin phrase.
	if window_qin.playing:
		window_mix=move_toward(window_mix,1. if m.state=="title" else .0,dt*1.24)
		window_qin.volume_db=-9.4+linear_to_db(maxf(window_mix,.0001))
		if window_mix<=.0: window_qin.stop()
	if m.touring and m.state=="day" and not first_steps and m.day_age>5.:
		var where:Vector3=m.to_local(m.eye.global_position)
		if absf(where.x)>32. or where.z>33. or where.z< -25.:
			first_steps=true
			_play("hills",-12.4)
	if not score.playing: return
	var speaking:=rest>.06 or echo.playing
	var close:bool=m.state in ["thread","sip","restore","brocade"] or (m.state=="day" and m.day.frozen)
	var lower:=7.8 if speaking else (5.2 if close else .0)
	duck=move_toward(duck,lower,dt*(61. if lower>duck else 8.1))
	score.volume_db=cue_db-duck
	if m.state=="letgo": score.volume_db-=smoothstep(.0,2.44,m.age)*48.
	elif m.state=="truth": score.volume_db-=smoothstep(13.,17.62,m.age)*27.
	elif m.state=="siege": score.volume_db-=smoothstep(9.88,12.51,m.age)*32.

func tick(dt:float) -> void:
	if m.state!=last: change(m.state)
	if muting: return
	if speaker.playing: speaker.global_position=_spot()
	if wet>.0:
		wet-=dt
		if wet<=0. and speaker.playing: echo.play()
	rest=maxf(.0,rest-dt)
	pulse+=dt
	# The same enveloping gesture animates both nearby and distant greetings.
	if role=="w" and rest>.0 and speaker.playing:
		var a:float=smoothstep(.0,.071,pulse)*smoothstep(.39,.67,rest)
		var mouth:float=clampf(.383+.316*sin(29.*pulse)+.186*cos(53.*pulse),.04,.867)
		m.studio.woman.expression.set_shader_parameter("speak",mouth*a)
	if m.state=="letgo":
		var amount:=smoothstep(.0,2.44,m.age)
		for stem in [speaker,echo]:
			if stem.playing: stem.volume_db=lerpf(-11.,-64.,amount)
	_music(dt)
	_distant(dt)
