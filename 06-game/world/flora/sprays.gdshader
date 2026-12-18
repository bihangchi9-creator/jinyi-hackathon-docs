shader_type spatial;
render_mode world_vertex_coords, cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://world/flora/wind.gdshaderinc"

uniform sampler2D sprays : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 branch_normal;
varying float density;
varying float falloff;

void vertex() {
	vec3 p = VERTEX;
	VERTEX += branch_wind(p, p.y - MODEL_MATRIX[3].y, COLOR.a, TIME);
	branch_normal = normalize(mat3(VIEW_MATRIX) * NORMAL);
	float gap = length(CAMERA_POSITION_WORLD - p);
	density = smoothstep(16.0, 94.0, gap);
	falloff = .94 + .13 * sin(p.z * .5 + p.x * .6);
}

void fragment() {
	vec4 sample_leaf = texture(sprays, UV);
	// Clamp the outermost mip texels before adjacent atlas cells can bleed in.
	vec2 cell = fract(UV * 2.);
	float edge = min(min(cell.x, 1.-cell.x), min(cell.y, 1.-cell.y));
	ALPHA = sample_leaf.a * smoothstep(.003, .056, edge);
	ALPHA_SCISSOR_THRESHOLD = mix(.45, .28, density);
	NORMAL = normalize(branch_normal);
	vec3 pigment = sample_leaf.rgb * COLOR.rgb * falloff;
	if (UV.y < .5 || UV.x < .5) {
		// Dark, cool interiors offset the warm tips of exposed sprays.
		float ash = dot(pigment,vec3(.32,.57,.11));
		pigment = mix(pigment,vec3(ash),.12) * vec3(.72,.75,.84);
	}
	ALBEDO = pigment;
	AO = .66 + .34 * COLOR.a;
	BACKLIGHT = pigment * vec3(.57, .46, .18);
	ROUGHNESS = .86;
}
