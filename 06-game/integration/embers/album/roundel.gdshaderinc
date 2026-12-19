// One embroidered master for the loose hoops, the album and the picked seal.
// The ninth chapter keeps the very same red weft as the working loom.
uniform sampler2D weft : source_color, filter_linear_mipmap, repeat_disable;
const vec2 SIZE = vec2(1672.,941.);
vec2 centre(int id) {
	return vec2(400. + float(id % 4)*290., 231.+float(id / 4)*228.5);
}

vec3 fire_thread(vec2 p, vec3 cloth, vec3 linen) {
	float r = length(p);
	if (r > 88.) return cloth;
	vec4 red = texture(weft,p/176.+0.5);
	return mix(cloth,mix(linen,red.rgb,red.a),1.-smoothstep(85.,88.,r));
}
