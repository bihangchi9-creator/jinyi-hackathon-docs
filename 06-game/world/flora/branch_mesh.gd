extends RefCounted
## Several levels of detail index the same vertices. Branch junctions, projected
## shadows, and gust offsets remain in the same place when the LOD changes.
var _xyz := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _tints := PackedColorArray()
var _tangents := PackedFloat32Array()
var _full := PackedInt32Array()
var _medium := PackedInt32Array()
var _low := PackedInt32Array()
var _distant := PackedInt32Array()

func add_surface(target: ArrayMesh, material: Material) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _xyz
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_COLOR] = _tints
	if not _tangents.is_empty():
		arrays[Mesh.ARRAY_TANGENT] = _tangents
	arrays[Mesh.ARRAY_INDEX] = _full
	var lod := {0.015: _medium, 0.038: _low, 0.079: _distant}
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lod)
	target.surface_set_material(target.get_surface_count() - 1, material)

func _connect(out: PackedInt32Array, first: int, rings: int, sides: int, stride: int, skip: int) -> void:
	for j in range(0, rings - 1, skip):
		var a := first + j * (sides + 1)
		var b := first + mini(j + skip, rings - 1) * (sides + 1)
		for i in range(0, sides, stride):
			out.append(a + i)
			out.append(b + i + stride)
			out.append(b + i)
			out.append(a + i)
			out.append(a + i + stride)
			out.append(b + i + stride)

func wood(path: PackedVector3Array, radii: PackedFloat32Array, sides: int, twist: float, age: float, phase: float, kind: int) -> void:
	var smooth := kind < 2
	if smooth:
		var detailed := PackedVector3Array()
		var profile := PackedFloat32Array()
		for step in range(path.size()-1):
			var p := path[step]
			var q := path[step+1]
			var prev := path[maxi(0, step-1)]
			var next := path[mini(path.size()-1, step+2)]
			detailed.append(p)
			detailed.append(p.cubic_interpolate(q,prev,next,.5))
			profile.append(radii[step])
			profile.append((radii[step]+radii[step+1])*.49)
		detailed.append(path[-1])
		profile.append(radii[-1])
		path = detailed
		radii = profile
	var first := _xyz.size()
	var u_repeat := maxf(1., round(TAU * radii[0] * .62))
	var prev := Vector3.RIGHT
	var span := 0.0
	var count := path.size()
	for j in count:
		var back := maxi(0, j - 1)
		var next := mini(count - 1, j + 1)
		var along := path[next] - path[back]
		var axis := along.normalized()
		var ex := prev.slide(axis)
		if ex.length_squared() < 0.02:
			ex = Vector3.FORWARD.slide(axis)
		ex = ex.normalized()
		var ez := ex.cross(axis).normalized()
		prev = ex
		span += path[j].distance_to(path[back])
		var slope := (radii[back] - radii[next]) / maxf(.001, along.length())
		var angle := phase + twist * span
		var radial_width := radii[j]
		var ridges := age * (1.-.73*smoothstep(4.6,9.2,path[j].y))
		var ring_tint := lerpf(.56, 1., smoothstep(-.08, .38, path[j].y))
		for k in sides + 1:
			var u := float(k) / sides
			var a := u * TAU
			var t := a + angle
			var r := ex * cos(t) + ez * sin(t)
			var tangent := ez * cos(t) - ex * sin(t)
			# Layer broad ribs and narrow sinuous folds, following the grain.
			var groin := 5.0*a + phase + sin(span*1.4) * .37
			var channel := 9.0*a - phase + sin(span*.9) * .48
			var ripple := ridges * (.11 * sin(groin) + .054 * sin(channel))
			var gradient := ridges * (.55 * cos(groin) + .486 * cos(channel))
			var shade := clampf((.86 + ripple * 1.8) * ring_tint, .25, 1.)
			_xyz.append(path[j] + r * radial_width * (1.0 + ripple))
			_normals.append((r - tangent * gradient + axis * slope).normalized())
			_uv.append(Vector2(u * u_repeat, phase - span * .54))
			_tints.append(Color(shade, shade, shade, 1.0))
			var tex_u := (tangent + r * gradient).normalized()
			_tangents.append(tex_u.x)
			_tangents.append(tex_u.y)
			_tangents.append(tex_u.z)
			_tangents.append(1.0)
	_connect(_full, first, count, sides, 1, 1)
	_connect(_medium, first, count, sides, 2 if sides >= 8 else 1, 2)
	if kind <= 1:
		_connect(_low, first, count, sides, 4 if sides >= 16 else 2, 4)
		_connect(_distant, first, count, sides, 8 if sides >= 32 else 2, 6)

func spray(origin: Vector3, span: Vector3, width_axis: Vector3, bend: Vector3, tint: Color, atlas_cell: int, rank: int) -> void:
	var first := _xyz.size()
	var cell := Vector2(atlas_cell % 2, int(atlas_cell / 2))
	var center := span.normalized() * .52 + Vector3.UP * .64
	var width := width_axis.normalized()
	for row in 3:
		var v := float(row) * .5
		for col in 3:
			var u := float(col) * .5
			var dx := u - .5
			var normal := (center + width * (dx * 1.37) + Vector3.UP * (v - .5)).normalized()
			var fold := bend * (sin(v*PI) - absf(dx)*.90)
			_xyz.append(origin + span*v + width_axis*dx + fold)
			_normals.append(normal)
			_uv.append((cell + Vector2(u, 1.0-v)*.998 + Vector2.ONE * .001)*.5)
			var lit := tint * (.61 + v*.39)
			lit.a = v
			_tints.append(lit)
	_connect(_full, first, 3, 2, 1, 1)
	_connect(_medium, first, 3, 2, 2, 1)
	_connect(_low, first, 3, 2, 2, 2)
	if rank == 0:
		_connect(_distant, first, 3, 2, 2, 2)
