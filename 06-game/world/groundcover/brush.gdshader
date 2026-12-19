shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://world/sky/memory.gdshaderinc"
uniform vec3 walker;
uniform float cutoff = 42.;
uniform float flex = 1.;
varying vec3 leaf_normal;
varying float sun;
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	vec3 pt = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float dist = distance(p,CAMERA_POSITION_WORLD);
	float fade = 1.-smoothstep(cutoff*.64,cutoff,dist);
	vec3 axis = vec3(.92,0.,-.33);
	float w = dot(p,axis);
	float zone = sin(w*.39 - field_time(TIME)*1.7 + sin(p.z*.48))*.5+.5;
	float gust = (.34+zone*.66)*(.50 + .36*sin(w*1.85 - field_time(TIME)*3.) + .17*sin(w*5.9 - field_time(TIME)*4.7));
	float weight = UV.y*UV.y;
	vec3 to_blade = pt-walker;
	float bend = (1.-smoothstep(.0,.78,length(to_blade.xz)))*(1.-smoothstep(.27,1.,abs(p.y-walker.y)));
	vec3 press = normalize(vec3(to_blade.x,.001,to_blade.z))*bend;
	vec3 motion = weight*flex*(axis*gust*.135 + .24*press - vec3(0.,bend*.15,0.));
	VERTEX = VERTEX*fade + inverse(mat3(MODEL_MATRIX))*(motion*fade);
	leaf_normal = normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
	float hue = .9+.1*sin(w*.9+p.z*.62);
	sun = hue*(.74 + .22*UV.y + .17*zone);
}
void fragment() {
	vec3 green = pow(COLOR.rgb,vec3(2.2))*sun;
	NORMAL = normalize(leaf_normal);
	ALBEDO = green;
	AO = .47+.53*UV.y;
	BACKLIGHT = green * vec3(.68,.54,.29)*UV.y;
	ROUGHNESS = .87;
}
