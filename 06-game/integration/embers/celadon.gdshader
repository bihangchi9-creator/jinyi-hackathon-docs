shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
varying vec3 local;
uniform bool broken;
uniform float shine = 0.0;

void vertex() {
	local = VERTEX;
}

vec2 hash22(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.103,.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx+q.yz)*q.zy);
}

float crackle(vec2 uv) {
	vec2 c = floor(uv);
	vec2 p = fract(uv);
	vec2 near2 = vec2(5.);
	for (int i=-1; i<=1; i++) {
		for(int j=-1; j<=1; j++) {
			vec2 offset = vec2(float(i),float(j));
			vec2 d = offset + hash22(offset+c)-p;
			float l = dot(d,d);
			near2 = vec2(min(l,near2.x), min(max(l,near2.x),near2.y));
		}
	}
	float edge = sqrt(near2.y) - sqrt(near2.x);
	return 1. - smoothstep(.005,.026,edge);
}
void fragment() {
	vec3 glaze = pow(COLOR.rgb,vec3(2.10));
	float gilt = step(COLOR.g*1.19,COLOR.r);
	vec2 p = local.xy + vec2(.713,1.17)*local.z;
	float crazing = crackle(p*106.+sin(p.yx*263.)*.07);
	float coarse = (hash22(floor(p*728.)).x-.5)*.07;
	float f = pow(1.-clamp(abs(dot(normalize(NORMAL),VIEW)),.0,1.),3.);
	vec3 warm = vec3(1.,.67,.29);
	ALBEDO = glaze * (1. + coarse - .16*crazing);
	METALLIC = .06 + .76*gilt;
	ROUGHNESS = .22 + .041*crazing + coarse;
	CLEARCOAT = .63;
	CLEARCOAT_ROUGHNESS = .16;
	SPECULAR = .58;
	EMISSION = .052*glaze + vec3(.21,.373,.34)*f*.23 + (broken ? shine*warm*(.35*gilt+f*.5) : vec3(0.));
}
