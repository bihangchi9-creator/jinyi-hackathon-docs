shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Continuous skin. Vertex colours carry warmth, creases, occlusion and the
// nail bed. UV is a nail-local chart and UV2 is measured on the neutral hand.
uniform float ash = 0.;
uniform float tension = 0.;
uniform vec3 complexion = vec3(1.);
varying vec4 mask;
void vertex() {
	mask = COLOR;
}
float hash(vec2 a) {
	vec3 p = fract(a.xyx*vec3(.1127,.1091,.1039));
	p += dot(p,p.zxy+33.14);
	return fract((p.x+p.y)*p.z);
}
float noise(vec2 p) {
	vec2 a = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+1.),f.x),f.y);
}
void fragment() {
	vec2 m = UV2;
	float blot = .7*noise(m*73.)+.3*noise(m*137.);
	float pores = noise(m*1776.)-.5;
	float mottled = noise(m*382.)-.5;
	float ridges = sin(m.x*5118.+2.02*sin(m.y*611.))*sin(m.y*4071.+sin(m.x*123.));
	ridges *= 1.-smoothstep(.00013,.00064,max(fwidth(m.x),fwidth(m.y)));
	float stain = .57*blot+.29*noise(m*251.)+.14*pores;
	float woodsmoke = smoothstep(.579,.826,stain)*(.136+.46*ash);
	vec3 dye = mix(vec3(.337,.156,.085),vec3(.378,.162,.09),blot);
	dye = mix(dye,vec3(.371,.102,.055),mask.r*.65);
	dye *= (1.-.46*mask.b-.42*mask.g-woodsmoke)*(.978+.047*pores+.066*mottled+.027*ridges);
	dye = mix(dye,dye*vec3(.473,.581,.676),ash*.93);
	float rim = 1.-clamp(abs(dot(normalize(NORMAL),VIEW)),0.,1.);
	// Flush curved nails with a translucent base, crescent, short worn edge
	// and a narrow groove. No disc sits on top of the finger.
	float shape = pow(abs(UV.x),2.8)+pow(abs(UV.y),2.36);
	float aa = clamp(fwidth(shape)*.68,.054,.25);
	float nail = (1.-smoothstep(.914-aa,.914+aa,shape))*smoothstep(.38,.79,mask.a);
	float bed = (1.-smoothstep(.93,1.49,shape))*mask.a;
	float line = smoothstep(.56,1.15,shape)*bed;
	float end = 1.-smoothstep(-.831,-.693,UV.y-.205*UV.x*UV.x);
	float base = smoothstep(.564,.819,UV.y-.47*UV.x*UV.x);
	vec3 shell = mix(dye,vec3(.57,.32,.203)*(1.-ash*.33),.393+.33*end+.16*base);
	shell *= .95+.078*blot+.018*pores;
	dye *= 1.-.419*line;
	dye = mix(dye,shell,nail);
	dye *= .91+.04*(1.-tension);
	float manual = .69+.28*clamp(dot(normalize(NORMAL),normalize(vec3(-.47,.74,.23)))+.35,.0,1.);
	ALBEDO = dye*manual*complexion;
	ROUGHNESS = clamp(.698-.243*nail+.08*mottled+.049*pores,.32,.816);
	SPECULAR = .204+.132*nail;
	EMISSION = dye*(.089+.085*rim*rim)*vec3(1.,.759,.67);
	RIM = .137;
	RIM_TINT = .54;
}
