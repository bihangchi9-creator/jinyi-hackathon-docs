shader_type canvas_item;
render_mode unshaded;
uniform float morning;
uniform float invitation;

float seeds(vec2 tile){
	return fract(sin(dot(tile, vec2(114.281,12.57)))*32121.287);
}

float mote(vec2 pane,float t){
	vec2 index=floor(pane);
	float n=seeds(index);
	vec2 center=.50+.33*sin(vec2(n*29.1,n*36.43)+vec2(1.1,.73)*t*.42);
	float distance_px=length(fract(pane)-center);
	return (1.-smoothstep(.002,.025,distance_px))*smoothstep(.4,.97,n)*(.46+.37*sin(n*256.4+t));
}

void fragment(){
	// The sill is a foreground matte. Inside the four jambs we see the
	// current 3D courtyard, including the actor, shadows and moving foliage.
	vec2 uv=UV;
	float x=uv.x, y=uv.y;
	float sill=.6757+x*.1968-y;
	float lintel=y-.326+.463*x;
	float aperture=min(min(x-.4917-.0011*y,.9386+.041*y-x),min(sill,lintel));
	float reveal=smoothstep(-.0019,.0007,aperture);
	vec3 cloth=texture(TEXTURE,uv).rgb;
	float near=1.-smoothstep(.18,.524,x);
	float weight=near*smoothstep(.26,.59,y);
	// The threads keep their own colour even in the moving bands of light.
	float drift=.0039*sin(morning*.77)+.003*sin(morning*.453+1.14);
	float band=x+.479*y+drift;
	float slit=(1.-smoothstep(.0,.116,abs(band-.739)))*smoothstep(.318,.716,y);
	float braid=sin(band*139.+sin(band*59.))*.43+.57;
	cloth*=1.-.33*weight;
	cloth+=vec3(.046,.029,.011)*slit*(.35+.54*braid);
	vec2 bell=(uv-vec2(.434,.454))*vec2(1.77778,1.);
	float gold=exp(-length(bell)*51.)*(.28+.12*sin(morning*1.46)+.41*invitation);
	cloth+=vec3(.42,.25,.082)*gold;
	float ray=(1.-smoothstep(.054,.198,abs(band-.721)))*smoothstep(.2,.412,x);
	vec2 part=uv*vec2(24.,13.5)+morning*vec2(.121,-.102);
	float dust=(mote(part,morning)+mote(part*1.36+vec2(.47,.8),morning*1.44))*(.83*ray+.125);
	cloth+=vec3(.88,.68,.42)*dust;
	vec3 light=vec3(.999,.9,.748);
	float glint=.029+.023*(1.-smoothstep(.002,.166,aperture))+.013*sin(morning*.63);
	float alpha=mix(1.,glint,reveal);
	COLOR=vec4(mix(cloth,light,glint*reveal/alpha),alpha);
}
