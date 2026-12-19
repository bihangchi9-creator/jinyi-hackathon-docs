shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://integration/embers/kesi/brocade.gdshaderinc"
#include "res://integration/embers/kesi/singe.gdshaderinc"
#include "res://integration/embers/kesi/selvedge.gdshaderinc"
uniform float scorch = 0.;
uniform float done = 0.;
uniform float draw = .0;
uniform float tremor = 0.;
uniform float time = 0.;
uniform vec3 touch;
uniform vec3 thumb;
uniform vec3 bamboo;
uniform vec3 bronze;
uniform vec4 tools[4];
uniform float work = 0.;
// The soft contact patches are wider than the 5 mm weave grid.
// Locate them on the actual surface once per vertex, including its roll.
varying float occlusion;
float spread(vec2 m,vec4 bar,float r) {
	vec2 v = bar.zw-bar.xy;
	float t = clamp(dot(m-bar.xy,v)/max(.000001,dot(v,v)),.0,1.);
	float width = r*(.346+.654*pow(max(.0,sin(PI*t)),.43));
	float d = length(m-bar.xy-t*v)/width;
	return exp(-d*d);
}
float contact_at(vec2 m) {
	float shadow = 0.;
	if (work>.5) {
		shadow = exp(-length((m-touch.xz)*vec2(1.,1.12))*76.);
		shadow += .87*spread(m,vec4(touch.xz,touch.xz+vec2(-.039,.046)),.018);
		shadow += exp(-length(m-thumb.xz)*42.)*.734;
		shadow += .91*spread(m,vec4(bamboo.xz,thumb.xz),.036);
		shadow += .69*spread(m,vec4(thumb.xz,thumb.xz+vec2(.103,.157)),.077);
		shadow += .74*spread(m,vec4(touch.xz,touch.xz+vec2(-.086,.158)),.078);
		shadow += .483*exp(-length(m-bronze.xz-vec2(.007,.007))*29.);
	}
	float shade = .0;
	for (int i=0;i<4;i++) {
		shade+=.823*spread(m,tools[i],.016)+.31*spread(m-vec2(.003,.004),tools[i],.026);
	}
	shade+=.58*exp(-length(m-tools[3].xy+vec2(.0,.009))*55.);
	return (1.-clamp((shadow*work+shade)*.73,.0,.78))*(1.-.316*smoothstep(.319,.359,abs(m.x)));
}
void vertex() {
	occlusion = contact_at(UV);
	float u = VERTEX.x;
	float v = UV.y;
	float warp = sin(u*255.)+.27*cos(u*617.);
	float tent = smoothstep(.121,.175,v)*(1.-smoothstep(.575,.61,v));
	float arc = .0016*sin(v*12.5-1.)*(1.-pow(abs(u)/.355,3.));
	float z = max(.0,v-.122);
	float tension = .0019*tremor*sin(z*122.-time*42.)*exp(-z*19.)*exp(-abs(u-.051)*10.);
	float tuck = smoothstep(.18,.35,u)*smoothstep(.15,1.,scorch);
	float curl = max(.0,sin(v*63.1+u*26.61)+.64*cos(u*134.3))*tuck;
	float pressing = .0037*work*exp(-length(VERTEX.xz-touch.xz)*76.);
	VERTEX.y += (warp*.00034-arc-.0009*sin(v*40.+u*11.)+.0047*curl)*tent+tension-pressing;
}
void fragment() {
	vec2 m = UV;
	vec3 g = yarn_grain(m);
	float jitter = dapple(vec2(m.x*337.,m.y*73.))-.5;
	vec2 pick = m+vec2(.00062*jitter,.00015*g.x);
	vec4 ink = silk_piece(pick);
	float gilt = ink.a;
	float red = vermilion(vec4(ink.rgb,1.));
	vec3 dye = ink.rgb;
	float uneven = floor(m.x*383.);
	float loose = filament(vec2(uneven,.68));
	float point = .211+.085*inlay(abs(m.x-.069)-.049)+.009*cos(m.x*91.)+.015*loose;
	float notch = .040+.008*floor((m.y-.148)*32.);
	float width = smoothstep(notch-.003,notch+.002,m.x);
	float raw = width*(1.-smoothstep(.13,.164,m.x))*(1.-smoothstep(point,point+.005,m.y));
	float sewn = (1.-smoothstep(.124,.15,m.y))*smoothstep(bamboo.x-.002,bamboo.x+.004,m.x)*work;
	sewn *= 1.-smoothstep(.209,.212,m.x);
	// Each section of the red weft tightens behind the returning shuttle.
	float packed = smoothstep(.0,.34,done-(m.x-.037)*3.16-(m.y-.08)*.79);
	float restitch = raw*(1.-packed)*(1.-draw*max(sewn,smoothstep(.0,.074,done)*(1.-smoothstep(.124,.15,m.y))));
	float contour = red;
	float exposed = .5+.5*sin(m.x*TAU*387.)*fly(m.x*387.);
	vec3 pale = mix(vec3(.024,.013,.011),vec3(.449,.267,.103),.776*exposed+.169*loose);
	pale *= 1.-.55*contour;
	pale *= .83+.17*smoothstep(.0,.012,abs(m.x-notch));
	pale *= .53+.47*smoothstep(.0,.008,abs(m.y-point));
	float stray_tie = smoothstep(.66,.83,filament(vec2(floor(m.y*341.),3.)));
	pale = mix(pale,vec3(.292,.013,.007),stray_tie*(1.-smoothstep(.002,.027,m.x-notch)));
	float lash = ruled(m.y-.128,.00156)*sewn+ruled(m.y-.125,.0016)*sewn;
	float pull = 1.-smoothstep(.004,.021,abs(m.x-notch));
	pale *= 1.-.316*pull;
	// A few picks are missing. Undyed warps are visible between the two colours.
	dye = mix(dye,pale,restitch);
	dye = mix(dye,vec3(.452,.017,.005),clamp(lash*draw,0.,1.));
	gilt *= 1.-restitch;
	red *= 1.-restitch;
	float scar;
	float drift;
	bool missing = singed(m,scorch,dye,scar,drift);
	// Silk flecks and a striated specular response along the weft.
	float folded = sin(m.x*57.1+1.7*sin(m.y*34.1));
	float grazing = pow(1.-clamp(abs(dot(normalize(NORMAL),VIEW)),.0,1.),2.);
	float soot_mask = (1.-scar);
	float relief = smoothstep(.13,.22,m.y)*(1.-smoothstep(.595,.646,m.y));
	vec3 slope = normalize(dFdx(VERTEX)+vec3(.000001))*(.061*g.x+.037*folded);
	slope += normalize(dFdy(VERTEX)+vec3(.000001))*(.087*g.y+.014*drift);
	NORMAL = normalize(NORMAL+slope*relief);
	float polish = smoothstep(.33,.98,done)*(1.-smoothstep(.65,1.,done));
	float fibre = .948+g.z*1.21+.038*folded;
	if (missing) {
		discard;
	}
	ALBEDO = dye*fibre*occlusion;
	ROUGHNESS = clamp(.574-.178*gilt-.082*red+.096*g.y+.39*scar,.239,.93);
	METALLIC = .316*gilt*soot_mask;
	SPECULAR = .34;
	RIM = .13+.26*gilt;
	RIM_TINT = .74;
	EMISSION = dye*(.046+.116*grazing+.084*red*soot_mask)*occlusion;
	EMISSION += vec3(.54,.138,.014)*soot_mask*(.085*gilt+polish*raw*packed*.34);
}
