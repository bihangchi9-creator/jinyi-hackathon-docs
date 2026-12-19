shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock;
uniform float gust;
uniform float caught;
uniform float compressed;
uniform float heat;
varying float pleat;

// Coordinates are measured in the weft and warp of a single uncut length.
// Keep the top on its rail. Fold displacement runs out at the free hem.
vec3 drape(vec2 st) {
	float hang=1.-st.y;
	float x=(st.x-.5)*1.84;
	float q=x*19.1+.42*sin(x*4.2+st.y*3.3);
	float wave=sin(2.53*clock+3.72*hang-3.49*x);
	float sweep=hang*hang*gust;
	float arch=.5+.5*cos(x*2.72+2.*hang-2.42*clock);
	float fold=q+.47*hang*wave+1.71*sweep*arch;
	float rib=.65*sin(fold)+.137*sin(2.*fold)-.072*cos(3.*fold);
	float sway=sweep*(.113+.173*arch)+.009*hang*(.52+wave);
	float y=.107+4.018*st.y+hang*(.023*wave+.036*pow(abs(2.*st.x-1.),4.));
	y+=.017*hang*cos(fold)+sway*sway*.92;
	float z=.152+.077*rib+.038*hang*(.52+.5*sin(x*6.3+hang*3.3+wave))+sway*.604;
	float press=compressed*hang*hang;
	y-=.192*press*sin(PI*st.y);
	z=mix(z,.143+.046*rib,press);
	return vec3(x+.015*hang*wave+sway*(1.-press),y,z);
}

void vertex(){
	vec3 a=drape(UV);
	vec3 dx=drape(UV+vec2(.002,0.))-a;
	vec3 dy=drape(UV+vec2(0.,.001))-a;
	VERTEX=a;
	NORMAL=normalize(cross(dx,dy));
	pleat=clamp(.47+(a.z-.171)*4.43,.07,1.);
}
float rim(float d,float w){
	float v=min(.036,max(.00024,fwidth(d)));
	return 1.-smoothstep(w-v,w+v,abs(d));
}
void fragment(){
	vec2 p=UV*vec2(1.84,4.018);
	float x=min(p.x,1.84-p.x);
	float h=min(p.y,4.018-p.y);
	float edge=min(x,h);
	float coarse=texture(grain,p*.7).r;
	float yarn=texture(grain,p*vec2(12.,2.16)).r;
	float thread=cos(p.y*2397.)*cos(p.x*1831.)*(1.-smoothstep(.0009,.003,fwidth(p.y)));
	vec2 cell=p*vec2(4.349,4.41);
	cell.x+=.5*mod(floor(cell.y),2.);
	vec2 petal=fract(cell)-.5;
	float r=length(petal);
	float phase=atan(petal.y,petal.x+.0001);
	float face=r+.069*cos(6.*phase);
	float blossom=.85*rim(face-.253,.018)+.41*rim(face-.17,.013)+rim(r-.076,.017);
	float trellis=rim(abs(petal.x)+abs(petal.y)-.48,.014);
	float field=smoothstep(.113,.136,edge);
	float pattern=field*(.105*blossom+.062*trellis);
	vec3 silk=mix(vec3(.174,.0036,.009),vec3(.319,.009,.007),.49*yarn+.51*pleat);
	silk=mix(silk,vec3(.52,.125,.042),pattern);
	vec2 cord=vec2(x<h?p.y:x,edge);
	float repeat=abs(fract(cord.x*8.7)-.5);
	float gold=rim(edge-.016,.0033)+rim(edge-.033,.0017)+rim(edge-.102,.0043)+rim(edge-.117,.0014);
	gold+=rim(abs(edge-.062)+repeat*.073-.027,.002);
	gold+=rim(repeat,.031)*rim(edge-.062,.007);
	gold=clamp(gold,0.,1.);
	vec3 band=mix(vec3(.036,.04,.037),vec3(.102,.011,.009),step(.035,edge));
	silk=mix(band,silk,smoothstep(.084,.09,edge));
	silk=mix(silk,vec3(.526,.261,.065)*(.91+thread*.17),gold*.915);
	silk*=.59+.36*pleat+.206*coarse+.052*thread;
	float char_height=.93-abs(p.x-.83)*.72;
	float irregular=texture(grain,p*2.27).r-.49;
	float spread=caught*(char_height*1.88+.51*irregular+.18*coarse);
	float d=p.y-spread;
	if(caught>.056 && d<-.157) discard;
	float burnt=(1.-smoothstep(-.106,.235,d))*smoothstep(.0,.17,caught);
	float coals=rim(d+.082,.039)*burnt*heat*(1.-.91*compressed);
	float fresnel=pow(1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.),2.4);
	ALBEDO=mix(silk,vec3(.011,.006,.004)*(.62+yarn),burnt);
	ROUGHNESS=mix(.668,.436,gold)+burnt*.16;
	METALLIC=gold*.536*(1.-burnt);
	SPECULAR=.26+.19*gold;
	EMISSION=silk*mix(.057,.13,fresnel)*(1.-burnt)+vec3(1.9,.226,.012)*coals*(.78+.2*sin(clock*19.+p.x*36.));
}
