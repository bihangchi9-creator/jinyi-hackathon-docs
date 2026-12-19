extends Node3D
## Local adapter probe for an absent team module. Excluded from the release.
signal state_changed(id: StringName, value: float)
signal resolved(id: StringName, ok: bool)
var player: CharacterBody3D
var area: Node3D
var calls: Array[StringName] = []
var interrupted := 0
var lit := false

func bind_world(_main: Node, play_area: Node3D, actor: CharacterBody3D) -> void:
	player = actor
	area = play_area
	global_position = actor.global_position+Vector3(0,1.24,1.15)

func highlight(on: bool) -> void:
	lit = on

func interrupt() -> void:
	interrupted += 1

func operate(phase: StringName, strength: float, _dt: float) -> void:
	calls.append(phase)
	if phase==&"pressed":
		state_changed.emit(&"test",strength)
	elif phase==&"released":
		resolved.emit(&"test",true)
