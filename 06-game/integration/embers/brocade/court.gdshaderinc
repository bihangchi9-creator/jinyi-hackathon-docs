// Measurements in metres on the pattern before the side folds roll under.
// The upper sleeve motifs, stars and paired mountains belong to the back.
uniform sampler2D field : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D coils : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D signs : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 cut;
uniform int style=0;
uniform bool verso=false;
uniform vec2 luminaries=vec2(1.);
uniform vec2 restoring=vec2(1.);
uniform float furl=0.;

vec3 roundel(vec3 dye,vec2 p,vec2 centre,float radius,float atlas,float side){
	vec2 d=(p-centre)/radius;
	float len=length(d);
	float aa=max(.001,min(.041,.56*fwidth(len)));
	if(len>1.08){return dye;}
	vec2 pos=(vec2(atlas>.5?1323.:440.,443.)+d*vec2(431.*side,431.))/vec2(1774.,887.);
	vec3 dragon=texture(coils,pos).rgb;
	// Floss and voided gilt on the same ground as the two hanging ties.
	float warm=smoothstep(.29,.67,dragon.r)*smoothstep(.045,.17,dragon.g);
	dragon=mix(dragon*vec3(.55,.682,.813),dragon*vec3(1.013,1.22,1.534),warm);
	float key=1.-smoothstep(.988-aa,.988+aa,len);
	float ink=1.-smoothstep(.017-aa,.017+aa,abs(len-.996));
	return mix(mix(dye,dragon,key),vec3(.043,.008,.005),ink);
}

vec3 sign_at(vec3 silk,vec2 q,int cell){
	if(max(abs(q.x),abs(q.y))>.5){return silk;}
	vec2 uv=(vec2(float(cell%4),floor(float(cell)/4.))+.5+.984*q)*vec2(.25,.5);
	vec4 dye=texture(signs,uv);
	return mix(silk,dye.rgb,dye.a);
}

vec3 stars(vec3 silk,vec2 q){
	float j=clamp(round(q.x/.043),-2.,2.);
	vec3 hue=j < -1.5?vec3(.014,.037,.091):(j<-.5?vec3(.775,.23,.045):(j<.5?vec3(.46,.01,.016):(j<1.5?vec3(.57,.42,.31):vec3(.03,.083,.32))));
	float r=length(q-vec2(j*.043,.0));
	silk=mix(silk,LAC,1.-smoothstep(.017,.018,r));
	return mix(silk,hue,1.-smoothstep(.014,.016,r));
}

vec3 medallions(vec3 silk,vec2 p,vec2 q) {
	float length_m=cut.w-cut.z;
	float w=cut.x/1.106;
	float r=style==0?.145:.142;
	vec2 phys=vec2(p.x,p.y-cut.z);
	vec2 flap=vec2(abs(p.x),phys.y);
	// Three full roundels, one half over each shoulder and two on each
	// side seam. The reverse shares the two shoulders and the four sides.
	silk=roundel(silk,phys,vec2(.0,.305*length_m),r,.0,1.);
	silk=roundel(silk,phys,vec2(.0,.537*length_m),r*.985,1.,-1.);
	silk=roundel(silk,phys,vec2(.0,.767*length_m),r*.977,1.,1.);
	silk=roundel(silk,vec2(flap.y,flap.x),vec2(.002,.356*w),.145*w,.0,sign(p.x));
	float down=clamp((q.y-.293)/.707,.0,1.);
	float side=cut.y+(style==0?.24*pow(down,.959):.153*pow(down,1.43));
	if(down>.03 && flap.x>.325){
		vec2 across=vec2(flap.x-side,phys.y);
		silk=roundel(silk,across,vec2(.008,.512*length_m),.137,1.,1.);
		silk=roundel(silk,across,vec2(.008,.757*length_m),.135,1.,-1.);
	}
	return silk;
}

vec3 regalia(vec2 p,inout float metalness,inout float silver,inout float crest,inout float imprint){
	float h=cut.w-cut.z;
	float w=cut.x/1.106;
	vec2 q=vec2(abs(p.x), (p.y-cut.z)/h);
	vec2 repeat_at=(p+vec2(.037,.072)+vec2(.115*smoothstep(.22,.591,q.y)*step(.42,q.x),.0))/vec2(.589,.456);
	vec3 silk=texture(field,repeat_at).rgb;
	silk*=style==0?vec3(1.018,.942,1.028):vec3(.943,.731,.749);
	silk=medallions(silk,p,q);
	float ax=.221+.038*smoothstep(.28,.72,q.y);
	float hand=sign(p.x);
	if(q.x>.134 && q.x<.329 && q.y>.176 && q.y<.871){
		vec2 row=vec2(q.x-ax,q.y*h);
		vec2 vessel=vec2(row.x*hand,row.y-.343*h);
		silk=sign_at(silk,vessel/vec2(.08,.087),p.x<.0?1:0);
		silk=sign_at(silk,vec2(row.x*hand,row.y-.418*h)/.083,2);
		silk=sign_at(silk,(row-vec2(.0,.566*h))/.086,3);
		silk=sign_at(silk,(row-vec2(.0,.645*h))*vec2(-1.,1.)/.089,4);
		silk=sign_at(silk,(row-vec2(.0,.725*h))/.083,5);
		if(verso){
			silk=sign_at(silk,(row-vec2(.0,.259*h))/.098,6);
		}
	}
	float bright=dot(silk,vec3(.36,.52,.12));
	imprint=bright*.74+.12;
	metalness=smoothstep(.11,.47,silk.r-silk.b)*smoothstep(.142,.77,bright);
	metalness*=style==0?.628:.824;
	if(verso){
		silk=stars(silk,vec2(p.x,h*q.y-.124));
		if(q.x>.412*w && q.x<.984*w && q.y<.24){
			vec2 bird=vec2((q.x-.592*w)*hand,h*q.y-.062);
			silk=sign_at(silk,bird/.122,7);
			bird.x=(q.x-.724*w)*hand;
			silk=sign_at(silk,bird/.122,7);
		}
	} else {
		vec2 shoulder=vec2(p.x-.156*hand,h*q.y-.062);
		float r=length(shoulder);
		if(r<.078){
			float lamp=1.-smoothstep(.0,.45,abs(glance-.783*hand));
			float lit=1.-smoothstep(.002,.059,abs(shoulder.x-.29*shoulder.y-(glance-.758*hand)*.171));
			vec2 uv=shoulder/.053;
			vec2 cell=(vec2(p.x<.0?436.:1325.,443.)+uv*vec2(410.,416.))/vec2(1774.,887.);
			vec3 sky=texture(inlay,cell).rgb;
			float sun=dot(sky,vec3(.37,.5,.13));
			float energy=clamp(.36+lamp*.49+.21*lit,0.,1.);
			float aa=max(.00035,.45*fwidth(r));
			float disc=1.-smoothstep(.053-aa,.053+aa,r);
			float rim=bar(r-.053,.00113)+.49*bar(r-.0505,.00068);
			float state=p.x<.0?luminaries.x:luminaries.y;
			vec2 returned=lay_in(uv*.5+.5,state);
			float grey=smoothstep(.026,.271,sun)*.142;
			vec3 silk_under=mix(vec3(sun*.73)+grey*.39,sky,.446);
			vec3 gilt=energy*mix(silk_under,sky,returned.x)+vec3(.82,.57,.242)*returned.y*.61;
			silk=mix(silk,gilt,disc);
			silk=mix(silk,GOLD,min(1.,rim));
			metalness=mix(metalness,.42+.381*sky.r+.172*lamp,disc);
			silver=step(p.x,.0)*smoothstep(.16,.48,sun)*disc;
			crest=disc*(.46*lamp+.24*lit+.443*returned.y)*smoothstep(.0,.65,sun);
			imprint=mix(imprint,sun+rim*.23,disc);
		}
	}
	vec2 c=vec2(p.x-ax*hand,(q.y-.492)*h);
	float radius=length(c);
	if(radius<.062){
		float glint=1.-smoothstep(.0,.174,abs(glance-.4*hand));
		vec2 uv=c/.085+.5;
		float phase=p.x<.0?fire_pair.x:fire_pair.y;
		// An intact pair on the back locates the original arrangement.
		silk=fire_patch(silk,uv,verso?1.:phase,glint,metalness,imprint,crest);
		float edge=bar(radius-.041,.00098);
		silk=mix(silk,vec3(.084,.029,.011),edge);
		metalness*=1.-edge*.8;
	}
	return silk;
}
