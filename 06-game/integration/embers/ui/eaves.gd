extends Node3D
## The near loom and the lit frame are a painted foreground. The open
## window looks into the very same hall the keeper will walk through.
var frame:=TextureRect.new()
var material:=ShaderMaterial.new()
var rung:=false
var pulse:=0.

func mount() -> void:
	material.shader=preload("res://integration/embers/ui/morning_window.gdshader")
	frame.texture=preload("res://integration/embers/ui/morning_window.png")
	frame.material=material
	frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.show_behind_parent=true

func drift(s:Node3D,active:bool) -> void:
	var m:Node3D=s.m
	if not frame.get_parent(): m.hud.add_child(frame)
	frame.visible=active
	if not active:
		rung=false
		return
	var rect:Vector2=m.hud.size
	var span:=maxf(rect.y,rect.x*9./16.)
	frame.size=Vector2(span*16./9.,span)
	frame.position=(rect-frame.size)*.5
	var t:float=m.age if not m.hud.reduce else 1.32
	material.set_shader_parameter(&"morning",t)
	pulse=lerpf(pulse,1. if m.hud.hover in ["continue","start"] else .0,.082)
	material.set_shader_parameter(&"invitation",pulse)
	if not rung and m.age>.72:
		rung=true
		m.cue(&"bell",.196)
	var dim:WorldEnvironment=s.eras.sky
	var sun:DirectionalLight3D=dim.get_node("Sun")
	sun.rotation_degrees=Vector3(-24.,52.,0.)
	sun.light_color=Color("ffe6c8")
	sun.light_energy=2.18
	dim.environment.ambient_light_color=Color("91b7db")
	dim.environment.ambient_light_energy=.426
	dim.environment.volumetric_fog_density=.0041
	dim.environment.fog_light_color=Color("ecbe90")
	dim.environment.fog_density=.0038
	dim.environment.tonemap_exposure=1.036
	dim.sky_mat.set_shader_parameter("sun_dir",sun.global_basis.z.normalized())
	dim.sky_mat.set_shader_parameter("horizon",Color("f1bd82"))
	dim.sky_mat.set_shader_parameter("zenith",Color("52667a"))
