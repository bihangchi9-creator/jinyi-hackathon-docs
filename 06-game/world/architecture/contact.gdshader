shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void fragment(){
	vec2 p = UV*2.-1.;
	float d = dot(p,p);
	float ink = exp(-5.*d);
	ALBEDO = vec3(.013,.007,.006);
	ALPHA = ink*.67*(1.-smoothstep(.46,1.,d));
}
