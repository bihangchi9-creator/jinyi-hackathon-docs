extends Node3D
## A 点原位试装。用归一化输入直接解算右臂，时间由外部驱动。
@export var silhouette := true
@onready var rig: Skeleton3D = $Figure/Rig/Skeleton3D
@onready var wrist: Marker3D = $SyncWrist_R
@onready var grip: Marker3D = $Grip_R
var value := 0.0

func _ready() -> void:
	$Figure.player.stop(true)
	if silhouette:
		var ink := StandardMaterial3D.new()
		ink.albedo_color = Color("222838")
		ink.roughness = 0.94
		ink.cull_mode = BaseMaterial3D.CULL_DISABLED
		for mesh in rig.get_children():
			if mesh is MeshInstance3D:
				mesh.material_override = ink
	set_lift(0.0)

func _align(joint: String, point: Vector3, end: Vector3) -> Basis:
	var y := end.direction_to(point)
	var z := Vector3.RIGHT.cross(y).normalized()
	var facing := Basis(y.cross(z), y, z)
	rig.set_bone_global_pose(rig.find_bone(joint), Transform3D(facing, point))
	return facing

func set_lift(fraction: float) -> void:
	if not is_finite(fraction):
		return
	value = clampf(fraction, 0.0, 1.0)
	var target := Vector3(0.305, 1.15 + value * 0.38, -0.30)
	var hand := rig.to_local(to_global(target))
	var fingertip := rig.to_local(to_global(target + Vector3(0, 0.08, -0.14)))
	var shoulder := rig.get_bone_global_pose(rig.find_bone("RightUpperArm")).origin
	var axis := shoulder.direction_to(hand)
	var distance := shoulder.distance_to(hand)
	var upper := 153.0 / 540.0
	var lower := 139.0 / 540.0
	var reach := (upper * upper - lower * lower + distance * distance) / (2.0 * distance)
	var away := Vector3(0.65, -1.0, 0.55).slide(axis).normalized()
	var elbow := shoulder + reach * axis + sqrt(maxf(0.0, upper * upper - reach * reach)) * away
	var arm := _align("RightUpperArm", shoulder, elbow)
	_align("RightLowerArm", elbow, hand)
	var palm := _align("RightHand", hand, fingertip)
	rig.set_bone_pose_rotation(rig.find_bone("RightFingers"), Quaternion(Vector3.RIGHT, -0.66))
	rig.set_bone_pose_rotation(rig.find_bone("RightThumb"), Quaternion(Vector3.BACK, 0.48))
	var pad := Basis.IDENTITY.slerp(arm, 0.44)
	rig.set_bone_global_pose(rig.find_bone("RightPauldron"), Transform3D(pad, shoulder))
	wrist.transform = Transform3D(palm, target)
	grip.transform = Transform3D(palm, target + Vector3(0, 0.08, -0.14))
