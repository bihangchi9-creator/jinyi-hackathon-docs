extends RefCounted
## Align the root with the stone's center. Do not inherit its yaw.

const Sleeve = preload("res://atelier/sleeve.gd")
const ARTISAN: ArrayMesh = preload("res://atelier/artisan.res")
const COTTON: ArrayMesh = preload("res://atelier/cotton.res")
const FINISH: Shader = preload("res://atelier/fiber.gdshader")

static var _field: ImageTexture


static func make(id: String) -> Node3D:
	var root: Node3D = Node3D.new()
	var anchor: Node3D = Node3D.new()
	root.name = id
	anchor.name = "ModelAnchor"
	root.add_child(anchor)
	if id != "old" and id != "new":
		push_error("Unknown hand %s" % id)
		return root
	var old: bool = id == "old"
	_part(anchor,"Palm",ARTISAN if old else COTTON,0 if old else 1)
	_part(anchor,"Sleeve",Sleeve.new().cut(old),2 if old else 3)
	if old:
		_part(anchor,"Mending",Sleeve.new().darn(),4)
	return root


static func _part(anchor: Node3D, title: String, mesh: Mesh, finish: int) -> void:
	if not _field:
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.frequency = 0.128
		noise.fractal_octaves = 3
		noise.seed = 1538
		var cloth: Image = noise.get_seamless_image(256,256)
		cloth.generate_mipmaps()
		_field = ImageTexture.create_from_image(cloth)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = FINISH
	mat.set_shader_parameter("kind",finish)
	mat.set_shader_parameter("fibre",_field)
	var detail: MeshInstance3D = MeshInstance3D.new()
	detail.name = title
	detail.mesh = mesh
	detail.material_override = mat
	anchor.add_child(detail)
