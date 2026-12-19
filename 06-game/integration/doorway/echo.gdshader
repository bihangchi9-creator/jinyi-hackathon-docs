shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;
uniform float amount = 1.;
uniform float peel = 0.;
uniform float clock = 0.;
uniform vec3 cuff;
uniform vec3 axis;
varying float along;
varying float warp;
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz - cuff;
	along = dot(p,axis);
	warp = dot(p,vec3(.95,.23,-.38));
}
void fragment(){
	float rim = pow(clamp(1.-abs(dot(normalize(NORMAL),VIEW)),0.,1.),1.38);
	float fibre = sin(warp*510.+sin(along*31.)*2.-clock*4.);
	float edge = .253-peel*.7-along+.012*fibre;
	float ribbon = 1.-smoothstep(.0,.044,abs(edge));
	float pulse = pow(max(0.,cos(along*22.+clock*4.2)),6.);
	float stroke = smoothstep(.31,.95,fibre)*(1.-smoothstep(.004,.013,fwidth(warp)));
	ALBEDO = mix(vec3(.96,.34,.013),vec3(3.6,2.29,.34),rim+.26*stroke+.23*pulse+.71*ribbon);
	ALPHA = amount*(.57+.42*rim+.17*stroke+.13*pulse)*smoothstep(-.008,.014,edge);
}
