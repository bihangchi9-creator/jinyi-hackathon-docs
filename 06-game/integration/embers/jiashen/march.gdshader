shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D cycle : filter_linear, repeat_enable;
uniform float advance;
void vertex(){
	VERTEX=textureLod(cycle,vec2(UV.x,advance*.94+INSTANCE_CUSTOM.x),0.).xyz;
	COLOR.rgb*=vec3(.71+INSTANCE_CUSTOM.y*.57,.79+INSTANCE_CUSTOM.z*.28,.84);
}
void fragment(){
	ALBEDO = COLOR.rgb*.27;
	ROUGHNESS = .82;
	SPECULAR=.27;
	float rim=pow(1.-abs(dot(VIEW,NORMAL)),3.);
	EMISSION=vec3(.115,.049,.015)*rim;
}
