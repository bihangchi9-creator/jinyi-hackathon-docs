extends StaticBody3D
## A spring issuing from a high cleft drops over one broken ledge into the shallow basin.
const Kit = preload("res://world/mesh_kit.gd")
const Land = preload("res://world/terrain/land.gd")
const Palette = preload("res://world/materials/palette.gd")
const SIDES := 16
var stone := Kit.new()
var flow := Kit.new()
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 4268
	# x, z, exposed crown, horizontal radius. Sink the lower course into the scarp.
	for anchor: Vector4 in [
		Vector4(-14.8,94.1,24.4,4.3),Vector4(-17.3,91.7,17.8,3.6),
		Vector4(-5.1,94.4,19.4,3.32),Vector4(-1.8,92.6,13.3,3.1),
		Vector4(-10.15,95.2,14.6,2.8),Vector4(-12.65,92.4,12.56,1.29),
		Vector4(-6.19,92.5,13.38,1.84),Vector4(-15.3,89.8,9.47,2.63),
		Vector4(-9.5,92.13,7.61,2.26),Vector4(-4.35,90.56,7.04,2.25),
		Vector4(-2.55,89.9,4.21,1.45),Vector4(-13.22,89.79,6.02,1.48),
		Vector4(-18.6,87.94,5.29,1.923),Vector4(-6.35,89.75,3.81,.93),
		Vector4(-12.45,88.61,2.75,.8),Vector4(-11.36,88.85,2.26,.62),
		Vector4(-8.08,88.5,2.03,.48),Vector4(-10.3,87.91,1.74,.53),
		Vector4(1.5,91.4,8.73,2.92),Vector4(-21.,92.7,16.54,4.16),
		Vector4(-22.4,89.2,11.36,2.7),Vector4(4.14,92.6,12.38,3.56)
	]:
		_column(anchor.x,anchor.y,anchor.z,anchor.w)
	var mat := Palette.surface(preload("res://world/terrain/granite.gdshader"),
		{"granite":"rock_surface","lichen":"lichen_rock","strata":"aerial_rocks_02"})
	stone.attach(self,"Schist",mat)
	# Each strip is sampled at equal flight-time intervals to reproduce acceleration.
	_sheet(Vector3(-10.14,14.85,93.84),Vector3(-9.61,7.37,91.21),2.06,1.74,.93)
	_sheet(Vector3(-8.73,14.80,93.97),Vector3(-8.66,7.28,91.23),.39,.49,.55)
	_sheet(Vector3(-9.54,7.95,91.65),Vector3(-9.06,1.31,88.34),3.54,3.94,1.0)
	_sheet(Vector3(-11.03,7.82,91.55),Vector3(-11.28,1.42,88.54),.43,.36,.44)
	_sheet(Vector3(-7.85,7.82,91.52),Vector3(-7.52,1.27,88.35),.44,.68,.58)
	var water := ShaderMaterial.new()
	water.shader = preload("res://world/water/silk.gdshader")
	water.set_shader_parameter("weather",Palette.noise_texture())
	var fall := flow.attach(self,"Silk",water)
	fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fall.extra_cull_margin = .26
	var curtain := StaticBody3D.new()
	curtain.name = "SprayScreen"
	curtain.collision_layer = 8
	curtain.collision_mask = 0
	add_child(curtain)
	Kit.solid(curtain,Vector3(-9.55,4.5,89.63),Vector3(4.82,7.3,.79),Basis(Vector3.RIGHT,.37))
	_spray(Vector3(-9.5,1.38,88.44),4.68,1.)
	_spray(Vector3(-9.7,7.61,91.09),2.3,.76)

func _column(x: float,z: float,top: float,r: float) -> void:
	var y := minf(top-r,Land.height(x,z))-maxf(1.6,r*1.88)
	var h := top-y
	var forward := rng.randf_range(.69,.84)
	var phase := rng.randf()*TAU
	var lean := rng.randf_range(-.29,.27)
	var tilt := rng.randf_range(-.20,.18)
	var rings := [Vector2(.0,1.19),Vector2(.41,1.09),Vector2(.60,.94),Vector2(.83,1.),Vector2(.952,.87),Vector2(1.,.65),Vector2(1.015,.0)]
	var pts := PackedVector3Array()
	for ring: Vector2 in rings:
		for i in SIDES:
			var a := i*TAU/SIDES
			var b := Vector2(cos(a),sin(a))
			var fold := pow(pow(absf(b.x),4.2)+pow(absf(b.y),4.2),1./4.2)
			b *= r*ring.y*(.96+.091*sin(3.*a+phase)+.055*cos(a*7.-phase)+rng.randf_range(-.057,.084))/fold
			var d := b.x*tilt+.13*b.y
			pts.append(Vector3(b.x+lean*r*(ring.x-.4),h*ring.x+d,b.y*forward))
	var hull := ConvexPolygonShape3D.new()
	hull.points = pts
	var pos := Vector3(x,y,z)
	Kit.collider(self,pos,hull)
	var start := stone.verts.size()
	for row in rings.size():
		for i in SIDES:
			var k := row*SIDES+i
			var u := row*SIDES+(i+1)%SIDES
			var last := row*SIDES+(i+SIDES-1)%SIDES
			var normal := (pts[k+SIDES*int(row<rings.size()-1)]-pts[k-SIDES*int(row>0)]).cross(pts[u]-pts[last]).normalized()
			if row==rings.size()-1: normal=Vector3.UP
			var p := pos+pts[k]
			var shade := lerpf(.46,.93,smoothstep(.0,5.4,absf(x+9.42)))*rng.randf_range(.81,1.)
			stone.point(p,normal,Color(shade,shade,shade),Vector2.ZERO)
			if row<rings.size()-1:
				stone.indices(start+k,start+k+SIDES,start+u+SIDES,start+u)

func _sheet(a: Vector3,b: Vector3,w: float,end: float,opacity: float) -> void:
	var start := flow.verts.size()
	var cols := clampi(ceili(w*13.),7,48)
	var seed := rng.randf()*TAU
	const ROWS := 25
	for j in ROWS+1:
		var t := j/float(ROWS)
		var fall := .09*t+.91*t*t
		for i in cols+1:
			var u := i/float(cols)-.5
			var v := a.lerp(b,t)
			v.y = lerpf(a.y,b.y,fall)
			v.x += u*lerpf(w,end,t)+.09*sin(seed+u*11.+t*.7)
			v.z += .17*cos(12.*u+seed)+.055*sin(u*38.)-.37*sin(t*PI)
			var k := start+j*(cols+1)+i
			var n := Vector3(.18*cos(u*19.),exp(-t*6.),-1.).normalized()
			flow.point(v,n,Color(.85,opacity,1),Vector2(u+.5,t))
			if i<cols and j<ROWS: flow.indices(k,k+1,k+cols+2,k+cols+1)

func _spray(at: Vector3,w: float,size: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 148
	for i in mm.instance_count:
		var speed := rng.randf_range(.7,1.5)
		var side := rng.randf_range(-1.,1.)
		var start := Vector3(side*w*.5,.0,rng.randf_range(-.35,.12))
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,start))
		mm.set_instance_custom_data(i,Color(rng.randf(),speed*.6,size,side*.5+.5))
	var foam := MultiMeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/water/spray.gdshader")
	mat.set_shader_parameter("weather",Palette.noise_texture())
	foam.multimesh = mm
	foam.position = at
	foam.material_override = mat
	foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	foam.extra_cull_margin = 3.5
	add_child(foam)
