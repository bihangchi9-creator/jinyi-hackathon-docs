extends Node3D
## The distant fire has its own sources. None of these is the votive lamp
## or the western curtain. A saved local fire stays out, even in silhouette.
const K=preload("res://world/architecture/study.gd")
const Palette=preload("res://world/materials/palette.gd")
const FIRE=preload("res://world/sky/cinders.gdshader")
const PLUME=preload("res://integration/embers/jiashen/smoke.gdshader")
const GRIT=preload("res://integration/embers/jiashen/showers.gdshader")
# Root locations in metres relative to the hall landing. The distant group
# sits over the road, two near groups meet the wall and the gate eaves.
const SITES:=[
	[Vector3(29.,-1.,41.),27.,19.,.0],
	[Vector3(-20.,.0,51.),37.,23.,.48],
	[Vector3(-8.1,3.58,26.),17.1,12.,1.24],
	[Vector3(10.,3.63,26.46),15.,11.,1.8],
	[Vector3(-36.,-1.9,16.),29.,19.,2.46],
	[Vector3(1.3,4.21,28.32),20.,13.,3.94],
	[Vector3(31.,1.66,9.),23.,14.,2.11],
	[Vector3(-24.,-1.,-33.),29.,19.,3.76]]
var s:Node3D
var ash:=ShaderMaterial.new()
var soot:Array[ShaderMaterial]=[]
var flame:Array[ShaderMaterial]=[]
var start:=PackedFloat32Array()
var lamps:Array[OmniLight3D]=[]
var gleam:DirectionalLight3D
var strength:=.0
var clock_time:=.0
var onset:=.0
var roof_smoke:Array[ShaderMaterial]=[]
var spill:=OmniLight3D.new()

func setup(stage:Node3D) -> void:
	s=stage
	# A separate smoke column over the burning rafters. It can be
	# located from the courtyard without setting a rescued window alight.
	for i in 2:
		var fog:=ShaderMaterial.new()
		fog.shader=PLUME
		fog.set_shader_parameter("weather",Palette.noise_texture())
		fog.set_shader_parameter("seed",3.67+7.51*i)
		fog.set_shader_parameter("height",21.3-3.7*i)
		fog.set_shader_parameter("size",10.6-i*1.89)
		fog.set_shader_parameter("drift",Vector3(.65,.0,-.28))
		fog.set_shader_parameter("breeze",.68+i*.12)
		roof_smoke.append(fog)
		var sheet:=_sheet(fog,Vector3(-3.8+2.16*i,10.3,4.1-.62*i),Vector2.ONE)
		sheet.extra_cull_margin=32.
		sheet.sorting_offset=1.+i
	add_child(spill)
	spill.position=Vector3(-3.44,3.05,4.75)
	spill.light_color=Color("ff803e")
	spill.light_specular=.32
	spill.light_volumetric_fog_energy=.33
	spill.omni_range=7.8
	var rng:=RandomNumberGenerator.new()
	rng.seed=1644
	for i in SITES.size():
		var site:Array=SITES[i]
		var p:Vector3=site[0]
		for j in 2:
			var fog:=ShaderMaterial.new()
			fog.shader=PLUME
			fog.set_shader_parameter("weather",Palette.noise_texture())
			fog.set_shader_parameter("seed",rng.randf_range(.1,22.))
			fog.set_shader_parameter("height",site[1]*(1.-.26*j))
			fog.set_shader_parameter("size",site[2]*(1.-.27*j))
			fog.set_shader_parameter("breeze",.67+.29*j)
			fog.set_shader_parameter("drift",Vector3(.61,.0,-.32))
			soot.append(fog)
			var sheet:=_sheet(fog,p+Vector3(j*-.86,.0,j*.88),Vector2.ONE)
			sheet.extra_cull_margin=site[1]+9.
			sheet.sorting_offset=4.-j
		for j in 5:
			var blaze:=ShaderMaterial.new()
			blaze.shader=FIRE
			var w:float=site[2]*rng.randf_range(.26,.42)
			var h:float=w*rng.randf_range(.89,1.49)
			blaze.set_shader_parameter("weather",Palette.noise_texture())
			blaze.set_shader_parameter("drape",j%2==0)
			blaze.set_shader_parameter("base_offset",h*.5)
			blaze.set_shader_parameter("phase",rng.randf_range(.01,22.))
			var at:=p+Vector3((j-2)*w*.276,h*.5,rng.randf_range(-.91,-.38))
			_sheet(blaze,at,Vector2(w,h))
			flame.append(blaze)
			start.append(site[3]+j*.211)
	for p in [Vector3(-8.2,4.74,23.4),Vector3(9.2,4.69,23.2),Vector3(3.4,2.21,22.3),Vector3(-13.2,1.6,17.4)]:
		var light:=OmniLight3D.new()
		add_child(light)
		light.position=p
		light.light_color=Color("ff7837")
		light.omni_range=13.91
		light.light_volumetric_fog_energy=.68
		light.light_specular=.38
		lamps.append(light)
	gleam=DirectionalLight3D.new()
	add_child(gleam)
	gleam.rotation_degrees=Vector3(-13.1,-4.,.0)
	gleam.light_color=Color("ff7442")
	gleam.light_specular=.39
	gleam.light_volumetric_fog_energy=.0
	var dust:=K.new()
	for i in 1774:
		var u:=Vector3(rng.randf_range(-33.,14.),rng.randf_range(3.,14.),rng.randf_range(9.,41.))
		var tint:=Color(rng.randf(),rng.randf(),rng.randf())
		var k:=dust.verts.size()
		for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			dust.point(u,Vector3.BACK,tint,uv)
		dust.indices(k,k+1,k+2,k+3)
	ash.shader=GRIT
	var motes:=dust.attach(self,"SootOverTheWall",ash)
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.extra_cull_margin=39.
	hide()

func _sheet(mat:ShaderMaterial,p:Vector3,size:Vector2) -> MeshInstance3D:
	var quad:=QuadMesh.new()
	quad.size=size
	quad.material=mat
	var sheet:=MeshInstance3D.new()
	sheet.mesh=quad
	add_child(sheet)
	sheet.position=p
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.extra_cull_margin=2.1
	return sheet

func show_at(state:String,t:float,dt:float) -> void:
	var m:Node3D=s.m
	var third:bool=m.ledger.data.n==3 and m.day.impact_blocked and m.ledger.data.crossed
	var final_fire:=state=="truth"
	var prologue:bool=state in ["opening","history","collapse","rewind","unwind"] or m.ledger.data.n<=2
	var other:bool=(prologue or final_fire) and state!="title"
	var seconds:=t-(6.24 if third else 5.9)
	if state=="siege": seconds+=m.age
	if other and not third:
		seconds=t-.15
	if state=="unwind" and third:
		seconds+=10.27*(1.-smoothstep(.0,.45,m.rebuild))
	if state=="title" or not (third or other) or seconds<=0.:
		strength=.0
		onset=.0
		hide()
		return
	show()
	var speed:=smoothstep(.0,6.9,seconds)
	strength=speed*(1. if third else (.98 if final_fire else .62))
	# Don't snap wind and smoke back to frame zero when the keeper
	# catches up, pauses, unpauses or walks outside the door.
	if state=="day" and m.day.wait_scene and not m.day.frozen and not m.day.backward:
		onset+=dt*.91
	clock_time=seconds+onset
	var sky:WorldEnvironment=s.eras.sky
	var env:=sky.environment
	var amount:=strength
	var pulse:=1.+.142*sin(clock_time*8.)+.068*cos(clock_time*14.)
	var over_hall:=smoothstep(4.79,8.39,t) if other and not third else .0
	spill.visible=over_hall>.001
	spill.light_energy=over_hall*(2.49+.37*cos(17.6*clock_time))*pulse
	for plume in roof_smoke:
		plume.set_shader_parameter("since",maxf(.0,clock_time-3.44))
		plume.set_shader_parameter("density",over_hall*.94)
	var low:=Color("fc854a")*1.06
	sky.sky_mat.set_shader_parameter("horizon",Color("ffb371").lerp(low,amount))
	sky.sky_mat.set_shader_parameter("zenith",Color("625663").lerp(Color("241927"),amount))
	sky.sky_mat.set_shader_parameter("brightness",lerpf(.93-.50*s.eras.sky.inside,.534,amount))
	sky.sky_mat.set_shader_parameter("glare",Color("ffa066").lerp(Color("f75527"),amount))
	sky.sky_mat.set_shader_parameter("cover",.71-.28*amount)
	env.fog_light_color=env.fog_light_color.lerp(Color("995e52"),amount)
	env.fog_sky_affect=.19+.11*amount
	env.fog_density=lerpf(env.fog_density,.0066,amount)
	env.volumetric_fog_albedo=Color("bfa594").lerp(Color("d7835a"),amount)
	env.ambient_light_color=env.ambient_light_color.lerp(Color("b18c87"),amount)
	env.tonemap_exposure*=1.-.127*amount
	env.adjustment_saturation=.939-.098*amount
	gleam.light_energy=amount*.324*pulse
	for i in lamps.size():
		lamps[i].light_energy=amount*(3.41+cos(clock_time*17.+i)*.68)*pulse
	ash.set_shader_parameter("since",clock_time)
	ash.set_shader_parameter("strength",strength)
	for i in soot.size():
		var k:=soot[i]
		k.set_shader_parameter("since",maxf(.0,seconds-SITES[i/2][3])+onset)
		k.set_shader_parameter("density",smoothstep(.0,2.46,seconds-SITES[i/2][3])*(.95 if i%2==0 else .71))
	for i in flame.size():
		var a:=flame[i]
		var burn:=smoothstep(.0,2.37,seconds-start[i])
		a.set_shader_parameter("clock",clock_time*.71)
		a.set_shader_parameter("burn",burn)
		a.set_shader_parameter("height_factor",.17+.83*burn*(.95+.051*cos(i+clock_time*2.64)))
