shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D field : repeat_enable, filter_linear_mipmap_anisotropic;
uniform int kind;
varying vec3 p;
varying vec3 axis;

void vertex() {
	p = VERTEX;
	axis = NORMAL;
}

float n(vec2 st, float scale) {
	return 2.0 * texture(field, st * (scale / 58.0)).r - 1.0;
}

// Tapered hand cuts across the dressing face. Varying shank widths and run-out.
float gouges(vec2 q, float chips) {
	mat2 turn = mat2(vec2(0.816, 0.578), vec2(-0.578, 0.816));
	vec2 uv = turn * (q - vec2(0.167, 0.017));
	float i = clamp(round(uv.x / 0.0465), -3.0, 3.0);
	float d = uv.x - 0.0465*i + sin(i*5.0)*uv.y*0.058 + 0.0025*chips;
	float tip = (uv.y - 0.018*sin(i*8.0)) / (0.118 - abs(i)*0.014 + sin(i*2.1)*0.009);
	float blade = abs(d)/(0.009 + 0.0015*cos(i*16.0)) + tip*tip;
	return 1.0-smoothstep(0.0,1.16,blade);
}

float fissure(vec2 q, float chips) {
	float z = 0.445 - q.y;
	float x = q.x - 0.128 + z*0.32 + 0.0035*chips;
	x += n(vec2(z, 0.0),37.0)*0.016 + n(vec2(z, 0.0),14.0)*0.039;
	float split = min(abs(x), abs(x - min(0.0,0.138-z)*0.83) + max(0.0,z-0.225)*0.05);
	float w = mix(0.0046,0.0006,smoothstep(0.0,0.37,z));
	return (1.0-smoothstep(0.0,w + 0.0006,split)) * (1.0-smoothstep(0.27,0.36,z));
}

// Height gradients in the current view, so this works on unwrapped and cut faces.
vec3 relief(vec3 pos, vec3 base, float h) {
	vec3 dx = dFdx(pos);
	vec3 dy = dFdy(pos);
	vec3 u = cross(dy,base);
	vec3 v = cross(base,dx);
	float det = dot(dx,u);
	return normalize(base - (dFdx(h)*u + dFdy(h)*v) * sign(det) / max(1e-10,abs(det)));
}

void fragment() {
	vec2 q = p.xz + p.y*vec2(0.476,0.951);
	if (kind >= 7) q += vec2(0.43,0.25) * float(kind-7);
	float a = n(q,5.4);
	float b = n(q.yx,17.5);
	float grain = n(q,82.0);
	float dust = n(q.yx,280.0);
	float spots = 0.55*a + 0.36*b + 0.23*grain + 0.18*dust;
	float h = 0.0;
	float rough = 0.7;
	vec3 color = vec3(0.0);
	if (kind < 2) {
		bool old = kind == 0;
		vec2 stone = vec2(q.x*0.37, q.y - q.x*0.282 + 0.053*a + 0.008*b);
		float mineral = n(stone,12.0) + 0.34*grain;
		float vein = 1.0 - smoothstep(0.0,0.12,abs(mineral-0.23));
		float pit = smoothstep(0.48,0.79,dust - 0.36*grain);
		color = old ? vec3(0.346,0.384,0.382) : vec3(0.711,0.667,0.549);
		color *= 1.0 + (spots*0.89 + mineral*0.16 + dust*0.19 + vein*0.086 - pit*0.48) * (old ? 1.0 : 0.32);
		h = (spots*0.00083 + grain*0.00044 - pit*0.00098) * (old ? 1.0 : 0.37);
		if (old) {
			float face = smoothstep(0.53,0.95,axis.y);
			float tide = 1.0 - smoothstep(-0.085,0.096,p.y + spots*0.083);
			float wash = smoothstep(-0.12,0.44,spots + 0.24*tide);
			float cut = gouges(p.xz,grain) * face;
			float fracture = smoothstep(0.435,0.492,p.x) * (1.0-smoothstep(0.027,0.175,abs(p.z-0.05)));
			color *= mix(vec3(1.0),vec3(0.38,0.349,0.268),tide * 0.87 + 0.21*wash);
			color *= (1.0 - cut*0.82) * (1.0 - 0.36*fracture*(1.0-face));
			rough = 0.56 - wash*0.32 + 0.16*tide + cut*0.21;
			h += 0.0017*spots*tide - 0.0063 * cut;
			CLEARCOAT = 0.22 + wash*0.55;
			CLEARCOAT_ROUGHNESS = 0.30 - wash*0.18;
		}
	} else if (kind <= 4) {
		vec3 wood = (kind == 2) ? p.yzx : p;
		vec2 uv = vec2(wood.z*0.13, wood.x + 0.85*wood.y + 0.006*a);
		float pulp = n(uv,31.0) + n(uv,140.0)*0.54;
		vec2 core = wood.xy + vec2(0.078,0.036);
		core.x *= 1.113;
		float ring = length(core) + 0.006*a + 0.002*b + wood.z*0.021;
		float band = smoothstep(0.38,0.97,sin(ring*573.0+0.45*pulp+sin(ring*76.0)*1.14));
		float growth = 0.61 + spots*0.41 + pulp*0.42 + dust*0.12 - band*0.255;
		float wear = smoothstep(0.11,0.19,length(wood.xy));
		color = mix(vec3(0.092,0.026,0.008),vec3(0.605,0.313,0.107),clamp(growth,0.0,1.0));
		if (kind == 2) color *= vec3(1.25,1.47,1.75) * (0.94 + wear*0.1);
		if (kind == 3) {
			float strike = smoothstep(0.036,0.157,length(p.xy)+spots*0.046);
			float worn = pow(abs(axis.z),6.0);
			color *= mix(1.0 - wear*0.44,0.69+strike*0.18+0.28*grain,worn);
		}
		if (kind == 4) color *= smoothstep(0.125,0.27,p.z)*0.69 + 0.34;
		h = (pulp - 0.5*band + 0.5*dust)*0.00044;
		rough = 0.54 - growth*0.12 + dust*0.11;
	} else if (kind <= 6) {
		float rib = sin(731.0*p.z + 43.0*atan(p.y,p.x));
		color = (kind == 5 ? vec3(0.115,0.057,0.026) : vec3(0.274,0.041,0.012)) * (0.95 + spots + dust*0.6 + rib*0.26);
		h = (rib + grain + dust)*0.00025;
		rough = 0.86;
	} else if (kind <= 9) {
		bool old = kind == 7;
		float zone = length(vec2(p.x,p.y + 0.285));
		float edge = smoothstep(0.353,0.373,zone + spots*0.004);
		float kiln = smoothstep(-0.36,-0.34,p.z + 0.008*spots);
		float damage = old ? smoothstep(0.213,0.267,spots + 0.087*grain + 0.16*(1.0-edge)) : 0.0;
		float coat = edge*kiln*(1.0 - damage);
		float pool = smoothstep(-0.20,0.55,b*0.14 + a*0.5 + abs(p.x)*0.73);
		vec3 clay = vec3(0.326,0.219,0.144) * (0.85 + spots + grain*0.23 + dust*0.45);
		vec3 gold = mix(vec3(0.816,0.369,0.023), vec3(0.608,0.211,0.007),pool);
		if (kind == 8) gold = mix(vec3(0.609,0.294,0.021), vec3(0.291,0.138,0.009),pool);
		if (old) gold = mix(vec3(0.551,0.336,0.033),vec3(0.069,0.112,0.043),smoothstep(-0.28,0.195,spots + 0.174*pool));
		float crack = kind == 8 ? fissure(p.xz,dust) : 0.0;
		float kiln_tone = 1.0 + spots*(kind == 9 ? 0.095 : 0.32) + dust*0.071;
		color = mix(clay, gold * kiln_tone, coat) * (1.0 - crack*0.99);
		rough = mix(0.88, (old ? 0.362 : 0.201) + 0.085*spots, coat) + 0.35*crack;
		h = mix((spots + dust*0.42)*0.0015,0.001 + spots*0.00033 + grain*0.000078,coat) - 0.002*crack;
		CLEARCOAT = coat*(old ? 0.31 : 0.69);
		CLEARCOAT_ROUGHNESS = old ? 0.28 : 0.14;
	} else {
		color = vec3(0.965,0.521,0.069)*(0.92+spots*0.6);
		METALLIC = 0.67;
		h = (dust+grain)*0.00021;
		rough = 0.335 + spots*0.09;
	}
	ALBEDO = max(vec3(0.0),color);
	ROUGHNESS = clamp(rough,0.09,1.0);
	NORMAL = relief(VERTEX,NORMAL,h);
}
