shader_type spatial;
#include "res://museum/grain.gdshaderinc"

#include "res://museum/sweep.gdshaderinc"

uniform float amount : hint_range(0.0,1.0) = 1.0;
varying vec3 pos;
varying float surface;

void vertex() {
	pos = VERTEX;
	surface = UV2.x;
}

float line(float u, float width) {
	return 1.0-smoothstep(width,width+max(.005,fwidth(u)*.66),abs(fract(u+.5)-.5));
}

float brocade(vec2 uv){
	vec2 g = uv*vec2(3.0,7.0);
	float edge = max(line(g.x,.029),line(g.y,.027));
	vec2 tile = abs(fract(g)-.5);
	float inner = abs(tile.x+tile.y-.32);
	float diamond = 1.0-smoothstep(.024,.024+.77*fwidth(inner),inner);
	return max(edge,diamond);
}

vec3 painting(vec2 uv) {
	vec2 t = vec2(uv.x*2.4,uv.y*8.0);
	vec2 cell = fract(t)-.5;
	float lobe = length(vec2(cell.x*2.55,cell.y));
	float arc = abs(abs(cell.y)-.29+.116*cos(t.x*18.85));
	float stripes = max(line(t.y,.025),line(t.x,.018));
	float ink = 1.0-smoothstep(.025,.084,min(arc,abs(lobe-.246)));
	float sun = 1.0-smoothstep(.083,.18,lobe);
	vec3 base = mix(vec3(.012,.041,.075),vec3(.012,.143,.133),smoothstep(.02,.27,abs(cell.x)));
	return mix(base,vec3(.62,.35,.095),max(sun,max(stripes,ink*.89)));
}

void fragment() {
	float edge = 1.0;
	if(amount<1.0) {
		edge = boundary(pos,amount);
		if(edge<0.0) discard;
	}
	vec3 color = pow(COLOR.rgb,vec3(2.2));
	vec3 light = vec3(0.0);
	float metal = .025;
	float rough = .44;
	float texture_noise = grain(pos.xz*117.0+pos.y*vec2(7.3,21.0));
	if(surface>2.5 && surface<3.5) {
		float u = fract(UV.x+.5)-.5;
		float ridge = exp(-19.3*u*u);
		float seam = line(UV.y,.018);
		float roll = fract(UV.y);
		float ceramic = hash(floor(UV+vec2(.5,0.0)));
		float h = .025*ridge + .004*roll;
		NORMAL = bump(NORMAL,VERTEX,h);
		color = mix(vec3(.225,.074,.012),vec3(.815,.392,.062),ridge*.93+.05);
		color *= (.63+.26*ceramic+.115*roll)*(1.0-.24*seam);
		color *= .90+.13*texture_noise;
		metal = .19;
		rough = .24+.09*ceramic;
		light += color*.19;
	} else if(surface>3.5) {
		color = painting(UV);
		light = color*.34;
	} else if(surface>1.5) {
		float bars = brocade(UV);
		float lamp = .72+.5*grain(vec2(pos.x*2.7+pos.z*3.0,pos.y*3.1));
		lamp *= 1.0-smoothstep(.1,.51,abs(UV.y-.39))*.68;
		vec3 rice = mix(vec3(1.0,.316,.056),vec3(1.0,.681,.29),lamp*.85);
		light = mix(rice*lamp*1.12,vec3(.063,.017,.003),bars);
		color = mix(rice*.6,vec3(.145,.04,.012),bars);
	} else if(surface>.5) {
		metal = .50;
		rough = .31;
		light = color*.31;
	} else {
		float aging = grain(pos.xy*4.1+pos.z);
		color *= .71+.15*texture_noise+.20*aging;
		light = color*.235;
	}
	float burn = exp(-edge*23.0);
	float ember = 1.0-smoothstep(.003,.009,edge);
	light += vec3(1.0,.42,.075)*(burn*1.73+ember*3.2);
	ALBEDO = color;
	EMISSION = light;
	METALLIC = metal;
	ROUGHNESS = rough;
}
