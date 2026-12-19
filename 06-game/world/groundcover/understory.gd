extends Node3D
const Land = preload("res://world/terrain/land.gd")
const Herbs = preload("res://world/groundcover/herbs.gd")
const SHADER = preload("res://world/groundcover/brush.gdshader")
const TILE := 14
const REACH := [42.,54.,67.]
var mats: Array[ShaderMaterial] = []
var models: Array[ArrayMesh] = []
var rng := RandomNumberGenerator.new()
var weather := FastNoiseLite.new()

func _ready() -> void:
	rng.seed = 2306
	weather.seed = 455
	weather.frequency = .127
	weather.fractal_octaves = 3
	for i in 3:
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("cutoff",REACH[i])
		material.set_shader_parameter("flex",[1.0,1.3,0.45][i])
		mats.append(material)
	models = [Herbs.new().tuft(mats[0]),Herbs.new().plume(mats[1]),Herbs.new().shrub(mats[2])]
	for u in range(-6,6):
		for v in range(-6,6):
			_patch(Vector3((u+.5)*TILE,0,(v+.5)*TILE))

func track(p: Vector3) -> void:
	for mat in mats:
		mat.set_shader_parameter("walker",p)

func _patch(center: Vector3) -> void:
	if absf(center.x)<19 and center.z < -23 and center.z >-54:
		return
	var positions := [[],[],[]]
	var count := 680 if absf(center.x)<15 or Land.basin(center.x,center.z)<1.4 else 302
	for j in count:
		var x := center.x+rng.randf_range(-.5,.5)*TILE
		var z := center.z+rng.randf_range(-.5,.5)*TILE
		if (x>13.5 and x<46.5 and absf(z-30.)<1.59) or Vector2(x-49.,z+43.).length_squared()<13.0 or Land.in_court(x,z) or Land.is_road(x,z) or (absf(x)<11.2 and absf(z+16.0)<3.2):
			continue
		var edge := absf(x) < 5.3 and z>-12.0 and z<76.0
		var path := Land.trail_distance(x,z)
		var field := weather.get_noise_2d(x,z)*.85+weather.get_noise_2d(3*x,3*z)*.32
		var water := Land.basin(x,z)
		var bank := water >.84 and water <1.07
		if water<.84 or (not edge and not bank and field<-.125) or path<.68:
			continue
		var height := Land.height(x,z)
		var kind := 0
		if rng.randf() < (0.24 if bank else .037) and field>-.11:
			kind = 1
		elif rng.randf()<.059 and not bank and (not edge or absf(x)>3.8) and path>1.65:
			kind = 2
		var size := rng.randf_range(.57,1.24)*(1.0+field*.58)
		size *= smoothstep(.60,1.85,path)
		if edge:
			size *= clampf(absf(x)-2.47,.3,1.22)
		if size < .22:
			continue
		var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3(size,size*rng.randf_range(.71,1.3),size))
		if (absf(x)<1.39 and absf(z+62.65)<2.) or Land.on_ledge(x,z) or (absf(absf(x)-3.38)<.89 and absf(z-70.)<1.24):
			continue
		positions[kind].append(Transform3D(basis,Vector3(x,height,z)-center))
	for kind in 3:
		if positions[kind].is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = models[kind]
		mm.instance_count = positions[kind].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,positions[kind][i])
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = mm
		batch.visibility_range_end = REACH[kind]+10.0
		batch.extra_cull_margin = .55
		if kind != 2:
			batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.position = center
		add_child(batch)
