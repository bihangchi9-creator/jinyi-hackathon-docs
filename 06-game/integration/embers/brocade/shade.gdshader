shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 mulberry:source_color;
uniform float seed;
void fragment(){
	vec2 q = UV*vec2(2.44,1.91);
	vec2 f=fwidth(q);
	float reed=(1.-smoothstep(.002,.008,f.y))*.059*sin(q.y*593.);
	float fibre=(1.-smoothstep(.001,.006,f.x))*.067*sin(q.x*1168.);
	float fine=.036*sin(q.y*131.+seed)+.034*sin(q.x*98.);
	float knot=smoothstep(.45,.5,abs(fract(q.x*4.08)-.5));
	float end=min(UV.y,1.-UV.y);
	float joint=min(UV.x,1.-UV.x);
	float rim=smoothstep(.0,.18,joint)*smoothstep(.0,.16,end);
	float dye=.81+rim*.19+.093*cos(q.x*8.+q.y+seed)+fine+fibre+reed-.14*knot;
	ALBEDO=mulberry.rgb*dye;
	ROUGHNESS=.83;
	SPECULAR=.122;
}
