extends Node3D
## Rehearsal sound set, skipped entirely when an audio_scene is supplied.
## All samples generated in memory. No recordings or platform TTS.
const RATE := 22050
const VOICES := 16
var samples := {}
var voices: Array[AudioStreamPlayer3D] = []
var cursor := 0
var air := AudioStreamPlayer.new()
var hearth := AudioStreamPlayer.new()
var room := AudioStreamPlayer.new()
var muted := false
var mix := 0.
var elapsed := 0.
var rng := RandomNumberGenerator.new()
var next_pop := 0.
var playing := 0
var memory_air := 1.

func build() -> void:
	rng.seed = 131804
	samples[&"bell"] = _tone(1.82,[[0.,987.,.34,2.9],[0.,992.1,.11,3.8],[.0,2111.,.17,6.6],
		[.0,2820.,.094,10.5],[.0,4261.,.05,21.],[.212,732.,.25,8.2],[.212,1391.,.084,13.],[.212,3249.,.044,24.]],.08)
	samples[&"shuttle"] = _tone(.29,[[0.,532.,.39,41.],[.0,1600.,.17,84.],[.045,787.,.25,45.]],.26)
	samples[&"weft"] = _tone(.167,[[.004,618.,.117,71.],[.0,1192.,.079,92.],[.014,337.,.066,61.]],.226,27.)
	samples[&"knock"] = _tone(.55,[[0.,181.,.43,15.],[.0,419.,.23,38.],[.0,696.,.13,69.]],.24)
	samples[&"stake"] = _tone(.93,[[0.,134.,.52,11.],[.0,338.,.24,32.],[.025,601.,.09,46.]],.32)
	samples[&"catch"] = _tone(.64,[[0.,701.,.34,11.],[0.,1419.,.21,19.],[.027,242.,.18,14.]],.31)
	samples[&"step"] = _tone(.28,[[.002,118.,.39,35.],[.0,61.,.24,19.],[.026,230.,.092,52.]],.37)
	samples[&"fall"] = _tone(2.,[[.0,134.,.24,3.1],[.0,53.,.3,2.9],[.157,78.,.26,2.7],[.15,46.,.21,3.8],[.34,315.,.08,9.]],.65,4.2)
	samples[&"paper"] = _tone(.63,[],.57,6.)
	# The morning bowl repeats on each waking. A damp, low knock with a
	# single rim resonance. The breaking offering has a much longer scatter.
	samples[&"tea"] = _tone(.43,[[0.,272.,.4,29.],[.009,587.,.21,24.],
		[.019,1445.,.083,18.],[.071,154.,.09,36.]],.17,33.)
	samples[&"porcelain"] = _tone(1.38,[[0.,877.,.38,21.],[.0,2452.,.192,8.],[.031,3602.,.19,12.],
		[.046,1590.,.27,13.],[.083,1854.,.18,11.],[.139,3051.,.196,8.],[.215,1741.,.126,8.],
		[.372,2819.,.105,13.],[.566,2411.,.09,17.]],.64,16.)
	var collision: PackedByteArray = samples[&"porcelain"].data
	var returning := PackedByteArray()
	returning.resize(roundi(.31*RATE)*2)
	for i in returning.size()/2:
		var u := i*2./returning.size()
		var k := returning.size()-i*2-2
		returning.encode_s16(i*2,roundi(collision.decode_s16(k)*smoothstep(0.,.35,u)*(1.-smoothstep(.975,1.,u))))
	samples[&"gather"] = _sample(returning)
	samples[&"string"] = _tone(1.48,[[0.,392.,.28,2.85],[.0,784.,.21,4.86],[.0,1179.,.128,7.],[.0,1571.,.069,9.],
		[.068,392.8,.144,3.05],[.12,783.,.061,5.]],.046)
	samples[&"final"] = _tone(4.8,[[0.,195.7,.15,1.26],[.0,392.,.16,1.74],[.38,440.,.128,1.91],[.85,588.,.16,1.56],
		[1.51,294.,.17,1.4],[1.51,587.,.124,1.8],[1.52,1178.,.06,3.],[2.36,196.,.18,1.58],[2.39,393.,.16,1.65]],.006)
	# Bed layers fade at the wrap so no hard splice is audible.
	_layer(air,_noise(6.81,.028,.056),-22.)
	_layer(hearth,_noise(5.3,.053,.18),-65.)
	_layer(room,_noise(2.4,.128,.062),-65.)
	for i in VOICES:
		var speaker := AudioStreamPlayer3D.new()
		add_child(speaker)
		speaker.max_distance = 26.
		speaker.unit_size = 2.63
		speaker.max_db = -4.
		voices.append(speaker)

func _layer(out: AudioStreamPlayer, stream: AudioStreamWAV, level: float) -> void:
	add_child(out)
	out.stream = stream
	out.volume_db = level
	out.play()

func _sample(data: PackedByteArray, looped := false) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = RATE
	sample.data = data
	if looped:
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = data.size()/2
	return sample

func _tone(length: float, modes: Array, noise: float, decay := 35.) -> AudioStreamWAV:
	var n := int(RATE*length)
	var bytes := PackedByteArray()
	bytes.resize(n*2)
	var smooth := 0.
	for i in n:
		var t := float(i)/RATE
		smooth = lerpf(smooth,rng.randf_range(-1.,1.),.44)
		var value := smooth*noise*exp(-decay*t)
		for mode in modes:
			var age: float = t-mode[0]
			if age>0.:
				value += sin(age*mode[1]*TAU)*mode[2]*exp(-mode[3]*age)*minf(1.,age*712.)
		bytes.encode_s16(i*2,roundi(clampf(value,-.997,.997)*32767.*minf(1.,(length-t)*23.)))
	return _sample(bytes)

func _noise(length: float, speed: float, bright: float) -> AudioStreamWAV:
	var n := int(length*RATE)
	var bytes := PackedByteArray()
	bytes.resize(n*2)
	var bass := 0.
	var hiss := 0.
	for i in n:
		bass = lerpf(bass,rng.randf_range(-1.,1.),speed)
		hiss = lerpf(hiss,rng.randf_range(-1.,1.),.62)
		var t := float(i)/RATE
		var breath := .69+.17*sin(t*1.82)+.082*sin(t*6.1)
		var v := (bass*2.+bright*hiss)*breath*minf(1.,minf(t,length-t)*6.)
		bytes.encode_s16(i*2,roundi(clampf(v,-.99,.99)*32767.))
	return _sample(bytes,true)

func sound(id: StringName, point: Vector3, strength := 1.) -> void:
	if muted or not samples.has(id):
		return
	var speaker := voices[cursor]
	cursor = (cursor+1)%VOICES
	speaker.stop()
	speaker.global_position = point
	speaker.stream = samples[id]
	speaker.pitch_scale = 1. if id in [&"bell",&"final",&"tea",&"porcelain",&"gather"] else rng.randf_range(.954,1.052)
	speaker.volume_db = linear_to_db(clampf(strength,.002,1.)) - 5.5
	speaker.play()
	playing += 1

func footsteps(at: Vector3, surface: StringName, speed: float, _landed: bool) -> void:
	var strength := clampf(.083*speed,.15,.45)
	sound(&"step" if surface in [&"stone",&"wood"] else &"paper",at,strength)

func mute(off: bool) -> void:
	muted = off
	for out in [air,hearth,room]:
		out.stream_paused = off
		if off:
			out.volume_db = -80.
	if off:
		for speaker in voices:
			speaker.stop()

func reset() -> void:
	for speaker in voices:
		speaker.stop()
	mix = 0.
	memory_air = 1.
	next_pop = elapsed+.45

func _exit_tree() -> void:
	for out in [air,hearth,room]:
		out.stop()
		out.stream = null
	for speaker in voices:
		speaker.stop()
		speaker.stream = null
	samples.clear()

func tick(dt: float, burn: float, effort: bool, still := false) -> void:
	elapsed += dt
	if muted:
		return
	mix = move_toward(mix,1. if effort else 0.,dt*5.)
	memory_air = move_toward(memory_air,0. if still else 1.,dt*5.3)
	air.volume_db = -23.-burn*9.+sin(elapsed*.83)-14.*(1.-memory_air)
	hearth.volume_db = linear_to_db(.19*burn*memory_air+.0001)
	room.volume_db = linear_to_db(.08*mix+.0001)
	room.pitch_scale = .65+.24*mix+.044*sin(elapsed*8.)
	if not still and burn>.45 and elapsed>next_pop:
		next_pop = elapsed+rng.randf_range(.31,1.26)
		var p := Vector3(rng.randf_range(-4.,4.),rng.randf_range(.5,2.6),rng.randf_range(-2.,3.))
		sound(&"shuttle",to_global(p),.094*burn)
