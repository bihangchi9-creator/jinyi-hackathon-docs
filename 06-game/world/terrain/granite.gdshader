shader_type spatial;
#include "res://world/materials/surface.gdshaderinc"
uniform sampler2D granite : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D granite_n : repeat_enable, filter_linear_mipmap;
uniform sampler2D granite_arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D lichen : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D lichen_n : repeat_enable,filter_linear_mipmap;
uniform sampler2D strata : source_color, repeat_enable,filter_linear_mipmap;
varying vec3 axis;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
vec3 stone_texture(sampler2D tex, vec3 pos, vec3 blend) {
	return texture(tex,pos.zy).rgb*blend.x+texture(tex,pos.xz).rgb*blend.y+texture(tex,pos.xy).rgb*blend.z;
}
void fragment(){
	vec3 w = pow(abs(axis),vec3(3.));
	w /= max(.0001,w.x+w.y+w.z);
	vec3 p = wp*vec3(.324,.43,.324);
	float stain=texture(weather,p.xz*.45+wp.y*.05).r;
	vec3 rock = stone_texture(granite,p*1.43,w);
	vec3 face = stone_texture(strata,p*.51,w);
	vec3 patina = stone_texture(lichen,p*1.75,w);
	float presence=smoothstep(.42,.82,stain+axis.y*.23);
	float g = (lum(rock)*.81+.032)*.62+lum(face)*.49;
	vec3 color = mix(vec3(g)*vec3(.95,1.,1.014),patina*vec3(.88,.92,.74),presence*.64);
	color=mix(color,color*vec3(.56,.67,.29),smoothstep(.52,.92,stain)*max(.0,axis.y));
	float tide = 1.-smoothstep(1.42,1.72,wp.y);
	float wet=tide*(1.-smoothstep(16.,22.,length((wp.xz-vec2(28.,18.))*vec2(1.,.63))));
	ALBEDO = color * COLOR.r * shade(wp.xz,TIME)*(1.-.37*wet);
	ROUGHNESS=.86-.54*wet;
	vec3 nm = texture(granite_n,p.xz*1.43+p.y*vec2(.27,.75)).rgb-.5;
	NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(nm.x,nm.y,nm.x*.75,.0)).xyz*.76);
	SPECULAR=.28;
}
