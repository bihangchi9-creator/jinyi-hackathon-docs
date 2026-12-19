shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform float burn = 1.;
uniform float height_factor = 1.;
uniform float base_offset = 0.;
uniform float phase = 0.;
uniform float clock = 0.;
uniform bool smoke = false;
uniform bool drape = false;
void vertex() {
	VERTEX.y = (VERTEX.y + base_offset) * height_factor - base_offset;
	if (drape) VERTEX.y += .054*(1.-smoothstep(.22,.61,height_factor));
	VERTEX.x *= drape ? .42+.58*height_factor : .63+.37*height_factor;
	// Cylindrical billboards stay rooted even when the player looks down.
	vec3 x = normalize(vec3(INV_VIEW_MATRIX[0].x,.0,INV_VIEW_MATRIX[0].z));
	if (drape) x = normalize(mix(vec3(1.,0.,0.),x,.36));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x,0.),vec4(0.,1.,0.,0.),vec4(cross(x,vec3(0.,1.,0.)),0.),MODEL_MATRIX[3]);
}
void fragment() {
	float t = clock*(smoke?.147:.58)+phase;
	vec2 p = vec2(UV.x*2.-1.,1.-UV.y);
	float edge = 1.-smoothstep(.51,.995,abs(p.x));
	float haze = smoothstep(.0,.16,p.y)*(1.-smoothstep(.46,1.,p.y));
	vec2 v = vec2(p.x*.245,p.y*.25-t*.33);
	float gust = texture(weather,v*.52+vec2(.21*t,0.)).r-.5;
	float curl = texture(weather,v*1.58-vec2(.073*t,.18*t)).r-.5;
	p.x += (.14*sin(t*3.1+p.y*6.)+gust*.78+curl*.32)*p.y;
	float field = texture(weather,v+vec2(gust*.21+curl*.092,-.085*t)).r;
	float detail = texture(weather,v*vec2(3.9,2.68)-vec2(.13*t,.25*t)).r;
	float depth = smoothstep(.22,.87,-VERTEX.z);
	if (drape && !smoke) {
		// Break the flame into hot cores, a translucent edge and dark gaps
		// between tongues. All motion is sampled in incident time.
		float lift = p.y;
		float root = smoothstep(.0,.083,lift+.045*curl+.071*(detail-.5));
		float taper = .71-.42*lift;
		float drift = p.x + (.29*gust+.18*curl)*(.45+lift)+.24*lift*lift;
		vec2 jet = vec2(drift*.47,lift*.34-.39*t);
		float finger = texture(weather,jet+vec2(.19*curl,.11*gust)).r;
		float thin = texture(weather,jet*vec2(3.4,2.5)+vec2(.2*gust,-.51*t)).r;
		float body = .56-abs(drift)/taper-.65*lift+
			.81*(field-.5)+.64*(finger-.5)+.37*(thin-.5)+.24*curl;
		float heat = smoothstep(.03,.69,body)*(.98-.45*lift);
		vec3 vermilion = vec3(.68,.041,.006);
		vec3 amber = vec3(2.76,.61,.042);
		vec3 straw = vec3(3.57,1.71,.37);
		ALBEDO = mix(mix(vermilion,amber,smoothstep(.0,.42,heat)),straw,smoothstep(.44,.86,heat));
		float veil = smoothstep(-.22,.143,body)*(.57+.32*heat);
		ALPHA = root*veil*edge*(1.-smoothstep(.62,1.,lift))*burn*depth;
	} else if (smoke) {
		float mass = smoothstep(.095,.52,field*.78+detail*.27-.34*abs(p.x));
		ALBEDO = mix(vec3(.018,.014,.019),vec3(.24,.095,.042),detail*(1.-p.y));
		if (drape) ALBEDO = mix(vec3(.036,.028,.033),vec3(.156,.097,.069),detail);
		ALPHA = mass*edge*haze*.77*burn*depth;
	} else {
		float base = smoothstep(.018,.115,p.y+curl*.084);
		float heat = (.53-abs(p.x)*.68-p.y*.78)+(field-.5)*1.12+(detail-.5)*.34+curl*.22;
		float core = heat*base;
		vec3 red = vec3(.92,.019,.002);
		vec3 gold = vec3(3.03,.63,.018);
		vec3 white = vec3(4.8,2.74,.57);
		ALBEDO = mix(mix(red,gold,smoothstep(.023,.24,core)),white,smoothstep(.24,.6,core));
		ALPHA = smoothstep(-.072,.095,heat)*edge*(1.-smoothstep(.71,1.,p.y))*base*burn*depth;
	}
}
