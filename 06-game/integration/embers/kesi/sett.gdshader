shader_type spatial;
render_mode diffuse_burley, cull_disabled, depth_draw_never, blend_mix;
// One continuous integral per shed. The width is the fraction of one pitch
// occupied by silk. Even a pixel that covers fifty ends keeps the right tint.
uniform float width = .25;
uniform float offset = .0;
uniform float twist = .0;
uniform vec3 silk : source_color;
float integral(float x) {
	return floor(x)*width + min(fract(x),width);
}
void fragment() {
	float p = UV.x+offset+.5*width+twist*sin(UV.y*PI);
	float half_pixel = max(.024,.54*fwidth(p));
	float filled = (integral(p+half_pixel)-integral(p-half_pixel))/(2.*half_pixel);
	filled = mix(filled,width,smoothstep(.183,.355,half_pixel));
	float bundle = pow(.5+.5*cos(p*TAU/9.),5.)*(1.-smoothstep(.48,1.23,half_pixel));
	float streak = .93+(.116*sin(.461*p)+.086*sin(1.077*p))*(1.-smoothstep(.71,2.02,half_pixel));
	streak += .23*bundle;
	filled *= .912+.38*bundle+.161*sin(.641*p);
	float sheen = cos(TAU*p)*(1.-smoothstep(.08,.34,half_pixel));
	float rope = .941+.19*sheen+.041*sin(21.*UV.y);
	rope *= 1.-.39*pow(abs(UV.y*2.-1.),4.);
	ALBEDO = silk*(streak*rope);
	ROUGHNESS = .69;
	SPECULAR = .143;
	EMISSION = silk*(.072+.098*sheen);
	ALPHA = clamp(filled,0.,1.);
}
