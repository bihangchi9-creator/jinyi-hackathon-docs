extends MeshInstance3D
## A thread spans two positions in the actual scene. Its depth is tested
## against world geometry, and its end follows the animated bone or object.
const K = preload("res://world/architecture/study.gd")
var silk := ShaderMaterial.new()

func _ready() -> void:
	var k := K.new()
	for n in 2:
		for i in 121:
			var u := i/120.
			var j := k.verts.size()
			k.point(Vector3(u,0,n),Vector3.BACK,Color.WHITE,Vector2(u,0))
			k.point(Vector3(u,1,n),Vector3.BACK,Color.WHITE,Vector2(u,1))
			if i:
				k.indices(j-2,j-1,j+1,j)
	silk.shader = preload("res://integration/embers/gold_thread.gdshader")
	mesh = k.mesh(silk)
	visibility_range_end = 0.
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 30.
	hide()

func wind(a: Vector3, b: Vector3, turn: float, strength: float, light := 1., width := 1.) -> void:
	var end := to_local(b)
	visible = end.z<-.07 and light>.004
	if not visible:
		return
	silk.set_shader_parameter("finger",to_local(a))
	silk.set_shader_parameter("knot",end)
	silk.set_shader_parameter("phase",turn)
	silk.set_shader_parameter("taut",strength)
	silk.set_shader_parameter("energy",light)
	silk.set_shader_parameter("width",width)
