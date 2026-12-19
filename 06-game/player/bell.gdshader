shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float glow = .0;
varying vec3 p;
varying vec4 casting;
void vertex() {
	p = VERTEX;
	casting = COLOR;
}

float cell(vec2 x) {
	vec3 a = fract(x.xyx*vec3(.1081,.1037,.0973));
	a += dot(a,a.zyx+19.7);
	return fract((a.x+a.y)*a.z);
}
float tarnish(vec2 q) {
	vec2 f = fract(q);
	vec2 i = floor(q);
	f = f*f*(3.-2.*f);
	return mix(mix(cell(i),cell(i+vec2(1.,0.)),f.x),mix(cell(i+vec2(0.,1.)),cell(i+1.),f.x),f.y);
}
void fragment() {
	vec2 v = p.xy+p.z*vec2(1.19,.721);
	float body = tarnish(v*124.)*.55+tarnish(v*282.)*.345+tarnish(v*703.)*.218;
	float specks = tarnish(v*1189.);
	float polished = casting.a;
	float oxide = smoothstep(.524,.809,body+.11*specks-.17*polished);
	vec3 base = pow(casting.rgb,vec3(2.14));
	base *= .351+.163*body+.101*specks+.23*polished;
	vec3 color = mix(base,vec3(.012,.024,.017),oxide*.74);
	float rim = 1.-clamp(abs(dot(normalize(NORMAL),VIEW)),0.,1.);
	float edge = rim*rim*rim;
	float chisel = sin(4907.*p.y)*.014*(1.-smoothstep(.00021,.00071,fwidth(p.y)));
	ALBEDO = color*(1.+chisel+.092*edge);
	METALLIC = mix(.689+.19*polished,.24,oxide);
	SPECULAR = .269;
	ROUGHNESS = clamp(.513-.107*polished+.087*specks+.173*oxide+chisel,.348,.824);
	EMISSION = base*(.078+.103*edge+.107*glow)+vec3(.027,.017,.006)*polished*(.2+edge);
}
