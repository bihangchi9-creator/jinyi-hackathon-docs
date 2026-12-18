extends RefCounted
## All visible parts live below ModelAnchor. Local +Z faces the viewer.

const Form = preload("res://atelier/form.gd")
const Inlay = preload("res://atelier/inlay.gd")
const FINISH: Shader = preload("res://atelier/finish.gdshader")
const FONT_PATH: String = "res://art/LXGWWenKai-Regular.ttf"

enum Surface { WET, NEW, PAD, HEAD, HANDLE, CORD, OXIDE, WORN, CRACKED, GOLDEN, LEAF }
static var _noise: ImageTexture


static func make(id: String) -> Node3D:
	var prop: Node3D = Node3D.new()
	prop.name = id
	var anchor: Node3D = Node3D.new()
	anchor.name = "ModelAnchor"
	prop.add_child(anchor)
	match id:
		"stone":
			var stone: ArrayMesh = Form.new().slab(Vector3(0.55, 0.075, 0.22), 0.017, true)
			Form.mount(anchor, "Stone", stone, _finish(Surface.WET))
		"sample":
			# Allow for the raised gold and stamp within the same envelope.
			var blank: ArrayMesh = Form.new().slab(Vector3(0.55, 0.0742, 0.219575), 0.006, false)
			var block: MeshInstance3D = Form.mount(anchor, "Stone", blank, _finish(Surface.NEW))
			block.position = Vector3(0.0, -0.0008, -0.000425)
			Form.mount(anchor, "GildedCloud", Inlay.new().cloud(), _finish(Surface.LEAF))
			_makers_mark(anchor)
		"pad":
			var board: ArrayMesh = Form.new().slab(Vector3(0.38, 0.035, 0.145), 0.008, false)
			Form.mount(anchor, "Pad", board, _finish(Surface.PAD))
		"mallet":
			_mallet(anchor)
		"tile_a", "tile_b", "tile_c":
			var glaze: Surface = Surface.WORN if id == "tile_a" else Surface.CRACKED
			Form.mount(anchor, "Tile", Form.new().pantile(), _finish(Surface.GOLDEN if id == "tile_c" else glaze))
		_:
			push_error("Unknown atelier prop %s" % id)
	return prop


static func _finish(kind: Surface) -> ShaderMaterial:
	# Synchronous and shared so close-ups have detail even on the first frame.
	if not _noise:
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.seed = 7281
		noise.frequency = 0.151
		noise.fractal_octaves = 3
		var image: Image = noise.get_seamless_image(384, 384)
		image.generate_mipmaps()
		_noise = ImageTexture.create_from_image(image)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = FINISH
	material.set_shader_parameter(&"field", _noise)
	material.set_shader_parameter(&"kind", kind)
	return material


static func _makers_mark(anchor: Node3D) -> void:
	var font: FontFile
	if ResourceLoader.exists(FONT_PATH):
		font = load(FONT_PATH) as FontFile
	else:
		font = FontFile.new()
		font.load_dynamic_font(FONT_PATH)
	var relief: TextMesh = TextMesh.new()
	relief.font = font
	relief.font_size = 96
	relief.pixel_size = 0.00068
	relief.depth = 0.0007
	relief.text = "新制"
	var pigment: StandardMaterial3D = StandardMaterial3D.new()
	pigment.albedo_color = Color("863d27")
	pigment.roughness = 0.81
	var mark: MeshInstance3D = Form.mount(anchor, "Mark", relief, pigment)
	mark.position = Vector3(0.39, 0, 0.21965)


static func _mallet(anchor: Node3D) -> void:
	var head: ArrayMesh = Form.new().turned([
		Vector2(-0.125,0.150), Vector2(-0.124,0.156), Vector2(-0.116,0.165),
		Vector2(-0.108,0.169), Vector2(-0.088,0.172), Vector2(-0.081,0.171),
		Vector2(-0.076,0.174), Vector2(-0.024,0.179), Vector2(0,0.180),
		Vector2(0.070,0.175), Vector2(0.076,0.172), Vector2(0.081,0.174),
		Vector2(0.108,0.169), Vector2(0.117,0.164), Vector2(0.124,0.156),
		Vector2(0.125,0.151)])
	var block: MeshInstance3D = Form.mount(anchor, "Head", head, _finish(Surface.HEAD))
	block.rotation.x = -PI * 0.5
	var handle: ArrayMesh = Form.new().turned([
		Vector2(0,0.051), Vector2(0.19,0.051), Vector2(0.219,0.047),
		Vector2(0.28,0.039), Vector2(0.387,0.037), Vector2(0.493,0.041),
		Vector2(0.516,0.046), Vector2(0.53,0.046), Vector2(0.78,0.046),
		Vector2(0.79,0.053), Vector2(0.81,0.055), Vector2(0.825,0.052),
		Vector2(0.83,0.044)])
	Form.mount(anchor, "Handle", handle, _finish(Surface.HANDLE))
	var cord: Array[Vector2] = [Vector2(0.523,0.046)]
	for i: int in 19:
		var z: float = 0.524 + 0.013 * i
		cord.append_array([Vector2(z,0.05), Vector2(z+0.003,0.053), Vector2(z+0.0095,0.053)])
	cord.append(Vector2(0.772,0.047))
	Form.mount(anchor, "Hemp", Form.new().turned(cord), _finish(Surface.CORD))
	for z: float in [0.19, 0.506, 0.77]:
		var rim: ArrayMesh = Form.new().turned([Vector2(z,0.049), Vector2(z+0.002,0.054),
			Vector2(z+0.009,0.054), Vector2(z+0.012,0.053), Vector2(z+0.019,0.053), Vector2(z+0.021,0.049)])
		Form.mount(anchor, "Binding", rim, _finish(Surface.OXIDE))
