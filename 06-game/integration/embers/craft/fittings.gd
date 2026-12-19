extends RefCounted
## Baked at working scale. Only the wooden structure and its finish are shared.
## Each garment keeps its own light, warp, restored motifs and orientation.
enum { RACK, LOOM, OIL }
const SCENES := [preload("res://integration/embers/craft/Rack.scn"),
	preload("res://integration/embers/craft/Loom.scn"),preload("res://integration/embers/craft/Lotus.scn")]
const GRAIN := [preload("res://integration/embers/craft/Rack.webp"),preload("res://integration/embers/craft/Loom.webp")]
static var coats:Dictionary = {}

static func _finish(id:int) -> Material:
	if id==OIL:
		var glaze:=ShaderMaterial.new()
		glaze.shader=preload("res://integration/embers/craft/enamel.gdshader")
		glaze.set_shader_parameter("lotus",preload("res://integration/embers/craft/Lotus.webp"))
		return glaze
	var timber:=StandardMaterial3D.new()
	timber.albedo_texture=GRAIN[id]
	timber.albedo_color=Color("c4b8ab") if id==RACK else Color("e0d1bd")
	timber.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	timber.metallic_specular=.31
	timber.roughness=.46 if id==RACK else .59
	return timber

static func make(id:int) -> Node3D:
	var fitted:=SCENES[id].instantiate() as Node3D
	if not coats.has(id):
		coats[id]=_finish(id)
	for piece in fitted.get_children():
		piece.material_override=coats[id]
	return fitted
