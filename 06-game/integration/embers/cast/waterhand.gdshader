shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Shuran v1.1 usually sits inside a sleeve. Here the workman's forearm
// is bare. Seat the overlap just inside the wrist, without the cuff shadow.
uniform sampler2D dermis : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D horn : source_color, filter_linear_mipmap;
uniform float fair = 0.;
uniform float tension = 0.;

void vertex() {
	float joint = smoothstep(.009,.041,VERTEX.z);
	VERTEX.xy *= 1.+.15*smoothstep(-.058,-.002,VERTEX.z)-joint*.76;
	VERTEX.z *= 1.-joint*.14;
}

void fragment() {
	float nail = step(.25,COLOR.a);
	float thumb = step(.75,COLOR.a);
	vec3 albedo = mix(texture(dermis,UV).rgb,texture(horn,UV).rgb,thumb);
	albedo *= max(vec3(.89),COLOR.rgb);
	float tone = dot(albedo,vec3(.27,.61,.12));
	vec3 flesh = mix(albedo,vec3(1.,.748,.588)*(.106+tone),.48);
	flesh=mix(flesh,vec3(1.,.71,.59)*(.219+.96*tone),fair*.79);
	NORMAL_MAP=texture(detail,UV).rgb;
	NORMAL_MAP_DEPTH=mix(.29,.13,nail)*(1.-thumb);
	ALBEDO = flesh*mix(vec3(1.),vec3(.98,.962,.926),tension);
	ROUGHNESS = .71-.17*nail;
	SPECULAR = .205;
	EMISSION = ALBEDO*vec3(.039,.031,.025)*(1.+fair*.79);
}
