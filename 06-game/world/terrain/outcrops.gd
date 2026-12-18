extends StaticBody3D
## A handful of eroded, stratified forms repeat at different inclinations and scales.
const Land = preload("res://world/terrain/land.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
const SIDES := 15
const LEVELS := 9
const SETS := 7
var rng := RandomNumberGenerator.new()
var models: Array[ArrayMesh] = []
var gravel: Array[ArrayMesh] = []
var cells: Dictionary = {}
var hulls: Array[PackedVector3Array] = []
var trees := PackedVector3Array()
var total := 0

func populate(roots: PackedVector3Array) -> void:
	trees = roots
	rng.seed = 7354
	var shader := Palette.surface(preload("res://world/terrain/granite.gdshader"),
		{"granite":"rock_surface","lichen":"lichen_rock","strata":"aerial_rocks_02"})
	for sample in SETS:
		_model(shader)
	# Open sightlines through the valley, heavier outcrops where the hills break.
	for anchor in [Vector3(-9.7,1.32,47.4),Vector3(6.4,.80,50.2),Vector3(5.4,.42,58.8),
			Vector3(-4.3,.51,54.7),Vector3(8.7,1.39,23.1),Vector3(-15.2,1.67,21.5),
			Vector3(38.8,2.75,-3.0),Vector3(42.6,2.2,-8.),Vector3(-31.,2.0,34.8),
			Vector3(-43.,2.33,-9.8),Vector3(-34.,2.25,-22.3),Vector3(44.5,2.3,-44.8)]:
		_group(anchor.x,anchor.z,anchor.y)
	for j in 145:
		var x := rng.randf_range(-89.,89.)
		var z := rng.randf_range(-88.,87.)
		var scale := rng.randf_range(.48,2.4)
		if absf(x)>12 or z< -63:
			_group(x,z,scale)
	for j in 102:
		var a := rng.randf()*TAU
		var r := rng.randf_range(.79,1.09)
		var x := 28.0+cos(a)*17.*r
		var z := 18.0+sin(a)*27.*r
		if absf(z-30.)>3.5 and Land.basin(x,z)>.72:
			_group(x,z,rng.randf_range(.21,.89))
	# Shallow, weathered pebbles along the verges and around the waterline.
	for j in 460:
		var z := rng.randf_range(-5.65,71.)
		var x := rng.randf_range(2.73,4.0)*(-1. if j%2==0 else 1.)
		_rock(x,z,rng.randf_range(.035,.148),.6,rng.randf()*TAU)
	_scree()
	# Splinters and weathered blocks at the ends of the north treads.
	var ascent := Vector2(11,23).normalized()
	for i in 41:
		var side := (1. if i%2 else -1.)
		var p := Vector2(38,-66)+ascent*rng.randf_range(7.1,20.)
		p += ascent.orthogonal()*side*rng.randf_range(1.21,1.66)
		_rock(p.x,p.y,rng.randf_range(.06,.17),.72,rng.randf()*TAU)
	for pos: Vector3 in [Vector3(8.8,.93,-2.78),Vector3(12.7,.87,2.67),Vector3(16.3,.72,-2.6)]:
		var p := Vector2(38,-66)+ascent*pos.x+ascent.orthogonal()*pos.z
		_group(p.x,p.y,pos.y)
	_batches()

func _batches() -> void:
	# A single valley-wide AABB forced even off-screen rocks into every shadow split.
	# Each cell shares one source mesh. Gravel has a smaller index buffer and no shadow pass.
	for key: Vector3i in cells:
		var tiny := key.z >= SETS
		var mm := MultiMesh.new()
		mm.mesh = gravel[key.z-SETS] if tiny else models[key.z]
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var poses: Array = cells[key]
		mm.instance_count = poses.size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,poses[i])
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = mm
		if tiny:
			batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			batch.visibility_range_end = 49.
			batch.visibility_range_end_margin = 4.
		add_child(batch)

func _scree() -> void:
	# Clusters of tilted strata interrupt the soil rim. Downhill fragments share
	# the exact convex rock proxy used on the paths.
	for side in 4:
		for i in 51:
			var spread := rng.randf_range(-1.6,1.6)
			var x := -91.+3.64*i+spread
			var z := 92.4+sin(x*.113)*1.62
			var uv := Vector2(x,z).rotated(PI*.5*side)
			if uv.y>80. and uv.x>-24. and uv.x<4.: continue
			var size := rng.randf_range(2.1,5.0)
			_rock(uv.x,uv.y,size,rng.randf_range(1.05,2.45),side*PI*.5+spread*.29)
			for q in 2:
				var u := Vector2(x+rng.randf_range(-2.,2.),z-rng.randf_range(2.5,7.7)).rotated(PI*.5*side)
				if Land.path_distance(u.x,u.y)>3.:
					_rock(u.x,u.y,rng.randf_range(.5,2.1),rng.randf_range(.6,1.6),rng.randf()*PI)
	for i in 54:
		var a := rng.randf()*TAU
		var uv := Land.SPRING+Vector2(cos(a)*9.3,sin(a)*6.52)
		if uv.y<80. and (absf(uv.x+8.)<2. or absf(uv.x+16.8)<2.7): continue
		if Land.path_distance(uv.x,uv.y)>1.5 and uv.y<88.:
			_rock(uv.x,uv.y,rng.randf_range(.24,.98),rng.randf_range(.47,.83),rng.randf()*PI)

func _group(x: float,z: float,r: float) -> void:
	if absf(x)<3.3+r or (absf(x)<29.+r and absf(z+39.)<25.+r):
		return
	if (z>77 and x>-22 and x<3) or Land.on_ledge(x,z) or Vector2(x-49.,z+43.).length()<5.+r:
		return
	if Land.path_distance(x,z)<r+1.2 or (absf(z-30.)<2.+r and x>9 and x<51):
		return
	if Vector2(x-15.3,z-38.9).length()<r+1.65:
		return
	for t in trees:
		if (t.x-x)*(t.x-x)+(t.z-z)*(t.z-z)<(r+.53)*(r+.53):
			return
	var yaw := rng.randf()*TAU
	_rock(x,z,r,rng.randf_range(.52,1.25),yaw)
	for i in rng.randi_range(1,4):
		var u := rng.randf()*TAU
		var offset := Vector2(cos(u),sin(u))*r*rng.randf_range(.76,1.64)
		var p := Vector2(x,z)+offset
		if Land.path_distance(p.x,p.y)>1.45 and absf(p.x)>3.26 and not Land.in_court(p.x,p.y):
			_rock(p.x,p.y,r*rng.randf_range(.22,.59),rng.randf_range(.41,.85),yaw+.44)

func _rock(x: float,z: float,r: float,h: float,yaw: float) -> void:
	var k := rng.randi_range(0,SETS-1)
	# Group the eastern boulders against the high bank, leaving the ford open.
	if x>36. and x<41. and z>17.7 and z<21.3:
		z -= 4.48
	var bed := Land.floor_height(x,z)
	var at := Vector3(x,bed-r*.09,z)
	var frame := Basis(Vector3.UP,yaw)*Basis(Vector3.FORWARD,rng.randf_range(-.32,.32))
	var scaled := frame*Basis.from_scale(Vector3(r,r*h,r*rng.randf_range(.64,.96)))
	# A submerged loose rock is bed dressing. Keep the mesh itself flush
	# with the bed instead of letting the capsule snag on an unseen lip.
	var shingle := false
	if bed<Land.WATER+.01 and Land.basin(x,z)<1.05:
		var top := .0
		for v in hulls[k]:
			top = maxf(top,(scaled*v).y)
		if at.y+top<Land.WATER+.26 or (z>17. and z<21.0 and x>40.):
			at.y = bed+minf(top*.49,.135)-top
			shingle = true
	var tiny := r < .245 and r*h < .20
	var span := 26. if tiny else 49.
	var cell := Vector3i(floori(x/span),floori(z/span),k+SETS if tiny else k)
	if not cells.has(cell):
		cells[cell] = []
	cells[cell].append(Transform3D(scaled,at))
	if not shingle and (r*h > .20 or r>.39):
		var shape := ConvexPolygonShape3D.new()
		shape.points = Transform3D(scaled,Vector3.ZERO)*hulls[k]
		Kit.collider(self,at,shape)
	total += 1

func _model(mat: Material) -> void:
	var pts := PackedVector3Array()
	var coarse := PackedVector3Array()
	var kit := Kit.new()
	var grain := FastNoiseLite.new()
	grain.seed = rng.randi_range(0,4000)
	grain.frequency = 1.83
	grain.fractal_octaves = 3
	var shear := rng.randf_range(-.36,.38)
	for row in LEVELS:
		var angle := PI*(row/(LEVELS-1.)-.5)
		for j in SIDES:
			var az := TAU*j/SIDES
			var p := Vector3(cos(az)*cos(angle),sin(angle),sin(az)*cos(angle))
			p *= 1./pow(pow(absf(p.x),3.4)+pow(absf(p.y),3.4)+pow(absf(p.z),3.4),1./3.4)
			var n := grain.get_noise_3dv(p)
			p *= 1.+n*.23
			p.y += shear*p.x
			p.x += p.y*.12
			pts.append(p)
			if row%2==0 and j%2==0: coarse.append(p)
	for row in LEVELS:
		for j in SIDES:
			var i := row*SIDES+j
			var u := row*SIDES+(j+1)%SIDES
			var prev := row*SIDES+(j+SIDES-1)%SIDES
			var normal := (pts[i+SIDES*int(row<LEVELS-1)]-pts[i-SIDES*int(row>0)]).cross(pts[u]-pts[prev]).normalized()
			if row==0 or row==LEVELS-1:
				normal = Vector3.UP if row>0 else Vector3.DOWN
			var light := .63+.35*smoothstep(-.3,.7,pts[i].y)
			kit.point(pts[i],normal,Color(light,light,light),Vector2.ZERO)
			if row<LEVELS-1:
				kit.indices(i,i+SIDES,u+SIDES,u)
	models.append(kit.mesh(mat))
	hulls.append(coarse)
	var small := Kit.new()
	const RING := 8
	for row in range(0,LEVELS,2):
		for j in RING:
			var src := row*SIDES+2*j
			var k := small.verts.size()
			small.point(pts[src],kit.normals[src],kit.colors[src],Vector2.ZERO)
			if row<LEVELS-1:
				var u := k+1 if j+1<RING else k+1-RING
				small.indices(k,k+RING,u+RING,u)
	gravel.append(small.mesh(mat))
