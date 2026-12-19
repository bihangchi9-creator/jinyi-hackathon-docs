shader_type spatial;
render_mode world_vertex_coords, cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://world/flora/wind.gdshaderinc"

uniform sampler2D sprays : source_color, filter_linear_mipmap, repeat_disable;
uniform float season = 0.;
uniform vec4 climber = vec4(0.);
varying vec3 branch_normal;
varying float density;
varying float falloff;
varying float clearing;

void vertex() {
	vec3 p = VERTEX;
	VERTEX += branch_wind(p, p.y - MODEL_MATRIX[3].y, COLOR.a, TIME);
	branch_normal = normalize(mat3(VIEW_MATRIX) * NORMAL);
	float gap = length(CAMERA_POSITION_WORLD - p);
	// Part nearby sprays only along the sightline inside a crown.
	clearing=1.;
	if (climber.w > .5) {
		// In first person, look through a gap immediately in front of
		// the face. In third person the gap ends at the shoulders.
		vec3 over=climber.xyz-INV_VIEW_MATRIX[2].xyz*max(0.,climber.w-1.);
		vec3 path = CAMERA_POSITION_WORLD-over;
		float along=clamp(dot(p-over,path)/max(.04,dot(path,path)),.0,1.);
		float radius=length(p-over-along*path);
		clearing=smoothstep(.794,1.41,radius);
	}
	density = smoothstep(16.0, 94.0, gap);
	falloff = .94 + .13 * sin(p.z * .5 + p.x * .6);
}

void fragment() {
	vec4 sample_leaf = texture(sprays, UV);
	// Clamp the outermost mip texels before adjacent atlas cells can bleed in.
	vec2 cell = fract(UV * 2.);
	float edge = min(min(cell.x, 1.-cell.x), min(cell.y, 1.-cell.y));
	ALPHA = clearing * sample_leaf.a * smoothstep(.003, .056, edge);
	ALPHA_SCISSOR_THRESHOLD = mix(.45, .28, density);
	NORMAL = normalize(branch_normal);
	vec3 pigment = sample_leaf.rgb * COLOR.rgb * falloff;
	if (UV.y < .5 || UV.x < .5) {
		// Dark, cool interiors offset the warm tips of exposed sprays.
		float ash = dot(pigment,vec3(.32,.57,.11));
		pigment = mix(pigment,vec3(ash),.12) * vec3(.72,.75,.84);
	}
	if (season>0.) {
		float luma = dot(pigment,vec3(.28,.62,.1));
		vec3 tint = mix(vec3(.94,1.29,.61),vec3(.61,1.,.48),smoothstep(.52,1.6,season));
		tint = mix(tint,vec3(2.17,.97,.31),smoothstep(1.56,2.24,season));
		tint = mix(tint,vec3(1.39,1.65,1.87),smoothstep(2.42,3.,season));
		pigment = mix(pigment,luma*tint,.82*smoothstep(.0,.51,season)*(1.-smoothstep(3.17,4.,season)));
	}
	ALBEDO = pigment;
	AO = .66 + .34 * COLOR.a;
	BACKLIGHT = pigment * vec3(.57, .46, .18);
	ROUGHNESS = .86;
}
