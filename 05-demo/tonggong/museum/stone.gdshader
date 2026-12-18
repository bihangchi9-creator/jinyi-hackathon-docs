shader_type spatial;
#include "res://museum/grain.gdshaderinc"

varying vec3 pos;
varying vec3 normal;
void vertex() {
	pos = VERTEX;
	normal = NORMAL;
}

void fragment() {
	vec2 q = pos.xz+vec2(0.58,-1.7)*pos.y;
	float wash = grain(q*3.5);
	float cloud = grain(q*10.0+wash);
	float chip = grain(q*62.0);
	float sand = grain(q*181.0);
	float salt = hash(floor(q*316.0));
	float tone = 0.33*wash + 0.28*cloud + 0.21*chip + 0.18*sand;
	vec3 rock = pow(COLOR.rgb,vec3(2.2));
	float moss = smoothstep(.53,.69,tone+.07*grain(pos.xz*6.0)-.08*normal.y);
	float lime = smoothstep(.45,.54,tone)*.15;
	float streak = grain(pos.xy*vec2(36.0,2.0)+vec2(0.0,pos.z));
	float damp = (1.0-normal.y)*(.05 + streak*.18) + .32*(1.0-smoothstep(.03,.38,pos.y));
	vec3 color = rock*(.37+tone*1.01+.102*salt);
	color = mix(color,vec3(.39,.37,.29),lime);
	color = mix(color,mix(vec3(.038,.052,.021),vec3(.178,.196,.065),chip),moss*.68);
	color *= 1.0-damp;
	if (UV2.x>4.5) {
		float leaves = grain(q*46.0)*.32+grain(pos.xy*91.0)*.29+chip*.24+salt*.15;
		if (UV.x>leaves*1.41+.073) discard;
		color = rock*(leaves*.97+.21+chip*.32);
	}
	float relief = (.4*cloud+.28*chip+.24*sand+.08*salt)*.0023;
	NORMAL = bump(NORMAL,VERTEX,relief);
	ALBEDO = color;
	ROUGHNESS = clamp(.41+.16*sand+.32*moss-.20*damp,.25,.95);
	SPECULAR = .23;
}
