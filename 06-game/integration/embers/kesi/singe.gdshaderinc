// Metres in the same length of silk, on the loom, in both hands and on
// the table. The edge cannot depend on camera distance or filtered yarn.
bool singed(vec2 m,float scorch,inout vec3 dye,out float scar,out float drift) {
	// Two incursions from the right: the first takes a tongue of the
	// flame, the second stops short of the rosette. A turn of blue survives.
	// Broader damage where a fold touched the coals. Keeping the whole
	// distance field in cloth coordinates makes the heat front monotone.
	vec2 p = m;
	p.y += .012*sin(42.*p.x)+.005*sin(89.*p.x);
	float low = length(vec2(min(p.x-.294,.0),p.y-.252)/vec2(.326,.103));
	float high = length(vec2(min(p.x-.362,.0),p.y-.331)/vec2(.283,.098));
	float nick = length(vec2(min(p.x-.372,.0),p.y-.559)/vec2(.21,.081));
	float front = min(.159*(min(low,high)-1.),.128*(nick-1.));
	float soot = .057*dapple(m*13.)+.035*dapple(m*37.)+.016*dapple(m*109.);
	soot += .009*dapple(m*251.)+.006*dapple(m*418.);
	front += soot-.0615+.013*sin(m.y*39.)+.007*cos(m.y*115.);
	float line = front+(.64-m.x)*(1.-smoothstep(.04,1.,scorch));
	scar = 1.-smoothstep(-.011,.031,line);
	float cut = 1.-smoothstep(-.029,-.004,line);
	float after = dapple(m*vec2(461.,221.));
	drift = dapple(m*81.);
	float ash = clamp(.274*after+.216*drift,.0,.45);
	vec3 singe = mix(vec3(.012,.006,.004),vec3(.06,.034,.016),ash);
	dye = mix(dye,vec3(.147,.043,.014)*(.462+drift),scar);
	dye = mix(dye,singe*(.61+after),cut);
	// Discontinuous, singed wefts still protrude from the fractured edge.
	float row = (m.y+.0019*sin(m.x*101.+24.*m.y))*169.;
	float length_ = filament(vec2(floor(row),2.71));
	float tail = .016*length_*length_*step(abs(fract(row)-.5),.179);
	float bite = line+.009*(after-.5)+tail;
	return bite<-.047 || (bite<-.037 && after<.289);
}
