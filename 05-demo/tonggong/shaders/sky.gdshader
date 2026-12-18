shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D hills : source_color;
uniform float dawn=0.;
uniform float age=0.;
void fragment(){
	vec2 p=UV;
	vec3 sky=texture(hills,p).rgb;
	vec3 night=vec3(.16,.46,.72)*dot(sky,vec3(.21,.72,.07))*1.28+sky*.095;
	vec2 d=(p-vec2(.155,.109))*vec2(2.4,1.);
	float g=pow(max(0.,1.-length(d)),5.);
	float a=atan(d.y,d.x);
	float haze=smoothstep(.24,.99,.5+.32*sin(a*39.+.17*sin(age*.4))+.17*cos(a*63.+age*.05));
	ALBEDO=mix(night,sky*1.36,dawn)+g*(.34+.46*haze)*mix(vec3(.08,.35,.55),vec3(1.,.71,.35),dawn);
}