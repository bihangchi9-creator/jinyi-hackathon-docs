shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float drop;
uniform float lean;
uniform float clock;
uniform float shake;
varying vec3 pos;
void vertex(){
	float slope=tan(lean);
	float fill=.056-.021*drop;
	// Analytically intersect a horizontal surface with the sloping bowl.
	float v=VERTEX.z*slope;
	float rim=(.0484+.40*fill)/(1.+.40*v);
	float h=fill-v*rim;
	if(h<.042) rim=(.0062+1.4*fill)/(1.+1.4*v);
	rim=clamp(rim+.0007,.035,.0795);
	vec2 p=VERTEX.xz*rim;
	float radial=length(p);
	float edge=smoothstep(.38,.97,length(VERTEX.xz));
	float wave=radial*262.-16.*clock;
	VERTEX=vec3(p.x, fill-p.y*slope+.0007*edge+.0006*shake*sin(wave),p.y);
	pos=VERTEX;
	NORMAL=normalize(vec3(-cos(wave)*shake*.143,1.,slope+.012*shake));
}
void fragment(){
	float r=length(pos.xz);
	float wave=sin(298.*r-12.11*clock);
	float halo=smoothstep(.024,.071,r);
	vec3 tea=mix(vec3(.039,.014,.003),vec3(.303,.122,.014),halo);
	float glint=pow(1.-abs(dot(NORMAL,VIEW)),4.);
	ALBEDO=tea*(1.+.117*shake*wave+.51*drop);
	ROUGHNESS=.346;
	CLEARCOAT=.068;
	CLEARCOAT_ROUGHNESS=.067;
	SPECULAR=.087;
	EMISSION=tea*.463+vec3(.34,.51,.72)*.063*glint;
}
