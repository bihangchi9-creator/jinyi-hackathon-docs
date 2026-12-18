shader_type spatial;
render_mode blend_add, unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
uniform float age=0.;
uniform float warm=0.;
uniform float power=0.;
uniform sampler2D mist_map: repeat_enable;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 q=(uv-vec2(.075,-.17))*vec2(1.7777,1.);
	float r=length(q);
	float a=atan(q.y,q.x);
	float j=.008*sin(age*.41);
	float h=texture(mist_map,vec2(a*1.31,age*.007)).r;
	float k=texture(mist_map,vec2(a*3.7,age*.018)).r;
	float wind=texture(mist_map,uv*vec2(.86,.75)+vec2(-age*.014,age*.005)).r;
	float slat=.8*exp(-pow(abs(a-.875-j)*8.1,2.))+.57*exp(-pow(abs(a-.635+j)*16.,2.));
	slat+=.32*exp(-pow(abs(a-.746+j)*70.,2.))+.33*exp(-pow(abs(a-.97-j)*61.,2.));
	float air=slat*smoothstep(.13,.825,.68*h+.32*k)*(1.54-r)*(.4+wind*.8);
	float halo=exp(-r*4.35);
	vec3 c=mix(vec3(.26,.59,.88),vec3(1.,.64,.26),warm);
	ALBEDO=c*max(0.,air*.48+halo*.75);
	ALPHA=power;
}