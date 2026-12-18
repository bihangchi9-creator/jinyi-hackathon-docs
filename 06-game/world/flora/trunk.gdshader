shader_type spatial;
render_mode world_vertex_coords, diffuse_burley, specular_schlick_ggx;
#include "res://world/flora/wind.gdshaderinc"

uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_arm : filter_linear_mipmap, repeat_enable;

instance uniform vec4 slopes;
instance uniform vec4 cross_slopes;
varying float stem_height;
varying float north;

void vertex() {
	stem_height = VERTEX.y - MODEL_MATRIX[3].y;
	vec3 p = VERTEX;
	north = dot(normalize(NORMAL), vec3(-.5, .52, -.69));
	vec3 shift = branch_wind(p, stem_height, 0., TIME);
	if (stem_height < 1.25) {
		vec2 d = p.xz - MODEL_MATRIX[3].xz;
		vec4 ds = max(vec4(d.x, -d.x, d.y, -d.y), vec4(0.0));
		float grade = dot(ds, slopes) + dot(ds.xxyy * ds.zwzw, cross_slopes);
		shift.y += (1.0 - smoothstep(.23, 1.25, stem_height)) * grade;
	}
	VERTEX += shift;
}

void fragment() {
	vec3 grain = texture(bark, UV).rgb;
	vec3 arm = texture(bark_arm, UV).rgb;
	float shield = 1.0 - smoothstep(.0, 2.8, stem_height);
	float mottling = smoothstep(.015, .15, grain.g + .16 * north + .06 * arm.r);
	float lichen = clamp((.64 * shield + .18) * mottling, 0., 1.);
	vec3 wood = mix(grain, vec3(dot(grain, vec3(.28, .62, .1))), .45);
	wood = mix(wood, vec3(.050, .071, .019) + grain.g * vec3(.5,.68,.24), lichen);
	ALBEDO = wood * COLOR.rgb * mix(.45, 1.08, arm.r);
	AO = arm.r * mix(.76, 1., COLOR.r);
	AO_LIGHT_AFFECT = .35;
	NORMAL_MAP = texture(bark_normal, UV).rgb;
	NORMAL_MAP_DEPTH = mix(.72, 1.20, smoothstep(.4, .9, COLOR.r));
	ROUGHNESS = max(.67, arm.g);
	SPECULAR = .16;
}
