shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform vec2 extent;
uniform bool panel;
float band(float d, float w) {
	float pix=max(.0003,fwidth(d)*.65);
	return 1.0-smoothstep(w-pix,w+pix,abs(d));
}
void fragment(){
	vec2 uv=(UV-.5)*extent;
	float edge=min(extent.x*.5-abs(uv.x),extent.y*.5-abs(uv.y));
	float gold=max(band(edge-.022,.006),band(edge-.042,.0019));
	vec2 cell=(mat2(vec2(.82,.56),vec2(-.56,.82))*uv)/.143;
	vec2 k=fract(cell)-.5;
	float l=length(k);
	float a=atan(k.y,k.x+.0001);
	float petal=max(band(l-.262-.074*cos(4.*a),.018),band(l-.121,.012));
	float stitch=max(band(l-.391,.013),band(max(abs(k.x),abs(k.y))-.486,.011));
	float dist=1.-smoothstep(.061,.49,length(fwidth(cell)));
	float motif=(.73*petal+.31*stitch)*dist;
	float slub=sin(uv.y*2950.)*sin(uv.x*2510.)*(1.-smoothstep(.0003,.0017,length(fwidth(uv))));
	float tier=smoothstep(.048,.05,edge);
	vec3 silk=panel?vec3(.067,.011,.005):vec3(.012,.052,.054);
	silk*=.71+.29*tier+.17*slub;
	silk+=vec3(.13,.069,.017)*motif*tier;
	vec3 trim=vec3(.62,.334,.099);
	float copper=max(gold,band(edge-.01,.0012));
	ALBEDO=mix(silk,trim,.83*copper);
	ROUGHNESS=.63-.24*copper-.15*motif;
	METALLIC=.58*copper+.17*motif;
	RIM=.18;
	RIM_TINT=.63;
	EMISSION=ALBEDO*.043;
}
