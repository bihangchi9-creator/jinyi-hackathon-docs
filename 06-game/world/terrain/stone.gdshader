shader_type spatial;
#include "res://world/materials/surface.gdshaderinc"
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stone_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stone_arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D patina : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D patina_n : repeat_enable, filter_linear_mipmap;
void vertex() { wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 uv = vec2(wp.x,-wp.z);
	vec2 p = uv*0.588+COLOR.rg*4.;
	vec2 s = uv*0.397;
	float patch = texture(weather,uv*0.14).r;
	float wet = texture(weather,uv*0.065+0.3).r;
	float edge = 1.-smoothstep(0.,0.061,min(UV.x,UV.y));
	float moss = smoothstep(0.47,0.85,patch+0.4*edge+0.12*abs(wp.x)-0.24);
	float damp = smoothstep(0.62,0.77,wet+0.17*(patch-0.5));
	vec3 base = texture(stone,p).rgb;
	float tone = lum(base);
	vec3 slab = mix(vec3(tone),base,0.19) * mix(vec3(0.91,1.0,1.09),vec3(1.23,1.16,1.0),COLOR.g);
	slab *= 0.57 + 0.74*COLOR.r;
	slab += smoothstep(0.56,0.86,patch)*vec3(0.048,0.042,0.031);
	vec3 growth = texture(patina,s).rgb*vec3(0.96,1.08,0.68);
	vec2 nm = mix(texture(stone_n,p).xy-0.5,texture(patina_n,s).xy-0.5,moss);
	vec2 arm = texture(stone_arm,p).rg;
	float grime = clamp(moss*0.84+edge*0.12,0.,1.);
	ALBEDO = mix(slab,growth,grime)*shade(wp.xz,TIME)*COLOR.b*(1.-damp*0.45);
	ROUGHNESS = clamp(arm.g*0.82+0.13-0.34*damp+0.21*edge,0.2,1.);
	AO = mix(1.,0.60,edge)*arm.r;
	NORMAL = up_normal(NORMAL,VIEW_MATRIX,nm*1.35);
	SPECULAR = 0.31;
}
