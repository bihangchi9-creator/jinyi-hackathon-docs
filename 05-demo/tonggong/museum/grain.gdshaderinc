float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float grain(vec2 p) {
	vec2 ip = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(ip), hash(ip+vec2(1,0)), f.x),
		mix(hash(ip+vec2(0,1)), hash(ip+vec2(1)), f.x), f.y);
}

vec3 bump(vec3 n, vec3 p, float h){
	vec3 a = dFdx(p), b = dFdy(p);
	vec3 r = cross(b, n), s = cross(n, a);
	float det = dot(a, r);
	vec3 g = dFdx(h)*r + dFdy(h)*s;
	return normalize(max(abs(det), 1e-10)*n - sign(det)*g);
}
