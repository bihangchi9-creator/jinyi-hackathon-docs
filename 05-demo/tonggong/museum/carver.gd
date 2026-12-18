extends RefCounted
## Batch relief, masonry and joinery. UV2.x identifies the surface finish.
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const METAL := 1.0
const PANE := 2.0
const TILE := 3.0
const FRIEZE := 4.0
const GREEN := 5.0
const INK := Color("30201d")
const LACQUER := Color("952f1c")
const RED := Color("98321f")
const JADE := Color("136059")
const BLUE := Color("134154")
const GOLD := Color("edb451")
const YELLOW := Color("d99432")
const STONE := Color("999384")
const PALE := Color("beb5a1")
const DARK := Color("706d62")
var verts := PackedVector3Array()
var norms := PackedVector3Array()
var tints := PackedColorArray()
var coords := PackedVector2Array()
var kinds := PackedVector2Array()
var indices := PackedInt32Array()
var rng := RandomNumberGenerator.new()
var finish: float = 0.0

func _init() -> void:
	rng.seed = 609123

func build() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = tints
	arrays[Mesh.ARRAY_TEX_UV] = coords
	arrays[Mesh.ARRAY_TEX_UV2] = kinds
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func point(p: Vector3, n: Vector3, color: Color, st: Vector2) -> void:
	verts.append(p)
	norms.append(n)
	tints.append(color)
	coords.append(st)
	kinds.append(Vector2(finish, 0))

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, out: Vector3,
	uv_a: Vector2 = Vector2.ZERO, uv_b: Vector2 = Vector2.RIGHT,
	uv_c: Vector2 = Vector2.ONE, uv_d: Vector2 = Vector2.DOWN) -> void:
	var i: int = verts.size()
	var n: Vector3 = (d - b).cross(a - c).normalized()
	var reverse: bool = n.dot(out) < 0.0
	if reverse:
		n = -n
	point(a, n, color, uv_a)
	point(b, n, color, uv_b)
	point(c, n, color, uv_c)
	point(d, n, color, uv_d)
	connect_quad(i, i + 1, i + 2, i + 3, reverse)

func connect_quad(a: int, b: int, c: int, d: int, reverse: bool) -> void:
	indices.append(a)
	indices.append(b if reverse else d)
	indices.append(c)
	indices.append(a)
	indices.append(c)
	indices.append(d if reverse else b)

func block(p: Vector3, size: Vector3, color: Color, basis: Basis = Basis.IDENTITY) -> void:
	for axis: int in 3:
		var j: int = (axis + 1) % 3
		var k: int = (axis + 2) % 3
		var v: Vector3 = basis[axis] * size[axis] * 0.5
		var a: Vector3 = basis[j] * size[j] * 0.5
		var b: Vector3 = basis[k] * size[k] * 0.5
		quad(p+v-a-b, p+v+a-b, p+v+a+b, p+v-a+b, color, v)
		quad(p-v-a-b, p-v+a-b, p-v+a+b, p-v-a+b, color, -v)

func beam(a: Vector3, b: Vector3, width: float, height: float, color: Color) -> void:
	var v: Vector3 = (b-a).normalized()
	var normal: Vector3 = Z if absf(v.z) < 0.98 else X
	var w: Vector3 = v.cross(normal).normalized()
	block((a+b)*0.5, Vector3(width, height, a.distance_to(b)), color, Basis(w.cross(v), w, v))

func tube(a: Vector3, b: Vector3, r: float, s: float, color: Color, sides: int = 8,
	closed: bool = false) -> void:
	var axis: Vector3 = (b-a).normalized()
	var u: Vector3 = axis.cross(Z if absf(axis.z) < 0.95 else X).normalized()
	var v: Vector3 = axis.cross(u)
	var slope: Vector3 = axis * (r-s) / a.distance_to(b)
	var base: int = verts.size()
	for j: int in sides:
		var angle: float = TAU * j / sides
		var radial: Vector3 = u*cos(angle) + v*sin(angle)
		var n: Vector3 = (radial+slope).normalized()
		point(a + radial*r, n, color, Vector2.ZERO)
		point(b + radial*s, n, color, Vector2.ONE)
		var i: int = base + j*2
		var k: int = base + ((j+1)%sides)*2
		connect_quad(i, k, k+1, i+1, false)
		if closed and j > 1:
			indices.append_array(PackedInt32Array([base+1,i+1,i-1]))
			if axis.y<.999:
				indices.append_array(PackedInt32Array([base,i-2,i]))

func drum(p: Vector3, y: float, height: float, r: float, s: float, color: Color,
	sides: int = 16) -> void:
	tube(p + UP*y, p + UP*(y+height), r, s, color, sides, true)

func bead(p: Vector3, r: float, color: Color, sides: int = 8) -> void:
	drum(p, -r*0.94, r*0.91, r*0.32, r, color, sides)
	drum(p, -r*0.03, r*0.96, r, r*0.32, color, sides)

func chain(path: PackedVector3Array, radius: float, tip: float, color: Color, sides: int = 6) -> void:
	var steps: float = path.size()-1
	for i: int in path.size()-1:
		tube(path[i], path[i+1], lerpf(radius, tip, i/steps), lerpf(radius, tip, (i+1)/steps), color, sides)
