shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D dye : source_color, filter_linear_mipmap_anisotropic;
uniform mat4 bind_face;
uniform vec4 sight; // two eye centres, in metres in the resting mesh
uniform vec2 lip;
uniform vec3 grade;
uniform vec3 lid : source_color;
uniform vec2 expression; // syllable, blink
uniform float effort;
uniform bool bearer = false;
varying vec3 p;

void vertex(){
	// The cheek and the jaw use the same bone. Measure the weight before
	// the chin moves, so neither speech nor a nod accumulates any error.
	p = (bind_face*vec4(VERTEX,1.)).xyz;
	vec2 v = p.xy-lip;
	float front = smoothstep(.065,.09,p.z);
	float weight = (1.-smoothstep(.020,.060,abs(v.x))) *
		(1.-smoothstep(.042,.066,-v.y))*(1.-smoothstep(-.008,.004,v.y));
	vec3 shift = vec3(-.12*v.x,-.009,-.0024)*expression.x*weight;
	shift.z += .002*effort*(1.-smoothstep(.0,.027,length(v)));
	// bind_face contains only rotation and translation.
	VERTEX += transpose(mat3(bind_face))*shift*front;
}

void fragment(){
	// When a moving passer-by crosses the lens, lose just the pieces
	// closer than a handspan. Never frame the inside of a jaw or hood.
	if (length(VERTEX)<.198) discard;
	vec3 tint = texture(dye,UV).rgb*grade;
	float front = smoothstep(.065,.093,p.z);
	float skin = front*(1.-smoothstep(.056,.099,abs(p.x-lip.x)))
		*(1.-smoothstep(.082,.126,abs(p.y-lip.y-.028)));

	if (bearer) {
		// The runner wears washed blue working cloth. Keep the original
		// folds, head, hands, hair, stitching and worn leather values.
		float cloth=(1.-smoothstep(1.352,1.445,p.y))*smoothstep(.083,.226,p.y);
		float l=dot(tint,vec3(.299,.587,.114));
		// Test the original dye, not distance from the animated head:
		// the bare forearms and leather tool pouch are ochre, not linen.
		float warm = smoothstep(.045,.21,(tint.r-tint.b)/(.014+tint.r+tint.b));
		float bands=(1.-warm)*(1.-smoothstep(.34,.55,l));
		tint=mix(tint,l*vec3(.348,.925,1.17),cloth*bands*.86);
		tint=mix(tint,tint*vec3(.87,.903,.944),skin);
	}
	float shine = 0.;
	if (skin>.01) {
		bool right = p.x<.5*(sight.x+sight.z);
		vec2 e = p.xy - (right?sight.xy:sight.zw);
		e.x *= right?-1.:1.;
		e.y -= e.x*.11;
		float aa = clamp(fwidth(e.y),.0004,.0027);
		float closing = max(expression.y,.089*effort);
		float mask = 1.-smoothstep(.77,1.08,length(e*vec2(47.,108.)));
		float lash = mix(.0086,-.002,closing) + 9.*e.x*e.x;
		float eyelid = smoothstep(lash-aa,lash+aa,e.y);
		float lower = 1.-smoothstep(-.011+closing*.009-aa,-.011+closing*.009+aa,e.y-6.*e.x*e.x);
		float line = 1.-smoothstep(.00041,.0007+aa,abs(e.y-lash));
		vec3 cover = lid*(.87+.13*smoothstep(-.009,.009,e.y));
		cover *= 1.-.87*line;
		tint = mix(tint,cover,skin*mask*clamp(max(eyelid+line,lower),.0,1.)*smoothstep(.13,.79,closing));
		shine = (1.-smoothstep(.0013,.003,length(e-vec2(-.0019,.0018))))*
			(1.-smoothstep(.24,.71,closing))*skin;
		tint += vec3(.082,.073,.052)*shine;
		vec2 q = p.xy-lip;
		float chin = expression.x;
		float opening = .00135+.00151*chin;
		q.y += .0011 + .0026*chin - 4.2*q.x*q.x;
		float syllable = length(q*vec2(1./(.011+.009*chin),1./opening));
		float gap = (1.-smoothstep(.57,1.21,syllable))*smoothstep(.017,.33,chin);
		vec3 inside = mix(vec3(.063,.009,.007),vec3(.19,.091,.064),smoothstep(.0003,.0028,q.y));
		tint = mix(tint,inside,skin*gap*.888);
	}
	float rim = pow(1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.),3.);
	tint *= mix(vec3(1.),vec3(.93,.85,.804),skin*smoothstep(.23,.68,tint.r));
	ALBEDO = tint;
	ROUGHNESS = .852-.132*skin-.192*shine;
	SPECULAR = .265-.047*skin;
	EMISSION = tint*vec3(1.,.785,.655)*(.026+.038*rim+.021*skin);
	RIM = .091;
	RIM_TINT = .59;
}
