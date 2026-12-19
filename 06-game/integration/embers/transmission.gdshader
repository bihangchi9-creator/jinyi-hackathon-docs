shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// The firebrand is OUTSIDE. Only the paper transmits its light. The lattice
// and sliding plate both write depth in front of this opaque surface.
uniform sampler2D pulp : filter_linear_mipmap, repeat_enable;
uniform vec3 source_m;
uniform vec2 tangent_xy;
uniform float penetration = -1.0;
uniform float transmission = 0.0;
uniform float shutter = 0.;
uniform float contrast = 0.0;
varying vec2 plane_m;

void vertex() {
	plane_m = VERTEX.xy;
}

void fragment() {
	vec2 p = plane_m;
	float fibre = texture(pulp,p*vec2(.88,5.4)).r-.5;
	float bloom = texture(pulp,p*.47).r-.5;
	float grit = texture(pulp,p*vec2(5.7,1.46)).r-.5;
	float twist = texture(pulp,p*vec2(.090,.47)).r;
	vec2 v = p*vec2(1.,.952);
	float a = atan(v.y,v.x+.00001);
	float scar = length(v) + .021*sin(a*5.+.5)+.013*sin(9.*a-1.)+
		.008*sin(23.*a+twist*3.)+fibre*.042+grit*.057;
	float radius = .055+.112*smoothstep(0.,.088,penetration);
	float rim = scar-radius;
	bool burnt = penetration>=0.;
	if (burnt && rim<0.) {discard;}
	float shade = 1.+.12*grit+.14*fibre+.22*bloom+.14*twist;
	// Slight loss of light at the edges of the four central bars.
	vec2 gaps = abs(fract(p/.31+.5)-.5)*.31;
	gaps += vec2(1.)-step(vec2(.15),abs(p));
	float frame = (1.-smoothstep(.018,.062,min(gaps.x,gaps.y)))*
		step(.152,max(abs(p.x),abs(p.y)));
	float sill = 1.-smoothstep(.61,1.63,length(p*vec2(.84,1.)));
	float tint = (.39+.47*sill)*(1.-frame*.24);
	vec3 paper = vec3(.43,.263,.129)*shade;
	vec3 sun = vec3(.19,.117,.065)*shade*tint;
	float scorch = burnt ? 1.-smoothstep(.013,.075+.036*grit,rim) : 0.;
	float singe = burnt ? 1.-smoothstep(.024,.137,rim) : 0.;
	paper = mix(mix(paper,vec3(.214,.059,.021),singe),vec3(.024,.008,.003),scorch);
	float coal = (1.-smoothstep(0.,.011,rim))*smoothstep(.31,.93,.12+fibre+grit+twist)
		*(1.-smoothstep(.074,.38,penetration))*scorch;
	sun = sun*(1.-scorch)*(.97-.66*singe)+coal*vec3(1.86,.28,.021);
	vec2 offset = p-source_m.xy;
	float depth = abs(source_m.z);
	float spread = .046+depth*.153;
	float dist2 = dot(offset,offset);
	float spot = exp(-dist2/(spread*spread));
	float mist = exp(-dist2/(.039+.126*depth));
	float along = dot(offset,tangent_xy);
	float across = abs(dot(offset,vec2(-tangent_xy.y,tangent_xy.x))+.237*along*along);
	float width = .032+.093*depth+.035*along;
	float trail = exp(-across*across/max(.00015,width*width))*
		(1.-smoothstep(-.02,.025,along))*smoothstep(-.69,-.145,along);
	// The side view resolves a narrower wake, never an exposed pinpoint.
	float shadow = 1.-smoothstep(.04,.57,abs(along));
	vec3 through = vec3(.32,.103,.013)*mist+vec3(3.14,1.23,.21)*spot;
	through += contrast*(.43*shadow+.76)*trail*vec3(1.86,.55,.042);
	through *= 1.-smoothstep(.0,.045,penetration);
	// Backlit silhouette of the real panel sliding on the exterior rails.
	vec2 block = abs(p-vec2(0.,.865*(1.-smoothstep(0.,1.,shutter))))-vec2(.334,.351);
	float shadePanel=1.-smoothstep(-.012,.061,max(block.x,block.y));
	shadePanel+=.36*(1.-smoothstep(.014,.049,abs(abs(p.x)-.363)))*step(-.415,p.y);
	sun*=1.-.88*shadePanel;
	paper*=1.-.5*shadePanel;
	ALBEDO = paper;
	ROUGHNESS = .94;
	SPECULAR = .16;
	EMISSION = sun + through*shade*transmission*(1.-scorch);
}
