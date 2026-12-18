shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D plate : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float index = -1.;
uniform float focus = 0.;

void fragment() {
	vec2 st = UV;
	vec2 p = UV - .5;
	if (index >= 0.) {
		st.x = .499 * UV.x + .5 * index + .0005;
		vec3 paint = texture(plate, st, -.48).rgb;
		float edge = smoothstep(.33, .53, max(abs(p.x), abs(p.y)));
		ALBEDO = paint * (.69 + .52 * focus) * (1. - .37 * edge);
	} else {
		st.x = UV.x * .87 + .028;
		vec3 paint = texture(plate, st).rgb;
		float mist = exp(-dot(p * vec2(1.8, 1.), p * vec2(1.8, 1.)) * 3.);
		float ink = .32 + .75 * mist + .25 * focus;
		float title = distance((UV - vec2(.383, .37)) * vec2(6.4, 2.4), vec2(0.));
		float patina = .8 - .48 * smoothstep(.24, .48, p.x);
		patina *= 1. - .73 * focus * (1. - smoothstep(.20, .87, title));
		patina *= 1. - .79 * smoothstep(.865, .921, UV.y);
		ALBEDO = paint * vec3(.65,.89,.98) * ink * patina;
	}
}
