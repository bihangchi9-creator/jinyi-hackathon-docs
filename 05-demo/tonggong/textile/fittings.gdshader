shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 tint : source_color;
uniform float jade = 0.;
uniform float polish = 0.;

varying vec3 local;
void vertex() {
	local = VERTEX;
}

void fragment() {
	vec2 p = local.xy;
	float patina = .45 * sin(p.x * 35. + p.y * 7.) + .27 * sin(p.x * 68. + p.y * 89.);
	float brush = fract(52.982 * fract(dot(floor(p * 670.), vec2(.06711,.005837))));
	vec2 rim = min(UV, 1. - UV);
	float bevel = 1. - smoothstep(.0, .16, min(rim.x, rim.y));
	float shine = pow(clamp(dot(normalize(vec3(-.47,.03,.88)), NORMAL), 0., 1.), 33.);
	float fibre = .5 + .5 * cos(13.0 * p.y + 1.8 * patina);
	vec3 albedo = tint * (1.0 + .23 * patina + .13 * brush + .25 * jade * fibre);
	ALBEDO = albedo * .73;
	METALLIC = mix(.78, .12, jade);
	ROUGHNESS = .31 + .08 * brush - .05 * polish;
	float edge = .53 + .25 * sin(UV.y * 4.) + .19 * bevel;
	vec3 gleam = mix(vec3(1., .81, .49), vec3(.83, 1., .85), jade);
	EMISSION = albedo * (edge + polish * .31) + gleam * shine * (.45 - jade * .22);
}
