shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 local;

void vertex() { local = VERTEX; }
void fragment() {
	float edge = 1. - clamp(dot(VIEW, NORMAL), 0., 1.);
	float end = smoothstep(.026, .14, abs(local.y + .071));
	float warm = .6 * end + .4 * edge;
	float fold = .92 + .08 * sin(62. * atan(local.z, local.x));
	ALBEDO = mix(vec3(1.75, 1.14, .55), vec3(.58, .16, .029), warm) * fold;
	ALPHA = .67 + .29 * warm;
}
