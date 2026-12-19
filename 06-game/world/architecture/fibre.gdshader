shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float glow = 0.;
uniform float metal = 0.;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float hash(vec2 p) {
	vec3 q = fract(p.xyx*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float grain(vec2 p) {
	vec2 t = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(t),hash(t+vec2(1,0)),f.x),mix(hash(t+vec2(0,1)),hash(t+1.),f.x),f.y);
}
void fragment() {
	vec2 p = local.xy+vec2(.53,1.17)*local.z;
	vec2 uv = p*385.;
	vec2 thread = sin(uv*TAU)*(1.-smoothstep(vec2(.2),vec2(.57),fwidth(uv)));
	float texture = (grain(p*44.)-.5)*.19+(grain(p*151.)-.5)*.13;
	texture += (.55*thread.x+.3*thread.y+thread.x*thread.y)*.09;
	vec3 dye = pow(COLOR.rgb,vec3(2.12));
	float rim = pow(clamp(1.-abs(dot(normalize(NORMAL),VIEW)),0.,1.),3.);
	float wrap = dot(normalize(NORMAL),normalize(vec3(-.68,.71,.25)));
	float shade = .73+.41*wrap;
	ALBEDO = dye*(1.+texture)*shade;
	METALLIC = metal;
	ROUGHNESS = clamp(.84-metal*.68+texture,.21,.96);
	SPECULAR = .27+metal*.32;
	EMISSION = dye*(glow+.05+.14*rim)*shade;
}
