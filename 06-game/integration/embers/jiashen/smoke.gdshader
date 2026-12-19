shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform float seed;
uniform float since;
uniform float height;
uniform float size;
uniform float density;
uniform float breeze;
uniform vec3 drift;

void vertex() {
	vec3 camera=INV_VIEW_MATRIX[3].xyz;
	vec3 base=MODEL_MATRIX[3].xyz;
	vec3 side=normalize(cross(vec3(0.,1.,0.),camera-base+vec3(.00001,0.,.00001)));
	float y=1.-UV.y;
	vec3 wind=drift*(pow(max(y,.0),1.42)*height*breeze);
	vec3 position=base+vec3(0.,y*height,0.)+side*(UV.x-.5)*size*(.71+.48*y)+wind;
	VERTEX=position-base;
}
void fragment(){
	float t=since*(.117+.016*sin(seed));
	float y=1.-UV.y;
	vec2 pixel=vec2(UV.x*2.-1.,y);
	vec2 uv=pixel*vec2(.27,.72)+vec2(.0,seed-t*.52);
	float curl=texture(weather,uv*.7+vec2(.12*t,.0)).r;
	float wave=texture(weather,uv*2.36+vec2(curl*.29,.14*t)).r;
	vec2 where=uv+.119*vec2(wave-.49,curl-.46);
	float rolling=texture(weather,where-vec2(.0,.07*t)).r;
	float fine=texture(weather,where*3.8+vec2(.18*t,seed-t*.32)).r;
	float detail=texture(weather,where*9.7+vec2(seed,t*.21)).r;
	float body=.52*(rolling-.31)+.32*(wave-.5)+.22*(fine-.5)+.117*(detail-.5);
	float radius=abs(pixel.x+.51*(curl-.52)+.22*(wave-.55));
	float h=smoothstep(.0,.42,y);
	float taper=mix(.22,.77,h);
	float across=1.-smoothstep(.0,taper+.22,radius);
	float rim=smoothstep(-.095,.189,body+.5*across-.29+.09*h);
	float fringe=1.-smoothstep(.76,.995,abs(pixel.x));
	float oil=smoothstep(.05,.84,y);
	float cap=1.-smoothstep(.59,.996,y+.093*(wave-.31));
	float growth=clamp(since*.16,.0,1.45);
	float rising=1.-smoothstep(growth*.64,growth+.002,y+.07*(rolling-.38));
	float light=smoothstep(.39,.82,rolling+.29*(detail-.52));
	float torch=exp(-y*7.8)*(.51+.56*fine+.63*wave)*smoothstep(.07,.72,across+.13*curl);
	vec3 black=vec3(.016,.011,.021);
	vec3 soot=mix(black,vec3(.112,.083,.089),light*.78+.21*(1.-rim));
	vec3 fire=vec3(1.58,.254,.021)*torch*torch*(.83+.17*sin(t*41.+seed));
	vec3 redness=(1.-oil)*vec3(.151,.053,.032)*(.24+light);
	ALBEDO=soot+redness+fire;
	ALPHA=.965*density*cap*rim*fringe*smoothstep(.0,.042,y)*rising*smoothstep(.76,3.9,-VERTEX.z);
}
