shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 nose;
uniform vec3 pad;
uniform float lift;
uniform float quiver;
uniform float time;
varying vec3 stain;
void vertex() {
	vec3 p = VERTEX;
	float side = p.y>.872 ? 1. : -1.;
	float shed = (1.-smoothstep(.044,.117,p.z))*smoothstep(-.205,-.056,p.z);
	float strain = exp(-abs(p.x-nose.x)*20.)*sin(38.*p.z+time*35.);
	float press = exp(-abs(p.x-pad.x)*43.)*smoothstep(.01,.117,p.z);
	p.y += lift*(.0044*side*shed-.0011*press)+quiver*strain*shed*.0027;
	// The upper sheet rides over the nose. Threads on the far side of the
	// split go below the tail. Both runs meet the fixed fell at z=.122.
	vec2 at = p.xz-nose.xz;
	float lane = dot(at,vec2(.905,.426));
	float off = dot(at,vec2(-.426,.905));
	float tool = (1.-smoothstep(.019,.058,abs(off)))*smoothstep(-.01,.026,lane)*(1.-smoothstep(.143,.19,lane));
	float under = smoothstep(.038,.049,at.x);
	float fade = (1.-smoothstep(.109,.122,p.z))*step(.01,lift);
	float clear = nose.y+.072*lane+mix(.0098,-.0097,under);
	if (side>0.) {
		p.y = mix(p.y,mix(max(p.y,clear),min(p.y,clear),under),tool*fade);
	}
	VERTEX = p;
	float fall = mix(.35,1.,smoothstep(-.28,.114,p.z));
	stain = pow(COLOR.rgb,vec3(2.16))*fall*(1.-.58*tool*under*fade);
}
void fragment() {
	float glint = pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.);
	ALBEDO = stain;
	ROUGHNESS = .56;
	SPECULAR = .147;
	RIM = .107;
	RIM_TINT = .83;
	EMISSION = stain*(.089+.15*glint);
}
