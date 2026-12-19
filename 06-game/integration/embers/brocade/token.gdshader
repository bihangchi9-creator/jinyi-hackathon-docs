shader_type canvas_item;
render_mode unshaded;

// This loose impression is woven from exactly the same threads as the
// image on the loom. The thread is laid across each row, then tucked away.
uniform sampler2D flax : source_color, filter_linear_mipmap;
uniform int design;
uniform float phase;
uniform float strength;
uniform bool still;

float fleck(vec2 p){
	vec3 c=fract(p.xyx*vec3(.11369,.11767,.10051));
	c+=dot(c,c.zyx+19.7);
	return fract((c.x+c.z)*c.y);
}
void fragment(){
	vec2 p=UV-.5;
	float r=length(p);
	float d=atan(p.y,p.x+.00001);
	float aa=max(.001,fwidth(r));
	float weft=UV.y*72.;
	float twist=sin(weft*TAU+.85*sin(p.x*9.));
	float nap=fleck(floor(UV*vec2(463.,72.)));
	vec2 uv=UV+.0019*vec2(twist,.6*sin(UV.x*171.+twist));
	vec2 at=uv;
	if(design==2 || design==3){
		at=(vec2(design==2?436.:1325.,443.)+(uv-.5)*vec2(844.,846.))/vec2(1774.,887.);
	}
	if(design==5){
		at=(uv-.5)*vec2(1.03,.776)+vec2(.5,.623);
	}
	vec4 silk=texture(TEXTURE,at);
	vec3 backing=texture(flax,vec2(.5,.46)+p*vec2(.42,.37)).rgb;
	if(design==4){backing=vec3(.031,.121,.089)*(.67+backing.g);}
	if(design==5){backing=vec3(.413,.016,.026)*(.67+backing.g);}
	silk.rgb=mix(backing,silk.rgb,silk.a);
	silk.a=1.-smoothstep(.48-aa,.48+aa,r);
	float progress=still ? 1. : smoothstep(.0,.38,phase);
	float pick=uv.y-.99+progress*1.04+.015*sin(floor(weft)*11.)+.012*nap;
	float open=smoothstep(-.054,.033,pick);
	float hem=1.-smoothstep(.006-aa,.006+aa,abs(r-.476));
	float gilt=.68+.31*sin(91.*d+52.*r);
	float light=still ? 0. : 1.-smoothstep(.026,.235,abs(p.x-.46*p.y-(phase-.477)*2.45));
	float tip=(1.-smoothstep(.0,.085,abs(pick)))*(1.-step(.38,phase));
	vec3 cloth=silk.rgb*(.973+.083*twist+.116*(nap-.41));
	cloth=mix(cloth,vec3(.95,.673,.292)*gilt,hem*.79);
	vec3 out_color=cloth+.66*vec3(1.,.795,.436)*tip;
	out_color+=vec3(1.,.89,.587)*light*(.205+.1*nap+.416*hem);
	float under=.42*(1.-smoothstep(.449,.51,length(p-vec2(.0,.019))));
	float coverage=silk.a+under*(1.-silk.a);
	COLOR=vec4(mix(vec3(.031,.017,.012),out_color,silk.a),strength*open*coverage);
}
