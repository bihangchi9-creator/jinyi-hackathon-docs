shader_type spatial;
render_mode cull_disabled, depth_draw_never, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D weather: repeat_enable,filter_linear_mipmap;
varying float alpha;
varying vec2 seed;
void vertex(){
	vec4 q = INSTANCE_CUSTOM;
	bool mist=q.x<.205;
	float t = fract(q.x*19.+TIME*(mist?.44:1.45)*q.y);
	float h = t*(1.-t);
	float w = mist ? mix(.83,2.92,t) : (.015+.052*q.y);
	alpha = (mist?.31:.85)*smoothstep(.0,.12,t)*(1.-smoothstep(.49,1.,t));
	vec3 travel = vec3((q.a-.5)*t*1.47,h*(mist?5.6:3.5)*q.y,-t*(mist?1.76:1.09))*q.z;
	vec3 center = MODEL_MATRIX[3].xyz+travel;
	alpha *= smoothstep(.75,3.0,length(center-CAMERA_POSITION_WORLD));
	MODELVIEW_MATRIX=mat4(vec4(1.,0.,0.,0.),vec4(0.,1.,0.,0.),vec4(0.,0.,1.,0.),VIEW_MATRIX*vec4(center,1.));
	VERTEX *= w*q.z;
	seed=q.xy+vec2(.025,-.082)*TIME;
}
void fragment(){
	float smoke = texture(weather,vec2(UV.x,UV.y)*.7+seed).r;
	ALPHA = alpha*(1.-smoothstep(.06,.5,length(UV-.5)))*smoothstep(.15,.68,smoke);
	ALBEDO = vec3(.71,.81,.79);
	EMISSION = ALBEDO*.18;
}
