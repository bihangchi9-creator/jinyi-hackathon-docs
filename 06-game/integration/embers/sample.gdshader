shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://integration/embers/kesi/brocade.gdshaderinc"
#include "res://integration/embers/kesi/singe.gdshaderinc"
#include "res://integration/embers/kesi/selvedge.gdshaderinc"

uniform vec3 near_pin;
uniform vec3 far_pin;
uniform vec3 near_pad;
uniform vec3 far_pad;
uniform vec3 hem;
uniform float swing;
uniform float drop;
uniform float pressure;
uniform float time;
uniform float scorch;
uniform float force;
uniform float fold;
uniform float carried;
uniform float bundle;
uniform float help;
uniform vec3 selvedge;
uniform float paving = .026;
varying float shade;

float handprint(vec2 p,vec2 pin,vec2 pad) {
	vec2 axis = pad-pin;
	float t = clamp(dot(p-pin,axis)/max(.000001,dot(axis,axis)),-.81,1.);
	return length(p-pin-t*axis);
}

vec3 drape(vec2 uv) {
	float u = uv.x;
	float v = uv.y;
	float side = u*2.-1.;
	vec3 p = mix(near_pin,far_pin,u);
	vec3 axis = normalize(far_pin-near_pin);
	vec3 normal = normalize(cross(vec3(0.,-1.,0.),axis));
	float bend = sin(PI*v);
	float pleat = sin(u*23.9 + 1.4*v + time*.86) + .47*sin(41.*u-3.7*v+time);
	float ripple = sin(v*4.9+u*1.4-time*2.)*.048;
	float sag = (1.-side*side)*(.052+.077*(1.-force))*(1.-.67*v);
	p.y -= .848*v+sag + .013*pleat*v*v;
	p += axis*(.059*side + .038*sin(time*1.34+3.2*v))*v;
	p += normal*(.017*pleat*(.46+.77*v)*smoothstep(0.,.084,v)+ripple*v);
	p += vec3(-.086,.16,.26)*swing*v*v;
	p.z += .075*bend + (.022+.058*swing)*sin(PI*u)*v;
	vec3 across = normalize(vec3(axis.x,0.,axis.z)+vec3(.0001,0.,0.));
	vec3 end = hem + across*side*.361;
	end += vec3(.012,.003,.006)*pleat;
	vec3 rim = mix(near_pin,far_pin,u);
	// Open the hem around the gripping fingers. The corners at the top of
	// the sample are pinned while hanging and slip under the palms on contact.
	rim += pressure*(across*side*.102 + vec3(.102,-.018,.027));
	vec3 wrap = mix(rim,end,pow(max(0.,v),1.11));
	wrap.y = mix(rim.y,end.y,smoothstep(-.045,.68,v)) + .016*bend*(pleat+.47);
	wrap.xz += vec2(.014,.019)*bend*(pleat*.62+.81);
	float touch = smoothstep(.0,.246,v);
	wrap.y = mix(wrap.y,mix(rim.y,paving+.01+.006*pleat,touch)+.013*bend,pressure);
	wrap.y += (.003+.009*sin(14.*v+3.*side))*bend*(.75+.33*pleat)*pressure;
	float wrap_weight = drop * mix(smoothstep(.0,.21,v),1.,smoothstep(.47,1.,pressure));
	p = mix(p,wrap,wrap_weight);
	float finger = min(handprint(p.xz,near_pin.xz,near_pad.xz),handprint(p.xz,far_pin.xz,far_pad.xz));
	p.y = mix(p.y,paving+.003,smoothstep(.78,1.,pressure)*(1.-smoothstep(.037,.117,finger)));
	// The fired paving reaches y=.0205. Pin only the selvage that rests
	// on the floor. No vertex, including the moving hem, can pierce it.
	if (carried>.001) {
		vec3 loose=mix(near_pin,far_pin,u);
		float roll=cos(u*12.56+.31*sin(time))*.042;
		loose.y-=v*(.488+.042*sin(u*3.14))+.012*pleat;
		loose.xz+=normal.xz*(roll+.066*bend+.087*sin(time*3.+u*.36)*v);
		loose.xz+=axis.xz*(.047*sin(17.3*u)*v+.033*sin(time*3.1+v)*v);
		p=mix(p,loose,carried);
	}
	if (bundle>.001) {
		float side_fold=sin(22.*u+v*1.8+time*.97);
		float curled=smoothstep(.0,.17,v);
		p+=bundle*(normal*(.093*side_fold-.197*v*v)+axis*(.053*pleat*v-.039*side))*curled;
		p.y+=bundle*(.297*v*v+.051*sin(17.*v+2.*u+time*2.)*v);
	}
	if(help>.0 && v>.0){
		float tension=help*smoothstep(.034,.99,v);
		vec3 at=mix(near_pin,selvedge,v);
		vec3 margin=at+axis*u*.741;
		margin.y+=bend*pleat*.017*(1.-pressure);
		margin.z+=.064*sin(PI*u)*bend;
		p=mix(p,margin,tension*(1.-smoothstep(.0,.889,u)));
	}
	p.y = max(p.y,paving+.003*abs(pleat)*(.2+drop));
	return p;
}
void vertex() {
	float e = .0014;
	vec3 p = drape(UV);
	vec3 a = drape(UV+vec2(e,0.)) - drape(UV-vec2(e,0.));
	vec3 b = drape(UV+vec2(0.,e)) - drape(UV-vec2(0.,e));
	NORMAL = normalize(cross(b,a) + vec3(0.,.00000001,0.));
	float touch = min(distance(p,near_pin),distance(p,far_pin));
	float squeeze = min(handprint(p.xz,near_pin.xz,near_pad.xz),handprint(p.xz,far_pin.xz,far_pad.xz));
	shade = 1.-.43*exp(-touch*27.)-.64*pressure*exp(-pow(squeeze*21.,2.));
	VERTEX = p;
}
void fragment() {
	vec2 uv = UV;
	vec2 m = cut_length(uv);
	vec4 ink = silk_piece(m);
	vec3 g = yarn_grain(m);
	vec3 dye = ink.rgb;
	float scar;
	float drift;
	bool missing = singed(m,scorch,dye,scar,drift);
	float gold = ink.a*(1.-scar);
	float facing = sign(dot(NORMAL,VIEW));
	vec3 across = normalize(dFdx(VERTEX)+vec3(.000001));
	vec3 down = normalize(dFdy(VERTEX)+vec3(.000001));
	float wave = sin(m.x*47.+1.32*sin(m.y*29.+time));
	vec3 slope = across*(.051*g.x+.026*wave) + down*(.068*g.y+.013*drift);
	NORMAL = normalize(NORMAL*facing+slope);
	// Real incident light only. Under a change of wrist angle the metal
	// wefts pick up the side fire. Folds receive cooler light from the bay.
	float fibre = .972+.81*g.z+.038*wave;
	if (missing || (fold>.0001 && uv.y+.031*sin(uv.x*217.)>1.04-1.09*fold)) {
		discard;
	}
	ALBEDO = dye*fibre*shade;
	ROUGHNESS = clamp(.649-.288*gold+.065*g.y+.29*scar,.26,.934);
	METALLIC = .36*gold;
	SPECULAR = .26+.192*gold;
	RIM = .056+.214*gold;
	RIM_TINT = .76;
	BACKLIGHT = dye*shade*(.123-.085*scar);
}
