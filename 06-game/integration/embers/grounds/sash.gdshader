shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://world/sky/memory.gdshaderinc"
uniform vec4 dye : source_color = vec4(0.06,0.41,0.41,1.);
uniform vec4 border : source_color = vec4(0.89,0.64,0.33,1.);
uniform vec2 cloth_m;
uniform float seed;
uniform vec2 breeze;
uniform float gust;
varying vec3 world;
varying float front;

vec3 fold(vec2 uv, float t) {
	float down=uv.y;
	float phase=t*2.03 - down*3.96 + uv.x*0.81 + seed;
	float pull=gust*(0.16 + 0.082*sin(phase) + 0.07*sin(phase*0.66+seed))*down;
	float pinch=sin(uv.x*14.4+seed+1.03*down+0.7*cos(phase));
	float ridge=pinch*0.031*min(1.,cloth_m.x*2.9)*(0.25+0.75*down);
	vec2 drift=breeze*pull*cloth_m.y;
	float y=cloth_m.y*(down - (0.017*pinch+pull*pull)*down);
	return vec3((uv.x-.5)*cloth_m.x+drift.x,-y,drift.y+ridge);
}
void vertex() {
	float t=field_time(TIME);
	VERTEX=fold(UV,t);
	vec3 along=fold(UV+vec2(.002,0),t)-VERTEX;
	vec3 down=fold(UV+vec2(0,.002),t)-VERTEX;
	NORMAL=normalize(cross(down,along));
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float edge(float d, float width) {
	float aa=max(fwidth(d),.0001);
	return 1.-smoothstep(width-aa,width+aa,abs(d));
}
void fragment() {
	vec2 metres=UV*cloth_m;
	float selvage=min(UV.x,1.-UV.x)*cloth_m.x;
	float bottom=(1.-UV.y)*cloth_m.y;
	vec2 p=vec2(UV.x-.5,metres.y/cloth_m.x);
	vec2 rad=vec2(p.x,fract(p.y)-.5);
	float r=length(rad), angle=atan(rad.y,rad.x+.00001);
	float curl=(sin(angle*6.)*.016+.071);
	float stroke=edge(r-.22,.006)+edge(r-.193,.004)+edge(r-.106-.029*cos(angle*6.),.011)+edge(r-curl,.005)+edge(r,.021);
	float diamond=abs(rad.x)+abs(rad.y);
	float accent=clamp(stroke+edge(diamond-.393,.007)+edge(diamond-.36,.004),0.,1.);
	float seam=clamp(edge(selvage-.022,.005)+edge(selvage-.038,.002)+edge(bottom-.067,.009)+edge(bottom-.036,.005),0.,1.);
	float band=edge(bottom-.143,.038);
	float filler=abs(fract(metres.x*14.)-.5)+abs(bottom-.143)*14.;
	seam=max(seam,band*edge(filler-.45,.119));
	float weave=sin(metres.x*811.)*sin(metres.y*991.)*(1.-smoothstep(.001,.005,length(fwidth(metres))));
	float gilt=clamp(seam+accent*.52*smoothstep(.09,.28,cloth_m.x),0.,1.);
	vec3 base=dye.rgb*(.87+.046*sin(148.*UV.x)+.121*weave+.08*sin(18.*UV.x));
	base*=1.-.47*band;
	ALBEDO=mix(base,border.rgb,gilt);
	EMISSION=base*.115;
	ROUGHNESS=.72-.34*gilt;
	METALLIC=gilt*.42;
	BACKLIGHT=base*.52;
	RIM=.11;
	RIM_TINT=.77;
}
