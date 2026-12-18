shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 hue : source_color;
uniform int kind;
varying vec3 p;

void vertex() { p = VERTEX; }

float hash(vec3 v) {
	v = fract(v * vec3(.1041, .1031, .0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise(vec3 v) {
	vec3 i = floor(v);
	vec3 w = smoothstep(vec3(0.), vec3(1.), fract(v));
	vec3 a = vec3(1., 0., 0.);
	vec3 b = a.zxy;
	vec3 c = b.zxy;
	return mix(mix(mix(hash(i), hash(i+a), w.x), mix(hash(i+b), hash(i+a+b), w.x), w.y),
		mix(mix(hash(i+c), hash(i+a+c), w.x), mix(hash(i+b+c), hash(i+a+b+c), w.x), w.y), w.z);
}

void fragment() {
	float tooth = hash(floor(p * 918.)) - .5;
	float cloud = .65 * noise(p * 24.) + .35 * noise(p * 93.);
	float fresnel = pow(1.0 - max(0., dot(VIEW, NORMAL)), 2.0);
	float sheen = pow(max(0., dot(normalize(vec3(-.44, .58, .74)), NORMAL)), 16.);
	vec3 color = hue;
	vec3 flash = vec3(0.);
	float reflectance = 0.;
	float rough = .67;
	float fill = .12;
	if (kind == 1) {
		// Hand-polished brass, patches of oxidation on the cast surface.
		color *= .64 + .55 * cloud + .14 * tooth;
		color = mix(color, vec3(.032,.098,.069), .6 * smoothstep(.73,.9,cloud));
		reflectance = .82;
		rough = .32 + .11 * tooth;
		fill = .31;
		flash = (.6 * sheen + .32 * fresnel) * sqrt(hue);
	} else if (kind == 2) {
		float ring = (p.z + p.y) * 218. + 14. * noise(p * vec3(2., 23., 12.));
		float grain = sin(ring) * .13 + sin(ring * 2.11 + 5. * cloud) * .085;
		color *= .72 + .43 * cloud + grain + .11 * tooth;
		rough = .35 + grain * .21;
		CLEARCOAT = .42;
		CLEARCOAT_ROUGHNESS = .24;
	} else if (kind == 3) {
		float vein = smoothstep(.63, .83, noise(p * vec3(12., 30., 17.) + .42 * cloud));
		color = mix(color * (.54 + .68 * cloud), vec3(.54, .74, .57), .62 * vein);
		rough = .215;
		flash = color * (.3 * fresnel + .16 * vein) + vec3(.9, 1., .91) * sheen * .095;
		CLEARCOAT = .67;
		CLEARCOAT_ROUGHNESS = .14;
		fill = .24;
	} else if (kind == 4) {
		float warp = cos(p.x * 790.) * cos((p.z + p.y) * 785.);
		color *= .86 + .17 * cloud + .11 * tooth + .079 * warp;
		rough = .81;
	} else if (kind == 5) {
		// The paper darkens in the gutter. Keep the stamp field clear.
		float inner = smoothstep(.005, .13, abs(p.x));
		float edge = smoothstep(.395, .47, abs(p.z)) + smoothstep(.645, .73, abs(p.x));
		color *= (.69 + .31 * inner) * (.96 + .096 * cloud + tooth * .092 - .096 * edge);
		color *= 1. - .12 * smoothstep(.75, .9, noise(p * 146.));
		fill = .29;
		rough = .92;
	} else if (kind == 6) {
		float tip = smoothstep(.15,.3,-p.x);
		color *= (.55 + .49 * tip) * (.84 + .28 * cloud + tooth * .21);
		fill = .18;
	}
	ALBEDO = color;
	EMISSION = color * fill + flash;
	METALLIC = reflectance;
	ROUGHNESS = rough;
}
