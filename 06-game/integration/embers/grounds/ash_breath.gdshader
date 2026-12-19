shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform float clock;
uniform float density;
uniform float phase;
void vertex(){
	vec3 eye=INV_VIEW_MATRIX[3].xyz-MODEL_MATRIX[3].xyz;
	vec3 side=normalize(cross(vec3(.0,1.,.0),eye+vec3(0.,0.,.0002)));
	VERTEX=side*VERTEX.x+vec3(.0,VERTEX.y,.0);
}
void fragment(){
	float h=1.-UV.y;
	vec2 p=vec2(UV.x,h);
	vec2 stream=vec2(.045, .133)*clock;
	vec2 uv=p*.74-stream+vec2(phase,phase*.76);
	float a=texture(weather,uv*.96).r;
	float b=texture(weather,uv*1.99+vec2(a*.554,h*.341-clock*.062)).r;
	float c=texture(weather,uv*4.1+.393*vec2(b,a)+vec2(.0,.135*clock)).r;
	float d=texture(weather,uv*9.3+vec2(b,.28*c)).r;
	float y=.52*a+.28*b+.17*c+.052*d;
	float x=abs(p.x-.473+.177*(a-.5)-.16*(p.y-.43));
	float edge=smoothstep(.0,.24,h)*(1.-smoothstep(.5,.982,h))*(1.-smoothstep(.09,.477,x));
	float mass=smoothstep(.196,.658,y+.143*edge-.42*x);
	vec3 soot=mix(vec3(.024,.013,.017),vec3(.139,.091,.071),.62*a+.38*c);
	float glow=(1.-smoothstep(.13,.648,h))*smoothstep(.28,.69,y);
	ALBEDO=soot+vec3(.49,.095,.016)*glow;
	ALPHA=mass*edge*density*smoothstep(.18,1.28,-VERTEX.z);
}
