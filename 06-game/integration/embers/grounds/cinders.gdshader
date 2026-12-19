shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, blend_mix;
varying flat vec3 progress;
void vertex() {
	vec4 f = INSTANCE_CUSTOM;
	progress = f.yzw;
	mat4 card = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	MODELVIEW_MATRIX=card;
	vec2 rot=vec2(cos(f.z),sin(f.z));
	vec2 p=VERTEX.xy*f.x;
	if (f.w>0.) p*=vec2(3.9,2.48);
	VERTEX.xy=mat2(rot,vec2(-rot.y,rot.x))*p;
}
void fragment() {
	vec2 p=UV*2.-1.;
	float t=progress.x;
	if (progress.z<0.) {
		p.x+=.12*sin(p.y*7.+progress.y+3.2*t)+.071*sin(p.y*24.+progress.y*.627);
		float ripple=.719+.27*cos(p.x*7.+p.y*17.+t*3.4)*sin(p.x*21.+t);
		ALBEDO=mix(vec3(.344,.138,.053),vec3(.055,.046,.049),smoothstep(.09,.56,t));
		ALPHA=exp(-4.6*dot(p,p))*ripple*abs(progress.z)*.22;
	} else {
		// Loose scales cool from a bright edge to brown before going dark.
		float edge=dot(p*vec2(1.,1.67),p*vec2(1.,1.67));
		float coal=1.-smoothstep(.035,.113,edge);
		ALBEDO=mix(vec3(4.71,.954,.051),vec3(.33,.045,.002),smoothstep(.32,.86,t))*(.42+.76*coal);
		ALPHA=progress.z*(.82*coal+.373*exp(-3.7*edge));
	}
}
