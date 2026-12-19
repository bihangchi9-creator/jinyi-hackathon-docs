shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float clock;
uniform float strength;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float height=1.-UV.y;
	float x=(UV.x-.5)+.16*height*sin(height*6.7-clock*2.)-.137*height;
	float w=.081+.092*height;
	float a=exp(-pow(abs(x/w),2.));
	float b=exp(-pow(abs((x+.113*sin(height*9.-clock*3.))/.116),2.));
	float stripes=sin(clock*4.7-22.*height+16.*x)*.28+.72;
	ALBEDO=vec3(1.,.926,.802);
	ALPHA=(a+.51*b)*stripes*.127*strength*smoothstep(.0,.13,height)*(1.-smoothstep(.2,1.,height));
}
