shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec2 glance;
uniform float blink;
uniform float speak;
uniform float worry;
varying vec3 local;
void vertex() {
	float part = COLOR.a;
	if (part>.41 && part<.56) {
		float u = UV.x-sign(UV.x)*2.;
		float width = pow(max(0.,1.-u*u),.68);
		VERTEX.y -= (.009*UV.y-.0015)*width*blink;
	} else if (part>.57 && part<.69) {
		VERTEX.y += .0026*worry*(1.-1.52*UV.x);
	} else if (part>.7 && part<.9) {
		VERTEX.y += (.0044*UV.y-.0036)*speak*(1.-UV.x*UV.x);
		VERTEX.z += speak*.00053;
	}
	local = VERTEX;
}
float soft(float v) {
	return exp(-v*v);
}
void fragment() {
	float part = COLOR.a;
	vec3 dye = pow(COLOR.rgb,vec3(2.12));
	float edge = 1.-clamp(dot(normalize(NORMAL),VIEW),.0,1.);
	float rough = .75;
	float gloss = .168;
	float warmth = .092;
	vec3 reflection = vec3(0.);
	if (part<.15) {
		rough = .427;
		gloss = .473;
	} else if (part<.35) {
		// Fine, dark strands disappear together below pixel size.
		float hair = sin(UV.x*89.+UV.y*2.3)*(1.-smoothstep(.4,2.8,fwidth(UV.x*89.)));
		dye *= .869+.103*hair;
		gloss = .142;
		rough = .617;
	} else if (part<.56) {
		float u = UV.x-2.*sign(UV.x);
		float v = UV.y;
		vec2 iris = vec2(2.23*u,1.52*(v-.491))-glance;
		float lit = length(iris);
		float aa = clamp(.47*fwidth(lit),.038,.252);
		vec3 ink = mix(vec3(.013,.005,.004),vec3(.105,.043,.017),smoothstep(.29,.64,lit));
		ink *= 1.-.65*smoothstep(.68,.94,lit);
		dye = mix(ink,dye*.53,smoothstep(.9-aa,.9+aa,lit));
		float line = smoothstep(.65,.87,v)+.44*(1.-smoothstep(.0,.228,v));
		dye = mix(dye,vec3(.028,.011,.008),clamp(line+blink+.53*pow(abs(u),5.),.0,1.));
		float light = soft(length(iris-vec2(-.27,.218))/.184);
		reflection = vec3(.316,.243,.195)*light*(1.-blink);
		rough = .56;
		gloss = .157;
	} else if (part>.71 && part<.9) {
		float v = UV.y;
		float slit = 1.-smoothstep(.069+.15*speak,.236+.166*speak,abs(v-.53));
		dye = mix(dye,vec3(.063,.016,.013),slit*.8);
		dye += vec3(.046,.022,.019)*soft((v-.23)/.23);
	} else if (part>.9) {
		dye *= .769+.123*smoothstep(.018,.115,local.y);
		dye *= 1.-.128*smoothstep(.13,.178,local.y);
	}
	float wrap = .78+.196*clamp(dot(normalize(NORMAL),normalize(vec3(-.32,.61,.73)))+.24,.0,1.);
	ALBEDO = dye*wrap;
	EMISSION = dye*(warmth+.047*edge*edge)*vec3(1.,.81,.719)+reflection;
	ROUGHNESS = rough;
	SPECULAR = gloss;
	RIM = .079;
	RIM_TINT = .743;
}
