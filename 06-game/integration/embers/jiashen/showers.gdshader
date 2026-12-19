shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float since;
uniform float strength;
varying float hot;
varying float thin;
void vertex(){
	vec3 id=COLOR.rgb;
	float life=fract(id.x+since*(.14+.066*id.y));
	float angle=life*6.28+id.x*41.;
	vec3 p=VERTEX;
	p.x+=life*18.+sin(angle*2.1)*1.4;
	p.y+=life*(-7.86+id.z*6.3)+.64*sin(angle*3.3)+.54*sin(angle);
	p.z-=life*27.+cos(angle*2.67)*.591;
	vec3 eye=INV_VIEW_MATRIX[3].xyz-MODEL_MATRIX[3].xyz;
	vec3 axis=normalize(vec3(.56,-.19+.091*sin(angle),-.67));
	vec3 side=normalize(cross(eye-p,axis)+vec3(.0,.00001,.0));
	float width=.018+id.y*.046;
	hot=step(.633,id.z)*(.53+.46*sin(angle*4.1));
	thin=strength*smoothstep(.0,.115,life)*(1.-smoothstep(.75,1.,life));
	VERTEX=p+width*(axis*(UV.x-.5)*(.77+1.77*hot)+side*(UV.y-.5)*(.17+.57*abs(sin(angle*8.3))));
}
void fragment(){
	float dotty=1.-smoothstep(.031,.3,dot(UV-.5,UV-.5));
	ALBEDO=mix(vec3(.252,.148,.121),vec3(3.42,1.18,.062),hot);
	ALPHA=dotty*thin*smoothstep(.4,1.37,-VERTEX.z);
}
