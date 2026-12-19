#include "res://integration/embers/kesi/chapter.gdshaderinc"
uniform vec2 fire_pair=vec2(-1.,1.);

// A pale pounced drawing remains visible before the silk goes in. Short
// steps across the warps catch the light as the new weft finds its place.
vec2 lay_in(vec2 uv,float phase){
	float column=floor(uv.x*119.);
	float return_at=uv.y+.063*cos(uv.x*6.31+.34)+.016*sin(column*32.63);
	float weft=return_at+smoothstep(.0,.88,max(.0,phase))*1.32-1.16;
	float fill=smoothstep(-.037,.025,weft);
	float front=1.-smoothstep(.005,.057,abs(weft));
	float strand=sin(uv.x*747.7);
	float loose=(1.-smoothstep(.0,.191,abs(weft)))*smoothstep(.1,.74,strand);
	return vec2(fill,.8*front+.52*loose);
}

vec3 unworked(vec3 dye,float mask,float phase){
	float tint=phase<-.75?.48:.156;
	return mix(vec3(.765,.525,.208),dye,1.-mask*(1.-tint));
}

vec3 fire_patch(vec3 silk,vec2 uv,float phase,float glint,inout float gold,inout float imprint,inout float crest){
	vec4 thread=chapter(uv);
	float r=length(uv-.5);
	float grad=max(.0005,fwidth(r)*.55);
	vec3 flax=vec3(.634,.416,.198)+vec3(.043,.035,.021)*sin(uv.y*197.)*(1.-smoothstep(.01,.025,grad));
	thread.rgb=mix(flax,thread.rgb,thread.a);
	thread.a=1.-smoothstep(.481-grad,.481+grad,r);
	vec2 seam=lay_in(uv,phase);
	float flame=vermilion(thread);
	float sheen=glint*.158*flame*seam.x;
	vec3 base=mix(unworked(thread.rgb,flame,phase),thread.rgb,seam.x);
	float twig=smoothstep(.41,.64,flame);
	vec3 highlight=vec3(.944,.658,.209)*seam.y*(.28+.715*twig);
	imprint=mix(imprint,.135+.54*flame*seam.x+.173*seam.y,thread.a);
	gold=mix(gold,.456-.258*flame+.091*glint+.65*seam.y,thread.a);
	crest=max(crest,thread.a*(sheen+.611*seam.y));
	return mix(silk,base+highlight,thread.a);
}
