shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float moment;
varying vec3 local;
void vertex() {
	local=VERTEX;
}
void fragment() {
	// Rough carbon shell with only the fissures and the windward tip lit.
	vec3 p=local*vec3(175.,89.,164.);
	float crack = abs(sin(p.y+sin(p.z*1.2)+.37*cos(p.x)));
	float ash = .52+.32*sin(p.x+2.*p.z)*cos(p.y+41.*moment);
	float hot = clamp(smoothstep(-.055,.051,local.y)*.74
		+.52*(1.-smoothstep(.07,.46,crack))+.36*ash,0.,1.);
	ALBEDO = mix(vec3(.085,.011,.001),vec3(2.83,.39,.016),hot*hot)
		+smoothstep(.87,1.,hot)*vec3(1.84,1.63,.46);
}
