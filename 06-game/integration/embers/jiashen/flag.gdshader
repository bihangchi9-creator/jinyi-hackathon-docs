shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float advance;
void vertex() {
	float t=advance*4.+MODEL_MATRIX[3].z*.3;
	float u=UV.x;
	float w=sin(t-u*7.+1.4*UV.y);
	VERTEX.z+=u*(.24*w+.06*cos(t-u*14.1-UV.y*.93));
	VERTEX.x-=.08*(1.-cos(t*1.33-4.*u))*u;
	VERTEX.y-=u*(.21+.113*w);
	NORMAL=normalize(vec3(.846*cos(t-u*7.+1.4*UV.y),.21*w,1.));
}
void fragment(){
	float edge=step(.964,UV.y)+step(UV.y,.036);
	ALBEDO=mix(vec3(.207,.023,.012),vec3(.294,.132,.038),min(1.,edge));
	BACKLIGHT=vec3(.23,.044,.019);
	ROUGHNESS=.76;
	EMISSION=vec3(.021,.002,.001);
}
