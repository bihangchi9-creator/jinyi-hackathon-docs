// A single drawing at different counts of silk per centimetre. This is
// always in the material's own reference frame, including the loose hem.
uniform sampler2D emblem : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

float vermilion(vec4 stitch) {
	return smoothstep(.523,.802,1.-stitch.g/max(.01,stitch.r))*stitch.a;
}

vec4 chapter(vec2 uv) {
	float pickup=sin(uv.y*174.8+sin(uv.x*53.))*sin(uv.y*73.);
	float seam=sin(uv.x*809.+.35*sin(uv.y*46.7));
	uv.x+=seam*.00066+.0017*sin(uv.y*581.+seam);
	float filament=sin(uv.y*1678.+.52*sin(uv.x*41.));
	filament*=1.-smoothstep(.0011,.0028,fwidth(uv.y));
	vec4 stitch=texture(emblem,uv);
	float red=vermilion(stitch);
	stitch.rgb*=mix(vec3(.796,.760,.731),vec3(.921,.864,.79),red);
	stitch.rgb*=.943+.083*pickup+.161*filament+.055*seam*(1.-smoothstep(.0009,.004,fwidth(uv.x)));
	return stitch;
}

vec4 swatch(vec4 cloth, vec2 m) {
	// No applique: the red weft and the surrounding twill share the same
	// ground. The occasional pales are tiny glimpses of the warp.
	vec2 uv=(m-vec2(.0,.333))/.302+.5;
	vec4 mark=chapter(uv);
	float twill=clamp(cloth.r/.52,.47,1.46);
	vec3 dye=mark.rgb*(.32+.78*twill);
	return vec4(mix(cloth.rgb,dye,mark.a),mix(cloth.a,.026,mark.a));
}
