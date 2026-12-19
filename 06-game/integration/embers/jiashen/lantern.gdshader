shader_type canvas_item;
render_mode unshaded;
uniform sampler2D negative_a : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D negative_b : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D vapour : filter_linear_mipmap, repeat_enable;
uniform vec4 film_a;
uniform vec4 film_b;
#include "res://integration/embers/kesi/chapter.gdshaderinc"
uniform bool carries_silk;
uniform float now;
uniform float air;
uniform float weight;
uniform float dissolve;
uniform vec2 ratio;
uniform vec2 fire;
uniform vec4 focus;
uniform vec3 cast;
uniform float quiet;

vec3 picture(sampler2D plate, vec4 lens, vec2 centre, float heat, vec2 p) {
	vec2 uv=(p-.5)*ratio*lens.z+lens.xy;
	vec2 direction=(p-centre)*vec2(1.44,1.);
	float r=smoothstep(.19,.94,length(direction));
	float b=(.35+1.5*r*r+lens.w)*.00055;
	vec2 f=b*vec2(.56,1.);
	vec3 image=texture(plate,uv).rgb*.52;
	image+=.12*(texture(plate,uv+f).rgb+texture(plate,uv-f).rgb);
	image+=.12*(texture(plate,uv+vec2(f.x,-f.y)).rgb+texture(plate,uv+vec2(-f.x,f.y)).rgb);
	// Only surfaces already reflecting fire take the changing light.
	float warmed=clamp(2.1*(image.r-image.b),.0,1.);
	image*=1.+warmed*heat*vec3(.147,.109,.052);
	return image;
}
// Only shot 03 has a bare silk ground. These coordinates live on the
// original plate, before camera movement and the cross-dissolve.
vec3 woven_sample(vec3 cloth, vec2 plate) {
	vec2 d = plate * vec2(1672.,941.) - vec2(329.,741.);
	vec2 p = vec2(dot(d,vec2(.914,.406)),dot(d,vec2(-.406,.914)));
	float fold = dot(d,vec2(.51,.86));
	p.y += 3.7*sin(.078*fold) + 1.8*sin(.048*d.x);
	p.x -= 2.8*sin(.089*fold) + .06*p.y;
	vec2 sample_uv = .5 + p / vec2(clamp(193. + .27*p.y,141.,228.),189.);
	vec4 mark = chapter(sample_uv);
	vec3 dyed = cloth * (vec3(.19,.103,.086) + mark.rgb*vec3(1.055,.81,.84));
	return mix(cloth,dyed,mark.a*.965);
}

float fly(vec2 p,float t,float scale,float seed) {
	vec2 u=p*vec2(1.78,1.)*scale;
	u+=vec2(-1.08,.83)*t+seed;
	vec2 cell=floor(u);
	vec2 l=fract(u)-.5;
	float id=fract(sin(dot(cell,vec2(95.81,81.29)))*3754.);
	vec2 d=l+vec2(.2*sin(t*1.7+id*71.),.21*cos(t+id*35.));
	float pulse=smoothstep(.84,.98,id)*smoothstep(-.2,.68,sin(t*2.28+id*61.));
	d=vec2(d.x+d.y*.47,d.y-d.x*.5)*vec2(1.89,.81);
	return exp(-dot(d,d)*1406.)*pulse;
}
void fragment(){
	vec2 p=UV;
	float t=now*(1.-.78*quiet);
	float motion=texture(vapour,p*vec2(.85,.67)+vec2(-.047,.071)*t).r;
	float cloud=texture(vapour,p*vec2(1.44,.88)+vec2(-.087,.04)*t).r;
	float mist=motion*.61+cloud*.39-.5;
	float reveal=smoothstep(.0,1.,dissolve+mist*1.8*sin(dissolve*3.14159));
	float flicker=(.38*sin(7.1*t)+.14*cos(t*17.9)+.18*sin(t*3.82)+.79*mist)*(1.-quiet);
	vec3 a=picture(negative_a,film_a,focus.xy,fire.x*flicker,p);
	vec3 b=picture(negative_b,film_b,focus.zw,fire.y*flicker,p);
	if (carries_silk) { a=woven_sample(a,(p-.5)*ratio*film_a.z+film_a.xy); }
	vec3 ink=mix(a,b,reveal);
	float transition=sin(reveal*3.14159);
	vec3 fog=vec3(.15,.08,.046)+.11*mist;
	ink=mix(ink,fog,clamp(transition*(.26+.46*mist)+.076*air*cloud,0.,1.));
	float spark=fly(p,t,12.3,71.)+.51*fly(p,t*.82,21.,161.);
	ink+=spark*air*vec3(1.,.326,.082)*(1.-quiet);
	float edge=1.-.225*smoothstep(.36,.88,length((p-.5)*vec2(1.23,1.)));
	float border=smoothstep(.0,1.,weight+.82*mist*sin(weight*3.14159));
	COLOR=vec4(ink*cast*edge,border);
}
