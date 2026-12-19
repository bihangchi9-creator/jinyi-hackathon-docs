shader_type spatial;
render_mode diffuse_burley, cull_disabled;
uniform vec3 eye;
uniform float taut;
uniform float time;
uniform float vibration;
varying float twist;
vec3 thread(float t) {
	vec3 fell = vec3(.212,.8744,.123);
	float a = clamp(t,0.,1.);
	float u = 1.-pow(1.-a,1.17);
	vec3 shoulder = vec3(eye.x+.016,.882,.105);
	vec3 p = mix(mix(eye,shoulder,u),mix(shoulder,fell,u),u);
	p.z += (.011+.036*(1.-taut))*sin(u*PI);
	p.y += (.002+.013*(1.-taut))*sin(PI*u)+.0019*sin(u*41.)*sin(PI*u);
	p.y += vibration*.003*sin(u*17.-time*38.)*sin(PI*u);
	return p;
}
void vertex() {
	float t = UV.x;
	vec3 v = normalize(thread(t+.002)-thread(t-.002)+vec3(.000001));
	vec3 bitan = normalize(cross(vec3(.0,1.,.0),v));
	vec3 norm = normalize(cross(v,bitan));
	NORMAL = normalize(norm*VERTEX.y+bitan*VERTEX.z);
	VERTEX = thread(t)+NORMAL*.00142;
	twist = UV.y*2.+t*361.;
}
void fragment() {
	float sheen = sin(twist)*.067;
	ALBEDO = vec3(.483+sheen,.012,.003);
	SPECULAR = .38;
	ROUGHNESS = .43;
	EMISSION = vec3(.145,.006,.0)*(.77+taut);
}
