extends RefCounted
## Each material gets a single indexed surface, including all the wire and inlay.

class Strip:
	var points: PackedVector3Array = PackedVector3Array()
	var triangles: PackedInt32Array = PackedInt32Array()

	func row(vertices: PackedVector3Array, start: bool) -> void:
		var at: int = points.size()
		var n: int = vertices.size()
		points.append_array(vertices)
		if start:
			return
		for i: int in n:
			var a: int = at + i
			var b: int = at + (i + 1) % n
			triangles.append_array([a - n, b - n, a, a, b - n, b])

	func mesh() -> ArrayMesh:
		var surface: SurfaceTool = SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for point: Vector3 in points:
			surface.add_vertex(point)
		for index: int in triangles:
			surface.add_index(index)
		surface.generate_normals()
		return surface.commit()

var surfaces: Dictionary[Material, Strip] = {}
var bronze: ShaderMaterial = finish("ad6934", 1)
var gold: ShaderMaterial = finish("e2b666", 1)
var dark: ShaderMaterial = finish("55321e", 1)
var wood: ShaderMaterial = finish("662d21", 2)
var jade: ShaderMaterial = finish("469788", 3)
var silk: ShaderMaterial = finish("913624", 4)

func finish(color: String, type: int) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = preload("res://instruments/surface.gdshader")
	mat.set_shader_parameter(&"hue", Color(color))
	mat.set_shader_parameter(&"kind", type)
	return mat

func batch(mat: Material) -> Strip:
	if not surfaces.has(mat):
		surfaces[mat] = Strip.new()
	return surfaces[mat]

func mount(parent: Node3D, shadows: bool) -> void:
	for material: Material in surfaces:
		var model: MeshInstance3D = MeshInstance3D.new()
		model.mesh = surfaces[material].mesh()
		model.material_override = material
		if not shadows:
			model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(model)

func band(mat: Material, path: PackedVector3Array, radius: float, sides: int = 7, end: float = -1.) -> void:
	var shape: Strip = batch(mat)
	var q: int = path.size() - 1
	var axis: Vector3 = (path[1] - path[0]).normalized()
	var u: Vector3 = Vector3.UP if absf(axis.y) < .90 else Vector3.RIGHT
	var loop: bool = path[0].is_equal_approx(path[q])
	for i: int in path.size():
		var before: Vector3 = path[i - 1] if i > 0 else (path[q - 1] if loop else path[0])
		var after: Vector3 = path[i + 1] if i < q else (path[1] if loop else path[q])
		axis = (after - before).normalized()
		u = u.slide(axis).normalized()
		var v: Vector3 = u.cross(axis)
		var r: float = radius if end < 0. else lerpf(radius, end, float(i) / q)
		var row: PackedVector3Array = []
		for j: int in sides:
			var t: float = TAU * j / sides
			row.append(path[i] + r * (u * cos(t) + v * sin(t)))
		shape.row(row, i == 0)

func oval(mat: Material, at: Vector3, r: Vector3, sides: int = 16) -> void:
	var shape: Strip = batch(mat)
	for i: int in 11:
		var phi: float = (i * .1 - .5) * PI
		var row: PackedVector3Array = []
		for j: int in sides:
			var t: float = TAU * j / sides
			row.append(at + r * Vector3(cos(t) * cos(phi), sin(phi), sin(t) * cos(phi)))
		shape.row(row, i == 0)

## Vector2 pairs give (radius, height) from foot to crown.
func lathe(mat: Material, profile: Array[Vector2], sides: int = 32, along_x: bool = false, offset: float = 0.) -> void:
	var shape: Strip = batch(mat)
	for i: int in profile.size():
		var row: PackedVector3Array = []
		var p: Vector2 = profile[i]
		for j: int in sides:
			var t: float = TAU * j / sides + offset
			var v: Vector3 = Vector3(p.x * cos(t), p.y, p.x * sin(t))
			row.append(Vector3(v.y, -v.x, v.z) if along_x else v)
		shape.row(row, i == 0)

func outline(at: Vector3, w: float, d: float, radius: float) -> PackedVector3Array:
	var row: PackedVector3Array = []
	for c: int in 4:
		var corner: Vector3 = Vector3(1 if c == 0 or c == 3 else -1, 0, 1 if c <= 1 else -1)
		var center: Vector3 = at + corner * Vector3(w * .5 - radius, 0, d * .5 - radius)
		for j: int in 6:
			var t: float = (c + j * .2) * PI * .5
			row.append(center + radius * Vector3(cos(t), 0, sin(t)))
	return row

func trim(mat: Material, at: Vector3, w: float, d: float, roundness: float, r: float) -> void:
	var path: PackedVector3Array = outline(at, w, d, roundness)
	path.append(path[0])
	band(mat, path, r)

func slab(mat: Material, at: Vector3, size: Vector3, corner: float, bevel: float) -> void:
	var half: float = size.y * .5
	var b: float = minf(bevel, half * .92)
	var shape: Strip = batch(mat)
	for side: float in [-1.0, 1.0]:
		var y: Vector3 = at + Vector3.UP * side * half
		for j: int in 6:
			var step: int = j if side < 0 else 5 - j
			var angle: float = clampf(step * .5 - 1.0, 0., 1.) * PI * .5
			var inset: float = b * (1.0 - sin(angle)) + maxf(2 - step, 0) * .0005
			var pos: Vector3 = y - Vector3.UP * side * b * (1.0 - cos(angle))
			if step == 5:
				pos = at + Vector3.UP * side * (half - b) * .96
			var row: PackedVector3Array = outline(pos, size.x - inset * 2., size.z - inset * 2., maxf(.0001, corner - inset))
			if step == 0:
				for k: int in row.size():
					row[k] = pos.lerp(row[k], .00001)
			shape.row(row, side < 0 and j == 0)
