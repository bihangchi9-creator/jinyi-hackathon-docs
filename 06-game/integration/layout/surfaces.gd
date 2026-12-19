extends RefCounted
## Read-only drafting layers, extracted from a running World instance.
## Keep simple datameshes so the guide can be opened without loading the valley.
const Kit = preload("res://world/mesh_kit.gd")
const Land = preload("res://world/terrain/land.gd")
const INK = preload("res://integration/layout/relief.gdshader")

const TINT := {
	"Causeway":Color("d5cab1"), "Gate":Color("bd6750"), "WestGate":Color("bd6750"),
	"Court":Color("bd6450"), "Gallery":Color("904735"), "Hall":Color("ad4335"),
	"Pavilion":Color("b47c38"), "Ledge":Color("ba8b57"), "Crossing":Color("b96934"),
	"Threshold":Color("d6c8aa"), "Cascade":Color("666963"), "Outcrops":Color("69716a"),
	"Grove":Color("2d594b"), "Treads":Color("ede2c4"), "Footbeds":Color("e0d3b8"),
	"SprayScreen":Color("97deed")
}
var solids := {}
var shape_count := 0
var steep_count := 0
var errors: Array[String] = []

func add_mesh(root: Node3D, label: String, mesh: ArrayMesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	node.owner = root
	return node

func terrain(root: Node3D, earth: MeshInstance3D, max_angle: float) -> void:
	var arrays := earth.mesh.surface_get_arrays(0)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var relief := ShaderMaterial.new()
	relief.shader = INK
	mesh.surface_set_material(0,relief)
	add_mesh(root,"Terrain",mesh)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var steep := PackedVector3Array()
	var limit := cos(max_angle)
	for i in range(0,faces.size(),3):
		var a := points[faces[i]]
		var b := points[faces[i+1]]
		var c := points[faces[i+2]]
		if absf((b-a).cross(c-a).normalized().y) < limit:
			steep.append(a)
			steep.append(b)
			steep.append(c)
	steep_count = steep.size()/3
	if not steep.is_empty():
		var inset := _flat(steep,PackedInt32Array(),Color("db6541"))
		var overlay := add_mesh(root,"SteepFaces",inset)
		overlay.position.y = .035
		overlay.visible = false

func _flat(points: PackedVector3Array, indices: PackedInt32Array, tint: Color) -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = tint
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	if not indices.is_empty():
		arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,mat)
	return mesh

func water(root: Node3D, pool: MeshInstance3D) -> void:
	var arrays := pool.mesh.surface_get_arrays(0)
	var surface := _flat(arrays[Mesh.ARRAY_VERTEX],arrays[Mesh.ARRAY_INDEX],Color("5da8b0"))
	add_mesh(root,pool.name,surface).transform = pool.global_transform

func _triangles(solid: Kit, points: PackedVector3Array, tint: Color) -> void:
	for i in range(0,points.size(),3):
		var n := (points[i+2]-points[i]).cross(points[i+1]-points[i]).normalized()
		for j in 3:
			solid.faces.append(solid.verts.size())
			solid.point(points[i+j],n,tint,Vector2.ZERO)

func obstacle(collider: CollisionShape3D) -> void:
	var body := collider.get_parent() as StaticBody3D
	if collider.disabled or not body:
		return
	var label := String(body.name)
	var shape := collider.shape
	if label == "Valley":
		# The large terrain collision is exactly the Earth mesh already copied.
		if shape is ConcavePolygonShape3D and shape.get_faces().size() == 6*(Land.WIDTH-1)*(Land.WIDTH-1):
			return
		label = "Causeway"
	if not solids.has(label):
		solids[label] = Kit.new()
	var solid: Kit = solids[label]
	var t := collider.global_transform
	var color: Color = TINT.get(label,Color("decdae"))
	if shape is BoxShape3D:
		if label == "Court" and t.origin.y < 5.7:
			color = Color("d7c8aa")
		solid.box(t.origin,shape.size,color,t.basis)
	elif shape is CylinderShape3D:
		var offset: Vector3 = t.basis.y*shape.height*.5
		solid.rod(t.origin-offset,t.origin+offset,shape.radius,shape.radius,color,16)
	elif shape is ConcavePolygonShape3D:
		_triangles(solid,t*shape.get_faces(),color)
	elif shape is ConvexPolygonShape3D:
		var hull := shape.get_debug_mesh()
		var points := hull.get_faces()
		if points.is_empty():
			errors.append("Empty collision hull "+label)
			return
		_triangles(solid,t*points,color)
	else:
		errors.append("Unmapped shape "+shape.get_class()+" at "+label)
		return
	shape_count += 1

func flush(root: Node3D) -> void:
	for label in solids:
		var part: Kit = solids[label]
		if part.faces.is_empty():
			continue
		# Give all proxies the same sidelight, independent of editor preview lights.
		var sun := Vector3(-.58,.8,.4).normalized()
		for i in part.colors.size():
			part.colors[i] = part.colors[i].darkened(.36-.36*maxf(0.,part.normals[i].dot(sun)))
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var node := add_mesh(root,label,part.mesh(mat))
		node.visible = label != "SprayScreen"
