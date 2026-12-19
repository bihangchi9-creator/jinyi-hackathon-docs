shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : filter_linear_mipmap_anisotropic,repeat_enable;
uniform float glow;
uniform float clock;
varying vec3 pos;
varying vec3 norm;
void vertex() {
	pos=VERTEX;
	norm=NORMAL;
}
void fragment(){
	float cross_section=abs(norm.x);
	vec2 p=vec2(pos.x,pos.y+pos.z);
	if (cross_section>.99) p=vec2(pos.z,length(pos.yz));
	float warp=texture(grain,p*vec2(.134,.783)).r;
	vec2 grain_uv=vec2(p.x*.394,p.y*2.79+.24*warp);
	float rough=texture(grain,grain_uv).r;
	float chip=texture(grain,grain_uv*vec2(1.12,1.75)).r;
	float cut=texture(grain,vec2(p.y*1.85,p.x*1.082)).r;
	float fine=texture(grain,grain_uv*vec2(3.17,2.83)).r;
	float veins=abs(sin((rough+.048*chip)*21.+cut*1.38));
	float broken=pow(1.-abs(sin(48.*p.x+2.64*cut+chip)),8.);
	float charred=smoothstep(.49,.88,rough+.195*cut+.32*chip+.22*glow);
	float fibre=sin(138.*grain_uv.y+21.*rough+2.77*fine);
	float pulse=.71+.147*sin(clock*6.+p.x*7.)+.123*cos(clock*14.03+p.y*39.);
	float heat=clamp((chip*.6+cut*.44+.29*fine-.41)*2.5+glow*.21,.0,1.);
	float hot=(1.-smoothstep(.011,.079,veins))*.428+.148*broken+.031*rough;
	float border=1.-smoothstep(.156,.197,abs(pos.z)+.04*rough);
	hot+=(1.-border)*heat*.136;
	vec3 oak=vec3(.143,.046,.027)*(.362+rough*1.13+fine*.328+.115*fibre);
	vec3 soot=vec3(.021,.012,.010)*(.145+1.4*chip+.87*fine);
	ALBEDO=mix(oak,soot,charred*glow);
	ROUGHNESS=.783+.174*chip;
	SPECULAR=.281;
	EMISSION=glow*pulse*vec3(2.51,.407,.016)*hot*heat*heat;
	vec3 dir=normalize(dFdx(VERTEX)+vec3(.00001));
	NORMAL=normalize(NORMAL+dir*(.088*fibre+.136*broken+.047*(rough-.5)));
}
