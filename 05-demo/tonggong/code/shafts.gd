extends MeshInstance3D
var mat:ShaderMaterial=ShaderMaterial.new()
func setup(source:Texture2D)->void:
	var q:QuadMesh=QuadMesh.new()
	q.size=Vector2(2.,2.)
	mesh=q
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin=30.
	mat.shader=preload("res://shaders/dawnlight.gdshader")
	mat.render_priority=4
	mat.set_shader_parameter("mist_map",source)
	material_override=mat

func illuminate(age:float,heat:float,amount:float)->void:
	mat.set_shader_parameter("age",age)
	mat.set_shader_parameter("warm",heat)
	mat.set_shader_parameter("power",amount)
