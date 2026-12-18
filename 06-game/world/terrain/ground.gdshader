shader_type spatial;
render_mode diffuse_burley;
#include "res://world/materials/surface.gdshaderinc"

uniform sampler2D litter : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D litter_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D litter_arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D sand : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D sand_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D sand_arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D cliffs : source_color, repeat_enable, filter_linear_mipmap;

varying vec3 axis;
void vertex() { axis = NORMAL; wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 g = wp.xz;
	float blotch = texture(weather,g*0.038).r;
	float patch = texture(weather,g*0.135+0.25).r;
	vec2 a = vec2(g.x,-g.y)*0.325+vec2(0.14,0.205)*blotch;
	vec2 b = vec2(g.x,-g.y)*0.416+vec2(-0.05,0.12)*patch;
	vec3 soil = texture(sand,b).rgb;
	vec3 moss = texture(litter,a).rgb;
	float trail = smoothstep(0.18,0.78,COLOR.r+0.72*(patch-0.52));
	float moss_weight = smoothstep(0.30,0.67,blotch+0.5*(patch-0.5))*(1.-trail);
	float damp = smoothstep(0.03,0.94,COLOR.g+0.3*(blotch-0.5));
	vec2 slope = mix(texture(sand_n,b).xy,texture(litter_n,a).xy,moss_weight)*2.-1.;
	vec2 orm = mix(texture(sand_arm,b).xy,texture(litter_arm,a).xy,moss_weight);
	vec3 vegetation = mix(moss * vec3(0.57,0.65,0.41),moss*vec3(0.28,0.49,0.21),smoothstep(0.28,0.8,patch));
	vec3 earth = mix(soil*vec3(0.6,0.59,0.58),soil*vec3(1.14,1.0,0.83),trail);
	vec3 diffuse = mix(earth,vegetation,moss_weight);
	vec3 weight = pow(abs(axis),vec3(4.));
	weight /= max(.01,weight.x+weight.y+weight.z);
	vec3 stone = texture(cliffs,wp.zy*.098).rgb*weight.x+texture(cliffs,wp.xz*.098).rgb*weight.y+texture(cliffs,wp.xy*.098).rgb*weight.z;
	diffuse = mix(diffuse,mix(stone,vec3(lum(stone)),0.42)*0.69,COLOR.b);
	diffuse *= mix(0.70,1.15,patch)*shade(g,TIME);
	diffuse = mix(diffuse,diffuse*vec3(0.39,0.49,0.54),damp);
	ALBEDO = diffuse;
	NORMAL = up_normal(NORMAL,VIEW_MATRIX,slope*0.84);
	AO = clamp(orm.r*1.12,0.25,1.);
	ROUGHNESS = mix(clamp(orm.g,0.67,1.),0.34,damp);
	SPECULAR = mix(0.15,0.45,damp);
}
