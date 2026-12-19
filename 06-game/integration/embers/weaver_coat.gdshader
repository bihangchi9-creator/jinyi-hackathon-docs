shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// The sleeve, skirt and coat share a matte madder ground. Only the facing
// changes thread direction. Evaluate yarn contrast below the pixel limit.
varying vec3 cut;
void vertex() {
	cut = VERTEX;
}
float strand(float distance_to_centre, float half_width) {
	float aa = max(.0001,.57*fwidth(distance_to_centre));
	return 1.-smoothstep(half_width-aa,half_width+aa,abs(distance_to_centre));
}
float twill(vec2 p) {
	vec2 thread = p*vec2(533.,481.);
	vec2 yarn = sin(TAU*thread)*(1.-smoothstep(vec2(.19),vec2(.5),fwidth(thread)));
	vec2 slub = p*vec2(117.,42.);
	float knot = cos(TAU*(slub.x+.028*sin(TAU*slub.y)))*(1.-smoothstep(.12,.54,fwidth(slub.x)));
	return 1.+.038*yarn.x*yarn.y+.024*yarn.y+.016*knot;
}
void fragment() {
	float part = COLOR.r;
	vec2 p = UV;
	vec3 madder = vec3(.326,.0143,.0106);
	vec3 lake = vec3(.134,.0094,.0081);
	vec3 straw = vec3(.46,.22,.068);
	vec3 dye = madder;
	float glint = 0.;
	float fill = .047;
	if (part<.16) {
		// The inner triangle is a plain return of the underlap, visible
		// between the two bindings. Shading at the waist seats the sash.
		float inset = (p.y-.339)*.616+.054*smoothstep(.478,.506,p.y)+.42*smoothstep(.5,.524,p.y)-abs(p.x);
		float hollow = smoothstep(-.004,.004,inset);
		// The layer below the binding crosses on the chest, not around
		// an ellipse of constant radius as the fabric reaches the neck.
		float flap = p.y-.419-.87*abs(cut.x+.002)+.079*smoothstep(.463,.508,p.y);
		float tuck = p.y-.423+1.12*cut.x;
		// A grey-green inner jacket stays separate from the neck in firelight.
		vec3 linen = mix(vec3(.034,.052,.055),vec3(.086,.129,.127),smoothstep(.02,.096,p.y-.414));
		linen *= .96+.031*cos(161.*tuck)+.021*cos(104.*p.y+cut.x*48.);
		linen *= .63+.32*smoothstep(.009,.029,inset);
		linen *= 1.-.53*strand(tuck,.0018)+.38*strand(tuck-.006,.0039);
		linen = mix(linen,vec3(.294,.269,.17),.48*strand(tuck-.011,.00084));
		linen *= 1.-.47*smoothstep(.479,.534,p.y);
		linen = mix(linen,vec3(.457,.288,.155),.82*strand(flap,.0058));
		dye = mix(madder,mix(lake*.69,linen,smoothstep(-.009,-.004,flap)),hollow);
		float under = smoothstep(.071,.115,p.y);
		float armpit = smoothstep(.113,.194,abs(cut.x))*(1.-smoothstep(.328,.484,p.y));
		vec2 tile = abs(fract(p*vec2(29.,24.))-.5);
		float weave = strand(tile.x+tile.y-.39,.032)*(1.-smoothstep(.21,.61,fwidth(p.y*24.)));
		dye *= (.71+.29*under)*(1.-.24*armpit)*(1.+.067*weave);
	} else if (part<.51) {
		float u = p.x;
		float hem = min(u,1.-u);
		float trim = strand(u-.249,.017)+strand(u-.861,.014);
		float lining = 1.-smoothstep(.113,.187,u);
		float leaf = strand(u-.552-.104*sin(p.y*TAU*22.),.018)*(1.-smoothstep(.18,.52,fwidth(p.y*22.)));
		dye = mix(vec3(.238,.028,.016),lake,smoothstep(.27,.57,u));
		dye = mix(dye,straw,.68*trim+.18*leaf);
		dye = mix(dye,vec3(.604,.436,.266),lining);
		dye *= .58+.42*smoothstep(.0,.09,hem);
		glint = .69*trim;
		p.x *= .0436;
	} else if (part<.84) {
		float u = p.x;
		float folded = min(u,1.-u);
		float lip = strand(folded-.108,.011);
		float seam = strand(u-.384+.064*sin(p.y*13.),.015);
		dye = mix(vec3(.13,.018,.0145),vec3(.074,.0094,.0082),.72*seam+.61*(1.-smoothstep(.011,.08,folded)));
		dye = mix(dye,straw,.56*lip);
		dye *= .92+.041*cos(p.y*80.+u);
		glint = .52*lip;
		p.x *= .094;
	} else {
		// Keep the neck in the softer shadow of the jaw and the collar.
		dye = vec3(.478,.193,.095)*(.78-.29*smoothstep(.531,.601,cut.y));
		dye *= .73+.27*smoothstep(.527,.55,cut.y);
	}
	float facing = clamp(dot(normalize(NORMAL),normalize(vec3(-.27,.56,.55))),0.,1.);
	ALBEDO = dye*(.824+.184*facing)*(part<.84 ? twill(p) : 1.);
	ROUGHNESS = .874-.118*glint;
	SPECULAR = .159+.137*glint;
	RIM = .086;
	RIM_TINT = .81;
	EMISSION = dye*(fill+.019*facing);
}
