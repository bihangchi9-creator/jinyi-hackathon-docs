extends RefCounted

const KAI: Font = preload("res://art/LXGWWenKai-Regular.ttf")

var wood: ShaderMaterial = ShaderMaterial.new()
var brass: ShaderMaterial = fitting("b88747", 0.0, 0.0)
var bright: ShaderMaterial = fitting("fbd58d", 0.0, 0.72)
var black: StandardMaterial3D = finish("102123", 0.23, 0.41)
var jade: ShaderMaterial = fitting("378377", 1.0, 0.18)
var cord: StandardMaterial3D = finish("9c2c1b", 0.04, 0.65)

func _init() -> void:
	wood.shader = preload("res://textile/lacquer.gdshader")

func fitting(tint: String, stone: float, polish: float) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://textile/fittings.gdshader")
	m.set_shader_parameter(&"tint", Color(tint))
	m.set_shader_parameter(&"jade", stone)
	m.set_shader_parameter(&"polish", polish)
	return m

func finish(tint: String, metal: float, radiance: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.roughness = 0.34
	m.metallic = metal
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = radiance
	return m

func group(parent: Node3D, title: String, at: Vector3) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = title
	node.position = at
	parent.add_child(node)
	return node

func part(parent: Node3D, shape: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	return mesh

func box(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var shape: BoxMesh = BoxMesh.new()
	shape.size = size
	return part(parent, shape, at, mat)

func rect(parent: Node3D, at: Vector3, size: Vector2, mat: Material) -> MeshInstance3D:
	var shape: QuadMesh = QuadMesh.new()
	shape.size = size
	return part(parent, shape, at, mat)

func rod(parent: Node3D, at: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var shape: CylinderMesh = CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 24
	return part(parent, shape, at, mat)

func label(parent: Node3D, title: String, at: Vector3, height: float, ink: Color) -> Label3D:
	var text: Label3D = Label3D.new()
	text.font = KAI
	text.font_size = 72
	text.outline_size = 0
	text.pixel_size = height / text.font_size
	text.modulate = ink
	text.text = title
	text.position = at
	text.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(text)
	return text

func moulding(parent: Node3D, at: Vector3, size: Vector2, w: float, d: float, mat: Material) -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = side * (size.x - w) * 0.5
		var y: float = side * (size.y - w) * 0.5
		box(parent, at + Vector3(x, 0, 0), Vector3(size.y - w * 2, w, d), mat).rotation.z = PI / 2
		box(parent, at + Vector3(0, y, 0), Vector3(size.x, w, d), mat)

func frame(parent: Node3D) -> void:
	var frame_root: Node3D = group(parent, "Rosewood", Vector3.ZERO)
	moulding(frame_root, Vector3(0, 0, -0.059), Vector2(5.8, 3.0), 0.115, 0.16, wood)
	moulding(frame_root, Vector3(0, 0, 0.022), Vector2(5.757, 2.957), 0.009, 0.008, brass)
	moulding(frame_root, Vector3(0, 0, 0.024), Vector2(5.634, 2.834), 0.012, 0.013, bright)
	moulding(frame_root, Vector3(0, 0, -0.015), Vector2(5.56, 2.76), 0.024, 0.075, black)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var joint: Node3D = group(frame_root, "Corner%d%d" % [sx, sy], Vector3(2.839 * sx, 1.439 * sy, 0.036))
			box(joint, Vector3(-0.097 * sx, 0, 0), Vector3(0.29, 0.062, 0.014), brass)
			box(joint, Vector3(0, -0.135 * sy, 0), Vector3(0.067, 0.208, 0.014), brass)
			rod(joint, Vector3.ZERO, 0.023, 0.026, black).rotation.x = PI / 2
			rod(joint, Vector3(0, 0, 0.01), 0.014, 0.026, bright).rotation.x = PI / 2
			var pin: Vector3 = Vector3(-0.19 * sx, -0.19 * sy, -0.006)
			moulding(joint, pin, Vector2(0.18, 0.18), 0.012, 0.01, brass)
			box(joint, pin, Vector3(0.14, 0.14, 0.012), black).rotation.z = PI / 4
			box(joint, pin + Vector3.BACK * 0.01, Vector3(0.087, 0.087, 0.013), brass).rotation.z = PI / 4

func handle(panel: Node3D) -> void:
	var grip: Node3D = group(panel, "Pull", Vector3(1.60, 0, 0.125))
	rod(grip, Vector3.ZERO, 0.037, 2.70, wood)
	rod(grip, Vector3(0, 0, 0.037), 0.006, 2.62, brass)
	rod(grip, Vector3.ZERO, 0.050, 0.67, jade)
	for s: float in [-1.0, 1.0]:
		rod(grip, Vector3(0, 1.302 * s, 0), 0.055, 0.096, brass)
		rod(grip, Vector3(0, 0.356 * s, 0), 0.058, 0.082, brass)
		for y: float in [0.286, 0.401, 1.23, 1.336]:
			rod(grip, Vector3(0, s * y, 0), 0.056, 0.012, bright)
	# Silk cord and pierced jade counterweight hang off the thumb grip.
	var loop: TorusMesh = TorusMesh.new()
	loop.inner_radius = 0.050
	loop.outer_radius = 0.083
	part(grip, loop, Vector3(0, -0.60, 0.085), jade).rotation.x = PI / 2
	rod(grip, Vector3(0, -0.47, 0.085), 0.011, 0.181, cord)
	rod(grip, Vector3(0, -0.703, 0.085), 0.018, 0.076, bright)
	var tassel: CylinderMesh = CylinderMesh.new()
	tassel.top_radius = 0.019
	tassel.bottom_radius = 0.044
	tassel.height = 0.247
	part(grip, tassel, Vector3(0, -0.86, 0.085), cord)
