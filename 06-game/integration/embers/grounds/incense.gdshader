shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
global uniform float recollection_time;
void vertex() {
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(MODEL_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment() {
	float t=recollection_time;
	float h=1.-UV.y;
	float x=UV.x-.5;
	float f=h*11.-t*1.13;
	float gust=h*(.136*sin(f)+.053*sin(2.31*f+.93*t)+.204*h);
	float w=.005+h*.062;
	float a=(x-gust)/w;
	float b=(x-gust-.087*h*sin(2.*f))/w;
	ALBEDO=vec3(.8,.768,.674);
	ALPHA=(.129*exp(-a*a)+.052*exp(-b*b))*(1.-smoothstep(.04,.931,h))*smoothstep(.0,.034,h);
}
