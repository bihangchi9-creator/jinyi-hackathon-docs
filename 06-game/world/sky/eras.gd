extends Node3D
## Local fire, ash, a surviving stone colonnade and a reversible reveal of the existing meshes.
const F = preload("res://world/architecture/fabric.gd")
const K = preload("res://world/architecture/study.gd")
const Palette = preload("res://world/materials/palette.gd")
var sky: WorldEnvironment
var grove: Node3D
var hall: Node3D
var ash: Node3D
var timber: Node3D
var beam_hit: StaticBody3D
var bases: StaticBody3D
var flecks: MeshInstance3D
var weather := ShaderMaterial.new()
var season := 0.
var active: Node3D
var scar: Node3D
var pieces: Array[MeshInstance3D] = []
var fires: Array[ShaderMaterial] = []
var hearths := PackedVector3Array()
var lamps: Array[OmniLight3D] = []
var intensity := 0.
var target := 0.
var era := -1
var sparks := ShaderMaterial.new()
var rise := -1.
var floor_y := 0.
var anchor: Vector3
var cooled := Vector3.INF

func build(world: Node3D, marks: Node3D) -> void:
	sky = world.get_node("Atmosphere")
	grove = world.get_node("Grove")
	hall = world.get_node("LandmarkSlot/Hall")
	floor_y = hall.global_position.y
	for child in hall.find_children("*","MeshInstance3D",true,false):
		if child.mesh and child.mesh.surface_get_material(0) is ShaderMaterial:
			pieces.append(child)
			child.set_instance_shader_parameter("memory_origin",hall.global_position)
	active = K.pivot(self,"Smoulder")
	ash = K.pivot(self,"Aftermath")
	bases = StaticBody3D.new()
	bases.name = "ColumnBases"
	bases.collision_mask = 0
	add_child(bases)
	anchor = marks.get_node("A").position
	_stones()
	_scars()
	_passing()
	_fire()
	present(0)
	reveal(1.,true)

func _stones() -> void:
	var g := F.new(bases)
	for node in hall.get_children():
		if node is CollisionShape3D and node.shape is CylinderShape3D:
			var p: Vector3 = hall.transform*node.position
			p.y = 0.
			var size: float = node.shape.radius*1.18
			g.column_solid(p,size*.95,.231)
			g.box(F.STONE,p+Vector3.UP*.059,Vector3(2.11*size,.118,2.11*size),F.GREY)
			g.band(F.STONE,p,PackedVector2Array([Vector2(size,.11),Vector2(size*.97,.15),Vector2(size*.74,.2),Vector2(size*.73,.244),Vector2(.001,.245)]),F.WHITE,24)
	g.flush()
	var stone := K.new()
	var outline := PackedVector3Array([Vector3(-.32,.0,-.23),Vector3(.32,0,-.23),Vector3(.32,0,.23),Vector3(.19,0,.23)])
	for i in 13:
		var a := PI*i/12
		outline.append(Vector3(.081+.101*cos(a),0,.23-.083*sin(a)))
	outline.append(Vector3(-.32,0,.23))
	for j in outline.size():
		var a := outline[j]
		var b := outline[(j+1)%outline.size()]
		var lift := Vector3.UP*.024
		stone.quad(a,b,b+lift,a+lift,Color("383434"))
		stone.quad(lift,lift+b,lift+a,lift+a*.0001,Color("827969"))
	var material := ShaderMaterial.new()
	material.shader = F.Finish
	material.set_shader_parameter("grain",F.Grain)
	material.set_shader_parameter("finish",F.STONE)
	scar = stone.attach(self,"MoonStone",material)
	scar.position = anchor

func _scars() -> void:
	var marks := K.new()
	for foot in [-1.,1.]:
		for line in [-1.,1.,0.]:
			for i in (1 if line==0. else 6):
				var t: float = i*.166+.087*foot
				var p := Vector3(.13*foot+.2+line*(.48+.63*t),.026 if line==0 else .013,3.45 if line==0 else 3.81+t*3.57)
				var shade := Color("3c3331").lightened(.092*maxf(0.,t))
				marks.oval(p,Vector3(.052,.003,.084),shade,Basis(Vector3.UP,line*.1),10)
				marks.oval(p-Vector3.BACK*.126,Vector3(.044,.003,.046),shade,Basis.IDENTITY,10)
	var rng := RandomNumberGenerator.new()
	rng.seed = 74
	for i in 167:
		var p := Vector3(rng.randf_range(-2.1,2.1),.018,rng.randf_range(2.45,4.24))
		marks.box(p,Vector3(.024,.024,rng.randf_range(.04,.25)),Color("36271f"),Basis(Vector3.UP,rng.randf_range(-.7,1.9)))
	marks.attach(ash,"Tracks")
	timber = K.pivot(ash,"Remnant")
	var charred := F.new(timber)
	charred.box(F.HARDWOOD,Vector3.ZERO,Vector3(4.31,.385,.36),Color("311d17"))
	for x in [-1.96,-.65,.72,1.98]:
		charred.box(F.BRASS,Vector3(x,0.,0.),Vector3(.096,.403,.397),Color("332c27"))
	charred.flush()
	beam_hit = K.hitbox(ash,"BeamVolume",Vector3(-.11,.232,3.12),Vector3(4.31,.393,.36))
	beam_hit.rotation.y = .106

func _passing() -> void:
	var seeds := K.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 383
	for i in 1150:
		var pt := Vector3(rng.randf_range(-9.,8.),0.,rng.randf_range(-7.,8.8))
		var tint := Color(rng.randf(),rng.randf(),rng.randf())
		var k := seeds.verts.size()
		for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			seeds.point(pt,Vector3.BACK,tint,uv)
		seeds.indices(k,k+1,k+2,k+3)
	weather.shader = preload("res://world/sky/passage.gdshader")
	flecks = seeds.attach(self,"Weather",weather)
	flecks.extra_cull_margin = 7.
	flecks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func seasons(u: float) -> void:
	season = smoothstep(.0,1.,u)*3.64+.36
	grove.set_season(season)
	var winter := smoothstep(2.27,2.89,season)*(1.-smoothstep(3.18,4.,season))
	var autumn := smoothstep(1.4,2.26,season)*(1.-smoothstep(2.55,3.11,season))
	var sun: DirectionalLight3D = sky.get_node("Sun")
	sun.rotation_degrees = Vector3(-lerpf(24.,41.,u)-sin(u*PI)*8.,lerpf(-114.,-41.,u),0.)
	sun.light_color = Color("ffd5a1").lerp(Color("fff1da"),u).lerp(Color("ffaa62"),autumn).lerp(Color("c4deff"),winter)
	sun.light_energy = lerpf(2.1,2.4,u)-winter*.98
	sky.sky_mat.set_shader_parameter("sun_dir",sun.global_basis.z.normalized())
	sky.environment.fog_density = lerpf(.003,.0015,u)+winter*.021
	sky.environment.fog_light_color = Color("98b3ce").lerp(Color("d1e2fa"),winter)
	sky.environment.adjustment_saturation = .93+.13*autumn-.61*winter
	sky.environment.volumetric_fog_density = lerpf(.008,.0027,u)+winter*.011
	weather.set_shader_parameter("season",season)
	weather.set_shader_parameter("weight",1.-smoothstep(.85,1.,u))
	flecks.show()

func _fire() -> void:
	var embers := K.new()
	var debris := K.new()
	var charcoal := K.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 357
	var sources := [Vector3(1.26,0,-.19),Vector3(-2.03,0,1.59),Vector3(2.12,0,1.63),
		Vector3(-4.83,0,-1.39),Vector3(4.35,0,-1.63),Vector3(1.53,0,-2.14),
		Vector3(-4.5,0,4.04),Vector3(4.94,0,3.88),Vector3(-1.38,0,-2.57),
		Vector3(-1.67,0,5.54),Vector3(1.97,0,5.73),Vector3(2.64,0,-3.38)]
	for i in sources.size():
		var pos: Vector3 = sources[i]
		for k in 16:
			var axis := Basis(Vector3.UP,rng.randf_range(-.91,.92))*Basis(Vector3.BACK,rng.randf_range(-.24,.25))
			var end := pos+Vector3(rng.randf_range(-.43,.43),rng.randf_range(.02,.13),rng.randf_range(-.25,.25))
			var length := rng.randf_range(.14,.62)
			charcoal.box(end,Vector3(length,.07,.082),Color("281d19").lightened(.098*rng.randf()),axis)
			debris.box(end+axis*Vector3(.019,.037,.02),Vector3(length*.73,.006,.016),Color("ea5213"),axis)
		for j in 4:
			var smoke := j==3
			var quad := QuadMesh.new()
			quad.size = Vector2(3.55,5.25) if smoke else Vector2(rng.randf_range(.87,1.33),rng.randf_range(1.53,3.02))
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://world/sky/cinders.gdshader")
			mat.set_shader_parameter("weather",Palette.noise_texture())
			mat.set_shader_parameter("smoke",smoke)
			mat.set_shader_parameter("base_offset",quad.size.y*.5)
			mat.set_shader_parameter("phase",rng.randf_range(1.,93.))
			quad.material = mat
			fires.append(mat)
			hearths.append(pos)
			var sprite := MeshInstance3D.new()
			sprite.mesh = quad
			sprite.position = pos+Vector3(.345*(j%3-1),quad.size.y*.5-.046+(.22 if smoke else 0.),rng.randf_range(-.29,.29))
			sprite.extra_cull_margin = 1.
			sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			active.add_child(sprite)
		if i<5 or i in [9,10]:
			var lamp := OmniLight3D.new()
			lamp.position = pos+Vector3.UP*1.22
			lamp.light_color = Color("ff852c")
			lamp.omni_range = 4.9
			lamp.light_volumetric_fog_energy = .59
			lamp.light_specular = .47
			active.add_child(lamp)
			lamps.append(lamp)
		for j in 82:
			var p := pos+Vector3(rng.randf_range(-1.1,1.1),.04,rng.randf_range(-.75,.75))
			embers.rod(p,p+Vector3(.004,rng.randf_range(.014,.054),.0),.005,.002,Color(rng.randf(),rng.randf(),0),3,false)
	charcoal.attach(active,"Timbers",K.finish(.025))
	debris.attach(active,"Coals",K.finish(2.4))
	sparks.shader = preload("res://world/sky/embers.gdshader")
	var mesh := embers.attach(active,"Rising",sparks)
	mesh.extra_cull_margin = 5.
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func present(index: int) -> void:
	# 0 early light, 1 fire, 2 cooled ashes, 3 present-day.
	era = index
	season = 0.
	grove.set_season(0.)
	flecks.visible = index==2
	weather.set_shader_parameter("season",0.)
	weather.set_shader_parameter("weight",1.)
	beam_hit.collision_layer = 4 if index==2 else 0
	target = 1. if index==1 else 0.
	sky.set_hour([0,2,0,1][index])
	ash.visible = index==2
	var env := sky.environment
	env.glow_enabled = false
	env.fog_sky_affect = .31 if index==1 else .09
	env.adjustment_saturation = [.94,.89,.36,.93][index]
	var sun: DirectionalLight3D = sky.get_node("Sun")
	if index==1:
		sun.light_energy = .42
		sky.sky_mat.set_shader_parameter("brightness",.42)
		sky.sky_mat.set_shader_parameter("cover",.36)
		sky.sky_mat.set_shader_parameter("zenith",Color("595060"))
		env.ambient_light_color = Color("988b97")
		env.ambient_light_energy = .39
		env.fog_light_color = Color("7e5041")
		env.fog_density = .041 if sky.economy else .024
		env.volumetric_fog_density = .034
		env.volumetric_fog_albedo = Color("bc8776")
		sky.exposure = .94
	elif index==2:
		sun.light_energy = 1.16
		env.fog_density = .012
		env.volumetric_fog_albedo = Color("a4b2c1")
	else:
		env.volumetric_fog_albedo = Color("c0c8d4")

func reveal(amount: float, solid: bool) -> void:
	hall.visible = amount>.0001
	hall.collision_layer = 1 if solid else 0
	bases.visible = amount<.07
	bases.collision_layer = 4 if bases.visible else 0
	if era==2:
		var raised := smoothstep(.08,.46,amount)
		var fill := smoothstep(.0,.93,amount)
		ash.visible = amount<.89 and season<=.001
		beam_hit.collision_layer = 4 if amount<.08 and season<=.001 else 0
		timber.position = Vector3(-.11,.24+4.64*raised,3.12+.61*raised)
		timber.rotation = Vector3(0,.106*(1.-raised),sin(raised*PI)*.22)
		if season<=.001:
			weather.set_shader_parameter("weight",1.-smoothstep(.0,.33,amount))
			sky.environment.adjustment_saturation = lerpf(.36,.98,fill)
			sky.environment.fog_density = lerpf(.012,.00255,fill)
			sky.get_node("Sun").light_energy = lerpf(1.16,2.1,fill)
	if is_equal_approx(amount,rise):
		return
	rise = amount
	var y := floor_y-.32+amount*18.4
	for piece in pieces:
		piece.set_instance_shader_parameter("memory_y",y if amount<1. else 4096.)

func tick(dt: float, t: float) -> void:
	if flecks.visible:
		weather.set_shader_parameter("clock",t)
	intensity = move_toward(intensity,target,dt*1.34)
	active.visible = intensity>.0
	if not active.visible:
		return
	for i in fires.size():
		var flame := fires[i]
		var pos := hearths[i]
		var fuel := 1. if not cooled.is_finite() else smoothstep(.67,2.7,Vector2(pos.x-cooled.x,pos.z-cooled.z).length())
		flame.set_shader_parameter("clock",t)
		flame.set_shader_parameter("burn",intensity*fuel)
		flame.set_shader_parameter("height_factor",lerpf(.055,1.,smoothstep(.0,.75,intensity*fuel)))
	for i in lamps.size():
		lamps[i].light_energy = intensity*(2.21+.28*sin(13.*t+i)+.24*cos(21.*t+3.*i))
	sparks.set_shader_parameter("clock",t)
	sparks.set_shader_parameter("burn",intensity)
