extends Node3D
## Small curled leaves collect in the joints and still air along the edges of the way.
const Kit = preload("res://world/mesh_kit.gd")
const Land = preload("res://world/terrain/land.gd")
const LEAF = preload("res://world/groundcover/leaves.gdshader")
const PALETTE := [Color("ce9a45"),Color("b68337"),Color("865323"),Color("d3a550"),
	Color("9b622d"),Color("ab6332"),Color("baa167"),Color("d29725")]
var rng := RandomNumberGenerator.new()
var groups := {}
var trail := preload("res://world/groundcover/foot_drift.gd").new()
var falling := ShaderMaterial.new()
var grounded := ShaderMaterial.new()

func _ready() -> void:
	rng.seed = 1831
	grounded.shader = LEAF
	falling.shader = LEAF
	falling.set_shader_parameter("airborne",true)
	var blade := _leaf()
	# Asymmetric leeward drifts with a sparse scatter across the crown of the path.
	for i in 104:
		var x := rng.randf_range(2.15,3.45)*(-1. if rng.randf()<.54 else 1.)
		var z := rng.randf_range(-11.,74.)
		_windrow(x,z,rng.randi_range(9,38),rng.randf_range(.15,.59))
	for i in 184:
		_scatter(rng.randf_range(-2.24,2.24),rng.randf_range(-12.,74.))
	for i in 45:
		var x := rng.randf_range(-25.8,25.8)
		_windrow(x,rng.randf_range(-24.8,-18.1),rng.randi_range(2,15),.67)
	for trail in [Land.WEST_PATH,Land.EAST_PATH,Land.RETURN_PATH,Land.GLEN_PATH]:
		for i in range(1,trail.size()):
			for j in 13:
				var p: Vector2 = trail[i-1].lerp(trail[i],rng.randf())
				var t := rng.randf()*TAU
				_windrow(p.x+cos(t),p.y+sin(t),rng.randi_range(3,16),.54)
	for i in 40:
		var edge := rng.randf_range(-23.,24.)
		var side := rng.randf_range(-59.9,-54.5)
		_windrow(edge,side,rng.randi_range(5,19),.49)
	for p: Vector2 in Land.WELLS:
		for i in 6:
			_windrow(p.x+rng.randfn(.0,1.7),p.y+rng.randfn(.0,1.23),rng.randi_range(15,38),.78)
	for origin in groups:
		_batch(blade,grounded,origin,groups[origin])
	var in_air := []
	for i in 145:
		var x := rng.randf_range(-10.4,7.9)
		var z := rng.randf_range(-10.8,73.)
		_aloft(in_air,x,z)
	for i in 140:
		var p := Vector2(rng.randf_range(-52.,50.),rng.randf_range(-70.,60.))
		if not Land.in_court(p.x,p.y):
			_aloft(in_air,p.x,p.y)
	for p: Vector2 in Land.WELLS:
		for i in 6:
			_aloft(in_air,p.x+rng.randfn(.0,1.5),p.y+rng.randfn(.0,1.51))
	_batch(blade,falling,Vector3.ZERO,in_air)
	_motes()
	groups.clear()

func _windrow(x: float,z: float,count: int,width: float) -> void:
	for i in count:
		_scatter(rng.randfn(x,width),rng.randfn(z,width*1.57))

func _scatter(x: float,z: float) -> void:
	if absf(z-30.)<1.65 and x>13. and x<47.: return
	if Land.on_ledge(x,z) or Land.basin(x,z)<1.02: return
	if Vector2(x-49.,z+43.).length_squared()<13.: return
	var root := Vector3(floorf(x/24.)*24.+12.,0.,floorf(z/24.)*24.+12.)
	if z< -11.9 and z> -17.62 and absf(x)<11.1: return
	var y := Land.floor_height(x,z)
	var normal := Vector3(y-Land.floor_height(x+.1,z),.1,y-Land.floor_height(x,z+.1)).normalized()
	if Land.in_court(x,z):
		if z< -61.33 or z> -17.7: return
		if z < -25.3 and z > -54.21 and (absf(x)<16.27 or (z> -51.3 and z< -46.7 and absf(x)<22.84)):
			return
		y = 4.025
		normal = Vector3.UP
		if z< -58.1 and absf(x)<12.32:
			y += .017
		for p: Vector2 in Land.WELLS:
			if Vector2(x,z).distance_to(p)<1.66:
				y += .029
		if Vector2(absf(x)-18.,z+23.).length()<1.66:
			y += .029
	elif Land.is_road(x,z):
		y += .036 if z< -6. else (.04 if absf(x)<2.31 else .065)
	else:
		y += .009
	var right := normal.cross(Vector3.FORWARD).normalized()
	var turn := Basis(right,normal,right.cross(normal))*Basis(Vector3.UP,rng.randf()*TAU)
	var size := rng.randf_range(.57,1.32)
	var frame := Transform3D(turn.scaled(Vector3.ONE*size),Vector3(x,y,z)-root)
	if not groups.has(root):groups[root] = []
	groups[root].append([frame,PALETTE[rng.randi()%PALETTE.size()].darkened(rng.randf_range(.02,.27))])

func _aloft(array: Array,x: float,z: float) -> void:
	var base := Vector3(x,maxf(Land.height(x,z),Land.WATER if Land.basin(x,z)<1. else -5.),z)
	var spin := Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.67,1.14))
	array.append([Transform3D(spin,base),PALETTE[rng.randi()%PALETTE.size()]])

func _batch(mesh: Mesh, material: Material, origin: Vector3, items: Array) -> void:
	var mm := MultiMesh.new()
	mm.mesh = mesh
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_transform(i,items[i][0])
		mm.set_instance_color(i,items[i][1])
		if material == grounded:
			trail.register(mm,i,items[i][0],origin)
	var bank := MultiMeshInstance3D.new()
	bank.multimesh = mm
	bank.position = origin
	bank.material_override = material
	bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if material==falling:
		bank.extra_cull_margin = 12.0
	else:
		bank.visibility_range_end = 48.0
	add_child(bank)

func _leaf() -> ArrayMesh:
	var m := Kit.new()
	# A bent midrib, two slightly asymmetric lobes and the rolled tip.
	for j in 7:
		var f := float(j)/6.
		var w := (.004+.021*sin(PI*f))*(.72+.32*f)
		var y := (f-.42)*(f-.42)*.038
		var z := (f-.5)*.119
		for side in [-1,0,1]:
			var u := Vector3(w*side+.006*f*f,y+absf(side)*.004+side*f*.006,z)
			m.point(u,Vector3(-.22*side,1,-.32*(f-.45)).normalized(),Color.WHITE,Vector2(side,f))
		if j<6:
			var i := j*3
			m.indices(i,i+3,i+4,i+1)
			m.indices(i+1,i+4,i+5,i+2)
	return m.mesh()

func _motes() -> void:
	var particles := MultiMesh.new()
	particles.transform_format = MultiMesh.TRANSFORM_3D
	particles.mesh = QuadMesh.new()
	particles.instance_count = 252
	for i in particles.instance_count:
		var p := Vector3(rng.randf(),rng.randf(),rng.randf())*13.0
		particles.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = particles
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/groundcover/motes.gdshader")
	cloud.material_override = mat
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.custom_aabb = AABB(Vector3(-104,-1,-104),Vector3(208,42,208))
	add_child(cloud)

func stir(at: Vector3,speed: float,heading: Vector3,landed: bool) -> void:
	trail.stir(at,speed,heading,landed,get_world_3d().direct_space_state)

func _physics_process(dt: float) -> void:
	if not trail.flight.is_empty():
		trail.advance(dt)
