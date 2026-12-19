shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float clock;
uniform float heat;
void vertex(){
	float tick=fract(COLOR.r+clock*(.476+COLOR.g*.36));
	float a=tick*11.+COLOR.b*6.283;
	VERTEX+=vec3(.122*sin(a)+tick*.47,-tick*tick*5.8,.206*cos(a)+.52*tick);
	COLOR.a=smoothstep(.0,.061,tick)*(1.-smoothstep(.56,1.,tick));
}
void fragment(){
	ALBEDO=vec3(2.47,.39+.61*COLOR.g,.023);
	ALPHA=COLOR.a*heat*smoothstep(.16,.696,-VERTEX.z);
}
