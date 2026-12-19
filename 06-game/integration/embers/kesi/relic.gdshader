shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://integration/embers/kesi/brocade.gdshaderinc"
#include "res://integration/embers/kesi/singe.gdshaderinc"
#include "res://integration/embers/kesi/selvedge.gdshaderinc"

uniform float scorch;
uniform bool reconstruction = false;
uniform float curl = 0.;
void vertex() {
	if (curl>.001) {
		float a = (VERTEX.z+.2475)*curl;
		float sn = sin(a);
		float cs = cos(a);
		VERTEX.yz += vec2(1.-cs, sn-a)/curl;
		NORMAL.yz = mat2(vec2(cs,-sn),vec2(sn,cs))*NORMAL.yz;
	}
}
void fragment() {
	vec2 m = cut_length(UV);
	vec4 ink = silk_piece(m);
	vec3 g = yarn_grain(m);
	float gilt = ink.a;
	float scar;
	float drift;
	vec3 dye = ink.rgb;
	float age = dapple(m*21.)*.37+dapple(m*7.1)*.63;
	vec3 yarn = vec3(.386,.244,.12);
	dye = mix(dye,yarn,reconstruction ? .012 : .041+.106*age);
	bool missing = singed(m,scorch,dye,scar,drift);
	vec3 tilt = normalize(dFdx(VERTEX)+vec3(.000001))*.052*g.x+normalize(dFdy(VERTEX)+vec3(.000001))*.062*g.y;
	float split = smoothstep(.741,.981,UV.x)*(.0015+.003*sin(m.y*412.)+.004*drift);
	if (missing || UV.x>1.-split) {
		discard;
	}
	gilt *= 1.-scar;
	if (reconstruction) {
		dye *= mix(vec3(1.08,1.039,.911),vec3(1.28,.63,.51),smoothstep(.18,.48,dye.r-dye.g));
		dye += vec3(.076,.043,.016)*gilt;
	}
	ALBEDO = dye*(.77+.132*age+g.z*.73);
	NORMAL = normalize(NORMAL+tilt);
	ROUGHNESS = clamp(.748-.293*gilt+.18*scar+.057*g.y,.38,.965);
	SPECULAR = .217+.12*gilt;
	METALLIC = .229*gilt;
}
