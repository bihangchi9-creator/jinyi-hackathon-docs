shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D brocade : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

// The streaming scarf and cape occupy two reserved U ranges. Large folds
// follow the skeleton. Only the small travelling creases are evaluated here.
uniform vec4 motion;
void vertex() {
	if (UV.x > 9.0) {
		float scarf = step(11.0, UV.x);
		UV.x -= 10.0 + 2.0*scarf;
		float hem = smoothstep(0.15, 1.0, UV2.y);
		float phase = UV2.y*12.0 - motion.x*5.0 + UV.x*11.0;
		float flutter = hem*(0.004+0.012*motion.y+0.006*scarf);
		VERTEX.z += sin(phase)*flutter;
		VERTEX.y += cos(phase)*flutter*0.48;
		VERTEX.x += sin(phase*0.65)*flutter*motion.w*0.70;
		VERTEX.x -= motion.z*hem*0.037;
		NORMAL = normalize(NORMAL-vec3(11.0,-13.0,0.0)*cos(phase)*flutter);
	}
}

float mottling(vec2 p) {
	vec2 tile = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	float key = dot(tile,vec2(1.0,71.0));
	vec4 a = fract((key+vec4(0,1,71,72))*0.1031);
	a *= a+31.32;
	a = fract(a*(a+a));
	return mix(mix(a.x,a.y,f.x),mix(a.z,a.w,f.x),f.y);
}

void fragment() {
	vec3 color = pow(COLOR.rgb, vec3(COLOR.a < 0.2 ? 1.92 : 2.12));
	float material = COLOR.a;
	bool straw = material > 0.4 && material < 0.6;
	vec2 thread = straw ? vec2(UV.x * 138.0, UV.y * 98.0) : UV * 310.0;
	vec2 coverage = 1.0-smoothstep(vec2(0.14), vec2(0.52), fwidth(thread));
	vec2 yarn = sin(thread*TAU)*coverage;
	float weave = yarn.x*yarn.y + 0.45*yarn.x + 0.25*yarn.y;
	float grain = mottling(UV*51.0)-0.5;
	float dust = mottling(UV*12.0)-0.5;
	ROUGHNESS = 0.83;
	SPECULAR = 0.21;
	if (material < 0.2) {
		vec4 ink = texture(brocade, UV2);
		color = mix(color, ink.rgb, ink.a * 0.85);
		color *= 1.0 + 0.14*weave + 0.16*grain + 0.11*dust;
		ROUGHNESS -= 0.24*ink.a;
		METALLIC = 0.19*ink.a;
		float silk = pow(max(1.0-abs(dot(VIEW,NORMAL)),0.0), 3.5);
		color += vec3(0.061,0.071,0.078)*silk;
		RIM = 0.30;
		RIM_TINT = 0.65;
		BACKLIGHT = color*0.18;
	} else if (material < 0.4) {
		ROUGHNESS = 0.61+0.15*grain;
		color *= 1.0 + 0.16*grain + 0.07*dust;
	} else if (material < 0.6) {
		float band = sin(UV.y*61.0*TAU)*(1.0-smoothstep(0.15,0.5,fwidth(UV.y)*61.0));
		color *= 0.91 + 0.30*weave + 0.18*band + 0.23*grain + 0.13*dust;
		ROUGHNESS = 0.80 - 0.12*yarn.y;
	} else if (material < 0.8) {
		METALLIC = 0.53;
		ROUGHNESS = 0.41;
		SPECULAR = 0.5;
	} else {
		ROUGHNESS = 0.80;
	}
	ALBEDO = color;
}
