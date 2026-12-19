shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

// The stock is cut on the bias. UV.y follows the grain, in metres.
uniform int kind = 0;
uniform float warming = 0.;
varying vec3 local_position;
varying vec4 pig;

float seed(vec2 p) {
	vec3 x = fract(p.xyx * vec3(.1027,.1063,.0973));
	x += dot(x,x.yzx+19.19);
	return fract((x.x+x.z)*x.y);
}
float mottling(vec2 p) {
	vec2 u = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(seed(u),seed(u+vec2(1.,0.)),f.x),mix(seed(u+vec2(0.,1.)),seed(u+1.),f.x),f.y);
}
void vertex() {
	local_position = VERTEX;
	pig = COLOR;
}
void fragment() {
	vec3 dye = pow(pig.rgb,vec3(2.12));
	vec2 p = UV;
	vec3 n = normalize(NORMAL);
	vec2 plane = local_position.xy + local_position.z * vec2(.7,1.11);
	float patch = mottling(plane*49.1)*.63 + mottling(plane*112.7)*.37;
	float grain = mottling(plane*629.);
	float edge = 1.-clamp(abs(dot(VIEW,n)),0.,1.);
	float sheen = pow(edge,3.);
	float reflectance = .57;
	float metal = .0;
	float lip = 0.;
	float scratch = 0.;
	if (kind == 0) {
		float cell = mottling(p*vec2(48.,8.));
		float hue = mottling(p*vec2(11.,3.1));
		float ray = p.x + cell*.0025 + .0052*sin(p.y*10.+p.x*9.);
		ray += .0017*sin(52.*p.x + p.y*29.) + .0009*mottling(p*122.);
		float early = smoothstep(-.95,-.49,sin(ray*1021.+hue*1.41));
		early = mix(early,.73,smoothstep(.0017,.005,fwidth(ray)));
		float fibre = mottling(vec2(ray*807.,p.y*21.));
		float pore = 1.-smoothstep(.14,.56,mottling(vec2(ray*1342.,p.y*98.)));
		pore *= 1.-smoothstep(.001,.003,fwidth(ray));
		lip = smoothstep(.21,.77,1.-pig.a) * (patch*.7+.3);
		dye *= (.68+.38*hue+.26*cell)*(.71+.26*early+.34*fibre-.21*pore);
		dye *= vec3(.98, .89+.16*patch, .87+.26*grain);
		dye += vec3(.137,.081,.027)*lip;
		reflectance = .54+.27*pore-.197*cell-lip*.12;
		scratch = .014*(early+pore+fibre);
	} else if (kind == 1) {
		float oxide = smoothstep(.41,.71,patch+.128*grain);
		dye = mix(dye,vec3(.041,.085,.061),oxide*.61)*(.79+.35*grain);
		dye += vec3(.061,.028,.011)*sheen;
		reflectance = .27+.39*oxide+.092*grain;
		metal = .81-oxide*.37;
		scratch = grain*.031;
	} else if (kind == 2) {
		vec2 uv = UV*vec2(611.,809.);
		vec2 cord = sin((uv+uv.yx*vec2(.41,.09))*TAU)*(1.-smoothstep(vec2(.08),vec2(.74),fwidth(uv)));
		dye *= .86+.19*patch+.095*grain+.094*cord.x+.047*cord.y;
		dye = mix(dye,vec3(.87,.54,.27),sheen*.143);
		reflectance = .62-.17*cord.x;
	} else if (kind == 3) {
		dye *= .88+.17*patch+.071*grain;
		reflectance = .41+.18*patch;
	} else {
		dye *= .85+.21*patch;
		reflectance = .27;
		metal = .16;
	}
	vec3 ddx = normalize(dFdx(VERTEX)+vec3(.000001));
	vec3 ddy = normalize(dFdy(VERTEX)+vec3(.000001));
	NORMAL = normalize(n+ddx*dFdx(scratch)+ddy*dFdy(scratch));
	ALBEDO = dye;
	ROUGHNESS = clamp(reflectance,.21,.899);
	METALLIC = metal;
	SPECULAR = .31+.11*metal;
	EMISSION = dye * (.032+.068*sheen+.034*metal+.24*warming);
}
