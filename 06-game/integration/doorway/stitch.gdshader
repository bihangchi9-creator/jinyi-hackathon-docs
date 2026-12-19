shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float age = 0.;
uniform float fade = 0.;
varying float offset;

void vertex(){
	offset = INSTANCE_CUSTOM.x;
}
void fragment(){
	float u = fract(age*.61-.63*offset);
	float tail = smoothstep(0.,.7,u)*(1.-smoothstep(.83,1.,u));
	float reveal = smoothstep(offset-.06,offset+.16,age*1.23);
	ALBEDO = mix(vec3(1.02,.215,.019),vec3(2.12,1.26,.31),tail);
	ALPHA = (.37+.55*tail)*fade*reveal;
}
