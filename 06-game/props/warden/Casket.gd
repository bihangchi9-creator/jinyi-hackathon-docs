extends Node3D
## 拉环绕本地 +X 向外转。外部先做距离、遮挡和操作许可判断。
signal state_changed(id: StringName, value: float)

@export var item_id: StringName = &"warden_ring"
@export var blocked := false
@onready var ring: Node3D = $Visual/Ring
const MAX_ANGLE := deg_to_rad(75.0)
var carried := false
var _target := 0.0

func ring_value() -> float:
	return clampf(ring.rotation.x / MAX_ANGLE, 0.0, 1.0)

func drive_ring(pressure: float) -> bool:
	if blocked or carried or not is_finite(pressure):
		_target = 0.0
		return false
	_target = clampf(pressure, 0.0, 1.0)
	return true

func release_ring() -> void:
	_target = 0.0

func _physics_process(delta: float) -> void:
	if carried or blocked:
		_target = 0.0
	var speed := 3.4 if _target > ring_value() else 4.2
	_apply(move_toward(ring_value(), _target, speed * delta))

func _apply(value: float) -> void:
	if is_equal_approx(ring_value(), value):
		return
	ring.rotation.x = value * MAX_ANGLE
	state_changed.emit(item_id, ring_value())

func set_carried(value: bool) -> void:
	carried = value
	$Body/Shell.set_deferred("disabled", value)
	if value:
		release_ring()
		_apply(0.0)

func reset_prop() -> void:
	blocked = false
	set_carried(false)
	release_ring()
	_apply(0.0)

func contact_position() -> Vector3:
	return ring.to_global(Vector3(0, -9.0 / 540.0, 0))

func operate(phase: StringName, strength: float, _dt: float) -> void:
	match phase:
		&"pressed", &"held":
			drive_ring(strength)
		&"released":
			release_ring()
