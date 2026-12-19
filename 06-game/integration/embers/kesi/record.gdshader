shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://integration/embers/kesi/brocade.gdshaderinc"
#include "res://integration/embers/kesi/singe.gdshaderinc"
#include "res://integration/embers/kesi/selvedge.gdshaderinc"

// One scale across both leaves. The diagram uses ink and survey lines.
// No gold thread or raised work touches this page.
uniform vec2 dimensions;
uniform vec2 paper;
uniform float sheet_centre;
uniform float scorch;
uniform bool diagram;
float guide(vec2 p, float width) {
	return max(ruled(p.x,width),ruled(p.y,width));
}
void fragment() {
	vec2 paper_m = (UV-.5)*paper;
	vec2 at = paper_m-vec2(.0,sheet_centre);
	vec2 uv = at/dimensions+.5;
	vec2 border = .5*dimensions-abs(at);
	float distance_in = min(border.x,border.y);
	float wide = max(.0004,fwidth(distance_in));
	float inside = smoothstep(-wide,wide,distance_in);
	float grain = .038*(dapple(paper_m*vec2(947.,368.))-.5);
	grain += .054*(dapple(paper_m*vec2(37.,28.))-.5);
	vec3 base = (diagram ? vec3(.592,.511,.369) : vec3(.387,.303,.193))*(.987+grain);
	vec2 m = cut_length(clamp(uv,vec2(0.),vec2(1.)));
	vec4 ink = silk_piece(m);
	vec3 indigo = vec3(.025,.051,.052);
	vec3 brick = vec3(.252,.053,.021);
	float clips = .46*exp(-length(vec2(max(.0,abs(paper_m.x)-.086),paper_m.y+.345))*69.);
	if (diagram) {
		// Four crop marks and a millimetre-scale drawing grid register
		// the missing contours against the surviving warp.
		vec2 mm = at*1000.;
		vec2 metric = abs(fract(mm/22.+.5)-.5)*22.;
		float axes = guide(mm,.47);
		float grid = guide(metric,.238);
		float corners = guide(border,.00076) * smoothstep(.003,.008,-distance_in)*(1.-smoothstep(.019,.028,-distance_in));
		base = mix(base,indigo,.72*corners);
		vec3 pigment = base;
		float red = smoothstep(.55,.82,1.-ink.g/max(.001,ink.r));
		float teal = 1.-smoothstep(-.004,.036,ink.r-ink.g);
		float contour = clamp(ink.a*.97,.0,1.);
		float hatch = ruled(fract((m.x+m.y*.7)*94.)-.5,.158);
		float pen = clamp(2.1*max(length(dFdx(ink.rgb)),length(dFdy(ink.rgb))),.0,.88);
		pigment = mix(pigment,indigo,teal*(.672+.19*hatch));
		pigment = mix(pigment,brick,red*(.264+.317*hatch));
		pigment = mix(pigment,vec3(.147,.071,.026),contour*.893);
		// A dry tracing before the full swatch settles over the page.
		float flame = vermilion(chapter((m-vec2(.0,.333))/.298+.5));
		pigment = mix(pigment,vec3(.183,.016,.006)*(.78+.65*hatch),flame);
		pigment = mix(pigment,vec3(.068,.034,.017),pen*.911);
		base = mix(base,mix(indigo,pigment,.41),inside*(.124+.319*pen+.25*flame));
		base = mix(base,indigo,(grid*.164+axes*.103)*smoothstep(-.019,-.009,distance_in));
	} else {
		// The small offset shadow follows the burn instead of projecting
		// a dark rectangular card across empty air.
		float scar;
		float drift;
		vec3 under = ink.rgb;
		bool missing = singed(m+vec2(.004,-.0025),scorch,under,scar,drift);
		float shadow = smoothstep(-.007,.003,distance_in);
		if (missing) shadow *= .11;
		base *= 1.-.54*shadow;
	}
	float line = max(ruled(paper_m.y+.291,.00071),ruled(paper_m.y-.255,.00071));
	line *= 1.-smoothstep(.269,.274,abs(paper_m.x));
	base = mix(base,indigo,.96*line);
	float lip = min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	base *= (.91+.09*smoothstep(.0,.018,lip))*(1.-clips);
	ALBEDO = base;
	ROUGHNESS = .911;
	SPECULAR = .09;
}
