shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://museum/grain.gdshaderinc"
#include "res://museum/sweep.gdshaderinc"

uniform float amount : hint_range(0.0,1.0) = 0.0;
varying float brightness;

void vertex() {
	float seed = COLOR.r;
	float phase = TIME*(1.6+seed*1.2) + seed*190.71;
	float age = -boundary(VERTEX,amount)/(.44+seed*.31);
	brightness = smoothstep(-.06,.05,age)*(1.0-smoothstep(.15,.95,age));
	brightness *= (.79+.21*sin(phase*3.7))*smoothstep(.0,.12,amount);
	float width = (.006+.014*seed)*brightness;
	VERTEX += vec3(.07*age*sin(phase),.31*age+.026*sin(phase),.04+.09*age);
	VERTEX.xy += (UV-.5)*width*vec2(1.0,1.6);
}

void fragment() {
	float d = length(UV-.5);
	ALBEDO = vec3(3.4,1.51,.31)*brightness;
	ALPHA = 1.0-smoothstep(.06,.48,d);
}
