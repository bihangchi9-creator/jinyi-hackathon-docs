extends RefCounted
## Incident lighting, in hall metres. No tweens. A cold source enters the
## south-east bay. An action never changes the sun azimuth to indicate guilt.
## The distant smoke belongs to the event, the wick and west fire belong to
## their individual objects. Removing one leaves the other two invariant.
# One origin, the coal leaving the basket. Each lens only chooses its
# field of view and the length of the interval shown on the strand.
const LENGTH := 16.
const WINDOW_LENGTH := 5.
const FIRST_FLAME := .333
const READABLE := 354
const IMPACT := LENGTH*.846
const OPEN_AT := 5.155
const END_AT := 15.475
const URGENCY := 1.62
const OPEN_DURATION := (END_AT-OPEN_AT)/URGENCY
var shaft: SpotLight3D
var spill: SpotLight3D
var field: Texture2D
var bound := false
var haze := 0.

static func fraction(seconds: float) -> float:
	return clampf(seconds/LENGTH,0.,1.)

static func pressed_at(t: float, pressing: bool) -> float:
	return smoothstep(FIRST_FLAME,.38,t)*(1.-.88*smoothstep(.671,.83,t) if pressing else 1.)

# Recessed light from the paper screen. Two narrower inner bars between
# stiles, wider frames on the bay boundaries. Mips soften the throw across
# the paving without drawing highlights on top of feet or intervening posts.
func _mullions() -> ImageTexture:
	var image := Image.create(384,384,false,Image.FORMAT_RGBA8)
	image.fill(Color.BLACK)
	for row in 10:
		for col in 12:
			var start := Vector2i(12+col*30,32+row*32)
			var side := 2 if col%4==0 else 0
			var edge := 2 if col%4==3 else 0
			var d := Vector2((col-5.5)/6.,(row-4.5)/5.)
			var centre := (1.-smoothstep(.52,1.18,d.length()))*(.823+.122*sin(.7*row+.35*col))
			for layer in 5:
				var inner := Vector2i(side+layer,layer)
				var area := Vector2i(30-side-edge-2*layer,32-2*layer)
				var v := centre*(.19+.195*layer)
				image.fill_rect(Rect2i(start+inner,area),Color(v,v,v))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func install(parent: Node3D) -> void:
	shaft = SpotLight3D.new()
	shaft.name = "SouthScreen"
	parent.add_child(shaft)
	shaft.position = Vector3(7.168,3.783,4.265)
	shaft.look_at(parent.to_global(Vector3(-.88,.23,-.53)))
	shaft.spot_range = 17.41
	shaft.spot_angle = 17.4
	shaft.spot_angle_attenuation = .254
	shaft.spot_attenuation = 1.48
	shaft.light_color = Color("b2d6f8")
	shaft.light_specular = .21
	shaft.light_volumetric_fog_energy = .063
	shaft.shadow_enabled = true
	shaft.shadow_bias = .035
	shaft.shadow_normal_bias = .87
	shaft.shadow_blur = 1.27
	field = _mullions()
	shaft.light_projector = field
	shaft.hide()
	# Soft sky at the west bay. Keep this fixed in the hall as the camera
	# moves past the wrists. The palms still cast shadows after the fire dies.
	spill = SpotLight3D.new()
	spill.name = "WestBaySkylight"
	parent.add_child(spill)
	spill.position = Vector3(-4.741,3.575,3.72)
	spill.look_at(parent.to_global(Vector3(-4.254,.451,-.59)))
	spill.spot_angle = 33.
	spill.spot_range = 8.6
	spill.spot_angle_attenuation = .62
	spill.spot_attenuation = 1.85
	spill.light_color = Color("c1d5e9")
	spill.light_specular = .34
	spill.light_volumetric_fog_energy = .062
	spill.shadow_normal_bias = .51
	spill.shadow_bias = .022
	spill.shadow_blur = 2.43
	spill.hide()

func light(stage: Node3D, smoke: float, enabled: bool, hold: bool, hours:float, dt:float) -> void:
	var eras: Node3D = stage.eras
	var sky: WorldEnvironment = eras.sky
	var env := sky.environment
	shaft.visible = enabled and not sky.economy
	spill.visible = enabled
	spill.shadow_enabled = not sky.economy
	if not enabled:
		if bound:
			bound = false
			sky.set_process(true)
			env.volumetric_fog_temporal_reprojection_enabled = true
			stage.light.light_color = Color("ffd9a3")
		return
	if not bound:
		bound = true
		sky.set_process(false)
	haze = clampf(smoke,0.,1.)
	var w := 1.-haze
	var p:Vector3=stage.to_local(stage.camera.global_position)
	var hall:=maxf(absf(p.x)-9.3,absf(p.z)-5.23)
	var loom:float=stage.east.inside(p)
	var covered:=smoothstep(-1.71,.85,-minf(hall,loom))
	sky.inside=lerpf(sky.inside,covered,1.-exp(-dt*2.83)) if dt>0. else covered
	var t:=clampf(hours/120.,0.,1.)
	var noon:=sin(PI*t)
	var dusk:=smoothstep(.62,1.,t)
	sky.exposure=1.109-.096*noon+.08*dusk-.159*haze
	env.adjustment_saturation=.94-.06*haze
	env.tonemap_exposure=sky.exposure*(1.+sky.inside*.277)
	env.volumetric_fog_temporal_reprojection_enabled=not hold
	env.volumetric_fog_density=.00715-.0037*noon+.0024*dusk+.009*haze
	env.volumetric_fog_albedo=Color("c0c8d4").lerp(Color("b59084"),haze)
	env.ambient_light_color=Color("abcaec").lerp(Color("aebee0"),dusk).lerp(Color("959eb6"),haze)
	env.ambient_light_energy=.437+.21*w-.038*dusk
	env.adjustment_saturation=.9+.052*w
	env.fog_light_color=Color("a6bdd2").lerp(Color("d6aa94"),dusk).lerp(Color("7d666a"),haze)
	env.fog_density=lerpf(.00267-.00118*noon,.018 if sky.economy else .0093,haze)
	env.fog_sky_affect=.086+.22*haze
	var sun:DirectionalLight3D=sky.get_node("Sun")
	sun.rotation_degrees=Vector3(-23.8-29.*noon+8.2*dusk,65.-137.*t,0.)
	sun.light_color=Color("ffd6a3").lerp(Color("ffeace"),noon).lerp(Color("ffa465"),dusk).lerp(Color("ffb680"),haze)
	sun.light_energy=.42+w*(1.89+noon*.19+dusk*.46)
	sky.sky_mat.set_shader_parameter("sun_dir",sun.global_basis.z.normalized())
	sky.sky_mat.set_shader_parameter("brightness",.43+.66*w-.159*dusk*w)
	sky.sky_mat.set_shader_parameter("cover",.43+.16*noon+.19*dusk)
	sky.sky_mat.set_shader_parameter("zenith",Color("595060").lerp(Color("456da3").lerp(Color("205399"),noon),w))
	sky.sky_mat.set_shader_parameter("horizon",Color("ffdebe").lerp(Color("c6ddf1"),noon).lerp(Color("ffb371"),dusk))
	sky.sky_mat.set_shader_parameter("glare",sun.light_color)
	shaft.look_at(stage.to_global(Vector3(-.86+3.7*t,.26,.18-2.52*t)))
	shaft.light_energy=(24.+67.*w)*(1.-.57*dusk)
	spill.light_energy=11.3+6.71*w
	stage.light.light_color=Color("cbd8e1").lerp(Color("c8b3b1"),haze)
	stage.light.light_energy=.713+.56*w
