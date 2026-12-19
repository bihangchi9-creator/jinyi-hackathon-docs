shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain: repeat_enable, filter_linear_mipmap;
uniform bool water=false;
uniform float now;
uniform float strike;
uniform float drops;
varying vec3 p;

void vertex(){
	p=VERTEX;
}

float circle(vec2 st,vec2 centre,float u){
	float d=length(st-centre);
	float r=d-.29*u;
	float packet=exp(-110.*r*r)*smoothstep(.0,.09,u)*(1.-smoothstep(.65,1.94,u));
	return .0027*sin(135.*r)*packet;
}

void fragment(){
	if (water) {
		if(length(p.xz)>.403) discard;
		float h=circle(p.xz,vec2(-.078,.052),strike);
		h+=drops*circle(p.xz,vec2(.192,.076),mod(now*1.18,1.56));
		h+=drops*circle(p.xz,vec2(-.112,-.122),mod(now*.89,1.81));
		h+=.00072*cos(27.*p.z+.95*sin(now)+7.*p.x);
		vec3 tangent=dFdx(VERTEX)+NORMAL*dFdx(h);
		vec3 across=dFdy(VERTEX)+NORMAL*dFdy(h);
		vec3 n=normalize(cross(across,tangent));
		NORMAL=dot(n,NORMAL)>.0?n:-n;
		float facing=1.-clamp(dot(NORMAL,VIEW),.0,1.);
		vec3 r=(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),.0)).xyz;
		float lip=1.-smoothstep(.37,.406,length(p.xz));
		float edge=smoothstep(-.07,.042,r.z+.063*sin(35.*r.x)+p.z);
		vec3 sky=mix(vec3(.04,.062,.056),vec3(.34,.54,.635),edge);
		ALBEDO=vec3(.015,.036,.029)*lip;
		ROUGHNESS=.173;
		SPECULAR=.47;
		EMISSION=sky*lip*(.27+.77*facing*facing);
	} else {
		vec2 q=vec2(UV.x+.07*UV.y,UV.y);
		float rust=.52*texture(grain,q*.783).r+.32*texture(grain,q*4.37).r+.16*texture(grain,q*35.).r;
		float worn=smoothstep(.53,.704,rust);
		float gold=smoothstep(.44,.6,COLOR.r);
		vec3 pigment=pow(max(COLOR.rgb,vec3(.002)),vec3(2.2));
		ALBEDO=mix(pigment*(.646+rust),vec3(.027,.109,.083),worn*(.85-.41*gold));
		ROUGHNESS=.37+.26*rust+.12*worn;
		METALLIC=.56-.31*worn+.19*gold;
	}
}
