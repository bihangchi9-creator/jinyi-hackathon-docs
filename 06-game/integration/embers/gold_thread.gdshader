shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;

uniform vec3 finger;
uniform vec3 knot;
uniform float phase;
uniform float taut = 0.;
uniform float energy = 1.;
uniform float width = 1.;
varying float strand;

vec3 curve(float t, float n) {
	vec3 span = knot - finger;
	float wave = t*(1.-t)*4.;
	vec3 lift = vec3(-.076,.193-.36*taut,.0)*min(2.9, length(span));
	vec3 p = finger + span*t;
	p -= lift*wave;
	vec2 curl = vec2(cos(t*9.+phase*.45+n*PI),sin(t*9.+phase*.45+n*PI));
	p.xy += (.012*sin(phase*1.8+t*17.)+curl*.053*n)*wave*(1.-taut*.85);
	return p;
}
void vertex() {
	strand = VERTEX.z;
	float t = UV.x;
	vec3 p = curve(t, strand);
	vec3 v = curve(t+.005, strand)-p;
	vec3 ribbon = normalize(cross(v,normalize(p))+.0000001);
	float w = max(.0015,min(.042,-p.z*.0077));
	VERTEX = p + ribbon * (UV.y*2.-1.) * w * width;
}
void fragment() {
	float d = abs(UV.y*2.-1.);
	float twine = exp(-d*7.)*.85+exp(-d*29.)*1.68;
	float bright = .62+pow(.5+.5*sin(UV.x*34.+phase*3.),18.)*2.;
	float moving = pow(.5+.5*cos(UV.x*321.+phase*4.),13.);
	float f = (1.-.73*strand) * energy;
	ALBEDO = vec3(2.9,1.36,.26) * bright * (1.+.32*moving) * f;
	ALPHA = twine * (1.-smoothstep(.74,1.,d)) * (.67+.33*taut);
}
