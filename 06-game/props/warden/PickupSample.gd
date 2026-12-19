extends Node3D
## 独立接线样例。正式关卡由调用者决定是否可以开始、何时取消。
@onready var actor = $Warden
@onready var item = $Casket
@onready var stand: StaticBody3D = $Plinth
var taking := false

func _ready() -> void:
	actor.grip_closed.connect(_attach)
	actor.clip_ended.connect(_finish)

func start_pickup() -> bool:
	if taking or item.carried or item.blocked or item.ring_value() > 0.001:
		return false
	if actor.global_position.distance_to(stand.get_node("Stance").global_position) > 0.02:
		return false
	if actor.global_basis.z.normalized().dot(stand.global_basis.z.normalized()) < 0.998:
		return false
	if item.global_position.distance_to(stand.get_node("Seat").global_position) > 0.005:
		return false
	item.release_ring()
	taking = actor.play_clip(&"Retrieve", 0.0, true)
	return taking

func _attach() -> void:
	if taking and not item.carried:
		item.set_carried(true)
		item.reparent(actor.socket, false)
		item.transform = Transform3D.IDENTITY

func _finish(title: StringName) -> void:
	if taking and title == &"Retrieve":
		taking = false
		actor.play_clip(&"Hold", 0.12)

func reset_sample() -> void:
	taking = false
	if item.get_parent() != self:
		item.reparent(self, false)
	item.global_transform = stand.get_node("Seat").global_transform
	item.reset_prop()
	actor.global_transform = stand.get_node("Stance").global_transform
	actor.play_clip(&"Idle", 0.0, true)
