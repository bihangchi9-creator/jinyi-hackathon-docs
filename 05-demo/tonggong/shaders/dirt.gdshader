shader_type spatial;
render_mode cull_disabled,depth_draw_never;
uniform sampler2D dust_map : repeat_enable, filter_linear_mipmap;
uniform float exposed=0.;
void fragment(){
	vec2 p=UV;
	float n=texture(dust_map,p*vec2(1.2,.54)).r;
	float s=texture(dust_map,p*vec2(12.7,5.4)).r;
	float g=texture(dust_map,p*vec2(61.,25.)).r;
	vec2 q=p*2.-1.;
	float blend=1.-smoothstep(.43,.965,length(q)*.85+(s-.5)*.34+(n-.44)*.41);
	float swept=smoothstep(exposed-.09,exposed+.1,p.x+.34*(s-.5)+.11*sin(p.y*39.));
	float speckle=smoothstep(.26,.56,g*.48+.52*s);
	ALBEDO=mix(vec3(.068,.044,.021),vec3(.44,.348,.228),n*.5+s*.24+g*.26);
	NORMAL_MAP=vec3(.32+g*.31,.35+s*.28,1.);
	ROUGHNESS=.94;
	ALPHA=clamp((.34+.86*blend)*(.27+1.2*speckle)*swept*blend*1.6,0.,.984);
}