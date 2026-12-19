shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
uniform float weight = 0.;
uniform float floor_y;
uniform float span;
uniform float clock;
uniform vec4 dye : source_color = vec4(.85,.52,.24,1.);
varying vec3 point;

void vertex(){
	point = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 q = vec2(dot(point.xz,vec2(.7,.72)),point.y-floor_y);
	float h = q.y / span;
	float top = -0.105+weight*1.35+.028*sin(q.x*6.4+clock*2.6)+.018*sin(q.x*13.8-clock*.78);
	float reach = top-h;
	if(reach<-.024){discard;}
	float fill = smoothstep(-.024,.003,reach);
	float rim = pow(1.-abs(dot(NORMAL,VIEW)),2.55);
	float thread = .5+.5*cos((q.x*.068+q.y)*282.+sin(q.x*7.)*.684);
	float glint = smoothstep(.62,.94,thread)*(1.-smoothstep(.003,.019,fwidth(q.y)));
	float running = .5+.5*sin(4.16*q.y-2.*clock+q.x*.91);
	float wick = pow(1.-smoothstep(.0,.095,abs(reach)),2.);
	float light = glint*(.094+.26*running)+rim*.39+.443*wick;
	vec3 gold = vec3(1.,.695,.276);
	vec3 under = mix(vec3(.075,.099,.116),dye.rgb,.59);
	vec3 pigment = mix(under,dye.rgb,running*.57);
	ALBEDO = pigment+gold*light*.938;
	EMISSION = gold*(.19*rim+.46*light+.62*wick);
	ALPHA = clamp((.26+.49*rim+.236*glint+.46*wick)*fill*weight,.0,.79);
}
