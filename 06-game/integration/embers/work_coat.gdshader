shader_type spatial;
#define WORK_COAT
#include "res://integration/embers/sleeve_cut.gdshaderinc"

uniform bool indigo = false;
// Coarse, plain work cloth. Only the facing at the turned cuff is darker.
void fragment() {
	vec2 yarn = UV*vec2(339.,292.);
	vec2 weave = sin(yarn*TAU)*(1.-smoothstep(vec2(.16),vec2(.5),fwidth(yarn)));
	float nap = .033*weave.x*weave.y+.023*weave.x+.016*sin(TAU*(UV.x*17.+.83*UV.y));
	float t = UV.y+.0019*sin(TAU*UV.x*3.);
	float band = smoothstep(.894,.901,t);
	float seam = braid(abs(UV.x-.68-.018*t),.004);
	float fold = braid(t-.900,.0031)+braid(t-.980,.0032);
	float picks = UV.x*35.;
	float thread = (1.-smoothstep(.12,.54,fwidth(picks)))*smoothstep(.02,.32,sin(TAU*picks));
	float hem = braid(t-.964,.0024)*thread;
	vec3 walnut = vec3(.133,.048,.024);
	vec3 turnback = vec3(.092,.037,.019);
	vec3 pigment = indigo ? mix(vec3(.061,.089,.102),vec3(.029,.046,.057),band) : mix(walnut,turnback,band);
	pigment *= 1.-.47*smoothstep(.991,1.03,t);
	pigment += vec3(.034,.021,.012)*fold+vec3(.052,.031,.017)*hem;
	if (dot(NORMAL,VIEW)<0.) {
		NORMAL = -NORMAL;
	}
	float wrap = dot(normalize(NORMAL),normalize(vec3(-.68,.71,.25)));
	float wick = .765+.357*wrap;
	ALBEDO = pigment*wick*(.905+nap-.199*seam);
	ROUGHNESS = .892-.0252*fold;
	SPECULAR = .147;
	RIM = .048;
	RIM_TINT = .79;
	EMISSION = pigment*wick*.111;
}
