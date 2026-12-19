shader_type canvas_item;
render_mode unshaded;
#include "res://integration/embers/album/roundel.gdshaderinc"

uniform int found;
uniform int selected = -1;
uniform int single = -1;
uniform float reveal = 1.;
uniform float motion = 1.;

void fragment() {
	vec2 px = UV*SIZE;
	int col = clamp(int(floor((px.x-255.)/290.)),0,3);
	int row = clamp(int(floor((px.y-117.)/228.5)),0,2);
	int id = single>=0 ? single : row*4+col;
	vec2 p = single>=0 ? (UV-.5)*207. : px-centre(id);
	float radius = length(p);
	vec3 c = texture(TEXTURE,(p+centre(id))/SIZE).rgb;
	if (id==8 && radius<89.) {
		vec3 ground = texture(TEXTURE,(vec2(651.,176.)+mod(p,vec2(18.,16.)))/SIZE).rgb;
		c = fire_thread(p,c,ground);
	}
	if (radius<106.) {
		bool picked = (found & (1<<id)) != 0;
		float ink = dot(c,vec3(.25,.62,.13));
		float k = smoothstep(101.,105.,radius);
		if (!picked && single<0) {
			c = mix(vec3(.021,.036,.063)+ink*vec3(.29,.37,.43),c,k);
		}
		float roll = 0.;
		if (single>=0) {
			roll = 1.-smoothstep(0.,33.,abs(p.x-.28*p.y-(reveal*290.-145.)));
		} else if (selected==id) {
			roll = .44+.27*motion*sin(TIME*2.7);
			c = mix(c,c*1.42+.053,1.-k);
		}
		c += vec3(1.,.76,.39)*roll*ink*(1.-k);
	}
	float a = single<0 ? 1. : 1.-smoothstep(99.,102.,radius);
	COLOR = vec4(c,a*COLOR.a);
}
