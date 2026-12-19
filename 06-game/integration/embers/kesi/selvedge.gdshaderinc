#include "res://integration/embers/kesi/chapter.gdshaderinc"
// Register the two short edges on the roll as well. The endpoints, braid
// and brocaded flames stay on the same warps when the cloth is carried.
uniform sampler2D plate : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
vec2 cut_length(vec2 uv) {
	return vec2((uv.x-.5)*.708,(uv.y-.46)*.819+.333);
}
vec4 silk_piece(vec2 m) {
	vec2 uv=(m+vec2(.36,.044))/vec2(.72,.82);
	vec3 base=texture(plate,uv).rgb;
	vec2 end=min(uv,1.-uv)*vec2(.72,.82)-vec2(.006,.0);
	float border=1.-smoothstep(.019,.026,min(end.x,end.y));
	float thread=.092+border*.631*smoothstep(.068,.37,base.g);
	return swatch(vec4(base,thread),m);
}
