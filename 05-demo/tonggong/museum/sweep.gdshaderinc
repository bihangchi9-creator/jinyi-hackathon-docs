// Local-space ordering keeps the sweep identical in the main and reflected views.
// The rear rafters clear first to avoid exposing a cutaway of the interior.
float boundary(vec3 pos, float amount) {
	vec2 q = vec2(pos.x+pos.z*.35,pos.y+pos.z*.64);
	float wave = .205*grain(q*2.4)+.11*grain(q*14.0)+.072*grain(q*92.0);
	return mix(-.105,5.55,amount)-pos.y-.205*pos.x+.37*min(0.0,pos.z)-wave;
}
