extends Node3D
## A memory is sampled in either direction. Noise, sparks and light all
## use the same argument. No particle emitter continues on wall time.
const K = preload("res://world/architecture/study.gd")
const Palette = preload("res://world/materials/palette.gd")
var flame: Array[ShaderMaterial] = []
var halo: OmniLight3D
var cast: SpotLight3D
var ash: ShaderMaterial
var coals: ShaderMaterial
var fuel := 0.
var moment := 0.

func build(height: float, width: float, strength := 3.2, shadows := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7721
	for j in 6:
		var smoke := j==5
		var quad := QuadMesh.new()
		var h := height*(1.84 if smoke else rng.randf_range(.57,1.12))
		quad.size = Vector2(width*(2.05 if smoke else rng.randf_range(.46,.714)),h)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://world/sky/cinders.gdshader")
		mat.set_shader_parameter("weather",Palette.noise_texture())
		mat.set_shader_parameter("smoke",smoke)
		mat.set_shader_parameter("drape",true)
		mat.set_shader_parameter("base_offset",h*.5)
		mat.set_shader_parameter("phase",rng.randf_range(1.,93.))
		quad.material = mat
		flame.append(mat)
		var sheet := MeshInstance3D.new()
		sheet.mesh = quad
		sheet.position = Vector3((j-2.18)*width*.132 if not smoke else 0.,h*.5-.033,rng.randf_range(-.19,.089))
		sheet.extra_cull_margin = 1.6
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sheet)
	halo = OmniLight3D.new()
	halo.position = Vector3(0,.85,.37)
	halo.omni_range = 4.85
	halo.light_volumetric_fog_energy = .23
	halo.light_color = Color("ff8d4a")
	halo.light_specular = .32
	halo.light_energy = strength
	add_child(halo)
	halo.set_meta("peak",strength)
	if shadows:
		# From the burning hem across to the near doorleaf and the woman's
		# sleeves. One shadow map instead of six surrounding the altar.
		cast = SpotLight3D.new()
		cast.name = "RakingFirelight"
		add_child(cast)
		cast.spot_range = 4.21
		cast.spot_angle = 73.
		cast.spot_angle_attenuation = .468
		cast.spot_attenuation = 1.51
		cast.light_color = Color("ffb064")
		cast.light_specular = .3
		cast.light_volumetric_fog_energy = .21
		cast.shadow_enabled = true
		cast.shadow_normal_bias = .72
		cast.shadow_bias = .036
		cast.shadow_blur = 1.51
		cast.basis = Basis.looking_at(Vector3(1.,-.13,.146))
		var floor_fire := MeshInstance3D.new()
		floor_fire.name = "FallenCoals"
		coals = ShaderMaterial.new()
		coals.shader = preload("res://integration/embers/coals.gdshader")
		coals.set_shader_parameter("weather",Palette.noise_texture())
		var sheet := PlaneMesh.new()
		sheet.size = Vector2(2.15,1.522)
		sheet.material = coals
		floor_fire.mesh = sheet
		floor_fire.position = Vector3(.0,.023,.242)
		floor_fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(floor_fire)
	var dots := K.new()
	for i in 89:
		var p := Vector3(rng.randf_range(-width*.37,width*.37),.04,rng.randf_range(-.23,.24))
		dots.rod(p,p+Vector3(.004,rng.randf_range(.014,.049),.0),.005,.002,Color(rng.randf(),rng.randf(),0),3,false)
	ash = ShaderMaterial.new()
	ash.shader = preload("res://world/sky/embers.gdshader")
	var mesh := dots.attach(self,"ReturnSparks",ash)
	mesh.extra_cull_margin = 5.
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sample(0.,0.)

func sample(t: float, amount: float, ignition := .05, air:=.0) -> void:
	visible = amount>.001
	moment = t
	# Drift affects light and wisps. Never change ignition or spread.
	var age:=t-ignition
	t+=air
	fuel = amount
	var pulse := 1.+.081*sin(18.*t)+.073*sin(31.*t)+.083*sin(8.*t)
	halo.light_energy = float(halo.get_meta("peak"))*amount*pulse
	halo.position = Vector3(-.068+.119*sin(t*6.35),.24+amount*(.52+.086*sin(8.9*t)),.18+.057*cos(t*5.23))
	if cast:
		cast.position = Vector3(-.312+.103*sin(t*6.81),.26+amount*(.98+.154*sin(t*7.3)),.061+.07*sin(t*3.91))
		cast.light_energy = 3.46*smoothstep(.22,.95,amount)*pulse
		coals.set_shader_parameter("clock",t)
		coals.set_shader_parameter("spread",smoothstep(.17,2.94,age))
		coals.set_shader_parameter("burn",amount)
	if not visible:
		return
	var size := .03+.97*amount
	if cast and age<.417:
		size += .185*smoothstep(.018,.23,amount)*(1.-smoothstep(.1,.68,amount))
	# The billboard shader faces the active camera, so shrink its actual
	# geometry rather than the parent transform.
	for i in flame.size():
		flame[i].set_shader_parameter("clock",t)
		flame[i].set_shader_parameter("burn",smoothstep(0.,.321 if cast else .44,amount))
		flame[i].set_shader_parameter("height_factor",size)
	ash.set_shader_parameter("burn",amount)
	ash.set_shader_parameter("since_ignition",maxf(0.,age))
	ash.set_shader_parameter("clock",t)
