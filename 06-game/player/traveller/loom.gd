extends RefCounted
## One skinned, indexed surface. UV is measured in metres except on the
## bamboo canopy, where it follows the radial weave. Color alpha selects finish.
const CLOTH := 0.10
const LEATHER := 0.30
const STRAW := 0.50
const METAL := 0.70
const SKIN := 0.90
var points := PackedVector3Array()
var normals := PackedVector3Array()
var tints := PackedColorArray()
var uv := PackedVector2Array()
var print_uv := PackedVector2Array()
var bones := PackedInt32Array()
var weights := PackedFloat32Array()
var faces := PackedInt32Array()

func stitch(p: Vector3, dye: Color, finish: float, coordinates: Vector2,
		bone: int, joint := 0, blend := 0.0, ink := Vector2.ZERO) -> void:
	points.append(p)
	normals.append(Vector3.ZERO)
	tints.append(Color(dye, finish))
	uv.append(coordinates)
	print_uv.append(ink/768.0)
	bones.append_array(PackedInt32Array([bone, joint, 0, 0]))
	weights.append_array(PackedFloat32Array([1.0 - blend, blend, 0.0, 0.0]))

func _triangle(i: int, j: int, k: int) -> void:
	var direction := (points[k]-points[i]).cross(points[j]-points[i]).normalized()
	normals[i] += direction
	normals[j] += direction
	normals[k] += direction
	faces.append(i)
	faces.append(j)
	faces.append(k)

func seams(first: int, width: int, rows: int, closed := true, reverse := false) -> void:
	for j in rows-1:
		for i in width-1:
			var v := first + i + j * width
			var a := v + (width if reverse else 1)
			var b := v + (1 if reverse else width)
			_triangle(v, a, b)
			_triangle(b, a, v+width+1)
	if closed:
		for j in rows:
			var v := first + j*width
			normals[v] += normals[v+width-1]
			normals[v+width-1] = normals[v]

## Profile records are height, two radii, optional depth offset and joint weight.
func loft(bone: int, center: Vector3, rings: Array, dye: Color, finish := CLOTH,
		sides := 24, crinkle := 0.0, joint := 0) -> void:
	var start := points.size()
	for row in rings:
		var h: float = row[0]
		var rx: float = row[1]
		var rz: float = row[2]
		var off: float = row[3] if row.size()>3 else 0.0
		var blend: float = row[4] if row.size()>4 else 0.0
		for i in sides+1:
			var t := float(i)/sides
			var angle := t*TAU
			var fold := 0.74*sin(angle*7+h*6)+0.35*cos(angle*11-h*9)+0.23*sin(4*angle+h*32)
			var r := 1.0 + crinkle * fold
			var edge := sin(3*angle+h*7)*crinkle*minf(rx,rz)
			var p := Vector3(rx*cos(angle)*r, h+edge, rz*sin(angle)*r+off)
			stitch(center+p, dye.darkened(maxf(0.0,-crinkle*fold*1.85)), finish,
				Vector2(t*TAU*rx,h), bone, joint, blend)
	seams(start,sides+1,rings.size())

func bead(bone: int, p: Vector3, radii: Vector3, dye: Color,
		finish := METAL, sides := 12) -> void:
	var rings := []
	for j in 9:
		var a := (j/8.0-0.5)*PI
		rings.append([radii.y*sin(a), radii.x*cos(a), radii.z*cos(a)])
	loft(bone, p, rings, dye, finish, sides)

func cord(bone: int, path: Array, radius: float, dye: Color,
		finish := CLOTH, sides := 6) -> void:
	var start := points.size()
	var cross_axis := Vector3.ZERO
	var length := 0.0
	for j in path.size():
		var center: Vector3 = path[j]
		var before: Vector3 = path[maxi(j-1,0)]
		var after: Vector3 = path[mini(j+1,path.size()-1)]
		var direction := (after-before).normalized()
		if j == 0:
			cross_axis = Vector3.UP if absf(direction.y) < 0.9 else Vector3.RIGHT
		length += center.distance_to(before)
		cross_axis = cross_axis.slide(direction).normalized()
		var along := cross_axis.cross(direction)
		for i in sides+1:
			var t := TAU*i/sides
			var p := center + (cross_axis*cos(t) + along*sin(t))*radius
			stitch(p, dye, finish, Vector2(t*radius,length), bone)
	seams(start,sides+1,path.size())

func finish_mesh() -> ArrayMesh:
	for i in normals.size():
		normals[i] = normals[i].normalized() if normals[i] != Vector3.ZERO else Vector3.UP
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = print_uv
	arrays[Mesh.ARRAY_COLOR] = tints
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = faces
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var silk := ShaderMaterial.new()
	silk.shader = preload("res://player/traveller/textile.gdshader")
	silk.set_shader_parameter("brocade",preload("res://player/traveller/brocade.gd").threadwork())
	mesh.surface_set_material(0,silk)
	return mesh
