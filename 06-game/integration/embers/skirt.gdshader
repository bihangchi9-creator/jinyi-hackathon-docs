shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 waist;
uniform mat3 belt;
uniform vec3 far_knee;
uniform vec3 near_knee;
uniform vec3 far_ankle;
uniform vec3 near_ankle;
uniform float press;
uniform float guard;

vec3 drape(vec2 uv) {
	float a = uv.x*TAU-PI;
	float v = uv.y;
	float s = smoothstep(.0,.89,v);
	float ripple = sin(12.*a+.39*sin(v*4.+guard*2.))+sin(23.*a-.6*v)*.34;
	vec2 ring = vec2(sin(a),cos(a))*(1.+ripple*(.018+.042*s));
	vec3 top = waist + belt*vec3(.182*ring.x,.016,.147*ring.y);
	// A planted knee leads the cloth. The rear heel draws only the lower
	// hem backwards, so the skirt never flips with a change of stride.
	float front = max(near_knee.z,far_knee.z)+.104;
	float back = min(near_ankle.z,far_ankle.z)-.134;
	float toe = max(near_ankle.z,far_ankle.z)+.149;
	float side = .5+.5*ring.y;
	float knee = mix(min(-.211,back*.7),front,side);
	float hem = mix(back,toe,side);
	float y = .125+.022*ring.y+.009*ripple+.011*guard*ring.x;
	y += .05*press*(1.-ring.y)+.063*max(0.,guard*ring.x);
	float ease = 1.-pow(1.-v,mix(2.52,7.68,press*side));
	float lift = smoothstep(.22+.14*side,1.,v);
	vec3 p = top;
	p.z = mix(top.z,mix(knee,hem,lift),ease);
	p.x = mix(top.x,ring.x*(.278+.032*press+.021*v),1.-pow(1.-v,3.4));
	p.y = mix(top.y,y,v)+.007*press*ring.y*sin(v*11.);
	p.z += .008*sin(v*16.+a*2.)*press*s;
	p.z -= .089*max(ring.x,0.)*press*s;
	return p;
}

void vertex() {
	vec2 dx = vec2(.001,0.);
	vec3 a = drape(UV+dx)-drape(UV-dx);
	vec3 b = drape(UV+dx.yx)-drape(UV-dx.yx);
	NORMAL = normalize(cross(b,a)+vec3(0.,.00000000001,0.));
	VERTEX = drape(UV);
}
void fragment() {
	vec3 field = vec3(.311,.014,.009)*(.91+.117*sin(75.*UV.x-.65*UV.y));
	float edge = min(abs(UV.y-.94),abs(UV.y-.98));
	float seam = abs(UV.x-.387+.013*UV.y);
	float hem = 1.-smoothstep(.004,.007,min(seam,edge));
	float braid = 1.-smoothstep(.0009,.0027,abs(seam-.009));
	field *= 1.-.26*smoothstep(.922,.953,UV.y);
	field = mix(field,vec3(.211,.034,.017),hem);
	field = mix(field,vec3(.468,.222,.072),braid);
	ALBEDO = field*(.96+.061*sin(UV.x*689.));
	SPECULAR = .27;
	ROUGHNESS = .77;
	EMISSION = field*.059;
}
