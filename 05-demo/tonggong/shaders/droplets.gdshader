shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform float rain=0.;
uniform float gold=0.;
uniform bool fire=false;
varying float glow;
void vertex(){
	vec3 p=INSTANCE_CUSTOM.rgb;
	float t=INSTANCE_CUSTOM.a;
	vec3 pos=vec3(12.*p.x-6.,p.y*5.,p.z*7.4-4.);
	if(fire){
		pos.y=mod(pos.y+TIME*(.06+t*.095),4.0);
		pos.x+=.21*cos(TIME*.61+t*9.)+.07*sin(TIME*1.91+p.y*9.);
		pos.z+=sin(t*20.+TIME*.3)*.32;
		VERTEX*=.42+t;
		glow=gold*(.54+.42*cos(t*62.+TIME*(.48+p.y)))*smoothstep(0.,.52,pos.y);
	}else{
		pos.y=mod(pos.y-TIME*(5.1+1.8*t),5.);
		pos.x-=.135*pos.y;
		VERTEX.x-=VERTEX.y*.135;
		glow=rain*(.1+.41*t)*smoothstep(.06,.44,pos.y);
	}
	VERTEX+=pos;
}
void fragment(){
	vec2 v=UV-.5;
	if(fire){
		ALPHA=glow*pow(max(1.-length(v)*2.,0.),1.6);
		ALBEDO=vec3(4.,1.85,.44);
	}else{
		ALPHA=glow*(1.-abs(v.y*2.));
		ALBEDO=vec3(.55,.82,1.15);
	}
}