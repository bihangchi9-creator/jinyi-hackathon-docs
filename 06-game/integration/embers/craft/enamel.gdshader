shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D lotus : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

void fragment() {
	vec3 tint = texture(lotus,UV).rgb;
	// Raised gilt ridges catch the window, the blue body carries the warm reflected wick.
	float gilt = smoothstep(.025,.29,tint.r - tint.b) * smoothstep(.025,.22,tint.g);
	ALBEDO = tint*vec3(.93,.91,.85);
	METALLIC = mix(.038,.48,gilt);
	ROUGHNESS = mix(.37,.295,gilt);
	SPECULAR = .36;
	if (!FRONT_FACING) {
		ALBEDO *= vec3(.66,.54,.45);
		ROUGHNESS = .78;
		METALLIC = .03;
	}
}
