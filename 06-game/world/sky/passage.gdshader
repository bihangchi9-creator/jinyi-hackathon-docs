shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
uniform float clock = 0.;
uniform float season = 0.;
uniform float weight = 1.;
varying float alpha;
varying vec3 dye;

void vertex(){
	vec3 seed = COLOR.rgb;
	// The rain belongs to the final morning. Only seeds, leaves and snow
	// cross the open terrace after release.
	float autumn = smoothstep(1.46,2.36,season);
	float snow = smoothstep(2.39,2.97,season);
	float cycle = fract(seed.x+clock*(.22+seed.z*.21));
	float phase = cycle*6.28+seed.y*27.;
	float width = mix(.012,.024,smoothstep(.8,2.,season))*(.62+.64*seed.z);
	width *= 1.-snow*.66;
	vec2 q = UV-.5;
	vec3 delta = vec3(.81*cycle+.38*sin(phase),5.95*(1.-cycle),.31*cos(phase));
	vec3 tx = vec3(cos(phase*1.5),.23*sin(phase),sin(phase*1.5));
	vec3 ty = normalize(vec3(.65*sin(phase),.4+.6*cos(phase),.4));
	VERTEX += delta + tx*q.x*width + ty*q.y*width*1.63;
	alpha = .89*smoothstep(.51,1.14,season)*smoothstep(0.,.18,cycle)*(1.-smoothstep(.8,1.,cycle))*weight;
	dye = mix(vec3(.92,.77,.59),vec3(.157,.43,.087),smoothstep(.82,1.42,season));
	dye = mix(dye,vec3(1.18,.43,.048),autumn);
	dye = mix(dye,vec3(1.32,1.43,1.48),snow);
}
void fragment(){
	vec2 p = abs(UV*2.-1.);
	ALPHA = alpha*(1.-smoothstep(.41,1.,length(p)));
	ALBEDO = dye;
}
