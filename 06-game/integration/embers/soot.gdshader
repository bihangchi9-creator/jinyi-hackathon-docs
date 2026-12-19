shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled, unshaded;
// Deposited soot, heel first. The instep is lighter and the outside bears
// more weight. Each impression loses different patches of dust to the stone.
float seed(vec2 q) {
	vec3 p = fract(q.xyx*vec3(.1087,.1092,.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 u = fract(p);
	u = u*u*(3.-2.*u);
	return mix(mix(seed(i),seed(i+vec2(1.,0.)),u.x),
		mix(seed(i+vec2(0.,1.)),seed(i+1.),u.x),u.y);
}
void fragment() {
	vec2 p = UV*2.-1.;
	p.x *= COLOR.g>.5 ? 1. : -1.;
	vec2 st = (p+vec2(COLOR.r*37.,COLOR.r*23.))*vec2(1.,1.86);
	float islands = noise(st*5.)-.5;
	float grain = noise(st*39.);
	float speck = noise(st*18.);
	float width = .625+.063*p.y-.167*exp(-32.*pow(abs(p.y+.119),2.));
	p.x += .098*exp(-15.*p.y*p.y)+.033*p.y-.019;
	vec2 shell = vec2(p.x/width,(p.y-.016)/.811);
	float sole = length(vec2(shell.x,max(0.,abs(shell.y)-.484)*1.938))-1.;
	sole += .103*islands+.149*(speck-.44)+.116*(grain-.5);
	float feather = .063+fwidth(sole)*.68;
	float area = 1.-smoothstep(-feather,feather,sole);
	float rib = smoothstep(-.33,-.077,sole);
	float arch = .823*exp(-21.*pow(abs(p.y+.174),2.))*smoothstep(-.51,.36,p.x);
	float scuff = .58+.43*islands+.26*grain+.13*speck+.19*rib-arch;
	float flick = smoothstep(.737,.89,grain*.52+speck*.48)*(1.-smoothstep(.02,.488,sole));
	float edge = 1.-smoothstep(.86,1.,max(abs(p.x),abs(p.y)));
	ALBEDO = mix(vec3(.0023,.0014,.0013),vec3(.018,.010,.007),speck*.68+grain*.23);
	ALBEDO += vec3(.119,.093,.061)*rib*smoothstep(.51,.78,speck)*.74;
	// A split in the worn heel leaves two clean ridges in every
	// returning step, visible when the player stoops to inspect it.
	float heel = smoothstep(.49,.59,-p.y)*(1.-smoothstep(.33,.44,abs(p.x)));
	float gap = (1.-smoothstep(.033,.071,abs(abs(p.x+.24*p.y)-.139)))*heel;
	ALPHA = clamp(area*scuff+.49*flick,.0,1.)*edge*COLOR.b*(1.-.837*gap*COLOR.a);
}
