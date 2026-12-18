extends Node3D
const Robe := preload("res://mirror/robe.gd")
const FABRIC := preload("res://mirror/fabric.gdshader")
var _material := ShaderMaterial.new()
var _body: MeshInstance3D
var _head: MeshInstance3D
var _arm: MeshInstance3D

func _ready() -> void:
	_material.shader = FABRIC
	position = Vector3(1.57,.742,1.01)
	rotation.y = .24
	_part(self,Robe.new().kneel(),Vector3.ZERO)
	_body = _part(self,Robe.new().coat(),Vector3(0,.316,0))
	_head = _part(_body,Robe.new().face(),Vector3(-.19,.544,0))
	_arm = _part(_body,Robe.new().swing(),Vector3(-.174,.19,.206))
	pose(1.0,0.0)

func _part(parent: Node3D, mesh: ArrayMesh, offset: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = offset
	node.material_override = _material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func pose(since: float, v: float) -> void:
	if not _head:
		return
	var look: float = smoothstep(0,.37,v)
	var nod: float = smoothstep(.36,.65,v)*(1.0-smoothstep(.65,.95,v))
	var swing: float = smoothstep(0,.16,since)*(1.0-smoothstep(.16,.53,since))
	var rest: float = smoothstep(.11,.50,since)
	_body.rotation.z = -.097*look+.114*nod+.034*swing
	_head.rotation.z = .34-.56*look+.49*nod+.061*swing
	_head.rotation.y = .64*look
	_arm.rotation.z = -.45*swing-.203*rest+.317*look*rest-.139*nod
	_material.set_shader_parameter(&"thread",1.0-smoothstep(.01,.36,since))
