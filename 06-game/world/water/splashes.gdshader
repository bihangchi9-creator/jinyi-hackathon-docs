shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform vec4 steps[8];
uniform float pool_level = 1.45;
varying float alpha;
void vertex() {
	vec4 wave = steps[INSTANCE_ID/17];
	vec4 param = INSTANCE_CUSTOM;
	float t = wave.z;
	float angle = param.x*6.283185;
	float lift = (1.1+1.62*param.y)*wave.w;
	float h = max(.0,lift*t-6.18*t*t);
	float drift = min(t,.85)*(.68+param.z*1.24);
	vec3 world = vec3(wave.x+cos(angle)*drift,pool_level+h,wave.y+sin(angle)*drift);
	float speed = lift-t*12.36;
	float scale = (.012+param.a*.024)*min(1.27,wave.w);
	alpha = smoothstep(.0,.045,h)*.68;
	vec3 u = mat3(VIEW_MATRIX)*vec3(cos(angle),speed,sin(angle));
	vec2 v = normalize(u.xy+vec2(.00001));
	VERTEX.xy = mat2(vec2(v.y,-v.x),v)*vec2(VERTEX.x,VERTEX.y*(1.+abs(speed)*.53))*scale;
	MODELVIEW_MATRIX = mat4(vec4(1.,0.,0.,0.),vec4(0.,1.,0.,0.),vec4(0.,0.,1.,0.),VIEW_MATRIX*vec4(world,1.));
}
void fragment() {
	vec2 q=UV-.5;
	ALPHA = (1.-smoothstep(.19,.50,length(q)))*alpha;
	NORMAL = normalize(vec3(q,.23));
	ROUGHNESS = .12;
	ALBEDO = vec3(.58,.78,.79);
	EMISSION = ALBEDO*.16;
}
