shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_disabled;
#include "res://world/sky/memory.gdshaderinc"
varying float visibility;
void vertex(){
	vec3 anchor = MODEL_MATRIX[3].xyz;
	float t = field_time(TIME)*.52+anchor.z*14.;
	vec3 travel = vec3(.24*field_time(TIME)+.15*sin(t*.6),.22*cos(t),-.083*field_time(TIME)+.16*sin(t+.64));
	vec3 delta = mod(anchor+travel-CAMERA_POSITION_WORLD+6.5,13.)-6.5;
	float d = length(delta);
	float size = .006+.006*fract(anchor.z*.64);
	visibility = (1.-smoothstep(3.35,6.35,d))*smoothstep(1.,2.3,d)*(.43+.31*sin(t*2.+anchor.x));
	MODELVIEW_MATRIX = mat4(vec4(1.,0.,0.,0.),vec4(0.,1.,0.,0.),vec4(0.,0.,1.,0.),VIEW_MATRIX*vec4(CAMERA_POSITION_WORLD+delta,1.));
	VERTEX *= size;
}
void fragment(){
	float falloff = 1.-smoothstep(.04,.49,length(UV-.5));
	ALPHA = clamp(falloff*visibility,0.,1.);
	ALBEDO = vec3(.71,.63,.41);
	ROUGHNESS = 1.;
}
void light(){
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * ALBEDO * (.13+.53*pow(max(0.,dot(-VIEW,LIGHT)),2.));
}
