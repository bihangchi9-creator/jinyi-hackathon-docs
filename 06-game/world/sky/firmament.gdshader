shader_type sky;
render_mode use_half_res_pass;
#include "res://world/sky/memory.gdshaderinc"
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 sun_dir;
uniform vec3 glare : source_color;
uniform float brightness;
uniform float cover;
uniform float nimbus : hint_range(0.0,1.0) = 0.0;

float cloud_field(vec2 p, float t) {
	vec2 shift = vec2(.00084,-.00033)*t;
	vec2 curl = vec2(textureLod(weather,p*.36-shift,.0).r, textureLod(weather,p*.38+.43-shift,.0).r);
	vec2 loc = p-shift+(curl-.5)*.15;
	float c = textureLod(weather,loc,0.).r;
	c += .36*(textureLod(weather,loc*2.76+shift*.21,0.).r-.5);
	c += .13*(textureLod(weather,loc*6.04+shift*.37,0.).r-.5);
	return c;
}
void sky() {
	vec3 d = normalize(EYEDIR);
	float elev = max(.0,d.y);
	float s = max(.0,dot(d,sun_dir));
	if (AT_HALF_RES_PASS) {
		vec2 p = d.xz / max(.085,elev+.055);
		vec2 at = p*vec2(.16,.31);
		float c = cloud_field(at,field_time(TIME));
		float plume = cloud_field(at*vec2(.32,.93)+.43,field_time(TIME)*.7);
		float thickness = smoothstep(cover-.15,cover+.13,c);
		float sunward = cloud_field(at+sun_dir.xz*.018,field_time(TIME));
		float occl = smoothstep(cover-.1,cover+.18,sunward);
		float rim = max(.0,c-sunward);
		float scatter = pow(s,7.);
		vec3 light = mix(vec3(.40,.49,.63),glare,clamp(.5 + scatter*.46 + rim*3.2-occl*.42,0.,1.));
		float opacity = thickness*.61+smoothstep(.43,.88,plume)*.25;
		COLOR = light*brightness*(1.25+rim*2.3+scatter*1.04);
		ALPHA = clamp(opacity*smoothstep(.025,.21,elev),0.,.99);
		if (nimbus>.001) {
			// A solid ceiling of soft grey with a darker lower layer.
			// Retain distance and texture all the way down to the hills.
			float strata=smoothstep(.136,.961,.62*c+.55*plume-.036);
			vec3 veil=mix(vec3(.54,.596,.635),vec3(.137,.181,.239),strata);
			veil=mix(horizon,veil,smoothstep(.02,.59,elev));
			COLOR=mix(COLOR,veil*brightness,nimbus);
			ALPHA=mix(ALPHA,.97,nimbus);
		}
	} else {
		vec3 sky_color = mix(horizon,zenith,1.0-exp(-elev*3.7));
		sky_color *= brightness;
		sky_color += (1.-nimbus)*(1.-nimbus)*glare*(pow(s,4.)*.22 + pow(s,32.)*.62 + pow(s,310.)*2.7);
		sky_color += (1.-nimbus)*(1.-nimbus)*glare*(1.-smoothstep(.004,.007,length(d-sun_dir)))*13.;
		sky_color = mix(sky_color,HALF_RES_COLOR.rgb,HALF_RES_COLOR.a);
		COLOR = mix(horizon*.24,sky_color,smoothstep(-.26,.01,d.y));
	}
}
