shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D wood : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 local;
// The join, the growth rings and the polish all run down a single board.
void vertex(){local=VERTEX;}
void fragment(){
	vec2 p=local.xz;
	float row=floor((p.y+4.98)*34./9.96);
	float joint=step(.27+1.83*sin(row*3.92),p.x);
	float id=fract(sin(row*15.45+joint*27.823)*10832.14);
	vec2 q=p+vec2(id*16.,id*7.);
	float stain=texture(wood,p*.163).r;
	float lines=texture(wood,q*vec2(.034,.247)).r;
	float early=texture(wood,q*vec2(.038,1.24)+vec2(.0,lines*.105)).r;
	float late=texture(wood,q*vec2(.129,4.54)+vec2(.0,early*.057+lines*.237)).r;
	float cotton=texture(wood,p*4.26).r;
	float growth=lines*37.+early*3.8+p.y*81.;
	float ring=cos(growth)*(1.-smoothstep(.6,3.,fwidth(growth)))*.043;
	float edge=min(abs(fract((p.y+4.98)*34./9.96+.5)-.5)*9.96/34.,abs(p.x-.27-1.83*sin(row*3.92)));
	float join=smoothstep(.0,.009,edge);
	float step_wear=1.-smoothstep(.1,.92,abs(p.x+.17)*.44+.06*abs(p.y+1.1));
	float wall=smoothstep(0.,1.1,min(3.97-abs(p.x),5.06-abs(p.y)));
	vec3 pigment=pow(COLOR.rgb,vec3(2.21));
	float lum=.25+lines*.28+early*.38+late*.205+ring+stain*.48+.091*cotton;
	vec3 warm=vec3(1.,.949,.884)*(.774+.18*id+.047*step_wear);
	ALBEDO=pigment*warm*lum*(.426+.574*join)*mix(.55,1.,wall);
	float polish=clamp(.63+.24*stain+.18*early-.18*step_wear,0.,1.);
	ROUGHNESS=.533+.21*polish-.137*step_wear+.124*(cotton-.5);
	SPECULAR=.24+.056*step_wear;
	float h=.002*join+.00085*(early+.57*late)+.00023*ring;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
	float det=dot(dx,r1);
	NORMAL=normalize(NORMAL-clamp(sign(det)*(dFdx(h)*r1+dFdy(h)*r2)/max(abs(det),1.e-8),vec3(-.23),vec3(.23)));
}
