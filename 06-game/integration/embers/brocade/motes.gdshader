shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://world/sky/memory.gdshaderinc"
varying float glow;
void vertex(){
	float phase = float(INSTANCE_ID)*148.11;
	float t=field_time(TIME)*.36;
	vec3 c=MODEL_MATRIX[3].xyz;
	c+=vec3(.296*sin(t+phase),.187*cos(t*1.15+phase*2.),.225*sin(t*.88+phase*4.));
	float r=.0028+.0016*sin(phase*4.33);
	vec4 point=VIEW_MATRIX*vec4(c,1.);
	float distance_to_camera=-point.z;
	glow=(.12+.38*pow(.5+.5*cos(t*5.21+phase),4.))*smoothstep(.3,1.83,distance_to_camera)*(1.-smoothstep(6.,11.,distance_to_camera));
	point.xy+=VERTEX.xy*r*max(1.,distance_to_camera*.37);
	POSITION=PROJECTION_MATRIX*point;
}
void fragment(){
	float w=1.-smoothstep(.05,.5,length(UV-.5));
	ALBEDO=vec3(1.,.754,.448);
	ALPHA=w*w*glow;
}
