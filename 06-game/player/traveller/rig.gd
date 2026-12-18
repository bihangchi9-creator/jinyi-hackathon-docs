extends RefCounted
## Authoring pose in metres. At runtime all animation except the pelvis uses
## local bone rotation, so this visual never competes for the character root.

enum {
	HIPS, SPINE, CHEST, HEAD, MANTLE, TAIL, STREAMER, KNOT, TIP,
	THIGH_L, SHIN_L, FOOT_L, ARM_L, ELBOW_L, HAND_L,
	THIGH_R, SHIN_R, FOOT_R, ARM_R, ELBOW_R, HAND_R
}
const UPPER := 0.442
const LOWER := 0.432
const REST := [
	Vector3(0, 0.954, 0),
	Vector3(0, 1.075, 0),
	Vector3(0, 1.305, 0),
	Vector3(0, 1.526, -0.008),
	Vector3(0, 1.365, 0.134),
	Vector3(0, 0.990, 0.191),
	Vector3(-0.079, 1.449, 0.141),
	Vector3(-0.181, 1.195, 0.220),
	Vector3(-0.207, 0.904, 0.290),
	Vector3(-0.096, 0.954, 0),
	Vector3(-0.096, 0.512, 0),
	Vector3(-0.096, 0.080, 0),
	Vector3(-0.206, 1.401, 0),
	Vector3(-0.206, 1.100, 0),
	Vector3(-0.206, 0.851, 0),
	Vector3(0.096, 0.954, 0),
	Vector3(0.096, 0.512, 0),
	Vector3(0.096, 0.080, 0),
	Vector3(0.206, 1.401, 0),
	Vector3(0.206, 1.100, 0),
	Vector3(0.206, 0.851, 0)
]
const PARENT := [
	-1, HIPS, SPINE, CHEST, CHEST, MANTLE, CHEST, STREAMER, KNOT,
	HIPS, THIGH_L, SHIN_L, CHEST, ARM_L, ELBOW_L,
	HIPS, THIGH_R, SHIN_R, CHEST, ARM_R, ELBOW_R
]
const NAMES := [
	"Hips", "Spine", "Chest", "Head", "Mantle", "MantleHem",
	"Stream", "StreamMid", "StreamTip",
	"ThighL", "ShinL", "FootL", "ArmL", "ElbowL", "HandL",
	"ThighR", "ShinR", "FootR", "ArmR", "ElbowR", "HandR"
]

static func make_skeleton() -> Skeleton3D:
	var rig := Skeleton3D.new()
	rig.name = "TravellingRig"
	for i in REST.size():
		rig.add_bone(NAMES[i])
		var offset: Vector3 = REST[i]
		if PARENT[i] >= 0:
			rig.set_bone_parent(i, PARENT[i])
			offset -= REST[PARENT[i]]
		rig.set_bone_rest(i, Transform3D(Basis.IDENTITY, offset))
		rig.set_bone_pose_position(i, offset)
	return rig
