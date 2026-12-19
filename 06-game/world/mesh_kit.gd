extends RefCounted
## Build one indexed surface per material. All points are in the parent node's space.
var verts := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var tex := PackedVector2Array()
var faces := PackedInt32Array()

func point(p: Vector3, n: Vector3, c: Color, uv: Vector2) -> void:
	verts.append(p)
	normals.append(n)
	colors.append(c)
	tex.append(uv)

func indices(i: int, j: int, k: int, l: int) -> void:
	faces.append(i)
	faces.append(k)
	faces.append(j)
	faces.append(i)
	faces.append(l)
	faces.append(k)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, repeat := Vector2.ONE) -> void:
	var n := (b-a).cross(d-a).normalized()
	var i := verts.size()
	point(a, n, tint, Vector2.ZERO)
	point(b, n, tint, Vector2(repeat.x, 0))
	point(c, n, tint, repeat)
	point(d, n, tint, Vector2(0, repeat.y))
	indices(i, i+1, i+2, i+3)

func box(p: Vector3, size: Vector3, tint: Color, basis := Basis.IDENTITY) -> void:
	var u := basis.x * size.x * 0.5
	var v := basis.y * size.y * 0.5
	var w := basis.z * size.z * 0.5
	var xy := Vector2(size.x, size.y)
	var yz := Vector2(size.z, size.y)
	var xz := Vector2(size.x, size.z)
	quad(p-u-v+w,p+u-v+w,p+u+v+w,p-u+v+w,tint,xy)
	quad(p+u-v-w,p-u-v-w,p-u+v-w,p+u+v-w,tint,xy)
	quad(p+u-v+w,p+u-v-w,p+u+v-w,p+u+v+w,tint,yz)
	quad(p-u-v-w,p-u-v+w,p-u+v+w,p-u+v-w,tint,yz)
	quad(p-u+v+w,p+u+v+w,p+u+v-w,p-u+v-w,tint,xz)
	quad(p-u-v-w,p+u-v-w,p+u-v+w,p-u-v+w,tint,xz)

func rod(a: Vector3, b: Vector3, r: float, s: float, tint: Color, sides := 10, caps := true) -> void:
	var y := (b-a).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	var start := verts.size()
	var h := a.distance_to(b)
	for j in range(sides + 1):
		var angle := TAU*j/sides
		var radial := x*cos(angle)+z*sin(angle)
		var normal := (radial*h+y*(r-s)).normalized()
		point(a+radial*r,normal,tint,Vector2(angle*r,0))
		point(b+radial*s,normal,tint,Vector2(angle*r,h))
		if j < sides:
			var i := start+j*2
			indices(i,i+1,i+3,i+2)
			if caps:
				faces.append_array(PackedInt32Array([start,i+2,i,start+1,i+1,i+3]))

func mesh(material: Material = null) -> ArrayMesh:
	var out := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = tex
	arrays[Mesh.ARRAY_INDEX] = faces
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if not material:
		var plain := StandardMaterial3D.new()
		plain.vertex_color_use_as_albedo = true
		plain.vertex_color_is_srgb = true
		plain.roughness = 0.9
		material = plain
	out.surface_set_material(0,material)
	return out

func attach(parent: Node, label: String, material: Material = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh(material)
	parent.add_child(instance)
	return instance

static func solid(parent: Node3D, center: Vector3, size: Vector3, basis := Basis.IDENTITY) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	collider(parent, center, shape, basis)

static func collider(parent: Node3D, center: Vector3, shape: Shape3D, basis := Basis.IDENTITY) -> void:
	var node := CollisionShape3D.new()
	parent.add_child(node)
	node.shape = shape
	node.transform = Transform3D(basis, center)
