extends RefCounted
## Shuran's palm uses the existing wrist contacts, sleeve and bell. No extra
## input or animation clock. Both left-hand nodes are mirrored by the game.
const PALM := preload("res://player/shuran_v11/palm.res")
const FINISH := preload("res://player/shuran_v11/dermis.gdshader")

static func equip(right: Node3D, left: Node3D, loom_left: Node3D, past_self: Node3D) -> void:
	if "--classic-palms" in OS.get_cmdline_user_args():
		return
	for wrist in [right, left, loom_left, past_self]:
		var hand = wrist.form
		var finish: ShaderMaterial = hand.pigment
		var ash = finish.get_shader_parameter("ash")
		var tension = finish.get_shader_parameter("tension")
		finish.shader = FINISH
		for channel in [&"dermis", &"detail", &"horn"]:
			finish.set_shader_parameter(channel, PALM.get_meta(channel))
		finish.set_shader_parameter("ash", ash)
		finish.set_shader_parameter("tension", tension)
		hand.palm.mesh = PALM
