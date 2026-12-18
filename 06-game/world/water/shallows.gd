extends Node3D
const Land = preload("res://world/terrain/land.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
var ripples := PackedVector4Array()
var next := 0
var active := false
var waves := ShaderMaterial.new()
var droplets := ShaderMaterial.new()
var splash := MultiMeshInstance3D.new()

func _ready() -> void:
	waves.shader = preload("res://world/water/waves.gdshader")
	waves.set_shader_parameter("weather",Palette.noise_texture())
	ripples.resize(8)
	ripples.fill(Vector4(0,0,4,0))
	waves.set_shader_parameter("steps",ripples)
	_pool("Pool",Vector2(7.,-10.),237,318)
	_pool("Spring",Vector2(-22.,74.),135,110)
	# One small batch of ballistic drops per footfall, asleep when both pools are still.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 17*ripples.size()
	var rng := RandomNumberGenerator.new()
	rng.seed = 68
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	droplets.shader = preload("res://world/water/splashes.gdshader")
	droplets.set_shader_parameter("pool_level",Land.WATER)
	splash.multimesh = mm
	splash.material_override = droplets
	splash.custom_aabb = AABB(Vector3(-24,1,-11),Vector3(74,3,106))
	splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	splash.visible = false
	add_child(splash)

func _pool(label: String, origin: Vector2, cols: int, rows: int) -> void:
	var lake := Kit.new()
	# Only wet cells and a small buried rim are drawn, keeping the shallows local.
	const CELL := .18
	for row in rows:
		for col in cols:
			var x := origin.x+col*CELL
			var z := origin.y+row*CELL
			var i := lake.verts.size()
			lake.point(Vector3(x,Land.WATER,z),Vector3.UP,Color.WHITE,Vector2(x,z))
			if col<cols-1 and row<rows-1 and Land.basin(x,z)<1.09:
				lake.indices(i,i+cols,i+cols+1,i+1)
	var sheet := lake.attach(self,label,waves)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.extra_cull_margin = .3

func disturb(at: Vector3, speed: float, landed: bool) -> void:
	ripples[next] = Vector4(at.x,at.z,0,1.8 if landed else clampf(speed*.26,.7,1.25))
	next = (next+1)%ripples.size()
	active = true

func _physics_process(delta: float) -> void:
	if not active:
		return
	active = false
	splash.visible = false
	for i in ripples.size():
		var wave := ripples[i]
		wave.z += delta
		if wave.z<.81: splash.visible = true
		if wave.z < 2.3:
			active = true
		ripples[i] = wave
	waves.set_shader_parameter("steps",ripples)
	waves.set_shader_parameter("disturbed",active)
	if splash.visible: droplets.set_shader_parameter("steps",ripples)
