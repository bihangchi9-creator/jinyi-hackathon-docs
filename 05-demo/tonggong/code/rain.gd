extends Node3D
const F=preload("res://code/form.gd")
var floor_mat:ShaderMaterial=ShaderMaterial.new()
var hills:ShaderMaterial=ShaderMaterial.new()
var drops:ShaderMaterial=ShaderMaterial.new()
var embers:ShaderMaterial=ShaderMaterial.new()
var rng:RandomNumberGenerator=RandomNumberGenerator.new()
var motes:MultiMeshInstance3D
var falling:MultiMeshInstance3D
var old_gold:StandardMaterial3D=F.paint("bd8845",.73,.29)
var ebony:StandardMaterial3D=F.paint("2c1712",.12,.31)

func _ready()->void:
	rng.seed=1435
	var plane:QuadMesh=QuadMesh.new()
	plane.size=Vector2(33.6,14.)
	hills.shader=preload("res://shaders/sky.gdshader")
	hills.set_shader_parameter("hills",preload("res://art/dawn.png"))
	var view:MeshInstance3D=F.mesh(self,Vector3(0,1.03,-11.),plane,hills)
	view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	floor_mat.shader=preload("res://shaders/slate.gdshader")
	var noise:FastNoiseLite=FastNoiseLite.new()
	noise.seed=1435
	noise.frequency=.047
	noise.fractal_octaves=6
	var texture:Image=noise.get_seamless_image(512,512)
	texture.generate_mipmaps()
	floor_mat.set_shader_parameter("grain",ImageTexture.create_from_image(texture))
	floor_mat.set_shader_parameter("sky",preload("res://art/dawn.png"))
	F.box(self,Vector3(0,-.114,-1.24),Vector3(11.3,.228,7.52),floor_mat)
	F.box(self,Vector3(0,-.196,-1.23),Vector3(11.45,.29,7.65),ebony)
	F.box(self,Vector3(0,-.027,2.52),Vector3(11.36,.032,.019),old_gold)
	for j:int in [-1,1]:
		F.box(self,Vector3(5.67*j,-.01,-1.24),Vector3(.07,.12,7.56),old_gold)
		_frame(float(j))
	falling=_weather(false,drops)
	motes=_weather(true,embers)

func _frame(side:float)->void:
	var origin:Node3D=F.base(self,"Frame",Vector3(side*6.5,0,-4.97))
	for i:int in 13:
		F.box(origin,Vector3(side*(i*.33),1.64,0),Vector3(.047,7.5,.075),ebony)
	for j:int in 9:
		F.box(origin,Vector3(side*2.,j*.79-.95,0),Vector3(4,.052,.075),ebony)
	for j:int in 2:
		F.box(origin,Vector3(side*(j*.125),1.64,.03),Vector3(.083,7.5,.075),old_gold if j==1 else ebony)

func _weather(fire:bool,m:ShaderMaterial)->MultiMeshInstance3D:
	var batch:MultiMesh=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.instance_count=390 if fire else 1350
	batch.custom_aabb=AABB(Vector3(-8,-1,-6),Vector3(16,9,13))
	var sheet:QuadMesh=QuadMesh.new()
	sheet.size=Vector2(.031,.031) if fire else Vector2(.0041,.119)
	batch.mesh=sheet
	for i:int in batch.instance_count:
		batch.set_instance_transform(i,Transform3D.IDENTITY)
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var n:MultiMeshInstance3D=MultiMeshInstance3D.new()
	n.multimesh=batch
	m.shader=preload("res://shaders/droplets.gdshader")
	m.set_shader_parameter("fire",fire)
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func climate(wet:float,sun:float,ash:float,time:float)->void:
	hills.set_shader_parameter("dawn",sun)
	hills.set_shader_parameter("age",time)
	floor_mat.set_shader_parameter("wet",clampf(.6+wet*.4,0.,1.))
	drops.set_shader_parameter("rain",wet)
	embers.set_shader_parameter("gold",ash)
	falling.visible=wet>.002
	motes.visible=ash>.002
