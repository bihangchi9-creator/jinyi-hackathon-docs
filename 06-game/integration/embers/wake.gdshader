shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
// A handspan of hot air left behind a tumbling coal.
uniform vec3 head;
uniform vec3 handle;
uniform vec3 root;
uniform float moment;
void vertex() {
	float u = UV.x;
	vec3 a = mix(head,handle,u);
	vec3 b = mix(handle,root,u);
	vec3 p = mix(a,b,u);
	vec3 eye = (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
	vec3 perpendicular = cross(normalize(eye-p),b-a);
	vec3 side = normalize(perpendicular+vec3(.000001));
	float off = (UV.y-.5)*2.;
	float wave = .014*sin(11.*u-43.*moment)*u;
	VERTEX = p+side*(off*mix(.063,.031,u)+wave);
}
void fragment() {
	float u = UV.x;
	float v = (UV.y-.5)*2.;
	float plait = abs(v+.29*u*sin(11.*u+37.*moment));
	float glow = exp(-v*v*4.1)*(.37+.17*sin(u*16.+moment*38.));
	float filament = exp(-plait*plait*17.)*(.24+.124*cos(13.*u-64.*moment));
	float falloff = exp(-3.61*u)*(1.-smoothstep(.35,.991,u));
	ALBEDO = vec3(1.37,.218,.016)*glow+vec3(1.271,.501,.035)*filament;
	ALPHA = falloff*(1.-smoothstep(.74,1.,abs(v)));
}
