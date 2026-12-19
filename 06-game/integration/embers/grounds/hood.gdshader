shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float heated;
void fragment(){
	vec2 cell=UV*vec2(7.4,8.9)*22.;
	vec2 mesh=abs(fract(vec2(cell.x+cell.y,cell.y-cell.x))-.5);
	float hole=max(mesh.x,mesh.y);
	float wire=1.-smoothstep(.25,.28,hole);
	ALPHA=1.-wire*.87;
	ALPHA_SCISSOR_THRESHOLD=.39;
	float leaf=sin(UV.x*115.)*sin(UV.y*128.);
	ALBEDO=vec3(.117,.079,.066)*(.88+leaf*.16);
	METALLIC=.56;
	ROUGHNESS=.49;
	EMISSION=vec3(.82,.123,.021)*heated*(.41+.29*leaf);
}
