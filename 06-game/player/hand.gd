extends RefCounted
## Temporary A01 rig. Wrist at (0,0,0), dorsal side +Y, fingers -Z.
## A replacement GLB can keep these local grip and fingertip transforms.
const SkinMesh = preload("res://player/hand_skin.res")
const SkinFinish = preload("res://player/skin.gdshader")
const NAMES := ["Index","Middle","Ring","Little","Thumb"]
var skeleton := Skeleton3D.new()
var rest: PackedVector3Array = SkinMesh.get_meta("rest")
var tips: PackedVector3Array = SkinMesh.get_meta("tips")
var bones: Array[Node3D] = []
var ends: Array[Node3D] = []
var pigment := ShaderMaterial.new()
var palm: MeshInstance3D

func build(parent: Node3D, soot: bool) -> void:
	skeleton.name = "HandRig"
	parent.add_child(skeleton)
	var skin := Skin.new()
	for j in 16:
		var digit := (j-1)/3
		var piece := (j-1)%3
		var prior := -1 if j==0 else (0 if piece==0 else j-1)
		var anchor := rest[j]
		var key: String = "Wrist_R" if not j else NAMES[digit]+str(piece+1)+"_R"
		skeleton.add_bone(key)
		if prior>=0:
			anchor-=rest[prior]
			skeleton.set_bone_parent(j,prior)
		skeleton.set_bone_rest(j,Transform3D(Basis.IDENTITY,anchor))
		skeleton.set_bone_pose_position(j,anchor)
		skin.add_bind(j,Transform3D(Basis.IDENTITY,-rest[j]))
		if j==0:
			bones.append(parent)
			continue
		# Synchronous object anchors for camera effects and physical contacts.
		# They don't depend on the renderer uploading its skeleton buffer.
		var point := Node3D.new()
		point.name = key
		bones[prior].add_child(point)
		point.position = anchor
		bones.append(point)
		if piece==2:
			var tip := Node3D.new()
			tip.name = NAMES[digit]+"Tip_R"
			point.add_child(tip)
			tip.position = tips[digit]-rest[j]+Vector3.DOWN*.0029
			ends.append(tip)
	pigment.shader = SkinFinish
	pigment.set_shader_parameter("ash",1. if soot else 0.)
	palm = MeshInstance3D.new()
	palm.name = "Hand_R"
	skeleton.add_child(palm)
	palm.mesh = SkinMesh
	palm.skin = skin
	palm.skeleton = NodePath("..")
	palm.material_override = pigment
	palm.extra_cull_margin = .21
	palm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	curl(.12)

func rotate(id: int,q: Quaternion) -> void:
	bones[id].quaternion = q
	skeleton.set_bone_pose_rotation(id,q)

func bend(i: int, flex: float, spread: float, base: float, middle: float, end: float) -> void:
	var j := i*3+1
	var angle := (.068+.026*i)*(1.-flex)
	rotate(j,Quaternion.from_euler(Vector3(-angle-base*flex,spread,.012*(2.-i))))
	rotate(j+1,Quaternion(Vector3.RIGHT,-.057-middle*flex))
	rotate(j+2,Quaternion(Vector3.RIGHT,-.029-end*flex))

func oppose(t: float) -> void:
	rotate(13,Quaternion.from_euler(Vector3(-.017-.272*t,-.046-.344*t,.034+.326*t)))
	rotate(14,Quaternion.from_euler(Vector3(-.083-.169*t,-.179-.384*t,-.033)))
	rotate(15,Quaternion.from_euler(Vector3(-.043+.078*t,-.125-.424*t,.051)))

func curl(strength: float) -> void:
	var t := clampf(strength,0.,1.)
	bend(0,t,-.046*t,.911,1.163,.661)
	bend(1,t,-.018*t,.995,1.22,.728)
	bend(2,t,.033*t,1.074,1.275,.818)
	bend(3,t,.104*t,1.127,1.292,.873)
	oppose(t)
	pigment.set_shader_parameter("tension",t)

func contact(i: int) -> Vector3:
	return bones[0].to_local(ends[i].global_position)
