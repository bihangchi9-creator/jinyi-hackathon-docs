shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 local_at;
varying float sun;
varying float track;

void vertex() {
	local_at = VERTEX;
	sun = dot(NORMAL, normalize(vec3(-0.6, 0.8, 0.35)));
	track = COLOR.r;
}

// All intervals are metres. Filter lines as the editor view zooms out.
float rule(float h, float period) {
	float dx = max(fwidth(h), 0.0001);
	float d = abs(mod(h + period * 0.5, period) - period * 0.5);
	return (1.0 - smoothstep(dx * 0.1, dx * 1.0, d)) * (1.0 - smoothstep(0.16, 0.6, dx/period));
}

void fragment() {
	float y = local_at.y;
	vec3 ground = mix(vec3(.165,.262,.211), vec3(.395,.464,.29), smoothstep(0.5,12.,y));
	ground = mix(ground,vec3(.62,.57,.41),smoothstep(15.,34.,y));
	ground = mix(ground,vec3(.72,.549,.314),track*.92);
	ground *= .48+.74*max(sun,0.);
	// Don't stripe the level apron and the flat floor beneath the hall.
	float contours = rule(y,5.0)*smoothstep(.008,.07,fwidth(y));
	float grid = max(rule(local_at.x,10.0),rule(local_at.z,10.0));
	ALBEDO = ground * (1.0-.33*contours-.19*grid);
}
