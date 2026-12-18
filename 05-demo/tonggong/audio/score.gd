extends Node
## 四时声场。只接受混音权重和单次触发，敲击的间隔由场景掌握。

const BEDS: Array[String] = ["pines", "rain", "qin", "xiao", "birds"]
const CUES: Array[String] = [
	"knock", "drop", "stone", "brush", "bad", "good", "cloth",
	"wood", "seal", "ripple", "dawn", "echo", "bell",
]
const SPACING: Dictionary[String, float] = {
	"brush": 0.17, "cloth": 0.19, "ripple": 0.24, "bad": 0.23,
	"stone": 0.10, "drop": 0.08, "dawn": 1.2, "bell": 0.8,
}
const VOICES: int = 16
const STRIKES: Array[float] = [1.0, 1.017, 0.984]

var _beds: Dictionary[String, AudioStreamPlayer] = {}
var _clips: Dictionary[String, AudioStream] = {}
var _voices: Array[AudioStreamPlayer] = []
var _last: Dictionary[String, float] = {}
var _strike: Dictionary[String, int] = {"knock": 0, "echo": 0}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _target: Vector3 = Vector3(0.0, 0.5, 0.0)
var _mix: Vector3 = Vector3.ZERO
var _age: float = 0.0
var _duck: float = 0.0
var _cursor: int = 0
var _strike_gain: float = 1.0


func _ready() -> void:
	_rng.randomize()
	for id: String in BEDS:
		var stream: AudioStreamOggVorbis = _load_clip(id, true) as AudioStreamOggVorbis
		stream.loop = true
		var track: AudioStreamPlayer = _player(id)
		track.stream = stream
		track.volume_db = -80.0
		_beds[id] = track
	for id: String in CUES:
		_clips[id] = _load_clip(id, false)
	for i: int in range(VOICES):
		_voices.append(_player("Foley%d" % i))
	for track: AudioStreamPlayer in _beds.values():
		track.play()


func _load_clip(id: String, bed: bool) -> AudioStream:
	var path: String = "res://audio/" + id + (".ogg" if bed else ".wav")
	# Support both the imported/exported project and a local run before first import.
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	if bed:
		return AudioStreamOggVorbis.load_from_file(path)
	return AudioStreamWAV.load_from_file(path)


func _player(label: String) -> AudioStreamPlayer:
	var voice: AudioStreamPlayer = AudioStreamPlayer.new()
	voice.name = label
	add_child(voice)
	return voice


func set_mix(rain: float, memory: float, ending: float) -> void:
	_target = Vector3(rain, memory, ending).clamp(Vector3.ZERO, Vector3.ONE)


func _process(delta: float) -> void:
	_age += delta
	_mix = _mix.lerp(_target, 1.0 - exp(-delta * 2.3))
	_duck = maxf(_duck - delta * 1.2, 0.0)
	var rise: float = smoothstep(0.0, 1.1, _age)
	var clear: float = 1.0 - _mix.z
	var music: float = rise * clear * (1.0 - _duck * 0.55)
	_beds["pines"].volume_linear = rise * (1.0 - _mix.x * clear * 0.5)
	_beds["rain"].volume_linear = rise * _mix.x * clear * (1.0 - _duck * 0.24)
	_beds["qin"].volume_linear = music * (0.72 + 0.28 * _mix.y)
	_beds["xiao"].volume_linear = music * (0.38 + 0.62 * _mix.y)
	_beds["birds"].volume_linear = rise * _mix.z * (1.0 - _duck * 0.4)


func cue(id: String) -> void:
	if not _clips.has(id):
		return
	var strike: bool = _strike.has(id)
	if not strike and _age - _last.get(id, -10.0) < SPACING.get(id, 0.075):
		return
	var gap: float = _age - _last.get(id, -10.0)
	_last[id] = _age
	var voice: AudioStreamPlayer = _free_voice()
	voice.volume_linear = 1.0
	voice.stream = _clips[id]
	if strike:
		# Keep every attack, including input coalesced into one rendered frame.
		_strike_gain = _strike_gain * 0.46 if gap < 0.045 else 1.0
		voice.volume_linear = _strike_gain
		# Equal three-note deviations on the answering mallet, no imposed rhythm.
		voice.pitch_scale = STRIKES[_strike[id] % STRIKES.size()]
		_strike[id] += 1
		_duck = 1.0
	elif id == "bell" or id == "good":
		voice.pitch_scale = 1.0
	else:
		voice.pitch_scale = _rng.randf_range(0.955, 1.045)
	voice.play()


func _free_voice() -> AudioStreamPlayer:
	for i: int in range(VOICES):
		var index: int = (_cursor + i) % VOICES
		if not _voices[index].playing:
			_cursor = (index + 1) % VOICES
			return _voices[index]
	var oldest: AudioStreamPlayer = _voices[_cursor]
	_cursor = (_cursor + 1) % VOICES
	oldest.stop()
	return oldest


func _exit_tree() -> void:
	for track: AudioStreamPlayer in _beds.values():
		track.stop()
		track.stream = null
	for voice: AudioStreamPlayer in _voices:
		voice.stop()
		voice.stream = null
	_clips.clear()
	# Godot 4.7.2 retires stopped playbacks on the next audio callback. On
	# direct quit even a single Dummy block may span 93 ms. Only drain on exit.
	var start: int = Time.get_ticks_usec()
	while Time.get_ticks_usec() - start < 140000:
		var elapsed: float = float(Time.get_ticks_usec() - start) / 1000000.0
		if AudioServer.get_time_since_last_mix() < elapsed:
			break
		OS.delay_msec(2)
