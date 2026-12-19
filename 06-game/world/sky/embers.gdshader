shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform float clock = 0.;
uniform float burn = 0.;
uniform float since_ignition = 12.;
void vertex() {
	float phase = COLOR.r;
	float f = fract(phase+clock*(.14+.21*COLOR.g));
	VERTEX.y += f*4.4;
	VERTEX.x += f*.8+.35*sin(f*5.+22.*phase);
	VERTEX.z += .24*cos(12.*phase+f*8.);
	COLOR.a = smoothstep(0.,.13,f)*(1.-smoothstep(.61,1.,f));
	// A high drifting ember must already have had time to rise.
	COLOR.a *= smoothstep(.0,.12,since_ignition-f/(.14+.21*COLOR.g));
}
void fragment() {
	ALBEDO = vec3(4.1,.5+.79*COLOR.g,.058);
	ALPHA = burn*COLOR.a;
}
