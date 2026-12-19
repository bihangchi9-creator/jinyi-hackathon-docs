shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float age = .2;
uniform float yarn = 0.;
uniform float glow = 0.;
uniform bool tailored = false;
uniform mat3 fit;
uniform mat3 normal_fit;
varying vec4 pigment;

void vertex() {
	pigment = COLOR;
	if (tailored) {
		// Cubic spine with continuous tangents. Roll each ring about its
		// own centre instead of pinching the fabric at a single elbow.
		float u = clamp(VERTEX.y,0.,1.);
		vec3 axis = vec3(0.,1.,0.);
		vec3 radial = vec3(VERTEX.x,0.,VERTEX.z);
		float turn = smoothstep(.51,1.,u);
		vec3 centre = axis*u + (fit*axis-axis)*(u*u*(u-1.));
		VERTEX = centre + mix(radial,fit*radial,turn);
		NORMAL = normalize(mix(NORMAL,normal_fit*NORMAL,turn));
	}
}
float hash(vec2 cell) {
	vec3 x = fract(cell.xyx*vec3(.1031,.169,.0973));
	x += dot(x,x.yzx+21.1);
	return fract((x.x+x.z)*x.y);
}
float grit(vec2 p) {
	vec2 u=floor(p);
	vec2 f=fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(u),hash(u+vec2(1.,0.)),f.x),mix(hash(u+vec2(0.,1.)),hash(u+1.),f.x),f.y);
}
void fragment() {
	vec2 uv = UV;
	float bloom = grit(uv*vec2(88.,49.))*.58+grit(uv*vec2(224.,62.))*.42;
	float fleck = grit(uv*1638.);
	vec2 warp = (uv+vec2(bloom*.00026))*vec2(793.,1027.);
	float fiber = grit(uv*vec2(989.,122.));
	vec2 band = 1.-smoothstep(vec2(.18),vec2(.65),fwidth(warp));
	vec2 wave = sin((warp+vec2(.263*warp.y,.11*warp.x))*TAU)*band;
	float twill = wave.x*wave.y+.271*wave.x+.128*wave.y;
	vec3 c = pow(pigment.rgb,vec3(2.16));
	float patina = .53*grit(uv*vec2(12.,9.))+.47*bloom;
	float worn = smoothstep(.337,.831,patina+.27*age);
	c *= .734+.134*bloom+.184*fiber+.093*fleck+.185*twill;
	c *= mix(vec3(1.),vec3(1.09,.938,.764),worn*.74);
	c += vec3(.049,.048,.036)*worn*max(.0,1.-yarn)*.343;
	float face = clamp(abs(dot(normalize(NORMAL),VIEW)),0.,1.);
	vec3 dn = dFdx(VERTEX);
	vec3 dp = dFdy(VERTEX);
	NORMAL = normalize(NORMAL+.098*(normalize(dn+vec3(.000001))*wave.x+normalize(dp+vec3(.000001))*wave.y));
	float rim = pow(1.-face,2.34);
	ALBEDO = c*(.89+.127*pigment.a);
	SPECULAR = .198+.048*yarn;
	ROUGHNESS = .872-.046*fiber-.13*yarn-.044*twill;
	RIM = .19;
	RIM_TINT = .59;
	EMISSION = c*(.041+.11*rim+glow)+vec3(.009,.007,.003)*rim;
}
