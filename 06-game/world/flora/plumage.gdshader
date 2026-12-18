shader_type spatial;
render_mode cull_disabled, diffuse_burley;

// x beat phase, y wing extension, z stroke power, w feeding tilt.
instance uniform vec4 pose = vec4(0.);
instance uniform float glance = 0.;

mat2 turn(float radians) {
	float c = cos(radians), s = sin(radians);
	return mat2(vec2(c,s),vec2(-s,c));
}

void vertex() {
	float spread = pose.y;
	float peck = pose.w;
	float phase = pose.x;
	float power = pose.z;
	float part = UV.x;
	float side = sign(VERTEX.x);
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	if (part > 1.5 && part < 2.5) {
		// Pose the manus about the wrist, then the forearm at the elbow,
		// then the whole wing at the shoulder. The tip lags the downstroke.
		p.x *= side;
		n.x *= side;
		float reach = clamp((p.x-.035)/.32,0.,1.);
		float trailing = clamp((p.z+.05)/.15,0.,1.);
		vec3 tucked = vec3(.053+.014*sin(reach*3.14)-.031*reach*reach, .042-.075*trailing-.029*reach, -.061+.253*reach+.053*trailing);
		tucked.xy += (p.y-.020)*vec2(.67,.38);
		vec3 rest_normal = normalize(vec3(.72,.84-trailing*1.4,.08));
		float hand = smoothstep(.174,.248,p.x);
		float arm = smoothstep(.083,.146,p.x);
		mat2 wrist = turn(hand*(-.21-power*.49*cos(phase-.44)));
		p.xy = vec2(.205,.018) + wrist*(p.xy-vec2(.205,.018));
		n.xy = wrist*n.xy;
		mat2 sweep = turn(hand*(.14-.22*sin(phase)*power));
		p.xz = vec2(.205,-.041) + sweep*(p.xz-vec2(.205,-.041));
		n.xz = sweep*n.xz;
		mat2 elbow = turn(arm*(.07-.36*cos(phase)*power));
		p.xy = vec2(.117,.023) + elbow*(p.xy-vec2(.117,.023));
		n.xy = elbow*n.xy;
		mat2 shoulder = turn(.11 + power*(.87*sin(phase)+.1));
		p.xy = vec2(.034,.024) + shoulder*(p.xy-vec2(.034,.024));
		n.xy = shoulder*n.xy;
		p = mix(tucked,p,spread);
		n = normalize(mix(rest_normal,n,spread));
		p.x *= side;
		n.x *= side;
	} else if (part > .5 && part < 1.5) {
		mat2 neck = turn(-.74*peck);
		mat2 look = turn(glance);
		p.yz = vec2(.007,-.054)+neck*(p.yz-vec2(.007,-.054));
		n.yz = neck*n.yz;
		p.xz = vec2(0.,-.063)+look*(p.xz-vec2(0.,-.063));
		n.xz = look*n.xz;
	} else if (part > 2.5 && part < 3.5) {
		mat2 legs = turn(-1.22*spread);
		p.yz = vec2(-.038,.003) + legs*(p.yz-vec2(-.038,.003));
		n.yz = legs*n.yz;
	} else if (part > 3.5) {
		mat2 tail = turn(-.015 + .06*spread*power*sin(phase-.74));
		p.yz = vec2(.014,.063)+tail*(p.yz-vec2(.014,.063));
		n.yz = tail*n.yz;
	}
	if (part < 2.5 || part > 3.5) {
		mat2 body = turn(.09*(1.-spread)-.59*peck);
		p.yz = body*p.yz;
		n.yz = body*n.yz;
		p.y -= .011*peck;
	}
	VERTEX = p;
	NORMAL = n;
	COLOR.rgb = pow(COLOR.rgb,vec3(2.2));
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = .63;
	SPECULAR = .21;
}
