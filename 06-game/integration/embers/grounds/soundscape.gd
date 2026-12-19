extends "res://integration/doorway/foley.gd"
## Local stems and diegetic sources. No global bus edits. The installed
## team audio scene still takes precedence when one is supplied by Main.
const BANK := "res://integration/embers/grounds/sounds/"
const BIRDS:=[&"bird_near",&"bird_twig",&"bird_far"]
const STEPS:=["stone","wood","soil","grass"]
const WINGS:=[Vector3(-18.,.55,20.),Vector3(18.,1.3,20.),Vector3(23.23,1.41,4.2),Vector3(-20.5,2.39,5.7),Vector3(-19.41,1.69,-14.72),Vector3(19.9,.74,-14.88)]
var m:Node3D
var foot:=0
var fire_tick:=0
var invite:=3.7
var reply:=0.
var high:=Vector3.ZERO
var next_knock:=6.2
var under_roof:=.0
var hush:=.0
var beat:=-1
var hush_wind:=.0
var twilight:=false
var drizzle:=AudioStreamPlayer.new()
var gust:=AudioStreamPlayer3D.new()
var brand:=AudioStreamPlayer3D.new()

func _breath(source:AudioStreamPlayer3D,file:String,reach:float,scale_:float) -> void:
	add_child(source)
	var layer:AudioStreamWAV=load(BANK+file+".wav").duplicate()
	layer.loop_begin=0
	layer.loop_end=roundi(layer.get_length()*layer.mix_rate)
	layer.loop_mode=AudioStreamWAV.LOOP_FORWARD
	source.stream=layer
	source.doppler_tracking=AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	source.max_distance=reach
	source.unit_size=scale_
	source.max_db=-11.
	source.attenuation_filter_cutoff_hz=6563.
	source.panning_strength=.91

func _breeze(dt:float) -> void:
	var s:Node3D=m.studio
	var t:float=s.scene_time
	if t< -16. or t>6.45 or m.state not in ["day","bearing","beam","thread","setting","lifting","brocade"]:
		if gust.playing: gust.stop()
		if brand.playing: brand.stop()
		return
	var ease:=1.-exp(-dt*11.1)
	var w:Node3D=s.west
	var high:=smoothstep(-15.8,-1.75,t)*(1.-smoothstep(2.,6.25,t))
	var moving:=smoothstep(-5.6,1.95,t)
	var far:Vector3=s.to_global(s.Threshold.BRAZIER+Vector3.UP*1.59)
	gust.global_position=far.lerp(s.to_global(w.OUTSIDE),moving)
	var reverse:bool=m.day.backward
	var speed:=.314 if reverse else 1.-.89*hush
	var success:=.73 if m.day.impact_blocked or m.day.hooded else 1.
	var db:=linear_to_db(.0001+.201*high*speed*success)
	if not gust.playing:
		gust.volume_db=-55.
		gust.play()
	gust.volume_db=lerpf(gust.volume_db,db,ease)
	gust.pitch_scale=.716+.187*high+.051*sin(.857*t)-.142*hush
	var sparks:bool=w.trace.visible and w.core.visible
	var level:=.0001
	if sparks:
		brand.global_position=w.core.global_position
		level+=.139*speed*(.41+.59*smoothstep(.011,1.39,t))*(1.-smoothstep(2.78,4.39,t))
	if level>.001 and not brand.playing:
		brand.volume_db=-53.
		brand.play()
	if brand.playing:
		brand.volume_db=lerpf(brand.volume_db,linear_to_db(level),ease)
		brand.pitch_scale=.91+.072*sin(11.3*t)-.16*hush
		if level<.001 and brand.volume_db< -68.: brand.stop()

func _bed(out:AudioStreamPlayer,id:String,level:float) -> void:
	var clip:AudioStreamWAV=load(BANK+id+".wav").duplicate()
	clip.loop_begin=0
	clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	_layer(out,clip,level)

func build() -> void:
	# Use the existing spatial voice pool and mute lifecycle. No synthetic
	# oscillators or random noise beneath the location recordings.
	rng.seed=131804
	m=get_parent()
	process_mode=Node.PROCESS_MODE_PAUSABLE
	for i in VOICES:
		var source:=AudioStreamPlayer3D.new()
		add_child(source)
		source.doppler_tracking=AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		source.max_distance=26.
		source.unit_size=2.63
		source.max_db=-4.
		voices.append(source)
	_breath(gust,"draught",37.,7.6)
	_breath(brand,"parch",16.,2.)
	_bed(air,"canopy",-42.)
	_bed(hearth,"conflagration",-76.)
	_bed(room,"thread_air",-76.)
	_bed(drizzle,"drizzle",-80.)
	drizzle.stop()
	for key in ["hinge","latch","lamp","beam","beam_short","silk","silk_long","qing",
			"ember","ember2","ember3","bird_near","bird_far","bird_twig","wood_left",
			"wood_right","backcall","tenon","quench","spun","bell","shuttle","weft",
			"knock","stake","catch","step","fall","paper","tea","string","pearl","splash","splash2"]:
		samples[StringName(key)]=load(BANK+key+".wav")
	samples[&"porcelain"]=load(BANK+"breakage.wav")
	samples[&"gather"]=load(BANK+"unbroken.wav")
	samples[&"final"]=samples[&"qing"]
	for material in STEPS:
		for side in ["a","b","c","d"]:
			var label:String="step_"+material+"_"+side
			samples[StringName(label)]=load(BANK+label+".wav")

func silence() -> void:
	muted=true
	for layer in [air,hearth,room,drizzle,gust,brand]:
		layer.stop()
	for voice in voices:
		voice.stop()

func _exit_tree() -> void:
	for layer in [drizzle,gust,brand]:
		layer.stop()
		layer.stream=null
	super._exit_tree()

func mute(off:bool) -> void:
	super.mute(off)
	for layer in [drizzle,gust,brand]: layer.stream_paused=off

func reset() -> void:
	super.reset()
	for layer in [drizzle,gust,brand]: layer.stop()
	invite=2.
	reply=0.
	next_knock=4.3
	foot=0
	beat=-1
	hush_wind=.0
	twilight=false

func sound(id:StringName,point:Vector3,strength:=1.) -> void:
	if muted or not samples.has(id): return
	if id==&"ember":
		id=[&"ember",&"ember2",&"ember3"][fire_tick%3]
		fire_tick+=1
	var speaker:AudioStreamPlayer3D=voices[cursor]
	super.sound(id,point,strength)
	speaker.max_db=-4.
	if id in [&"wood_left",&"wood_right"]:
		speaker.max_distance=37.
		speaker.unit_size=7.92
		speaker.attenuation_filter_cutoff_hz=5900.
		speaker.pitch_scale=rng.randf_range(.982,1.018)
	elif id in [&"porcelain",&"gather",&"tenon",&"backcall"]:
		speaker.max_distance=45.
		speaker.max_db=-2.9
		speaker.unit_size=9.6
		speaker.attenuation_filter_cutoff_hz=7200.
		speaker.pitch_scale=1.
	elif id==&"pearl":
		speaker.pitch_scale=rng.randf_range(.814,1.26)
		speaker.max_distance=9.2
		speaker.unit_size=2.26
		speaker.volume_db-=3.
		speaker.attenuation_filter_cutoff_hz=4300.
	elif id in BIRDS:
		speaker.max_distance=44.
		speaker.unit_size=7.65
		speaker.volume_db-=3.8
		speaker.attenuation_filter_cutoff_hz=6400.
	elif id in [&"beam",&"hinge",&"latch",&"beam_short",&"qing"]:
		var alarm:bool=id in [&"beam",&"beam_short"] and m.studio.scene_time>4.9 and strength>.68
		speaker.max_distance=65. if alarm else 37.
		speaker.unit_size=13.68 if alarm else 5.52
		speaker.volume_db-=2.
		speaker.attenuation_filter_cutoff_hz=7800.
	else:
		speaker.max_distance=26.
		speaker.unit_size=2.63
		speaker.attenuation_filter_cutoff_hz=8900.
	if id in [&"qing",&"lamp",&"hinge"]: speaker.pitch_scale=1.

func footsteps(at:Vector3,surface:StringName,speed:float,landed:bool) -> void:
	if muted or not m: return
	var p:=m.to_local(at)
	if surface==&"water":
		# One sound per stroke, on the same footfall as the surface ripple.
		sound(&"splash" if foot%2==0 else &"splash2",at,.49 if landed else .295)
		foot+=1
		return
	var material:=String(surface) if String(surface) in STEPS else "stone"
	if m.studio.room.visible and p.y<-2.95 and m.studio.east.inside(p)<.0:
		material="wood"
	var key:=StringName("step_"+material+"_"+["a","b","c","d"][foot%4])
	var intensity:=clampf(.273+speed*.036,.18,.479)
	sound(key,at,intensity*(1.16 if landed else .93))
	if foot%3==0 and m.state=="bearing": sound(&"silk",at+Vector3.UP*1.16,.117)
	foot+=1

func _outdoor(p:Vector3,dt:float) -> void:
	invite-=dt
	if invite<=0.:
		var closest:=Vector3.INF
		for site in WINGS:
			if p.distance_squared_to(site)<p.distance_squared_to(closest): closest=site
		if closest.distance_to(p)>26.: closest=p+Vector3(rng.randf_range(-8.,8.),5.5,6.1)
		high=closest+Vector3(0,.3,0)
		invite=rng.randf_range(11.,22.)
		reply=rng.randf_range(2.85,3.43)
		sound(&"bird_near" if rng.randf()<.72 else &"bird_twig",to_global(high),lerpf(.46,.24,under_roof))
	if reply>0.:
		reply-=dt
		if reply<=0.:
			var other:=p+(p-high)*.86
			other.y=p.y+4.3
			sound(&"bird_far",to_global(other),lerpf(.362,.179,under_roof))
	next_knock-=dt
	if next_knock<0.:
		next_knock=rng.randf_range(6.2,16.5)
		if m.studio.room.visible and absf(p.x)<17. and absf(p.z)<12.:
			sound(&"beam_short",to_global(Vector3(-8.62,3.2,-2.72)),.225)
	# Time the two strokes to the weaver's wrist, including the unhurried
	# work on the last morning. Fall silent while someone is at the loom.
	var time:float=m.day.time
	var fast:bool=m.day.urge and m.day.lamp_delay<=.0 and m.ledger.data.n<4
	if m.studio.company.tending and not fast and m.state in ["day","bearing"]:
		var count:=floori((time+m.studio.company.long_day)*5.24/TAU)
		if count!=beat:
			beat=count
			var loom:Vector3=m.studio.shop.loom.global_position+Vector3.UP*.82
			sound(&"wood_left" if count%2==0 else &"wood_right",loom,.485 if count%9 not in [6,7] else .13)

func tick(dt:float,burn:float,effort:bool,still:=false) -> void:
	# Drive the continuous room and flame layers separately from the
	# field recording. In still memories only the player's own cloth moves.
	elapsed+=dt
	if muted: return
	var p:Vector3=to_local(m.eye.global_position)
	var inside:=0.
	if m.studio.room.visible:
		var hall:=maxf(absf(p.x)-9.46,absf(p.z)-4.41)
		var wing:float=m.studio.east.inside(p)
		inside=smoothstep(-.8,1.01,-minf(hall,wing))
		if absf(p.x)<14. and absf(p.z)<9.: inside=maxf(.36,inside)
		if absf(p.x)<12.62 and absf(p.z+17.34)<2.41: inside=maxf(inside,.67)
	under_roof=lerpf(under_roof,inside,1.-exp(-dt*3.83))
	mix=move_toward(mix,1. if effort else 0.,dt*5.)
	hush=move_toward(hush,1. if still or m.state=="setting" else 0.,dt*4.5)
	_breeze(dt)
	var horizon:float=m.studio.siege.strength if m.studio.siege.visible else .0
	var sound_level:=maxf(burn,horizon*.77)*(1.-.955*hush)
	var fade:=.0
	if m.state=="restore": fade=1.
	elif m.state=="letgo": fade=1.-smoothstep(.61,6.42,m.age)
	hush_wind=lerpf(hush_wind,fade,1.-exp(-2.8*dt))
	air.volume_db=-22.6-8.17*under_roof-6.*burn-17.*hush-11.25*hush_wind
	if m.state=="title": air.volume_db-=4.
	var rain:float=m.studio.shower.amount
	if rain>.001:
		if not drizzle.playing: drizzle.play()
		drizzle.volume_db=linear_to_db(rain)-19.4-9.8*under_roof
		drizzle.pitch_scale=.957-.128*under_roof
		air.volume_db-=rain*2.8
	elif drizzle.playing: drizzle.stop()
	if m.state=="letgo": air.volume_db+=smoothstep(3.,5.57,m.age)*2.83
	if m.state=="unwind":
		var hush_back:=smoothstep(.0,.24,m.age)*(1.-smoothstep(2.8,4.11,m.age))
		sound_level*=1.-.97*hush_back
		air.volume_db-=hush_back*13.4
		room.pitch_scale=.57+.71*m.reverse_speed
	if m.state=="truth": sound_level*=.61+.24*smoothstep(6.9,15.,m.age)
	if m.state=="siege": sound_level*=1.-.813*smoothstep(.15,4.2,m.age)
	hearth.volume_db=linear_to_db(.227*sound_level+.0001)
	room.volume_db=linear_to_db(.076*mix+.0001)
	if m.state!="unwind": room.pitch_scale=.81+.152*mix
	if sound_level>.41 and elapsed>next_pop:
		next_pop=elapsed+rng.randf_range(.56,1.71)
		var spot:Vector3=m.studio.west.inner.global_position if m.west_lens() else m.studio.offering.flame.global_position
		if m.day.impact_blocked:
			spot=m.studio.rafter.floor_fire.global_position if m.studio.rafter.visible else m.to_global(Vector3(-.5,3.22,24.))
		sound(&"ember",spot+Vector3.UP*rng.randf_range(.41,1.64),.407*sound_level)
	if (m.exploring() or m.state=="wake") and m.studio.scene_time<.0 and not still: _outdoor(p,dt)
	if m.state=="letgo" and m.age>3.81 and not twilight:
		twilight=true
		sound(&"qing",m.eye.global_position,.37)
	if m.state=="restore": twilight=false
