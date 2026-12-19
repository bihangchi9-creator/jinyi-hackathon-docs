shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://world/architecture/eaves.gdshaderinc"
global uniform vec4 morning_shower;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform int finish;
instance uniform float memory_y = 4096.0;
instance uniform vec3 memory_origin=vec3(0.);
varying vec3 position_ws;
varying vec3 n_ws;

void vertex() {
	position_ws = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n_ws = MODEL_NORMAL_MATRIX * NORMAL;
}

// Fine relief from the same scalar field used for damp spots and edge wear.
vec3 relief(vec3 n, vec3 p, float h) {
	vec3 a = dFdx(p), b = dFdy(p);
	vec3 u = cross(b,n), v = cross(n,a);
	float det = dot(a,u);
	vec3 g = dFdx(h)*u + dFdy(h)*v;
	return normalize(max(0.0000001,abs(det))*n - sign(det)*g);
}

float hash21(vec2 p) {
	vec3 a = fract(p.xyx * vec3(.1031,.1030,.0973));
	a += dot(a, a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}


// Square coffer: warm ochre rosette, navy ground, pale leaf scrolls and a jade frame.
vec3 flower(vec2 uv) {
	vec2 local = fract(uv) - .5;
	float radius = length(local);
	float angle = atan(local.y,local.x+.00001);
	float border = max(abs(local.x),abs(local.y));
	vec3 jade = vec3(.206,.424,.26);
	vec3 gold = vec3(.77,.444,.122);
	vec3 ink = vec3(.021,.049,.076);
	vec3 pale = vec3(.794,.7,.399);
	vec3 c = jade;
	if (border > .411) c = vec3(.034,.118,.09);
	if (border > .446) c = vec3(.123,.321,.193);
	if (border > .483) c = vec3(.06,.133,.074);
	if (abs(border-.386) < .006) c = pale;
	if (min(abs(local.x),abs(local.y))>.385) {
		vec2 corner = .5-abs(local);
		c = vec3(.28,.103,.049);
		if (min(abs(corner.x-corner.y),length(corner)-.03)<.014) c = pale;
	}
	if (radius<.346) c = ink;
	if (abs(radius-.322)<.01 || abs(radius-.365)<.004) c = gold;
	float sector = mod(angle+.392699,.785398)-.392699;
	vec2 folded = vec2(cos(sector),sin(sector))*radius;
	vec2 petal = (folded-vec2(.224,.0))*vec2(1.15,1.46);
	if (length(petal)<.068) c = pale;
	if (length(petal)<.052) c = ink;
	if (length(petal-vec2(.027,.006))<.021) c = gold;
	if (abs(radius-(.232+.033*cos(angle*8.0)))<.007) c = gold;
	if (radius<.12+.028*cos(angle*8.0)) c = pale;
	if (radius<.101+.024*cos(angle*8.0)) c = gold;
	if (radius<.056) c = vec3(.43,.215,.029);
	if (radius<.034) c = pale;
	return c;
}


// Repeating painted beam. Each bay has paired ochre lotuses and a bracketed green field.
vec3 brocade(vec2 uv) {
	vec2 p = abs(uv-vec2(.5))*vec2(7.4,1.0);
	vec3 pale = vec3(.675,.485,.22);
	vec3 teal = vec3(.048,.133,.103);
	vec3 dark = vec3(.031,.068,.074);
	vec3 c = dark;
	float diamond = abs(p.x-2.39)+p.y;
	float x = p.x + .73*p.y;
	if (x<2.36) c = teal;
	if (x<1.61) c = vec3(.103,.205,.159);
	if (abs(x-1.606)<.034 || abs(x-1.847)<.019 || abs(x-2.08)<.023 || abs(x-2.25)<.016) c = pale;
	if (abs(diamond-.416)<.022 || diamond<.32) c = pale;
	if (diamond<.21) c = dark;
	if (diamond<.13) c = pale;
	if (p.x>2.62) {
		vec2 disk = vec2(p.x-3.104,p.y);
		float r = length(disk);
		float a = atan(disk.y,disk.x+.00001);
		if (r<.38) c = teal;
		if (abs(r-(.307-.071*cos(a*8.0)))<.029 || abs(r-.39)<.013) c = pale;
		if (r<.14+.047*cos(a*8.)) c = pale;
	}
	float corner = length(vec2(p.x-1.795,p.y-.341));
	if (abs(corner-.082)<.016 || corner<.026) c = pale;
	if (p.y>.424 && x<1.61) c = dark;
	if (p.y>.45 && p.y<.472) c = pale;
	return c;
}

void fragment() {
	vec3 base = pow(max(COLOR.rgb,vec3(0.001)),vec3(2.2));
	vec3 p = position_ws;
	vec3 axis = abs(n_ws);
	vec2 q = axis.y > 0.7 ? p.xz : (axis.x > axis.z ? p.zy : p.xy);
	float age = texture(grain,q*0.097).r;
	float rough = texture(grain,q*0.81).r;
	// First the weight-bearing posts, then brackets. Each pitched roof
	// returns in runs from the middle bay towards the eaves. A horizontal
	// cut through a slope would leave the corners floating in empty sky.
	float reveal = 4096.;
	if (memory_y < 100.) {
		vec3 r=p-memory_origin;
		float h=r.y;
		float span=abs(r.x);
		float body=h+smoothstep(.034,2.,h)*(.071*span+.139*sin(r.x*.85));
		float lower=6.67+.134*span+.35*(h-6.92)+.331*max(abs(r.z)-7.46,0.);
		float upper=10.17+.366*span+.352*max(0.,h-10.)+.672*max(abs(r.z)-5.32,0.);
		float need=mix(body,lower,smoothstep(5.91,7.13,h));
		need=mix(need,upper,smoothstep(9.24,10.139,h));
		float crest=memory_y-memory_origin.y;
		float wave=.139*sin(r.x*.579+r.z*.33)+.128*sin(.673*r.z+h*.66);
		float mottled=texture(grain,vec2(r.x*.34+r.z*.17,h*.367-r.z*.23)).r;
		float fibre=texture(grain,vec2(r.x*.66+r.z*.32,4.1*h+r.z*.87)).r;
		reveal=crest-need+wave+.431*(mottled-.5)+.106*(fibre-.5);
	}
	if (reveal < 0.) discard;
	float fine = texture(grain,q*4.75).r;
	float occlusion = 1.0;
	float height = 0.00085 * (fine + rough);
	float gloss = 0.74;
	float metal = 0.0;
	if (finish == 0) {
		// Pale limestone, balusters and stair nosings.
		base *= 0.28+0.67*age+0.47*rough+0.23*fine;
		base *= mix(vec3(0.53,0.63,0.41),vec3(1.0),smoothstep(.24,.39,rough*.38+age*.62));
		gloss = .68+rough*.24;
		height += rough*.009;
	} else if (finish == 1) {
		// Vermilion lacquer. Faint vertical wood fibres show most at grazing angles.
		float timber = texture(grain,vec2(q.x*2.3+age*.04,q.y*.11)).r;
		base *= 0.63 + 0.35*age + 0.25*timber + 0.14*rough + 0.07*fine;
		base = mix(base, vec3(.085,.036,.014), (1.0-smoothstep(.13,.32,rough*.4+age*.4+fine*.2))*.65);
		gloss = .43 + rough*.23;
		height = .002*timber + .0004*fine;
	} else if (finish == 2) {
		// Cast copper with a warm gilt surface.
		base *= .57+.65*rough+.22*fine;
		gloss = .24+rough*.21;
		metal = .68;
	} else if (finish == 3) {
		// Lime plaster, chalk erosion and dark rain tracks below the coping.
		float runs = texture(grain,vec2(q.x*.46+rough*.01,q.y*.044)).r;
		float splash = 1.0 - smoothstep(4.5,5.45, p.y+age*.36 - rough*.5);
		float flakes = 1.0-smoothstep(.20,.26,rough*.41+age*.29+fine*.13+runs*.17-.14*splash);
		base *= 0.645+0.29*age+0.126*rough+0.18*runs+0.095*fine;
		float gate = 1.0 - smoothstep(10.5,11.4,abs(p.x));
		float height_to_edge = 7.47 + (gate*(1.0-smoothstep(2.1,3.0,abs(p.z+16.0))))*2.46;
		base *= 1.0 - .31*smoothstep(height_to_edge-1.07,height_to_edge,p.y);
		base = mix(base, vec3(.19,.135,.081),flakes*.68);
		occlusion = 1.0 - .38*splash;
		height += age*.015+rough*.003-flakes*.002;
		gloss = .89;
	} else if (finish == 4) {
		// Glazed pantiles. UV.x increases across the slope in tile pitches.
		vec2 cell = UV;
		float distance_fade = 1.0 - smoothstep(.23,.6,max(fwidth(cell.x),fwidth(cell.y)));
		float tile = hash21(floor(cell));
		float ridge = pow(.5+.5*cos(cell.x*6.283185),2.3);
		float row = hash21(vec2(floor(cell.x+.5),.072));
		float edge = 1.0-smoothstep(.0,.095,fract(cell.y));
		height = ((.056*ridge-.006*edge)+.003*rough)*distance_fade;
		base *= mix(.92,.419+.18*tile+.57*ridge-.17*edge+.17*row,distance_fade);
		base *= .37+.73*age+.334*rough;
		base *= mix(vec3(.44,.384,.288),vec3(1.),smoothstep(.13,.32,age*.73+rough*.27));
		gloss = .36+rough*.19-.121*ridge*distance_fade;
	} else if (finish == 5 || finish == 6) {
		// Staggered joints. Mip attenuation prevents distant flicker.
		vec2 scale = finish == 5 ? vec2(.53,.205) : vec2(1.21,.64);
		vec2 cell = q / scale;
		cell.x += mod(floor(cell.y),2.0)*.5;
		float variation = hash21(floor(cell));
		vec2 dist = abs(fract(cell)-.5);
		vec2 cuts = (.5-dist)*scale;
		float d = min(cuts.x,cuts.y)+(rough-.5)*.015+(fine-.5)*.012;
		float width = max(.002,length(fwidth(q))*.39);
		float mortar = 1.0-smoothstep(-width,.009+width,d);
		float fade = 1.0-smoothstep(.025,.22,width);
		mortar *= fade;
		float bevel = smoothstep(.003,.029,d);
		height += rough*.008+.009*(bevel+variation*.186)*fade;
		base *= (0.344+.61*age+.39*rough+.18*fine)*mix(.73,1.17,variation);
		float damp = 1.-smoothstep(.25,.52,age*.74+rough*.26);
		base *= mix(vec3(1.),vec3(.48,.515,.32),damp*.84);
		if (finish==5) {
			// Patches of surviving lime and old mortar over the grey-green bricks.
			float lime = smoothstep(.68,.803,age*.55+rough*.33+fine*.12);
			base = mix(base,vec3(.311,.246,.172),lime*.7);
		}
		occlusion = 1.0 - mortar*.55;
		base = mix(base,vec3(.059,.051,.034),mortar*.73);
		gloss = .70+rough*.17;
	} else if (finish == 7) {
		// Teal and ultramarine painted brackets.
		base *= .52+.47*age+.34*rough+.18*fine;
		gloss = .53+.22*rough;
	} else if (finish == 8) {
		// Warm paper behind the timber fretwork.
		base *= .87+rough*.15+fine*.11;
		EMISSION = base * .25;
	} else if (finish == 9) {
		// Cloth lanterns. The axial folds are in the lathed profile.
		base *= .7+rough*.28+.14*fine;
		EMISSION = base * .38;
	} else if (finish == 10) {
		float fade = 1.0-smoothstep(.04,.13,length(fwidth(UV)));
		base = mix(vec3(.16,.28,.18),flower(UV),fade)*(.65+.32*age+.39*rough);
		EMISSION = base*.14;
		gloss = .77;
	} else if (finish == 11) {
		vec2 grain_uv = axis.y > .7 ? q : vec2(q.x, q.y);
		if (axis.y<.7 && COLOR.a < .5) grain_uv = grain_uv.yx;
		float grain1 = texture(grain,vec2(grain_uv.x*2.82+age*.064,grain_uv.y*.12)).r;
		float grain2 = texture(grain,vec2(grain_uv.x*9.0+rough*.031,grain_uv.y*.34)).r;
		base *= .16+.65*grain1+.38*grain2+.48*age+.245*rough;
		base = mix(base,vec3(.062,.032,.017),.59*(1.-smoothstep(.22,.40,age*.47+rough*.36+grain1*.17)));
		height = .0037*grain1+.00095*grain2;
		gloss = .52+rough*.21;
	} else if (finish == 12) {
		vec3 pattern = brocade(UV);
		float weather = .27*age+.43*rough+.30*fine;
		float legible = 1.0-smoothstep(.08,.261,max(fwidth(UV.x)*7.4,fwidth(UV.y)));
		base = mix(vec3(.067,.097,.081),pattern,legible);
		base = mix(vec3(.163,.113,.064),base,smoothstep(.312,.493,weather));
		base *= .576+.55*age+.303*rough;
		gloss = .68;
	} else if (finish == 13) {
		vec2 l = UV * 2.0-1.0;
		float radius = length(l);
		float a = atan(l.y,l.x+.00001);
		float pattern = float(abs(radius-.81)<.08 || radius<.42+.149*cos(a*6.0));
		base = mix(vec3(.284,.118,.034),vec3(.748,.427,.136),pattern);
		base *= .54+rough*.67+age*.31;
		metal = .19;
		gloss = .37;
		height = .002*pattern;
	}
	if (morning_shower.z>.001 && (finish==6 || finish==0) && n_ws.y>.65) {
		float wet=morning_shower.z*skylight(p.xz-morning_shower.xy);
		float pores=smoothstep(.14,.637,.94-age*.55-rough*.339-fine*.1);
		float slick=wet*(.35+.65*pores);
		base*=1.-.478*slick;
		gloss=mix(gloss,.154+.107*fine,slick);
		// Distant rings are narrower than a pixel. Fade them before
		// their crests can shimmer at the far end of the stairs.
		vec2 tile=p.xz*3.78;
		vec2 block=floor(tile);
		float seed=hash21(block);
		float wave=fract(morning_shower.w*(.91+seed*.66)+seed*55.);
		vec2 center=vec2(seed,hash21(block+9.))*.29+.355;
		float radius=length(fract(tile)-center);
		float lip=1.-smoothstep(.0,.035,abs(radius-.325*wave));
		height+=.00082*lip*wet*(1.-wave)*(1.-smoothstep(.018,.129,length(fwidth(tile))));
	}
	NORMAL = relief(NORMAL,VERTEX,height);
	ALBEDO = base*occlusion;
	if (reveal<.71) {
		float rim=1.-smoothstep(.015,.27,reveal);
		float after=1.-smoothstep(.09,.71,reveal);
		EMISSION+=vec3(1.16,.597,.223)*(.28+1.16*rough)*(.81*rim+.116*after);
	}
	ROUGHNESS = gloss;
	METALLIC = metal;
}
