shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D sky : source_color;
uniform float wet=0.0;
varying vec3 at;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(41.31,13.143)))*47915.7);}
float field(vec2 p){
	return texture(grain,p*.37).r*.6+texture(grain,p*2.4).r*.25+texture(grain,p*17.61).r*.15;
}
void fragment(){
	vec2 p=at.xz;
	vec2 tile=p*vec2(.97,1.63);
	tile.x+=floor(tile.y)*.5;
	vec2 edges=.5-abs(fract(tile)-.5);
	float detail=field(p);
	float lip=smoothstep(.003,.012,min(edges.x,edges.y)+.017*(detail-.5));
	float glisten=wet*smoothstep(.28,.59,field(p*.39)+.19*detail);
	float grit=texture(grain,10.*p).r;
	vec3 base=mix(vec3(.027,.024,.02),vec3(.114,.145,.151),detail);
	base*=.66+.4*hash(floor(tile));
	base*=mix(.26,1.,lip)*(.52+grit)*mix(1.,.34,glisten);
	float inlay=min(abs(abs(p.x)-4.71),min(abs(p.y-2.45),abs(p.y-2.422)));
	base=mix(vec3(.41,.18,.048),base,smoothstep(.002,.008,inlay));
	ALBEDO=base;
	float dx=field(p+vec2(.006,0.))-detail;
	float dy=field(p+vec2(0.,.006))-detail;
	NORMAL_MAP=normalize(vec3(dx,-dy,.25+.48*glisten))*.5+.5;
	SPECULAR=.46;
	ROUGHNESS=mix(.64,.14+.16*detail,glisten);
	vec3 ray=reflect(-VIEW,NORMAL);
	vec2 q=vec2(.49+ray.x*.53,.40-ray.y*.54)+vec2(dx,dy)*.15;
	EMISSION=textureLod(sky,clamp(q,vec2(.02),vec2(.98)),3.).rgb*glisten*.21;
}