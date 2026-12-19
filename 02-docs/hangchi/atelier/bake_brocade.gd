extends SceneTree
## Authoring only. Pass a new output PNG after --. Keep the alpha channel
## unchanged in the importer: it contains gold coverage, not transparency.
const Sample = preload("res://integration/embers/sample.gd")
const SIZE := Vector2i(2048,2304)
const BAKE := """
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://integration/embers/kesi/brocade.gdshaderinc"
uniform sampler2D emblem : filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() {
	vec2 m = UV*vec2(.72,.8)+vec2(-.36,.112);
	vec2 p = (m-vec2(.0,.333))/.565;
	vec2 edge = vec2((.354-abs(m.x))/.705,1.);
	float jitter = dapple(vec2(m.x*337.,m.y*73.))-.5;
	vec2 at = p+vec2(.0023*jitter,.0006*yarn_grain(m).x);
	float mark = texture(emblem,at*1.55+.5).r;
	float gilt;
	float red;
	vec3 dye = cartouche(at,edge,mark,gilt,red);
	COLOR = vec4(sqrt(max(dye,vec3(.0))),gilt);
}
"""

func _initialize() -> void:
	root.unfocusable = true
	bake.call_deferred()

func bake() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or args[0].get_extension()!="png" or FileAccess.file_exists(args[0]) or DisplayServer.get_name()=="headless":
		push_error("Supply a new PNG path and a working GPU")
		quit(1)
		return
	var paper := SubViewport.new()
	paper.disable_3d = true
	paper.size = SIZE
	paper.use_hdr_2d = false
	paper.transparent_bg = true
	paper.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(paper)
	var field := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = BAKE
	mat.set_shader_parameter("emblem",Sample.make_emblem())
	field.material = mat
	field.size = SIZE
	paper.add_child(field)
	await process_frame
	await RenderingServer.frame_post_draw
	var plate := paper.get_texture().get_image()
	var gold := 0
	var dye := 0
	for x in range(3,SIZE.x,23):
		for y in range(7,SIZE.y,23):
			var c := plate.get_pixel(x,y)
			gold+=int(c.a>.5)
			dye+=int(c.r>.12 and c.a<.1)
	print("Proof ",plate.get_size()," gilt ",gold," ground ",dye)
	if gold<200 or dye<3000 or plate.get_size()!=SIZE:
		quit(2)
		return
	quit(plate.save_png(args[0]))
