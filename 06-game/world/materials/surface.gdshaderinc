#include "res://world/sky/memory.gdshaderinc"
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
float shade(vec2 here, float t) {
	float w = texture(weather, here * 0.0021 - vec2(0.0021,-0.0008) * field_time(t)).r;
	return 1.0 - 0.19 * smoothstep(0.49,0.78,w);
}
float lum(vec3 col) { return dot(col,vec3(0.26,0.65,0.09)); }
vec3 up_normal(vec3 n, mat4 view, vec2 nm) {
	vec3 tangent = view[0].xyz;
	tangent = normalize(tangent-n*dot(n,tangent));
	return normalize(n + tangent*nm.x + cross(n,tangent)*nm.y);
}
