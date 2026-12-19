extends WorldEnvironment
## Three live lighting studies. The player, terrain, sky seed and lens stay the same.
const Palette = preload("res://world/materials/palette.gd")
const HOURS := [
	# azimuth, altitude, sunlight, energy, skylight, fill, zenith, horizon, haze, air, mist, exposure
	[-114.0,24.0,"ffd5a1",2.1,"a6c8e9",0.66,"4474ad","ffdebd","9eb4ce",0.00255,0.008,1.13],
	[-41.0,41.0,"ffebcf",2.4,"b6cff1",0.64,"205398","c4def0","a8bdd9",0.00136,0.0027,1.01],
	[-153.0,16.0,"ffb269",3.2,"aabbdf",0.54,"47649a","ffb871","c1a4a0",0.00193,0.0078,1.15],
]
var sky_mat := ShaderMaterial.new()
var hour := 1
var inside := 0.0
var economy := false
var exposure := 1.0
var close_near := 0.

func _ready() -> void:
	environment = Environment.new()
	var sky := Sky.new()
	sky_mat.shader = preload("res://world/sky/firmament.gdshader")
	sky_mat.set_shader_parameter("weather",Palette.noise_texture())
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_white = 5.2
	environment.ssao_enabled = true
	environment.ssao_radius = 1.13
	environment.ssao_intensity = 2.7
	environment.ssao_detail = 0.76
	environment.ssao_light_affect = 0.13
	environment.fog_enabled = true
	environment.fog_sky_affect = 0.09
	environment.fog_sun_scatter = 0.18
	environment.volumetric_fog_enabled = true
	environment.volumetric_fog_length = 72.0
	environment.volumetric_fog_detail_spread = 2.0
	environment.volumetric_fog_ambient_inject = 0.10
	environment.volumetric_fog_sky_affect = 0.038
	environment.volumetric_fog_temporal_reprojection_enabled = true
	environment.volumetric_fog_temporal_reprojection_amount = 0.83
	environment.volumetric_fog_anisotropy = 0.59
	environment.volumetric_fog_albedo = Color("c0c8d4")
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 0.95
	environment.adjustment_contrast = 1.04
	$Sun.light_volumetric_fog_energy = 1.25
	set_hour(hour)

func set_hour(index: int) -> void:
	hour = clampi(index,0,HOURS.size()-1)
	var h: Array = HOURS[hour]
	$Sun.rotation_degrees = Vector3(-h[1],h[0],0)
	$Sun.light_color = Color(h[2])
	$Sun.light_energy = h[3]
	environment.ambient_light_color = Color(h[4])
	environment.ambient_light_energy = h[5]
	environment.fog_light_color = Color(h[8])
	environment.fog_density = h[9]*(1.46 if economy else 1.)
	environment.volumetric_fog_density = h[10]
	exposure = h[11]
	environment.tonemap_exposure = exposure
	sky_mat.set_shader_parameter("sun_dir",$Sun.global_basis.z.normalized())
	sky_mat.set_shader_parameter("zenith", Color(h[6]))
	sky_mat.set_shader_parameter("horizon", Color(h[7]))
	sky_mat.set_shader_parameter("glare", Color(h[2]))
	sky_mat.set_shader_parameter("brightness", 1.07 if hour != 2 else 0.81)
	sky_mat.set_shader_parameter("cover", [0.52,0.60,0.55][hour])

func _process(dt: float) -> void:
	var eye := get_viewport().get_camera_3d()
	if not eye:
		return
	var pos := eye.global_position
	var hall := maxf(absf(pos.x)-9.2,absf(pos.z+43.0)-5.7)
	var gate := maxf(absf(pos.x)-9.6,absf(pos.z+16.0)-1.4)
	var covered := smoothstep(-2.1,0.8,-minf(hall,gate))
	inside = lerpf(inside,covered,1.-exp(-dt*2.25))
	environment.tonemap_exposure = exposure*(1.0+inside*0.27)

func set_economy(on: bool) -> void:
	economy = on
	environment.volumetric_fog_enabled = not on
	environment.ssao_enabled = not on
	environment.fog_density = HOURS[hour][9]*(1.46 if on else 1.)
	_shadow_layout()

# The two locked tabletop views and the west bay have opaque backdrops.
# Render the same nearest split with the same texel density. There is no
# distant landscape behind them. Roaming and exterior shots need all four.
func close_view(near_plane: float) -> void:
	if close_near==near_plane:
		return
	close_near=near_plane
	_shadow_layout()

func _shadow_layout() -> void:
	var sun: DirectionalLight3D = $Sun
	if close_near>0. and not economy:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = lerpf(close_near,100.,sun.directional_shadow_split_1)
		RenderingServer.directional_shadow_atlas_set_size(2048,true)
	else:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = 66. if economy else 100.
		RenderingServer.directional_shadow_atlas_set_size(2048 if economy else 4096,true)

func _exit_tree() -> void:
	if close_near>0. and not economy:
		RenderingServer.directional_shadow_atlas_set_size(4096,true)
