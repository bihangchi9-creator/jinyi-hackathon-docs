shader_type spatial;
render_mode cull_disabled, depth_draw_never, fog_disabled, specular_schlick_ggx;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform vec4 steps[8];
uniform bool high = true;
varying vec3 world;
uniform bool disturbed = false;

void vertex(){
	vec3 w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float wave = .008*sin(dot(w.xz,vec2(1.3,-.54))-TIME*1.55);
	wave += .006*sin(w.x*.8+w.z*1.02+TIME*1.03);
	if(disturbed) {
		for(int i=0;i<8;i++){
			vec4 r=steps[i];
			float rim=distance(w.xz,r.xy)-1.55*r.z;
			wave += sin(rim*11.)*.018*exp(-rim*rim*7.)*r.w*(1.-smoothstep(.0,2.3,r.z));
		}
	}
	VERTEX.y += wave;
	world = w+vec3(0.,wave,0.);
}
float linear_depth(vec2 uv,mat4 inv) {
	float d = textureLod(scene_depth,uv,0.).r;
	return 1.0 / (inv[2].w*d+inv[3].w);
}
// Trace along the reflected ray in camera space. The sky fills screen edges and missing hits.
vec4 trace(vec3 at, vec3 ray, mat4 projection, mat4 inv) {
	vec3 p = at+ray*.23;
	float stride = .24;
	for(int j=0;j<18;j++) {
		p += ray*stride;
		if(p.z>-.1)break;
		vec4 clip = projection*vec4(p,1.);
		vec2 uv = clip.xy/clip.w*.5+.5;
		vec2 edge = min(uv,1.-uv);
		if(min(edge.x,edge.y)<.0)break;
		float diff = -p.z-linear_depth(uv,inv);
		if(diff>=.0 && diff<stride*1.65){
			float fade = smoothstep(.003,.07,min(edge.x,edge.y));
			return vec4(textureLod(scene,uv,1.25).rgb,fade);
		}
		stride *= 1.235;
	}
	return vec4(.0);
}
void fragment() {
	vec2 p = world.xz;
	vec2 drift = vec2(.036,-.019)*TIME;
	vec2 a = p*.053+drift*.14;
	vec2 b = p*.084-drift*.52;
	float f1 = texture(weather,a).r;
	float f2 = texture(weather,b).r;
	vec2 n = vec2(texture(weather,a+vec2(.005,0.)).r-f1,texture(weather,a+vec2(.0,.005)).r-f1);
	n += vec2(texture(weather,b+vec2(.005,0.)).r-f2,texture(weather,b+vec2(.0,.005)).r-f2)*.55;
	n *= .29;
	float sharp = 0.;
	if(disturbed) {
		for(int i=0;i<8;i++){
			vec4 r=steps[i];
			if (r.z>=2.3) continue;
			vec2 radial=p-r.xy;
			float radius=max(.01,length(radial));
			float rim=radius-1.55*r.z;
			if (abs(rim)>.68) continue;
			float pulse=exp(-rim*rim*11.)*r.w*(1.-smoothstep(.0,2.3,r.z));
			float phase=rim*22.+.30*sin(p.x*10.+TIME);
			n -= radial/radius*cos(phase)*.178*pulse;
			sharp += max(.0,sin(phase))*pulse*.72;
		}
	}
	float froth=0.;
	if(p.y>79.) {
		vec2 offset=(p-vec2(-9.48,88.50))*vec2(.56,1.);
		float contact=length(offset);
		float crest=contact*10.5-TIME*5.2+f1*3.;
		n -= normalize(offset+.001)*.086*cos(crest)*exp(-contact*.74);
		float churn=texture(weather,p*.54-vec2(.07,.19)*TIME).r;
		froth = smoothstep(.25,.72,churn)*(1.-smoothstep(.45,2.48,contact+f2*.5));
		froth += smoothstep(.39,.54,churn)*(1.-smoothstep(.72,3.53,contact))*.20*max(.0,sin(crest));
	}
	vec3 N = normalize((VIEW_MATRIX*vec4(n.x,1.,n.y,0.)).xyz);
	NORMAL = N;
	float d = max(.0,linear_depth(SCREEN_UV,INV_PROJECTION_MATRIX)+VERTEX.z);
	vec2 bent = SCREEN_UV+(N.xy-VIEW_MATRIX[1].xy)*min(.059,.037*d);
	if (linear_depth(bent,INV_PROJECTION_MATRIX) < -VERTEX.z) bent=SCREEN_UV;
	vec3 bed = textureLod(scene,bent,.2).rgb;
	float fresnel = .055+.90*pow(1.-clamp(dot(N,VIEW),0.,1.),3.6);
	vec3 ray = reflect(-VIEW,N);
	vec4 hit = high ? trace(VERTEX,ray,PROJECTION_MATRIX,INV_PROJECTION_MATRIX) : vec4(0.);
	vec3 filter_col = exp(-vec3(2.17,1.26,1.42)*d);
	float front = 1.-exp(-d*6.);
	vec3 lake = bed*filter_col + vec3(.013,.050,.052)*(1.-filter_col);
	float ripple = clamp(sharp,0.,1.)*.23;
	float foam = (1.-smoothstep(.00,.135,d)) * smoothstep(.43,.72,f1);
	vec3 gloss = mix(vec3(.014,.058,.071),hit.rgb,hit.a);
	EMISSION = mix(bed,lake*(1.-fresnel)+gloss*fresnel,front) + vec3(.47,.61,.56)*(ripple+foam*.21+froth*.66);
	ALBEDO = vec3(.012,.045,.036)*front;
	ROUGHNESS = .125+.09*f1;
	METALLIC = .0;
	SPECULAR = .54;
	RADIANCE = vec4(hit.rgb,hit.a*.92);
	ALPHA = 1.;
}
