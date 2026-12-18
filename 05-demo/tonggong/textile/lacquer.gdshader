shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

varying vec3 local;
void vertex() { local = VERTEX; }

void fragment() {
	vec2 p = local.xy;
	float ring = p.y * 170.0 + 2.3 * sin(p.x * 2.1 + 4.0 * p.y) + sin(7.0 * p.x + 20.0 * p.y);
	float pore = fract(sin(dot(floor(p * 512.0), vec2(9.3, 26.1))) * 287.2);
	float grain = sin(ring) * 0.24 + sin(2.0 * ring + sin(ring * .3)) * .17 + pore * .13;
	vec3 wood = mix(vec3(.027, .006, .004), vec3(.142, .046, .019), .4 + grain);
	ALBEDO = wood;
	EMISSION = wood * (.38 + .18 * cos(2.4 * p.x));
	ROUGHNESS = .31 + grain * .09;
	CLEARCOAT = .35;
	CLEARCOAT_ROUGHNESS = .27;
}
