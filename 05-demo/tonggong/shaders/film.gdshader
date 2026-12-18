shader_type canvas_item;
uniform float washed=0.;
uniform float black=1.;
uniform float hush=0.;
void fragment(){
	vec2 d=UV-vec2(.5,.47);
	float a=.58*smoothstep(.30,.74,length(d*vec2(1.,.92)));
	a+=.33*(1.-smoothstep(.0,.155,UV.y));
	a+=mix(.18,.77,black)*smoothstep(.786,1.,UV.y);
	a+=.15*smoothstep(.67,.98,UV.y)*black;
	float lines=smoothstep(.0,.001,.017-UV.y)+smoothstep(.982,.983,UV.y);
	float noise=fract(sin(dot(floor(FRAGCOORD.xy),vec2(13.395,72.294)))*43758.54);
	a=mix(min(.97,a),1.,lines);
	vec3 base=mix(vec3(.012,.031,.042),vec3(.046,.023,.014),washed);
	COLOR=vec4(base+noise*.018,min(1.,a+.006*noise+.42*hush));
}