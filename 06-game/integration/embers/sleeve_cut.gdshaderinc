render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 shoulder;
uniform vec3 elbow;
uniform vec3 cuff;
uniform vec3 start_axis;
uniform vec3 end_axis;
uniform float side;
uniform float bend;
uniform float swing;
uniform float press;
uniform bool jacket = false;
uniform vec3 gravity = vec3(.0,1.,.0);

// Two straight seams joined with a smooth turn about the elbow. Parallel
// transport of each section prevents a flip when the elbow passes vertical.
vec3 drape(vec2 uv) {
	float a = uv.x*TAU;
	float t = min(1.,uv.y);
	float d = t-.5;
	float k = .024+.006*bend;
	float turn = sqrt(d*d+k);
	float weight = .5+.5*d/turn;
	vec3 upper = elbow-shoulder;
	vec3 lower = cuff-elbow;
	vec3 axis = normalize(mix(upper,lower,weight));
	vec3 line = shoulder+2.*t*upper+(d+turn+(.5-sqrt(.25+k)))*(lower-upper);
	vec3 x = mix(start_axis,end_axis,weight);
	x = normalize(x-axis*dot(x,axis));
	vec3 y = cross(axis,x);
	vec3 radial = x*cos(a)+y*sin(a);
	float cap = sqrt(max(.0006,1.-pow(clamp(-t/.174,.0,1.),2.)));
	float bulk = smoothstep(.008,.232,t)*(1.-smoothstep(.25,.95,t));
	float wrist = smoothstep(.683,.971,t);
	float seam = exp(-pow(abs(t-.929)*68.,2.));
	float roundness = .087+.01*bulk-.007*smoothstep(.225,.535,t);
	float r = mix(roundness,.0452,wrist)+.0019*seam;
	// Compression forms sparse scallops inside the bend. Pleats are
	// lengthwise and shift very slightly with the weight of the hands.
	float flutes = cos(7.*a+2.71*t+.47*sin(3.*a+7.*t))+.31*sin(12.*a-4.57*t);
	float pressure = exp(-pow(abs(t-.515)*6.,2.))*bend;
	vec3 inside = normalize(normalize(lower)-normalize(upper)+vec3(.00001));
	float inner = smoothstep(-.513,.86,dot(radial,inside));
	float folds = (.0018+.0026*bulk)*flutes;
	folds += .0046*pressure*inner*cos(46.*t+2.15*cos(a*2.+.2));
	folds += .0039*sin(a*2.-29.*t+.47*flutes)*exp(-pow(abs(t-.756)*8.,2.));
	vec3 down = jacket ? -gravity : vec3(.0,-1.,.0);
	vec3 drop = (down-dot(down,axis)*axis)*(.018+.018*bulk)*sin(PI*clamp(t,.0,1.));
	drop.z -= .0086*swing*sin(PI*t);
	drop.y -= .0088*press*sin(PI*t);
	float lining = smoothstep(1.,1.032,uv.y);
	// The seam starts underneath the shoulder of the work coat.
#ifdef WORK_COAT
	line.x -= side*.031*(1.-smoothstep(-.174,.132,t));
	line.y -= .019*(1.-smoothstep(-.174,.026,t));
	r -= .003*(1.-smoothstep(.0,.14,t));
	// A little extra ease gathers at the inside elbow and over the cuff.
	float elbow_fold = exp(-pow(abs(t-.577)*10.,2.));
	float cuff_fold = exp(-pow(abs(t-.817)*14.,2.));
	folds += .0048*elbow_fold*cos(68.*t+1.84*sin(2.*a)+.84*flutes)*(.4+.64*inner);
	folds += .0044*cuff_fold*sin(72.*t+1.14*sin(3.*a)+.52*flutes);
#endif
	vec3 rim = radial*(r+folds*(1.-wrist*.79)-.024*lining);
	return line+drop+rim*cap-axis*(.009*lining);
}
void vertex() {
	vec2 e = vec2(.0016,.0);
	vec3 across = drape(UV+e)-drape(UV-e);
	vec3 along = drape(UV+e.yx)-drape(UV-e.yx);
	NORMAL = normalize(cross(across,along)+vec3(.0000000001));
	VERTEX = drape(UV);
}
float braid(float x,float width) {
	float aa = max(.0007,.51*fwidth(x));
	return 1.-smoothstep(width-aa,width+aa,abs(x));
}
