extends Node3D

const Joinery: GDScript = preload("res://textile/joinery.gd")
const GUNFU: Texture2D = preload("res://textile/gunfu.png")
const ALBUM: Texture2D = preload("res://textile/album.png")
const APPROACH: Texture2D = preload("res://textile/approach.png")
const VISITOR: Texture2D = preload("res://textile/visitor.svg")
const IVORY: Color = Color("ffe5b4")
const INK: Color = Color("33241c")

var _tools: Joinery = Joinery.new()
var _panel: Node3D
var _robe: ShaderMaterial = ShaderMaterial.new()
var _veil: ShaderMaterial = ShaderMaterial.new()
var _view: ShaderMaterial
var _portraits: Array[ShaderMaterial] = []
var _edges: Array[StandardMaterial3D] = []
var _inscription: Array[Label3D] = []
var _record: Array[Label3D] = []
var _source: Label3D
var _selected: int = -1

func _ready() -> void:
	var anchor: Node3D = _tools.group(self, "ModelAnchor", Vector3.ZERO)
	_tools.frame(anchor)
	_make_visit(anchor)
	_make_album(anchor)
	_make_silk(anchor)
	pose(0.0, 0.5, 2)

## Binding for the host's lamp and rail. All positions are local to this display.
func pose(slide: float, gleam: float, portrait: int) -> void:
	if not is_instance_valid(_panel):
		return
	var opening: float = clampf(slide, 0.0, 1.0)
	var light: float = clampf(gleam, 0.0, 1.0)
	_panel.position.x = 1.50 * opening
	_robe.set_shader_parameter(&"gleam", light)
	_veil.set_shader_parameter(&"gleam", light)
	_view.set_shader_parameter(&"focus", opening)
	_veil.set_shader_parameter(&"slide", opening)
	_source.modulate.a = smoothstep(0.84, 0.98, opening)
	for text: Label3D in _inscription:
		text.modulate.a = 1.0 - smoothstep(0.02, 0.27, opening)
	for text: Label3D in _record:
		text.modulate.a = smoothstep(0.36, 0.51, opening)
	if portrait == _selected:
		return
	_selected = portrait
	_robe.set_shader_parameter(&"focus", 1.0 if portrait == 2 else 0.0)
	for i: int in 2:
		var chosen: bool = portrait == i
		_edges[i].emission_energy_multiplier = 1.09 if chosen else 0.23
		_portraits[i].set_shader_parameter(&"focus", 1.0 if chosen else 0.0)

func _plate(texture: Texture2D, index: int) -> ShaderMaterial:
	var card: ShaderMaterial = ShaderMaterial.new()
	card.shader = preload("res://textile/picture.gdshader")
	card.set_shader_parameter(&"plate", texture)
	card.set_shader_parameter(&"index", float(index))
	return card

func _make_visit(anchor: Node3D) -> void:
	_view = _plate(APPROACH, -1)
	_tools.rect(anchor, Vector3(0, 0, -0.095), Vector2(5.61, 2.81), _view)
	var shadow: StandardMaterial3D = StandardMaterial3D.new()
	shadow.albedo_texture = VISITOR
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	shadow.alpha_scissor_threshold = 0.5
	var figure: MeshInstance3D = _tools.rect(anchor, Vector3(.25, .09, -.058), Vector2(1.108, 2.43), shadow)
	figure.name = "Wanli"
	var tag: Node3D = _tools.group(anchor, "SpringVisit", Vector3(-.76, .39, -.019))
	_record.append(_tools.label(tag, "春\n祭\n行\n迹", Vector3.ZERO, .133, IVORY))
	_record.append(_tools.label(tag, "万\n历\n十\n一\n年", Vector3(-.193, -.124, 0), .091, IVORY))
	_source = _tools.label(anchor, "《万历起居注》 · 衣着未详", Vector3(-.395, -1.2, -.018), .104, IVORY)
	_inscription.append(_tools.label(anchor, "十\n二\n章\n衮\n服", Vector3(2.33, .19, -.021), .217, IVORY))
	_inscription.append(_tools.label(anchor, "黄\n缂\n丝\n　\n福\n寿\n如\n意", Vector3(1.992, .05, -.021), .108, Color("f6ce86")))

func _make_album(anchor: Node3D) -> void:
	var album: Node3D = _tools.group(anchor, "Xuanzong", Vector3(-1.98, 0, -.038))
	_tools.box(album, Vector3.ZERO, Vector3(1.62, 2.754, .046), _tools.black)
	_tools.moulding(album, Vector3(0, 0, .047), Vector2(1.62, 2.756), .053, .092, _tools.wood)
	_tools.moulding(album, Vector3(0, 0, .095), Vector2(1.549, 2.686), .009, .012, _tools.brass)
	_tools.label(album, "明 宣 宗", Vector3(-.134, 1.133, .077), .148, IVORY)
	_tools.box(album, Vector3(.394, 1.138, .036), Vector3(.293, .154, .019), _tools.cord)
	_tools.label(album, "拟绘", Vector3(.394, 1.138, .05), .097, IVORY)
	for i: int in 2:
		var at: Vector3 = Vector3(-.117, .39 - i * 1.095, .049)
		var card: ShaderMaterial = _plate(ALBUM, i)
		_portraits.append(card)
		var rim: StandardMaterial3D = _tools.finish("ca9a5b", .65, .3)
		_edges.append(rim)
		_tools.moulding(album, at, Vector2(1.019, 1.019), .016, .029, rim)
		_tools.rect(album, at, Vector2(.989, .989), card)
		var sign_at: Vector3 = at + Vector3(.66, .173, 0)
		_tools.box(album, sign_at, Vector3(.196, .669, .014), rim)
		_tools.moulding(album, sign_at + Vector3.BACK * .009, Vector2(.171, .64), .006, .005, _tools.wood)
		_tools.label(album, "坐\n像" if i == 0 else "行\n乐\n图", sign_at + Vector3.BACK * .015, .113, INK)

func _make_silk(anchor: Node3D) -> void:
	_panel = _tools.group(anchor, "SilkPanel", Vector3.ZERO)
	_veil.shader = preload("res://textile/veil.gdshader")
	_veil.render_priority = -5
	_veil.set_shader_parameter(&"robe", GUNFU)
	_tools.rect(_panel, Vector3(.25, 0, .047), Vector2(2.68, 2.68), _veil)
	_tools.moulding(_panel, Vector3(.25, 0, .058), Vector2(2.703, 2.71), .026, .042, _tools.brass)
	_tools.moulding(_panel, Vector3(.25, 0, .061), Vector2(2.61, 2.62), .006, .012, _tools.bright)
	_robe.shader = preload("res://textile/kesi.gdshader")
	_robe.set_shader_parameter(&"silk", GUNFU)
	var cloth: QuadMesh = QuadMesh.new()
	cloth.size = Vector2(2.56, 1.97)
	cloth.subdivide_width = 120
	cloth.subdivide_depth = 88
	var garment: MeshInstance3D = _tools.part(_panel, cloth, Vector3(.25, -.09, .132), _robe)
	garment.name = "Gunfu"
	garment.extra_cull_margin = .06
	_tools.box(_panel, Vector3(.25, -1.182, .071), Vector3(2.27, .187, .036), _tools.black)
	_tools.moulding(_panel, Vector3(.25, -1.182, .09), Vector2(2.28, .194), .009, .01, _tools.brass)
	_tools.label(_panel, "明神宗 · 定陵出土衮服纹样参考", Vector3(.25, -1.182, .101), .116, IVORY)
	_tools.handle(_panel)
