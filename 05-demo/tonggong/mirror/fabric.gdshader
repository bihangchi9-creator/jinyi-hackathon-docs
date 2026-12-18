shader_type spatial;
render_mode unshaded;
uniform float thread = 0.0;

void fragment(){
	vec3 base = pow(COLOR.rgb,vec3(2.2));
	float sky = clamp(dot(NORMAL,normalize(vec3(-.72,.71,.21))),0.0,1.0);
	float edge = pow(1.0-abs(dot(NORMAL,VIEW)),2.3);
	float linen = smoothstep(.62,.69,base.r);
	vec3 light = base*(.41+sky*.85);
	light += vec3(1.0,.57,.17)*edge*sky*.84;
	light += vec3(1.0,.69,.33)*linen*thread*2.1;
	ALBEDO = light;
}
