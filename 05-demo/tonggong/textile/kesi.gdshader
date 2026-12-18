shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D silk : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float gleam : hint_range(0, 1) = .5;
uniform float focus : hint_range(0, 1) = 1.0;

float fabric(vec2 p) {
	float flare = 1.0 + .39 * p.y;
	float thread = p.x / flare + .009 * sin(p.y * 13.0 + p.x * 7.0);
	float lap = .025 * sin(thread * 44.0) + .005 * cos(thread * 77.0 + p.y * 4.0);
	float sleeve = .016 * sin(p.y * 39.0 + 3.0 * p.x) + .008 * sin(p.y * 63.0 - 5.0 * p.x);
	float arm = smoothstep(.15, .36, abs(p.x)) * (1.0 - smoothstep(.24, .36, p.y));
	return mix(lap, sleeve, arm) + .026 * cos(p.x * 5.0) + .005 * cos(p.y * 16.0 + p.x * 7.0);
}

void vertex() {
	vec2 p = UV - vec2(.5, .0);
	float h = fabric(p);
	VERTEX.z += h;
	float dx = h - fabric(p + vec2(.002, 0.0));
	float dy = fabric(p + vec2(.0, .002)) - h;
	NORMAL = normalize(vec3(dx / .00512, dy / .00394, 1.0));
	TANGENT = normalize(vec3(1., 0., -NORMAL.x / NORMAL.z));
	BINORMAL = normalize(cross(NORMAL, TANGENT));
}

void fragment() {
	vec4 texel = texture(silk, UV);
	if (texel.a < .5) { discard; }
	vec3 pigment = texel.rgb;
	float value = dot(pigment, vec3(.24, .62, .14));
	float yellow = smoothstep(.15, .54, pigment.r - pigment.b) * smoothstep(.08, .32, pigment.g);
	float blue = smoothstep(.006, .13, pigment.b - pigment.r * .54);
	float bias = UV.x + .135 * (UV.y - .47) - gleam;
	float grazing = bias + .065 * NORMAL.x + .032 * VIEW.x;
	float beam = exp(-62.0 * grazing * grazing);
	float glint = exp(-490.0 * grazing * grazing);
	vec2 fibres = UV * vec2(878., 641.);
	float weave = (sin(fibres.x) * cos(fibres.y) + .6 * sin(2.0 * fibres.y)) / (1.0 + length(fwidth(fibres)));
	float strand = fract(52.982 * fract(dot(floor(fibres), vec2(.06711, .005837))));
	float stitch = smoothstep(.025, .21, length(vec2(dFdx(value), dFdy(value))));
	float metallic = yellow * (.21 + stitch * .69);
	vec3 plume = mix(vec3(.014, .23, .77), vec3(.015, .69, .48), smoothstep(-.08, .11, grazing + weave * .06));
	vec3 ink = mix(pigment, plume * (.27 + value + stitch * .9), beam * max(.98 * blue, metallic * .5));
	ink *= .94 + .17 * weave + .16 * (strand - .5);
	float lit = mix(.36, 1.0, focus);
	ALBEDO = ink * (.51 * lit);
	ROUGHNESS = .59 - .19 * metallic - .11 * blue;
	METALLIC = .08 + .26 * metallic;
	SPECULAR = .26;
	ANISOTROPY = .45;
	float relief = value + .073 * weave + .021 * strand;
	NORMAL_MAP = vec3(.5 + clamp(vec2(dFdx(relief), dFdy(relief)) * .43, vec2(-.22), vec2(.22)), 1.);
	vec3 light = normalize(vec3((gleam - .5) * 2.2, .27, .9));
	float diffuse = clamp(dot(NORMAL, light), .0, 1.);
	float spec = pow(max(0., dot(NORMAL, normalize(light + VIEW))), 51.);
	vec3 thread = mix(vec3(1., .59, .16), plume, blue);
	vec3 twinkle = thread * (.23 * spec + .39 * glint) * (metallic + blue) * (.2 + strand * .72);
	EMISSION = lit * (ink * (.39 + diffuse * .27 + beam * .15) + twinkle);
}
