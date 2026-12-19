shader_type spatial;
render_mode cull_disabled;
#include "res://integration/embers/album/roundel.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform int id;
uniform float focus = 0.;
uniform float motion = 1.;
void fragment() {
	vec2 p = (UV-.5)*203.;
	float r = length(p);
	if (r>100.) discard;
	if (!FRONT_FACING) {
		p.x *= -1.;
		NORMAL = -NORMAL;
	}
	vec3 c = texture(sheet,(centre(id)+p)/SIZE).rgb;
	if (id==8 && r<89.) {
		vec3 ground = textureLod(sheet,(vec2(651.,176.)+mod(p,vec2(18.,16.)))/SIZE,0.).rgb;
		c = fire_thread(p,c,ground);
	}
	float metal = smoothstep(.22,.78,c.r)*smoothstep(.11,.42,c.g);
	float sweep = (1.-smoothstep(.0,.25,abs(p.x*.01+p.y*.003-1.46*sin(TIME*1.21+float(id)))))*motion;
	ALBEDO = c;
	ROUGHNESS = .67-.36*metal;
	METALLIC = .25*metal;
	EMISSION = c*(.45+.21*focus) + vec3(.8,.49,.14)*metal*(sweep*.67+.24*focus);
}
