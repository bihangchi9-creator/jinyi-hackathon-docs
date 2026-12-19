// One original drawing shared by the weaver's sample and the unfinished
// tapestry. Work in the cloth plane so the motif survives folds and rolling.
float filament(vec2 p) {
	vec3 v = fract(p.xyx * vec3(.1081,.1283,.1277));
	v += dot(v,v.zxy+23.17);
	return fract((v.x+v.z)*v.y);
}
float dapple(vec2 p) {
	vec2 i = floor(p);
	vec2 u = fract(p);
	u = u*u*(3.-2.*u);
	return mix(mix(filament(i),filament(i+vec2(1.,0.)),u.x),
		mix(filament(i+vec2(0.,1.)),filament(i+vec2(1.)),u.x),u.y);
}
float ruled(float d, float w) {
	float e = max(.00032,.68*fwidth(d));
	return 1.-smoothstep(w-e,w+e,abs(d));
}
float fly(float a) {
	return 1.-smoothstep(.22,.65,fwidth(a));
}
float inlay(float d) {
	float e = max(.00019,.60*fwidth(d));
	return 1.-smoothstep(-e,e,d);
}
vec3 yarn_grain(vec2 m) {
	vec2 c = m*vec2(487.,679.);
	float warp = sin(TAU*c.x)*fly(c.x*.68);
	float weft = sin(TAU*c.y+.42*warp)*fly(c.y*.68);
	float hairs = (dapple(m*vec2(136.,913.))-.5)*.197;
	float tow = (dapple(m*vec2(15.,148.))-.5)*.101;
	float lustre = .121*weft+.092*warp+.198*warp*weft;
	vec2 pick = m*vec2(116.,318.);
	lustre+=.153*(dapple(pick)-.5)*fly(pick.y*.46)+.083*sin(pick.y*TAU+.7*warp)*fly(pick.y*.73);
	return vec3(warp,weft,lustre+tow+hairs);
}
