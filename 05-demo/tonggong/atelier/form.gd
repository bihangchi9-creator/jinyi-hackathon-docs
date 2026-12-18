extends RefCounted
## A closed contour in XY, swept from -Z to +Z. Keep the seam welded.

var _surface: SurfaceTool = SurfaceTool.new()
var _count: int = 0
var _first: PackedVector3Array
var _last: PackedVector3Array


func _init() -> void:
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func section(loop: PackedVector3Array) -> void:
	var n: int = loop.size()
	if _count == 0:
		_first = loop
	else:
		assert(_last.size() == n)
	for i: int in n:
		_surface.add_vertex(loop[i])
		if _count > 0:
			var a: int = _count + i
			var b: int = _count + (i + 1) % n
			_triangle(a - n, a, b - n)
			_triangle(b - n, a, b)
	_count += n
	_last = loop


func _triangle(a: int, b: int, c: int) -> void:
	_surface.add_index(a)
	_surface.add_index(b)
	_surface.add_index(c)


func _cap(loop: PackedVector3Array, front: bool) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for vertex: Vector3 in loop:
		points.append(Vector2(vertex.x, vertex.y))
		_surface.add_vertex(vertex)
	var tri: PackedInt32Array = Geometry2D.triangulate_polygon(points)
	assert(tri.size() > 0)
	for j: int in range(0, tri.size(), 3):
		var a: int = _count + tri[j]
		var b: int = _count + tri[j + 1]
		var c: int = _count + tri[j + 2]
		_triangle(a, c if front else b, b if front else c)
	_count += loop.size()


func close() -> ArrayMesh:
	_surface.set_smooth_group(1)
	_cap(_first, false)
	_surface.set_smooth_group(2)
	_cap(_last, true)
	_surface.generate_normals()
	return _surface.commit()


static func mount(anchor: Node3D, title: String, geometry: Mesh, finish: Material) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.name = title
	part.mesh = geometry
	part.material_override = finish
	anchor.add_child(part)
	return part


func turned(profile: Array[Vector2]) -> ArrayMesh:
	for point: Vector2 in profile:
		var loop: PackedVector3Array = PackedVector3Array()
		for i: int in 64:
			var theta: float = TAU * i / 64.0
			loop.append(Vector3(cos(theta) * point.y, sin(theta) * point.y, point.x))
		section(loop)
	return close()


## Soft rectangular shoulder. Relative edge location is preserved along the sweep.
static func _rectangle(half: Vector2, radius: float, length_steps: int) -> PackedVector2Array:
	var contour: PackedVector2Array = PackedVector2Array()
	var centers: Array[Vector2] = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	for c: int in 4:
		var center: Vector2 = centers[c] * (half - Vector2.ONE * radius)
		for i: int in 5:
			contour.append(center + Vector2.from_angle((c + i * 0.25) * PI * 0.5) * radius)
		var start: Vector2 = contour[-1]
		var finish: Vector2 = start * (Vector2(-1, 1) if c % 2 == 0 else Vector2(1, -1))
		var steps: int = length_steps if c % 2 == 0 else maxi(1, length_steps >> 3)
		for i: int in range(1, steps):
			contour.append(start.lerp(finish, float(i) / steps))
	return contour


func slab(half: Vector3, bevel: float, weathered: bool) -> ArrayMesh:
	var wear: FastNoiseLite = FastNoiseLite.new()
	wear.frequency = 18.0
	var depth_steps: int = 70 if weathered else 1
	var span: float = half.z - bevel
	for i: int in range(-4, depth_steps + 5):
		var angle: float = (i - clampi(i, 0, depth_steps)) * PI / 8.0
		var inset: float = bevel * (1.0 - cos(angle))
		var z: float = lerpf(-span, span, clampf(float(i) / depth_steps, 0.0, 1.0)) + sin(angle) * bevel
		var size: Vector2 = Vector2(half.x, half.y) - Vector2.ONE * inset
		var outline: PackedVector2Array = _rectangle(size, bevel * 1.2 - inset, 72 if weathered else 1)
		var loop: PackedVector3Array = PackedVector3Array()
		for p: Vector2 in outline:
			var v: Vector3 = Vector3(p.x, p.y, z)
			if weathered:
				v = _weather(v, wear)
			loop.append(v)
		section(loop)
	return close()


static func _weather(v: Vector3, noise: FastNoiseLite) -> Vector3:
	var grain: float = noise.get_noise_3dv(v)
	var wear: float = 0.002 + 0.005 * absf(grain)
	var y: float = smoothstep(-0.075, 0.075, v.y)
	var radius: float = 0.084 + y * 0.051
	var dz: float = v.z - 0.039 - v.y * 0.23
	var cut: float = maxf(0.0, sqrt(maxf(0.0, radius * radius - dz * dz)) - 0.033)
	var edge: float = smoothstep(0.271, 0.55, v.x)
	v.x -= edge * cut
	v.x -= signf(v.x) * smoothstep(0.46, 0.55, absf(v.x)) * (wear + 0.014 * grain)
	var scar: float = smoothstep(0.128, 0.207, absf(v.z)) * (1.0 - smoothstep(0.204, 0.22, absf(v.z)))
	v.z -= signf(v.z) * scar * (wear + grain * 0.009)
	var chipped: float = maxf(smoothstep(0.18, 0.22, absf(v.z)), edge)
	v.y -= signf(v.y) * (0.002 + grain * 0.005 + chipped * (0.003 - 0.009 * grain))
	return v.clamp(Vector3(-0.55, -0.075, -0.22), Vector3(0.55, 0.075, 0.22))


func pantile() -> ArrayMesh:
	# Rebated socket at the rear, rolled bead at the exposed lip.
	var profile: Array[Vector3] = [
		Vector3(-0.445,-0.030,0.006), Vector3(-0.441,-0.026,0.001),
		Vector3(-0.435,-0.025,0), Vector3(-0.357,-0.025,0),
		Vector3(-0.350,-0.023,0), Vector3(-0.344,-0.005,0),
		Vector3(-0.336,-0.002,0), Vector3(-0.326,-0.004,0),
		Vector3(-0.318,-0.005,0), Vector3(0.381,-0.005,0),
		Vector3(0.387,-0.006,0), Vector3(0.392,-0.008,0),
		Vector3(0.398,-0.005,0), Vector3(0.404,-0.001,0),
		Vector3(0.410,0.000,0), Vector3(0.429,0.000,0),
		Vector3(0.439,-0.002,0.001), Vector3(0.445,-0.008,0.007)
	]
	for s: Vector3 in profile:
		var loop: PackedVector3Array = PackedVector3Array()
		var outer: float = 0.38 + s.y
		var inner: float = 0.33 + s.z
		for side: int in [1, -1]:
			var r: float = outer if side == 1 else inner
			for j: int in range(-34, 35):
				var angle: float = 0.950 * absf(j / 32.0)
				var radius: float = r
				if absi(j) > 32:
					var corner: float = asin(0.31 / 0.378) if side == 1 else acos(0.19 / 0.332)
					angle = corner if absi(j) == 33 else 0.9690
					radius -= side * (0.002 if absi(j) == 33 else 0.006)
				angle *= -side * signi(j)
				loop.append(Vector3(radius * sin(angle), radius * cos(angle) - 0.285, s.x))
		section(loop)
	return close()
