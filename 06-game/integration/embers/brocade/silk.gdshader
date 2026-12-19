shader_type spatial;
render_mode cull_disabled;

uniform sampler2D weave : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D inlay : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
#include "res://integration/embers/brocade/return.gdshaderinc"
uniform float glance : hint_range(-1.0,1.0) = 0.0;
varying vec3 cloth;
varying vec3 along;
varying vec4 metal;
varying vec3 yarn;
const vec3 COPPER=vec3(.65,.27,.042);
const vec3 GOLD=vec3(.93,.595,.19);
const vec3 LAPIS=vec3(.008,.026,.033);
const vec3 LAC=vec3(.105,.009,.003);
const float TAUT=6.2831853;
float sq(float a){return a*a;}
float bar(float x,float w){
	float r = max(fwidth(x)*.50,.00005);
	return 1.-smoothstep(w-r,w+r,abs(x));
}
float thread(float phase){
	return sin(phase)*(1.-smoothstep(1.7,4.3,fwidth(phase)));
}
float mirror(float x){return 1.-abs(mod(x,2.)-1.);}
float grain(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}

#include "res://integration/embers/brocade/court.gdshaderinc"
#include "res://integration/embers/brocade/jackets.gdshaderinc"

void vertex(){
	cloth=vec3(CUSTOM0.x,VERTEX.y,CUSTOM0.y);
	// The shoulders are tied to the rod. Sleeves drop a little between
	// supports. Gravity draws each hem forward, with a slack return fold.
	float fall=clamp((cloth.z-cut.z)/(cut.w-cut.z),0.,1.);
	float ax=abs(cloth.x);
	float wing=smoothstep(.28,.65,ax);
	float roll=cloth.x*15.1+.65*cos(9.*cloth.x+3.5*fall);
	float plume=(.013*sin(roll)+.009*sin(roll*1.63))*fall;
	float drift=.012*sin(fall*4.+cloth.x*4.+glance*2.4+float(style)) *fall*fall;
	float drop=.024*wing*wing+.012*wing*sin(cloth.x*7.)*fall+.006*fall*sin(roll);

	VERTEX.z+=.22*drop;
	VERTEX.y+=.28*plume+.36*drift;
	NORMAL=normalize(NORMAL+vec3(-fall*.041*cos(roll),.0,-.022*fall)*NORMAL.y);
	// The bound lower edge rolls back towards the collar on a change
	// of sample. Preserve one set of coordinates on the bent cloth.
	float bend=VERTEX.z-mix(cut.w+.03,cut.z-.19,furl);
	if (bend>.0){
		float angle=clamp(bend/.044,.0,4.5);
		VERTEX.z+=.044*sin(angle)-bend;
		VERTEX.y+=.044*(1.-cos(angle));
		NORMAL.yz=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*NORMAL.yz;
	}
	along=normalize((MODELVIEW_MATRIX*vec4(1.,0.,0.,0.)).xyz);
}
// Use a plain patch of the same silk as the ground of the cords, facing
// and fire motif. The relief follows the weave, even under the red silk.
float jacquard(vec2 p){
	vec2 tile=vec2(mirror(p.x/.047),mirror(p.y/.047));
	vec2 sample_at=(vec2(12.,468.)+tile*vec2(96.,89.))/vec2(1536.,1024.);
	return texture(weave,sample_at).r-.51;
}

void fragment(){
	vec2 p=cloth.xz;
	float s=UV.y;
	float e=UV.x;
	float part=UV2.x;
	float shade=UV2.y;
	float nap=jacquard(p);
	float under=0.;
	float crest=0.;
	float imprint=0.;
	vec3 silk=vec3(0.);
	if(p.y-mix(cut.w+.03,cut.z-.19,furl)>.171){discard;}
	if(verso && part>2.5 && part<7.5 && style<2){discard;}
	float gold=.0;
	float silver=.0;
	bool red=style==1;
	vec3 tie=red?vec3(.245,.003,.012):vec3(.611,.281,.019);
	if (part>8.5){
		vec3 bias=style==0?vec3(.318,.094,.005):(style==1?vec3(.148,.003,.008):(style==2?vec3(.005,.081,.067):vec3(.29,.102,.066)));
		vec3 broider=style==0?vec3(.567,.26,.032):(style==1?vec3(.423,.011,.013):(style==2?vec3(.011,.17,.126):vec3(.55,.216,.053)));
		if(part>9.5){
			float edge=bar(e-.39,.054)+bar(e-.56,.02);
			silk=mix(mix(bias,broider,e),GOLD,.58*edge);
			gold=edge*.84;
		} else {
			float cord=bar(e-.057,.016)+bar(e-.912,.017);
			float lit=pow(abs(e*2.-1.),2.8);
			silk=mix(bias*.082,broider,lit);
			silk=mix(silk,GOLD,cord*.61);
			gold=cord*.87;
		}
		under=.76;
	} else if(part>7.5){
		silk=style==2?vec3(.012,.046,.04):(style==3?vec3(.4,.27,.106):vec3(.118,.025,.018));
		under=.66;
	}else if(style>=2){
		if(part<1.5){
			if(style==2){
				silk=doublet(p,gold,silver,crest,imprint);
			}else{
				silk=hares(p,gold,silver,crest,imprint);
			}
			float binding=bar(e-.0047,.00061);
			silk=mix(silk,GOLD,binding*(style==2?.132:.341));
			shade*=1.-.28*exp(-sq(e/.0048));
		}else{
			silk=seam(part,p,e,s,gold,imprint);
			under=.47;
		}
	}
	else if(part<1.5){
		silk=regalia(p,gold,silver,crest,imprint);
		// The tape is two passes of gold and the narrow red return of
		// the lining at the cuff. Keep the ground visible up to the edge.
		float cord=bar(e-.0043,.00067)+.64*bar(e-.0082,.00043);
		float bound=1.-smoothstep(.001,.0022,e);
		silk=mix(silk,tie,bound);
		silk=mix(silk,GOLD,cord*.63);
		gold=max(gold,cord*.9);
		shade*=1.-.26*exp(-sq(e/.004));
		if(!verso && part<.5){
			vec2 q=(p-vec2(.0,cut.z+.069))/vec2(.091,red?.125:.105);
			if(length(q)<.91){silk=tie*.085;gold=.0;}
			shade*=1.-.33*exp(-sq((length(q)-1.)/.17));
		}
	}
	else if(part<2.5){
		float t=bar(e-.32,.067);
		silk=mix(tie*.63,COPPER,t);
		gold=t;
	}
	else if(part<3.5){
		vec3 lining=texture(weave,vec2(.082,.10)+vec2(p.x,p.y-cut.z)*.62).rgb;
		silk=mix(vec3(.54,.283,.048),lining,.39);
		silk*=.095+.12*smoothstep(.0,.19,e);
		if(e>.194){
			silk=red?vec3(.291,.006,.017):vec3(.618,.289,.047);
			vec2 band=vec2(fract(s/.054)-.5,(e-.62)*1.61);
			silk=sign_at(silk,band,5);
			silk*=vec3(1.,1.06,1.13);
		}
		float cord=bar(e-.225,.024)+bar(e-.298,.011)+bar(e-.932,.019);
		gold=.247+.712*cord;
		imprint=silk.r+.263*cord;
		silk=mix(silk,GOLD,cord);
		under=.78;
	}
	else if(part<4.5){
		float t=.91*bar(e-.092,.027)+.91*bar(e-.825,.026);
		silk=mix(texture(field,(p+vec2(.037,.072))/vec2(.589,.456)).rgb,tie,.43);
		silk=mix(silk,GOLD,t);
		gold=t;
		under=.69;
	}
	else if(part<5.5){
		float flower=bar(e-.56+.19*cos(s*6.),.103);
		silk=mix(GOLD*.81,tie,flower*.7);
		gold=.97;
	}
	else if(part<6.5){
		float stripe=.5+.5*thread(1720.*s+e*2.);
		silk=mix(tie,GOLD,stripe);
		gold=.29+.45*stripe;
	}
	else{
		float lip=bar(e-.052,.021)+bar(e-.941,.024);
		float twill=thread(911.*s+e*72.);
		silk=mix(tie,GOLD,lip*.7)*(1.+twill*.14);
		gold=.34+.61*lip;
		under=.66;
	}
	if(part<1.5){
		// The return seam sits in a shallow shadow behind a padded cord.
		float piping=exp(-sq((e-.009)/.0031));
		shade*=.99-.19*exp(-sq((e-.014)/.009))+.09*piping;
		imprint+=.58*piping;
		if(!verso && style>=2) shade*=1.-.23*exp(-sq((abs(p.x)-.029)/.023));
	}
	if(part>1.5 && part<2.5){
		float cord=bar(e-.116,.041)+.76*bar(e-.16,.007);
		vec3 lining=style==2?vec3(.006,.034,.03):(style==3?vec3(.48,.29,.112):vec3(.227,.022,.009));
		silk=mix(mix(silk,lining,smoothstep(.135,.33,e)),GOLD,cord*.69);
		gold=max(gold*.48,cord*.72);
		shade*=1.-.26*smoothstep(.24,.94,e);
	}
	silk*=1.+nap*under*1.48;
	imprint+=under*nap*1.48;
	if(part<1.5){
		// Strands in the raised portions catch the oblique window light.
		// The low silk in a pleat receives substantially less sky light.
		float full=clamp((cloth.y-.016)/.193,.0,1.);
		shade*=mix(.59,1.06,sqrt(full));
		float rake=clamp(dot(normalize(NORMAL),normalize(vec3(-.69,.43,.75))),.0,1.);
		shade*=.70+.35*rake;
		vec3 base=style==0?vec3(.895,.762,.64):vec3(.947,.85,.802);
		silk*=mix(base,vec3(1.),.82*full);
	}
	float g=grain(floor(p*1840.))-.5;
	float resolution=1.-smoothstep(.0003,.00145,length(fwidth(p)));
	float warp=thread(p.x*6750.+.6*sin(p.y*205.));
	float weft=thread(p.y*5520.+.5*cos(p.x*191.));
	float h=.138*(warp+weft)+.29*g*resolution;
	silk*=vec3(.92,1.,1.083)*(1.+h);
	// Screen-space height gradient projected onto the tangent plane.
	// Filtering first keeps one thread from aliasing across the whole skirt.
	vec3 dx=dFdx(VERTEX);
	vec3 dy=dFdy(VERTEX);
	vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
	float d=dot(dx,r1);
	float height=imprint*.00047+h*.00014;
	vec3 slope=sign(d)*(dFdx(height)*r1+dFdy(height)*r2)/max(abs(d),.00000001);
	NORMAL=normalize(NORMAL-clamp(slope,vec3(-.36),vec3(.36)));
	vec3 dir=normalize(along-NORMAL*dot(NORMAL,along));
	yarn=part<1.5?normalize(mix(dir,cross(dir,NORMAL),smoothstep(.295,.481,abs(p.x))*(1.-smoothstep(-.33,-.06,p.y)))):dir;
	metal=vec4(clamp(.10+.90*gold,0.,1.),silver,crest,shade);
	ALBEDO=silk*shade;
	AO=clamp(shade,.25,1.);
	ROUGHNESS=.51-.22*clamp(gold,.0,1.);
	SPECULAR=.32;
}

void light(){
	// The floating metal weft makes a broad grazing reflection across each
	// fold and a tighter glint along its raised lip. No emissive decal.
	vec3 h=normalize(VIEW+LIGHT);
	float nl=max(dot(NORMAL,LIGHT),0.);
	float nv=max(dot(NORMAL,VIEW),0.);
	float nh=max(dot(NORMAL,h),0.);
	float vh=clamp(dot(VIEW,h),0.,1.);
	float F=pow(1.-vh,5.);
	float sheen=sq(1.-nv);
	float across=dot(h,cross(yarn,NORMAL));
	float tangent=dot(h,yarn);
	float broad=exp(-sq(across/.46)-sq(tangent/.197));
	float tight=exp(-sq(across/.27)-sq(tangent/.073));
	float retro=pow(nh,18.)*.41;
	float spec=(broad*.71+tight*1.15+retro*.35)*(.17+.83*metal.x);
	if(style>=2){spec*=style==2?.43:.654;}
	vec3 tint=mix(vec3(1.,.723,.315),vec3(.92,.95,1.),metal.y);
	vec3 col=LIGHT_COLOR*ATTENUATION*nl/PI;
	DIFFUSE_LIGHT+=col*(1.-metal.x*.18);
	SPECULAR_LIGHT+=col*metal.w*((spec*(.36+.64*metal.x)+metal.z*(.39*broad+.11))*tint+vec3(.11*sheen+.22*F));
}
