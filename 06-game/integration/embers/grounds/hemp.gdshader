shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform bool indigo;
varying vec3 local;
void vertex(){
	local=VERTEX;
}
float fleck(vec2 p){
	vec3 k=fract(vec3(p.x,p.y,p.x)*vec3(.103,.118,.126));
	k+=dot(k,k.zyx+31.5);
	return fract(k.x*(k.y+k.z));
}
float stain(vec2 p){
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	p=floor(p);
	return mix(mix(fleck(p),fleck(p+vec2(1.,0.)),f.x),mix(fleck(p+vec2(0.,1.)),fleck(p+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 q=vec2(atan(local.x,local.z+.00003)*.181,local.y);
	vec2 weave=q*vec2(442.,316.);
	float band=sin(q.y*26.-sin(q.x*7.)*5.)*.11;
	float kink=q.x*83.+1.74*sin(16.*q.y+8.*q.x)+1.2*sin(28.*q.x-q.y*5.);
	float folded=(sin(kink)+.62*cos(kink*2.+.6)+.33*sin(3.*kink))*.045;
	float rough=stain(q*vec2(6.,19.)+folded)*.126+.128*stain(q*55.);
	float edge=1.-smoothstep(-.41,-.24,q.y);
	vec2 fiber=cos(weave*TAU+folded*7.)*(1.-smoothstep(vec2(.13),vec2(.51),fwidth(weave)));
	vec3 dye=pow(COLOR.rgb,vec3(2.09));
	vec3 color=dye*(.917+.18*band+folded+rough+.058*fiber.x+.053*fiber.y);
	color=mix(color,vec3(.222,.137,.094),edge*(.104+.16*stain(q*38.)));
	if(!indigo) color+=vec3(.014,.006,.002)*stain(q*73.);
	ALBEDO=color;
	EMISSION=color*.1;
	ROUGHNESS=.86;
	SPECULAR=.16;
	RIM=.11;
	RIM_TINT=.72;
}
