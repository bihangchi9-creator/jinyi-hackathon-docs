shader_type spatial;
render_mode unshaded, shadows_disabled, cull_front, depth_draw_never, depth_test_disabled, blend_add, fog_disabled;

// A small sheared volume in the top opening of one real window. Integrate
// only the part between the eye and the nearest timber, silk or person.
uniform sampler2D nearest_surface : hint_depth_texture, filter_nearest, repeat_disable;
uniform float warmth = 1.;
varying flat vec3 origin;
varying vec3 behind;
void vertex(){
	origin=inverse(MODELVIEW_MATRIX)[3].xyz;
	behind=VERTEX;
}
float pane(vec2 p){
	float bar=abs(fract(p.y/.6075+.5)-.5)*.6075;
	float strip=smoothstep(.025,.061,bar)*smoothstep(.013,.042,abs(bar-.144));
	float rail=smoothstep(.009,.035,abs(p.x-.018));
	float clear=1.-smoothstep(.189,.249,abs(p.x));
	clear*=1.-smoothstep(.93,1.214,abs(p.y));
	float lattice=strip*rail;
	return clear*(.08+.92*lattice)*(.64+.31*cos(7.*p.y+1.13));
}
void fragment(){
	vec3 ray=behind-origin;
	vec3 span=vec3(2.362,.25,1.215);
	vec3 a=(-span-origin)/ray;
	vec3 b=(span-origin)/ray;
	vec3 bounds=min(a,b);
	float lo=max(max(bounds.x,bounds.y),max(bounds.z,0.));
	float depth=textureLod(nearest_surface,SCREEN_UV,0.).r;
	vec4 eye_z=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,depth,1.);
	float hi=min(1.,eye_z.z/(max(.00001,eye_z.w)*min(-.00001,VERTEX.z)));
	if(lo>=hi) discard;
	vec3 p=origin+ray*lo;
	vec3 step3=ray*((hi-lo)/10.);
	p+=step3*.5;
	float scatter=.0;
	for(int i=0;i<10;i++){
		scatter+=pane(p.yz)*smoothstep(-2.35,.9,p.x)*(1.-smoothstep(1.85,2.362,p.x));
		p+=step3;
	}
	float amount=.01*scatter*min(2.,length(VERTEX)*(hi-lo))*warmth;
	ALBEDO=vec3(1.,.736,.414);
	ALPHA=clamp(amount,.0,.139);
}
