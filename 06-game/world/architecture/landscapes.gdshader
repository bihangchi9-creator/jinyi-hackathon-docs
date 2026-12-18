shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Six circular washes for the open walk. One field of ridges, shifted along its length.
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;

float dry(vec2 q) { return texture(grain,q).r; }

float bird(vec2 q, float w) {
	float wing = abs(q.x);
	float d = abs(q.y+.38*wing-.0038*sin(66.*wing));
	return (1.-smoothstep(.006,.006+w,d))*(1.-smoothstep(.02,.061,wing));
}

void fragment(){
	vec2 p = UV*2.-1.;
	float s = COLOR.r;
	float aa = min(.085,max(.002,length(fwidth(p))*.72));
	float radius = length(p);
	float fiber = dry(p*.85+s);
	float stain = dry(p*.113+s*.46);
	vec3 paper = vec3(.73,.605,.394)*(.72+.39*stain+.21*fiber);
	vec3 pigment = paper;
	vec3 tint = mix(vec3(.035,.060,.059),vec3(.093,.052,.025),s);
	vec2 sun = vec2(.34*sin(s*22.),.36+.19*cos(s*14.));
	float light = length(p-sun)+.021*(fiber-.5);
	pigment = mix(pigment,vec3(.53,.099,.047),.86*(1.-smoothstep(.124,.135+aa,light)));
	for(int i=0;i<4;i++){
		float t = float(i);
		float x = p.x+.89*t+18.1*s;
		float valley = -.03+.07*sin(s*12.+t);
		float peak = .16*sin(x*3.8)+.075*sin(8.*x)+.12*cos(5.3*x+.4*t);
		peak += .21*(dry(vec2(x*.6,t*.26))-.5)+.068*(dry(vec2(x*2.19,.81))-.45);
		float edge = .17+valley+peak-.188*t-p.y+.055*(fiber-.55);
		float ink = smoothstep(-.02-aa,.012+aa,edge);
		float body = mix(.92,.15,smoothstep(-.015,.55-.05*t,edge+(.5-stain)*.24));
		pigment = mix(pigment,tint,ink*body*(.41+.16*t));
	}
	float bird_ink = bird(p-vec2(-.39+.18*s,.51),aa)+bird(p-vec2(-.278+.18*s,.579),aa);
	pigment = mix(pigment, tint, .83*clamp(bird_ink,0.,1.));
	float reed = .59+.155*cos(s*22.);
	float foot = abs(p.x+.46-.145*sin(p.y*5.-.8));
	float trunk = (1.-smoothstep(.004,.02+aa,foot-.017*smoothstep(.29,.71,-p.y)))*smoothstep(-.28,.06,-p.y);
	for(int i=0;i<8;i++){
		float y = float(i)*.094+reed-.46;
		vec2 q = p-vec2(-.46+.145*sin(-y*5.-.8)+.096*cos(9.*y),-y);
		float branch = length(q*vec2(.61,1.77));
		trunk += 1.-smoothstep(.027,.092+aa,branch-.05*y-(fiber-.54)*.153);
	}
	pigment = mix(pigment,tint*.51,.91*clamp(trunk,0.,1.));
	pigment = mix(pigment,paper,smoothstep(.898,.908+aa,radius));
	pigment = mix(pigment,vec3(.232,.11,.047),1.-smoothstep(.011,.018+aa,abs(radius-.923)));
	ALBEDO = pigment*(1.-.31*smoothstep(.82,1.,radius))*(.94+.126*fiber);
	ROUGHNESS = .91;
}
