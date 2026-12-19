shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://world/sky/memory.gdshaderinc"
uniform bool airborne = false;
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	float dist = length(CAMERA_POSITION_WORLD-p);
	float scale = 1.-smoothstep(19.,33.,dist);
	if (airborne) {
		float seed = fract(dot(p.xz,vec2(.1347,.387)));
		float t = fract(field_time(TIME)*(.049+seed*.04)+seed*13.9);
		float angle = seed*9.1+field_time(TIME)*(2.51+seed*1.61);
		float swing = angle+.45*sin(angle*2.23);
		mat2 r = mat2(vec2(cos(swing),sin(swing)),vec2(-sin(swing),cos(swing)));
		VERTEX.xy = r*VERTEX.xy;
		NORMAL.xy = r*NORMAL.xy;
		vec3 drift = vec3(4.87*t+.41*sin(angle),7.2*(1.-t)+.18*sin(angle*.67),-1.62*t+.36*cos(angle));
		scale *= smoothstep(.0,.13,t)*(1.-smoothstep(.77,1.,t));
		VERTEX = VERTEX*scale + inverse(mat3(MODEL_MATRIX))*drift;
	} else {
		VERTEX *= scale;
	}
}
void fragment() {
	float front = FRONT_FACING?1.:-1.;
	NORMAL *= front;
	float vein = 1.-smoothstep(.01,.058,abs(UV.x));
	float rib = pow(max(0.,cos(34.*UV.y-4.*abs(UV.x))),8.);
	vec3 leaf = pow(COLOR.rgb,vec3(2.2))*(.83+.41*vein+.15*rib);
	ALBEDO = leaf;
	ROUGHNESS = .81;
	BACKLIGHT = leaf*.45;
}
