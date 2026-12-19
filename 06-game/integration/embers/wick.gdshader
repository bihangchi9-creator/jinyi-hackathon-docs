shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, blend_mix;
uniform float clock;
uniform float base_shift;
uniform float life = 1.;
void vertex(){
	// Move the UV root onto the model origin before camera alignment.
	// The bowl tips around that point, the hot gas still rises vertically.
	VERTEX.y = (VERTEX.y+base_shift)*(.125+.875*life);
	VERTEX.x *= .18+.82*sqrt(life);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(0.,1.,0.,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = UV - vec2(.5,.68);
	float y = -p.y*(1.97+.082*sin(8.7*clock));
	float x = p.x-.19*y*y*sin(clock*6.1+1.6*y)-.083*y*sin(clock*9.-y*13.);
	float l = length(vec2(x*2.2,y-.124));
	float shaft = sin(3.14159*clamp((y+.039)/.47,0.,1.));
	float edge = shaft*(.108-.166*y)-abs(x);
	float shape = smoothstep(-.015,.01,edge)*smoothstep(-.036,.008,y)*(1.-smoothstep(.32,.447,y));
	float core = smoothstep(.013,.061,edge);
	vec3 fire = mix(vec3(3.4,.63,.034),vec3(4.,2.53,.54),core);
	fire = mix(vec3(.18,.24,1.6),fire,smoothstep(.0,.054,y));
	ALBEDO = mix(vec3(2.,.41,.035),fire,shape);
	ALPHA = max(.29*exp(-l*6.)*(1.-smoothstep(.41,.57,l)),shape)*(.33+.67*sqrt(life));
}
