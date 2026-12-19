// The flower branches on the sleeves and the standing lapels are
// continuous. Only the short jackets have this seam down the middle.
uniform sampler2D descent : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D flowers : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D breeze : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D companions : source_color,filter_linear_mipmap_anisotropic,repeat_disable;

vec3 spray(vec3 base,vec2 uv,float glint,inout float gold){
	vec4 stem=texture(flowers,uv);
	stem.a*=smoothstep(.0,.034,uv.y)*(1.-smoothstep(.961,1.,uv.y));
	gold=mix(gold,.36+.40*stem.r,stem.a);
	return mix(base,stem.rgb*vec3(.927,.913,.916)+glint*vec3(.138,.123,.061),stem.a);
}

vec3 doublet(vec2 p,inout float metalness,inout float silver,inout float crest,inout float imprint){
	float w=abs(p.x);
	float fall=p.y-cut.z;
	float slant=1.-smoothstep(.0,.194,abs(p.x-.873*glance));
	vec3 damask=texture(field,(p+vec2(.11,.071))/.418).rgb;
	float floral=dot(damask,vec3(.294,.536,.17));
	float hidden=smoothstep(.017,.186,floral)*.37+smoothstep(.065,.606,floral)*.48+.15*damask.g;
	float crossweft=1.-smoothstep(.0,.071,abs(p.x-.91*glance+.174*p.y));
	// The darker warp stays green under a warm sunset. Floats in the
	// damask catch more of the moving lamp than the surrounding ground.
	vec3 satin=vec3(.0087,.0726,.0428);
	satin*=.724+.991*hidden+.118*slant+.443*hidden*crossweft;
	metalness=.12+.205*hidden;
	silver=.75;
	imprint=.024+.225*hidden;
	// Raised gold cord turns in towards the waist between the two backs
	// of the sleeves. Each dragon descends along the line of a lapel.
	float ribbon=.128+.007*sin(3.6*w)+.009*w;
	float slope=1.-smoothstep(.113,.446,w);
	float y=ribbon+.349*pow(slope,1.58);
	float border=fall-y;
	float lip=bar(border,.0015)+.63*bar(border-.005,.00069);
	vec3 silk=satin;
	if(border<.002){
		vec3 dark=vec3(.0041,.0194,.0112);
		silk=mix(satin,dark,.774);
		vec2 repeat_at=vec2((w-.364)/.765,(fall-.009*abs(p.x))/.13);
		metalness=.19;
		silver=.01;
		if(w>.359){
			silk=spray(silk,repeat_at,slant,metalness);
			// Two little crossed clouds in the wind above a peony stem.
			vec2 local=vec2((w-.745)*sign(p.x),fall-.069)/.117+.5;
			if(max(abs(local.x-.5),abs(local.y-.5))<=.5){
				vec4 cloud=texture(breeze,local);
				vec2 hem=lay_in(local,restoring.x);
				float key=cloud.a;
				silk=mix(silk,dark,1.-smoothstep(.338,.502,length(local-.5)));
				silk=mix(silk,mix(cloud.rgb*.32,cloud.rgb,hem.x)+.43*GOLD*hem.y,key);
				crest=max(crest,key*(hem.y*.32+slant*.13));
				metalness=mix(metalness,.41+.24*hem.x,key);
			}
		}
		if(w<.476){
			float end=smoothstep(.08,.408,fall);
			float width=.415-.196*end;
			vec2 uv=vec2(1.-(w-.012)/width,(fall-.014)/.441);
			if(verso){
				width=.411-.238*end;
				uv=vec2(.5+.5*p.x/width,(fall-.006)/.467);
			}
			if(max(abs(uv.x-.5),abs(uv.y-.5))<.5){
				vec3 beast=texture(descent,uv).rgb;
				float key=smoothstep(.009,.045,max(max(beast.r,beast.b),beast.g));
				key*=smoothstep(.0,.041,uv.x)*(1.-smoothstep(.983,1.,uv.x));
				float scales=smoothstep(.136,.52,beast.r)*smoothstep(.115,.526,beast.g);
				float silver_spun=1.-smoothstep(.012,.21,beast.r-beast.g);
				beast=mix(beast,beast*vec3(.89,1.05,1.25),scales);
				if(!verso && uv.y<.55){
					float seg=smoothstep(.14,.27,beast.g)*(1.-smoothstep(.18,.312,beast.r-beast.g));
					beast=mix(beast,vec3(.928,1.,1.05)*beast.g,seg*.844);
					silver_spun+=seg*.555;
				}
				silk=mix(silk,beast,key);
				silver=mix(silver,clamp(silver_spun,.0,1.),key);
				metalness=mix(metalness,.212+.578*scales,key);
				crest+=slant*.123*key*beast.g;
			}
		}
		imprint=.041+.83*dot(silk,vec3(.36,.52,.12));
	}
	metalness=max(metalness,lip);
	return mix(silk,GOLD,lip);
}

vec3 hares(vec2 p,inout float metalness,inout float silver,inout float crest,inout float imprint){
	float w=abs(p.x);
	float fall=p.y-cut.z;
	float open=.012+.014*smoothstep(.091,cut.w,p.y)+.0019*sin(p.y*24.);
	float hand=sign(p.x);
	// Different flowers meet at the shoulder seam on the two leaves.
	vec2 tile=vec2((p.x-open*hand)/.674,(fall-.006)/.696);
	vec3 silk=texture(field,tile).rgb*vec3(.941,.936,.929);
	float petal=smoothstep(.01,.184,silk.r)*smoothstep(.094,.38,silk.b);
	metalness=.18+.52*smoothstep(.075,.47,silk.g)*smoothstep(.062,.193,silk.r-silk.b);
	silver=petal;
	vec2 panel=vec2((p.x-open*hand)/.342+.5,(fall-.177)/.405);
	if(max(abs(panel.x-.5),abs(panel.y-.5))<=.5){
		vec4 weave_in=texture(companions,panel);
		vec3 floss=weave_in.rgb;
		float emboss=smoothstep(.12,.37,floss.g);
		float paired=smoothstep(.445,.63,floss.b)*emboss*smoothstep(.32,.468,panel.y)*(1.-smoothstep(.816,.889,panel.y));
		vec2 returned=lay_in((panel-vec2(.0,.372))/vec2(1.,.507),restoring.y);
		float nap=.888+.082*sin(114.1*panel.y+11.*sin(12.8*panel.x));
		vec3 white_thread=mix(vec3(.611,.356,.204),floss,.656+.344*returned.x)*nap;
		floss=mix(floss,white_thread+returned.y*GOLD*.53,paired);
		crest=paired*returned.y*.44;
		float off_centre=abs(glance-hand*.37);
		float favours=1.-smoothstep(.01,.31,off_centre);
		crest+=favours*.184*paired;
		float gilded=smoothstep(.15,.382,floss.g)*smoothstep(.126,.48,floss.r-floss.b);
		metalness=mix(metalness,.081+.874*gilded,weave_in.a);
		silver=mix(silver,paired,weave_in.a);
		silk=mix(silk,floss,weave_in.a);
	}
	imprint=dot(silk,vec3(.391,.436,.173));
	return silk;
}

vec3 seam(float part,vec2 p,float e,float s,inout float gold,inout float imprint){
	bool pine=style==2;
	vec3 edge=pine?vec3(.003,.022,.014):vec3(.31,.003,.018);
	vec3 silk=edge;
	if(part<2.5){
		float cord=bar(e-.265,.05);
		gold=cord;
		return mix(silk,GOLD,cord);
	}
	if(part<3.5){
		float loop=bar(e-.43,.014)+.79*bar(e-.911,.015);
		if(e<.34){
			silk=pine?vec3(.017,.051,.028):vec3(.71,.386,.027);
			silk*=.094+.376*smoothstep(.115,.333,e);
		}
		if(!pine && e>.445){
			silk=texture(field,vec2(s*1.67,e*.17+.367)).rgb*.737;
		}
		gold=loop*.632;
		imprint=.21+.192*gold;
		return mix(silk,GOLD,gold);
	}
	if(part<4.5){
		float twist=bar(e-.115,.039)+bar(e-.929,.031);
		if(pine){
			silk=spray(silk,vec2(s/.229,.063+.841*e),.0,gold);
		}else{
			silk=texture(field,vec2((e-.5)*.086,s/.485)).rgb;
		}
		silk=mix(silk,GOLD,twist*.74);
		imprint=dot(silk,vec3(.45,.329,.221));
		gold=max(gold,twist);
		return silk;
	}
	float pitch=.5+.5*thread(1564.*s+.89*e);
	gold=.652+.314*pitch;
	return mix(edge,GOLD,.21+.432*pitch);
}
