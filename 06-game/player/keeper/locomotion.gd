extends Node3D
## 只负责角色外观和动画。调用者负责移动、交互判定和单次动作结束后的状态。
signal grip_closed
signal clip_ended(clip_name: StringName)

const GAITS := [&"Walk", &"Patrol", &"Carry"]
const GRIP_TIME := 71.0 / 60.0

@onready var player: AnimationPlayer = $Rig/AnimationPlayer
@onready var skeleton: Skeleton3D = $Rig/Skeleton3D
@onready var socket: BoneAttachment3D = $RelicSocket
var clip: StringName = &""
var _gripped := false
var _in_air := false
var _land_time := 0.0

func _ready() -> void:
	socket.bone_idx = skeleton.find_bone("Relic")
	for part in skeleton.get_children():
		if part is MeshInstance3D:
			part.custom_aabb = AABB(Vector3(-1.2, -0.25, -1.6), Vector3(2.4, 2.85, 3.2))
	player.animation_finished.connect(_on_end)
	play_clip(&"Idle", 0.0)

func play_clip(next: StringName, fade := 0.16, restart := false) -> bool:
	if not player.has_animation(next):
		return false
	if clip == next and not restart:
		return true
	var phase := -1.0
	if not restart and next in GAITS and clip in GAITS and player.is_playing():
		phase = fposmod(player.current_animation_position / player.current_animation_length, 1.0)
	if next != &"Jump" and (_in_air or _land_time > 0.0):
		_in_air = false
		_land_time = 0.0
		$Rig.position.y = 0.0
		player.speed_scale = 1.0
	_gripped = false
	clip = next
	if restart:
		player.stop()
	player.play(next, maxf(0.0, fade))
	if phase >= 0.0:
		player.seek(phase * player.current_animation_length, true)
	player.advance(0.0)
	return true

func _process(_delta: float) -> void:
	if clip == &"Retrieve" and not _gripped and player.current_animation_position >= GRIP_TIME:
		_gripped = true
		grip_closed.emit()

func _on_end(ended: StringName) -> void:
	if ended == &"Retrieve" and not _gripped:
		_gripped = true
		grip_closed.emit()
	clip_ended.emit(ended)

## 适配航驰 Player.replace_visual。基于受控角色的离地状态取样 Jump，
## 去除片段中的腾空位移，物理跳高只由玩家根节点提供。
func pose(delta: float, speed: float, vertical: float, grounded: bool, _phase: float, _turn: float) -> void:
	if clip == &"Retrieve" or clip == &"Carry" or clip == &"Hold" or clip == &"Swim":
		return
	if not grounded:
		# 出生点与地面间有短暂落差，避免把落脚当作起跳。
		if not _in_air and vertical <= 0.0 and vertical > -2.25:
			return
		if not _in_air:
			play_clip(&"Jump", 0.0, true)
		_in_air = true
		var progress := clampf((5.5 - vertical) / 11.0, 0.0, 1.0)
		player.speed_scale = 0.0
		player.seek(0.56 + 0.50 * progress, true)
		$Rig.position.y = -0.306 * 4.0 * progress * (1.0 - progress)
		return
	if _in_air:
		_in_air = false
		$Rig.position.y = 0.0
		player.seek(1.06, true)
		_land_time = 0.32
	if _land_time > 0.0:
		_land_time -= delta
		player.speed_scale = 1.4
		return
	var gait := &"Idle" if speed < 0.08 else (&"Patrol" if speed < 0.77 else &"Walk")
	play_clip(gait)
	var stride_speed := 0.561 if gait == &"Patrol" else 1.278
	player.speed_scale = 1.0 if gait == &"Idle" else clampf(speed / stride_speed, 0.45, 1.65)
