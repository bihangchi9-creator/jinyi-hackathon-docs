shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://world/architecture/eaves.gdshaderinc"
uniform float now;
uniform float shower;
varying float lit;
varying float visible_rain;

void vertex(){
	vec3 seed=VERTEX;
	vec3 observer=INV_VIEW_MATRIX[3].xyz-MODEL_MATRIX[3].xyz;
	float t=now*(.518+.181*COLOR.g);
	float dy=fract(seed.y+t);
	// Periodic in the courtyard, not in the view. A step forward
	// reveals the rain in front of us rather than carrying it along.
	vec3 p=vec3(seed.x*24.,8.47-12.42*dy,seed.z*24.);
	p.xz+=dy*vec2(1.67,.545)+.13*vec2(sin(t*2.3),cos(t*1.88));
	p.xz=mod(p.xz-observer.xz+12.,24.)+observer.xz-12.;
	float range=distance(p,observer);
	float pass=skylight(p.xz);
	float trail=.072+.121*COLOR.r;
	float width=clamp(range*.00135,.0038,.0146);
	VERTEX=p+INV_VIEW_MATRIX[0].xyz*(UV.x-.5)*width+vec3(-.134,1.,-.044)*(UV.y-.5)*trail;
	lit=COLOR.b;
	visible_rain=pass*smoothstep(.61,1.62,range)*(1.-smoothstep(8.21,11.9,range))*
		(1.-smoothstep(.79,.999,dy))*smoothstep(.0,.08,dy)*smoothstep(COLOR.b*.92,COLOR.b*.92+.11,shower);
}

void fragment(){
	float fall=1.-abs(UV.y*2.-1.);
	float edge=smoothstep(.0,.43,1.-abs(UV.x*2.-1.));
	ALBEDO=mix(vec3(.548,.646,.767),vec3(.915,.993,1.071),lit);
	ALPHA=visible_rain*edge*fall*(.158+.253*lit);
}
