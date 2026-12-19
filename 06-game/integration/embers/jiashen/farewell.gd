extends RefCounted
## End of the fifth morning. Only a matching down/up gesture on a focused
## game window may carry the present into the next scene. Never poll input
## as a substitute for release: OS focus changes also clear those states.
var m:Node3D
var whole:=false
var out_of_focus:=false
var pending:=.0
var reached:=.0
var recalled:=false
var heard:=false
var raise:=.0
var grip_motion:=.0
var steps:=.0
var last_weft:=.0
var stroke:=0
var after:=.0
var initial_azimuth:=.0
var initial_height:=.0
var initial_energy:=.0
var initial_dye:=Color.WHITE
const BLOW:=1.96
const SPAN:=4.24

func _init(main:Node3D) -> void:
	m=main

func begin() -> void:
	whole=false
	out_of_focus=false
	heard=false
	recalled=false
	pending=.0
	reached=.0
	steps=.0
	last_weft=.0
	stroke=0
	after=.0
	grip_motion=0.
	raise=0.
	m.rebuild=1.
	m.cue(&"silk_long",.43)

func catch_again() -> void:
	pending=.0
	out_of_focus=false
	m.tip=""

func interrupt() -> void:
	out_of_focus=whole or pending>.0
	pending=0.

func guidance() -> String:
	if pending>.0: return ""
	if not whole:
		if m.grip=="": return "按住右键或 Q，等最后一片屋瓦归位。"
		return "继续按住，等屋瓦归位。"
	if m.grip=="": return "大殿还在。准备好时，再按住右键或 Q，松手回到今日。"
	return "准备好了，松手回到今日。"

func release() -> void:
	if whole:
		if not out_of_focus: pending=.232
	elif m.age>BLOW+.11:
		m.tell(guidance(),3.1)

func tick(dt:float) -> void:
	var holding:bool=m.grip!=""
	grip_motion=move_toward(grip_motion,1. if holding or whole else .0,dt*1.94)
	if pending>.0:
		if m.get_viewport() is Window and not m.get_window().unfocusable and not m.get_window().has_focus():
			m.suspend()
			return
		pending=maxf(.0,pending-dt)
		if pending<=0.:
			m.enter("letgo")
			return
	if m.age<BLOW:
		m.rebuild=1.-smoothstep(.12,BLOW,m.age)
		return
	if not whole:
		var old:=raise
		raise=clampf(raise+dt*(1./SPAN if holding else -.42),.0,1.)
		m.rebuild=smoothstep(.0,1.,raise)
		if holding:
			if old<.15 and raise>=.15:
				m.cue(&"qing",.36)
				m.sound(&"stake",m.to_global(Vector3(.0,.0,10.91)),.56)
			if old<.32 and raise>=.32: m.cue(&"knock",.29)
			if old<.51 and raise>=.51:
				m.sound(&"hinge",m.to_global(Vector3(.0,.0,12.)),.6)
			if old<.644 and raise>=.644 and not heard:
				heard=true
				m.say("「大人，又要落雨了。」",2.54)
			if raise>=1.:
				whole=true
				m.tip=""
				m.touched=true
				m.rebuild=1.
				m.cue(&"bell",.3)
	if raise>.225:
		steps-=dt
		last_weft-=dt
		if steps<=.0:
			m.sound(&"step_stone_a" if int(after*2.)%2==0 else &"step_stone_b",m.to_global(Vector3(-2.37,-2.,15.)),.68 if after<3. else .305)
			steps=.506 if after<2.61 else 4.32
		if last_weft<=.0:
			var weight:=.429 if after<2. or after>9.52 else .232
			var east:Vector3=m.to_global(Vector3(7.18,-1.68,16.63))
			m.sound(&"wood_left" if stroke%2==0 else &"wood_right",east,weight)
			stroke+=1
			last_weft=1.26 if stroke%4!=3 else 3.72
		after+=dt
	if whole:
		reached+=dt
		if not recalled and reached>=1.36:
			recalled=true
			m.say("只要不松手，我就能留在昨天。",4.44)

func record(eras:Node3D) -> void:
	var sun:DirectionalLight3D=eras.sky.get_node("Sun")
	initial_azimuth=sun.rotation_degrees.y
	initial_height=sun.rotation_degrees.x
	initial_energy=sun.light_energy
	initial_dye=sun.light_color

func light(eras:Node3D,t:float) -> void:
	var sky:WorldEnvironment=eras.sky
	sky.set_process(false)
	var sun:DirectionalLight3D=sky.get_node("Sun")
	var u:=smoothstep(.0,1.,t)
	eras.seasons(t)
	eras.ash.hide()
	eras.beam_hit.collision_layer=0
	var autumn:=sin(PI*clampf(u*2.-.22,.0,1.))
	var snow:=sin(PI*clampf(u*2.64-1.42,.0,1.))
	var winter:=snow*snow
	sun.rotation_degrees=Vector3(lerpf(initial_height,-41.,u)+11.*winter,lerpf(initial_azimuth,-41.,u),0.)
	sun.light_color=initial_dye.lerp(Color("ffebcf"),u).lerp(Color("ffb476"),autumn*.83).lerp(Color("b8d8f6"),winter*.85)
	sun.light_energy=lerpf(initial_energy,2.4,u)-.874*winter
	sky.sky_mat.set_shader_parameter("sun_dir",sun.global_basis.z.normalized())
	sky.sky_mat.set_shader_parameter("horizon",Color("e7d3c4").lerp(Color("c4def0"),u))
	sky.sky_mat.set_shader_parameter("zenith",Color("426793").lerp(Color("205398"),u))
	sky.sky_mat.set_shader_parameter("brightness",1.063-.276*winter)
	sky.sky_mat.set_shader_parameter("glare",sun.light_color)
	sky.sky_mat.set_shader_parameter("cover",.608-.19*winter)
	var env:=sky.environment
	env.tonemap_exposure=lerpf(1.044,.93,u)
	env.fog_density=lerpf(.00245,.00136,u)+winter*.013
	env.fog_light_color=Color("aaafbe").lerp(Color("a8bdd9"),u).lerp(Color("cedeeb"),winter)
	env.volumetric_fog_density=lerpf(.0063,.0027,u)+winter*.009
	env.ambient_light_energy=lerpf(.62,.64,u)
	env.ambient_light_color=Color("b3c7e2").lerp(Color("b6cff1"),u)
	env.adjustment_saturation=.957+.114*autumn-.36*winter
