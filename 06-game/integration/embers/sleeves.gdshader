shader_type spatial;
#include "res://integration/embers/sleeve_cut.gdshaderinc"

void fragment() {
	vec2 p = vec2(UV.x*.53,UV.y*.564);
	vec2 yarn = p*vec2(639.,517.);
	vec2 weave = sin(yarn*TAU)*(1.-smoothstep(vec2(.16),vec2(.5),fwidth(yarn)));
	float nap = .033*weave.x*weave.y+.023*weave.x+.016*sin(TAU*(UV.x*17.+.83*UV.y));
	float t = UV.y+.0019*sin(TAU*UV.x*3.);
	float band = smoothstep(.894,.901,t);
	vec3 pigment = mix(vec3(.326,.0143,.0106),vec3(.156,.009,.009),band);
	float vine = braid(t-.934-.0102*sin(UV.x*TAU*12.),.0026);
	float line = braid(t-.892,.0026)+braid(t-.978,.0031);
	pigment = mix(pigment,vec3(.549,.269,.061),.675*line+.411*vine);
	pigment *= 1.-.52*smoothstep(1.,1.024,t);
	float facing = max(0.,dot(normalize(NORMAL),normalize(vec3(-.27,.56,.55))));
	float wick = .817+.198*facing;
	float seam = braid(abs(UV.x-.68-.018*t),.004);
	// Sparse, tone-on-tone diamond weave on the outer sleeve.
	vec2 repeat_at = abs(fract(p*vec2(29.,24.))-.5);
	float jacquard = braid(repeat_at.x+repeat_at.y-.39,.032);
	pigment *= 1.+.061*jacquard*(1.-band)*smoothstep(.0,.18,t);
	// Today's cotton coat uses the same elbow, with a plain ribbed cuff.
	if (jacket) {
		vec3 ochre = vec3(.502,.191,.0112);
		vec3 rib = vec3(.229,.096,.016);
		float cuff_line = braid(t-.894,.0066);
		pigment = mix(ochre,rib,band);
		pigment *= 1.-.33*(1.-smoothstep(-.08,.14,t))-.52*smoothstep(1.,1.024,t);
		pigment += vec3(.147,.084,.026)*cuff_line;
		seam = braid(abs(UV.x-.46-.047*t),.006);
		line = cuff_line;
	}
	ALBEDO = pigment*wick*(.905+nap-.199*seam);
	ROUGHNESS = .892-.09*line;
	SPECULAR = .147;
	RIM = .104;
	RIM_TINT = .79;
	EMISSION = pigment*(.046+.021*facing);
}
