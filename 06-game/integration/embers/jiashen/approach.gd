extends Node3D
## A distant column belongs only to the view down the avenue. One low LOD
## mesh, one walk cycle baked from the existing skeleton, no extra actors
## or collisions on the road during exploration.
const Land=preload("res://world/terrain/land.gd")
const K=preload("res://world/architecture/study.gd")
var rank:=MultiMesh.new()
var rigs:=MultiMesh.new()
var halberds:=MultiMesh.new()
var colors:=ShaderMaterial.new()
var stir:=ShaderMaterial.new()
var columns:=PackedVector3Array()
var banners:=PackedInt32Array()
var firelight:Array[OmniLight3D]=[]

func _block(label:String,mesh:Mesh,pieces:MultiMesh,n:int,custom:=false) -> void:
	var group:=MultiMeshInstance3D.new()
	group.name=label
	pieces.mesh=mesh
	pieces.transform_format=MultiMesh.TRANSFORM_3D
	pieces.use_custom_data=custom
	pieces.instance_count=n
	pieces.custom_aabb=AABB(Vector3(-7.,-10.,28.),Vector3(14.,20.,54.))
	group.multimesh=pieces
	add_child(group)

func prepare() -> void:
	if rank.mesh: return
	var base:=preload("res://integration/embers/jiashen/march.res")
	stir=base.surface_get_material(0)
	var iron:=K.new()
	iron.rod(Vector3.UP*.39,Vector3.UP*2.71,.019,.017,Color("442a22"),7)
	iron.rod(Vector3.UP*2.67,Vector3.UP*3.,.05,.001,Color("c29d71"),4)
	iron.rod(Vector3.UP*2.73,Vector3.UP*2.54,.026,.053,Color("922218"),8)
	var flag:=K.new()
	colors.shader=preload("res://integration/embers/jiashen/flag.gdshader")
	for j in 9:
		for i in 16:
			var u:=float(i)/15.
			var v:=float(j)/8.
			var x:=u*(1.83-.13*sin(v*PI)+.067*sin(v*19.))
			flag.point(Vector3(x,3.65-.978*v,.13*u),Vector3.BACK,Color.WHITE,Vector2(u,v))
			var a:=flag.verts.size()-1
			if i*j>0: flag.indices(a-17,a-16,a,a-1)
	var shaft:=K.new()
	shaft.rod(Vector3.UP*.27,Vector3.UP*3.79,.034,.025,Color("5a3623"),9)
	shaft.oval(Vector3.UP*3.813,Vector3(.053,.083,.053),Color("c7894f"),Basis.IDENTITY,7)
	var rng:=RandomNumberGenerator.new()
	rng.seed=1644
	for row in 18:
		for line in 4:
			if row not in [0,1] and rng.randf()<.123: continue
			var xx:float=(line-1.5)*1.048+rng.randf_range(-.174,.174)
			var zz:float=40.+row*1.568+rng.randf_range(-.44,.44)
			if (row*4+line) in [1,12,22,35,49,60]:
				banners.append(columns.size())
				var light:=OmniLight3D.new()
				light.light_color=Color("ff9833")
				light.omni_range=5.6
				light.light_volumetric_fog_energy=.093
				light.light_specular=.644
				light.shadow_enabled=false
				firelight.append(light)
				add_child(light)
			columns.append(Vector3(xx,rng.randf_range(.886,1.063),zz))
	_block("Procession",base,rank,columns.size(),true)
	for i in columns.size():
		rank.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	_block("Standards",flag.mesh(colors),rigs,banners.size())
	_block("Spears",iron.mesh(K.finish(.068,.38)),halberds,columns.size()-banners.size())
	var supports:=MultiMesh.new()
	_block("Poles",shaft.mesh(K.finish(.054)),supports,banners.size())
	get_node("Poles").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	masts=supports

var masts:MultiMesh
func sample(active:bool,t:float) -> void:
	visible=active
	if not active: return
	prepare()
	stir.set_shader_parameter("advance",t)
	colors.set_shader_parameter("advance",t)
	var b:=0
	for i in columns.size():
		var pt:=columns[i]
		var z:=pt.z-1.89*t
		var x:=pt.x+.118*sin(2.14*t+pt.z*.27)
		var p:=Vector3(x,Land.floor_height(x,z-43.)-7.12,z)
		var walk:=1.9*sin(t*5.96+float(i)*1.84)
		rank.set_instance_transform(i,Transform3D(Basis(Vector3.UP,.13*sin(x+i)).scaled(Vector3.ONE*pt.y),p))
		var arm:=p+Vector3(.307,.014*walk,-.193)
		if i in banners:
			var flag:=Transform3D(Basis.from_euler(Vector3(.11+.027*walk,.27*sin(i),-.048)),arm)
			rigs.set_instance_transform(b,flag)
			masts.set_instance_transform(b,flag)
			firelight[b].position=arm+Vector3(.432,2.,.417)
			firelight[b].light_energy=2.62+.297*walk
			b+=1
		else:
			halberds.set_instance_transform(i-b,Transform3D(Basis.from_euler(Vector3(-.19+.079*walk,.0,.148*cos(i))),arm))
