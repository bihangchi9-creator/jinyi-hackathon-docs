extends StaticBody3D
## All trees share a small library of branch meshes. Individual instances let
## Forward+ cull and select LOD per tree while batching identical forms.
const Land = preload("res://world/terrain/land.gd")
const Form = preload("res://world/flora/tree_form.gd")
const TRUNK = preload("res://world/flora/trunk.gdshader")
const SPRAYS = preload("res://world/flora/sprays.gdshader")
const SPACING := 5.6
const AVENUE := [
	Vector4(-5.7,57.5,7,1.17), Vector4(6.0,55.3,8,1.05),
	Vector4(8.3,40.2,3,1.10), Vector4(-7.2,39.9,1,.99),
	Vector4(-8.6,27.3,4,.97), Vector4(8.2,33.6,0,1.01),
	Vector4(9.4,17.0,1,.96), Vector4(-10.3,14.9,3,1.08),
	Vector4(-11.6,3.2,2,.90), Vector4(11.,2.4,4,.88),
	Vector4(12.7,-8.4,5,.88), Vector4(-13.7,-7.,0,.87),
	Vector4(-6.2,69.0,1,1.09), Vector4(6.7,68.8,0,1.00),
	Vector4(7.2,79.5,3,.91), Vector4(-15.6,76.9,4,.83),
	Vector4(-18.,-23.,5,1.), Vector4(18.,-23.,2,.92)
]
var _roots := PackedVector3Array()
var _forms: Array[ArrayMesh] = []
var _rng := RandomNumberGenerator.new()
var green := ShaderMaterial.new()

func set_season(phase: float) -> void:
	green.set_shader_parameter("season",phase)

func tree_positions() -> PackedVector3Array:
	return _roots.duplicate()

func _ready() -> void:
	_rng.seed = 137808
	var bark := ShaderMaterial.new()
	bark.shader = TRUNK
	bark.set_shader_parameter("bark", preload("res://world/flora/texture/metasequoia_bark_diff_1k.jpg"))
	bark.set_shader_parameter("bark_normal", preload("res://world/flora/texture/metasequoia_bark_nor_gl_1k.jpg"))
	bark.set_shader_parameter("bark_arm", preload("res://world/flora/texture/metasequoia_bark_arm_1k.jpg"))
	green.shader = SPRAYS
	green.set_shader_parameter("sprays",preload("res://world/flora/texture/sprays.png"))
	for variant in 9:
		_forms.append(Form.new().build(variant,bark,green))
	for spec: Vector4 in AVENUE:
		_place(spec.x, spec.y, int(spec.z), spec.w)
	_forest()
	# Keep the forest seed independent from the four trees planted in stone wells.
	for i in Land.WELLS.size():
		var p: Vector2 = Land.WELLS[i]
		_place(p.x,p.y,[6,3,5,6][i],[.824,.61,.72,.86][i])

func _forest() -> void:
	for i in 2600:
		var x := _rng.randf_range(-94.,94.)
		var z := _rng.randf_range(-94.,94.)
		var p := Vector2(x,z)
		if absf(x) < 31. and z > -65. and z < -12.7:
			continue
		if absf(x) < 10.4 + 4.3*smoothstep(31., 57., 61.-z) and z > -17.:
			continue
		if p.distance_squared_to(Vector2(49,-43)) < 64. or Land.basin(x,z) < 1.055:
			continue
		if Land.path_distance(x,z) < 2.34:
			continue
		# Views from the eastern bluff and west gate need a break in the stand.
		if (x > 29. and x < 49. and z < -33. and z > -49.) or (x > -45. and x < -26. and absf(z+33.) < 3.4):
			continue
		var grove := sin(.12*x+.072*z)*cos(.15*z-.051*x)
		var separation := SPACING * (1.25 + .36*grove)
		if maxf(absf(x),absf(z)) > 77.:
			separation *= .75
		if not _room(x,z,separation):
			continue
		var h := Land.height(x,z)
		var slope := absf(h-Land.height(x+1.,z)) + absf(h-Land.height(x,z+1.))
		if slope > 1.02:
			continue
		var form := _rng.randi_range(0,4)
		if _rng.randf() < (.13 if grove > .15 else .031):
			form = _rng.randi_range(5,6)
		_place(x,z,form,_rng.randf_range(.60,1.08))

func _room(x: float, z: float, spacing: float) -> bool:
	for tree in _roots:
		var dx := tree.x-x
		var dz := tree.z-z
		if dx*dx+dz*dz < spacing*spacing:
			return false
	return true

func _place(x: float, z: float, variant: int, size: float) -> void:
	var root := Vector3(x,Land.height(x,z),z)
	# Open two tapered views towards the bridge. Short trees form the near bank.
	if z > -38. and z < 5. and x < 58. and x > 22.:
		var t := clampf((z+35.)/65.,0.,1.)
		var line := lerpf(45.,30.,t)
		var dist := absf(x-line)
		if dist < 6. and z < -21.:
			return
		size *= lerpf(.39+.28*t,1.,smoothstep(3.+t*5.,10.+t*5.,dist))
	if z < -25. and z > -50. and x>28. and x<43.:
		size *= .61
	var crown := MeshInstance3D.new()
	crown.mesh = _forms[variant]
	var yaw := _rng.randf_range(-PI, PI)
	if variant >= 7:
		yaw = 0.0
	var basis_tree := Basis(Vector3.UP,yaw).scaled(Vector3(size,size*_rng.randf_range(.89,1.08),size))
	crown.transform = Transform3D(basis_tree,root)
	crown.extra_cull_margin = .34
	# Fit roots to an eight-sample terrain patch around each stem.
	var r := 1.68
	var h := root.y
	var slopes := Vector4(Land.height(x+r,z)-h,Land.height(x-r,z)-h,Land.height(x,z+r)-h,Land.height(x,z-r)-h) / r
	var cross_slopes := Vector4(
		Land.height(x+r,z+r)-h-r*(slopes.x+slopes.z),
		Land.height(x+r,z-r)-h-r*(slopes.x+slopes.w),
		Land.height(x-r,z+r)-h-r*(slopes.y+slopes.z),
		Land.height(x-r,z-r)-h-r*(slopes.y+slopes.w)) / (r*r)
	crown.set_instance_shader_parameter("slopes",slopes)
	crown.set_instance_shader_parameter("cross_slopes",cross_slopes)
	add_child(crown)
	var trunk := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = size * (.39 if variant in [5,6] else .56)
	cylinder.height = 4.14*size+.56
	trunk.shape = cylinder
	trunk.set_meta(&"leader_mesh",variant)
	trunk.set_meta(&"leader_basis",basis_tree)
	trunk.position = root+Vector3.UP*(cylinder.height*.5-.51)
	add_child(trunk)
	_roots.append(root)

func leader(stem:CollisionShape3D) -> PackedVector4Array:
	var curve:PackedVector4Array=_forms[stem.get_meta(&"leader_mesh")].get_meta(&"leader")
	var axes:Basis=stem.get_meta(&"leader_basis")
	var points:=PackedVector4Array()
	for sample in curve:
		var at:=axes*Vector3(sample.x,sample.y,sample.z)
		points.append(Vector4(at.x,at.y,at.z,sample.w*axes.x.length()))
	return points
