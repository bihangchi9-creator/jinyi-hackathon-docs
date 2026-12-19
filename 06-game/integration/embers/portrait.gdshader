shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// The same warm half-light and contact colour as the hand. The colour mask
// carries small shadows below the fringe, nose, eyes and lower lip.
void fragment() {
	vec3 skin = pow(COLOR.rgb,vec3(2.16));
	float rim = 1.-clamp(abs(dot(normalize(NORMAL),VIEW)),0.,1.);
	float wrap = .69+.28*clamp(dot(normalize(NORMAL),normalize(vec3(-.47,.74,.23)))+.35,.0,1.);
	ALBEDO = skin*wrap*.937;
	SPECULAR = .179;
	ROUGHNESS = .743;
	EMISSION = skin*(.084+.079*rim*rim)*vec3(1.,.759,.67);
	RIM = .127;
	RIM_TINT = .54;
}
