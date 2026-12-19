shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D dermis : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D horn : source_color, filter_linear_mipmap;
uniform float ash = 0.;
uniform float tension = 0.;

void fragment() {
	// One surface per hand. Vertex alpha selects skin, nail, or thumbnail.
	float nail = step(.25, COLOR.a);
	float thumb = step(.75, COLOR.a);
	vec3 pigment = mix(texture(dermis, UV).rgb, texture(horn, UV).rgb, thumb) * COLOR.rgb;
	vec3 grain = texture(detail, UV).rgb;
	NORMAL_MAP = grain;
	NORMAL_MAP_DEPTH = (1. - thumb) * mix(.34,.14,nail);
	float rim = 1. - clamp(dot(NORMAL, VIEW),0.,1.);
	float soot = clamp(ash * (1.03 + .86 * (grain.r - .5)), 0., 1.);
	vec3 flush = mix(vec3(1.),vec3(1.04,.912,.875),tension*(1. - nail));
	// Preserve the scanned skin texture while easing the deep creases
	// under sharp grazing light from the oil lamp.
	float value = dot(pigment,vec3(.27,.61,.12));
	pigment = mix(pigment,vec3(1.,.629,.423)*(.115+.956*value),.233*(1.-nail));
	vec3 dye = pigment * flush * mix(vec3(1.),vec3(.44,.52,.59),soot);
	ALBEDO = dye;
	ROUGHNESS = mix(.65,.43,nail) + .08*soot;
	SPECULAR = mix(.176,.244,nail);
	EMISSION = dye * (.056+.067*rim*rim) * vec3(1.,.76,.67);
	RIM = .12;
	RIM_TINT = .56;
}
