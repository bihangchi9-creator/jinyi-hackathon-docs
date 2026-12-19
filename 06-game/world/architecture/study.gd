extends "res://world/mesh_kit.gd"
## Metric placeholders for fittings, cloth and articulated silhouettes.
## Keep pivots on nodes so the final GLBs can replace individual parts.

static func pivot(parent: Node, label: String, p := Vector3.ZERO) -> Node3D:
	var part := Node3D.new()
	part.name = label
	parent.add_child(part)
	part.position = p
	return part

static func hitbox(parent: Node3D, label: String, p: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.collision_layer = 4
	body.collision_mask = 0
	parent.add_child(body)
	body.position = p
	solid(body,Vector3.ZERO,size)
	return body

static func shadow(parent: Node3D, p: Vector3, size: Vector2) -> Node3D:
	var shadow_mesh := PlaneMesh.new()
	shadow_mesh.size = size
	var tint := ShaderMaterial.new()
	tint.shader = preload("res://world/architecture/contact.gdshader")
	shadow_mesh.material = tint
	var contact := MeshInstance3D.new()
	contact.name = "FootShadow"
	contact.mesh = shadow_mesh
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(contact)
	contact.position = p
	return contact

static func finish(light := 0., metal := 0.) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/architecture/fibre.gdshader")
	mat.set_shader_parameter("glow",light)
	mat.set_shader_parameter("metal",metal)
	return mat

static func stretch(part: Node3D, a: Vector3, b: Vector3, radius := 1.) -> void:
	var v := b-a
	if v.length_squared()<.0000001:
		part.visible = false
		return
	part.visible = true
	part.transform = Transform3D(Basis(Quaternion(Vector3.UP,v.normalized()))*Basis.from_scale(Vector3(radius,v.length(),radius)),a)

func cord(points: PackedVector3Array, radius: float, tint: Color, sides := 7) -> void:
	for i in range(1,points.size()):
		if points[i-1].distance_squared_to(points[i])>.00000001:
			rod(points[i-1],points[i],radius,radius,tint,sides,false)

func ring(p: Vector3, radius: float, tube: float, tint: Color, orient := Basis.IDENTITY, steps := 28, start := 0., span := TAU) -> void:
	var curve := PackedVector3Array()
	for i in steps+1:
		var a := start+span*i/steps
		curve.append(p + orient*Vector3(cos(a),sin(a),0)*radius)
	cord(curve,tube,tint,9)

# Smooth elliptical profile along local +Y. Each row is (half-width, height, half-depth).
func loft(rows: Array, p: Vector3, tint: Color, axes := Basis.IDENTITY, folds := 0., sides := 24) -> void:
	for i in rows.size():
		var row: Vector3 = rows[i]
		var tangent: Vector3 = rows[mini(i+1,rows.size()-1)]-rows[maxi(0,i-1)]
		var base := verts.size()
		for j in sides+1:
			var a := TAU*j/sides
			var ripple := sin(a*8.+row.y*4.)+.5*sin(a*5.-row.y*2.)
			var r := 1.+folds*ripple
			var x := cos(a)
			var z := sin(a)
			var local := Vector3(x*r*row.x,row.y,z*r*row.z)
			var n := Vector3(tangent.y*x*row.z,-(x*x*row.z*tangent.x+z*z*row.x*tangent.z),tangent.y*z*row.x)
			var c := tint*(1.+ripple*folds*1.2)
			c.a = tint.a
			point(p+axes*local,axes*n.normalized(),c,Vector2(a*row.x,row.y))
			if i>0 and j<sides:
				var k := base+j
				indices(k-sides-1,k,k+1,k-sides)

func oval(p: Vector3, radii: Vector3, tint: Color, axes := Basis.IDENTITY, sides := 16) -> void:
	var rows := []
	for i in 11:
		var a := (i*.1-.5)*3.137
		rows.append(Vector3(cos(a),sin(a),cos(a))*radii)
	loft(rows,p,tint,axes,0.,sides)
