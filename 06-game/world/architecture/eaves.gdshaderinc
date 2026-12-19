// Eave lines on the terrace plan, in metres from the middle of the hall.
// The same footprint keeps sheltered paving dry and stops rain in the bays.
float skylight(vec2 p){
	vec2 hall=abs(p)-vec2(15.68,9.87);
	vec2 gallery=abs(p-vec2(0.,-17.34))-vec2(12.8,2.54);
	vec2 loom=abs(p-vec2(21.24,12.5))-vec2(4.91,5.04);
	vec2 south=abs(p-vec2(.0,27.))-vec2(9.56,3.98);
	vec2 west=abs(p-vec2(-27.,10.))-vec2(3.14,5.48);
	float edge=min(max(hall.x,hall.y),max(loom.x,loom.y));
	edge=min(edge,max(gallery.x,gallery.y));
	edge=min(edge,max(south.x,south.y));
	edge=min(edge,max(west.x,west.y));
	return smoothstep(-.081,.34,edge);
}
