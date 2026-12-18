shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

#include "res://museum/grain.gdshaderinc"

uniform sampler2D pavilion : source_color, repeat_disable, filter_linear;
uniform sampler2D hills : source_color, repeat_disable, filter_linear_mipmap;
uniform float clock;
uniform float rain = 0.0;
uniform float memory = 0.0;
uniform vec4 rings[10];
uniform bool active_rings = false;
varying vec2 world;

void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
}

// Surface tangent and the narrow specular lip of a circular pulse.
vec3 pulse(vec2 d, float age, float strike) {
	float r = max(.001,length(d));
	vec2 radial = d/r;
	float delta = r-age*mix(1.14,1.43,strike);
	float attenuation = (1.0-smoothstep(.55,1.94,age))/(1.0+age*2.6);
	float envelope = exp(-delta*delta*mix(15.8,10.2,strike));
	envelope *= (1.0-smoothstep(.015,.167,delta))*attenuation;
	float phase = delta*mix(38.0,29.0,strike);
	float slope = sin(phase)*envelope;
	float sun = .28+.72*abs(dot(radial,vec2(-.35,.936)));
	float lip = smoothstep(.71,1.0,cos(phase))*envelope*sun;
	return vec3(radial*slope,lip)*mix(.91,1.28,strike);
}

vec3 shower(vec2 p) {
	vec2 cell = floor(p);
	float seed = hash(cell);
	vec2 d = fract(p)-.5+.448*(vec2(hash(cell+2.6),hash(cell.yx))-.5);
	float t = fract(clock*(.69+.77*seed)+seed*44.0);
	float r = length(d);
	float phase = r-.253*t;
	float wave = (1.0-t)*exp(-phase*phase*511.0)*smoothstep(.0,.08,t);
	wave *= (1.0-smoothstep(.22,.28,r))*smoothstep(.18,.67,seed);
	return vec3(d*4.0*sin(phase*78.0),smoothstep(.69,1.0,cos(phase*78.0)))*wave;
}

void fragment(){
	float z = world.y-2.52;
	// The facade is projected into the lower 384 px of the closing shot.
	// The second coordinate explicitly runs from the base to the ridge.
	float foreshorten = 1.0/max(.41,1.0-.110*z);
	vec2 sample_base = vec2(.5+world.x*foreshorten/8.72,.944-.239*z*foreshorten);
	float t = clock;
	float swell = grain(world*vec2(1.14,5.7)+vec2(.063,-.229)*t);
	vec2 w = world*vec2(3.5,32.0)+swell*2.3;
	float chop = grain(w+vec2(-.35,.72)*t);
	float foam = grain(w*vec2(2.7,2.4)+vec2(.65,.91)*t);
	float flutter = .21*(swell-.5)+.52*(chop-.5)+.27*(foam-.5);
	vec3 strength = vec3(0.0);
	if(active_rings){
		for(int i=0;i<10;i++){
			float age = t-rings[i].z;
			if(age>=0.0 && age<2.2) strength += pulse(world+vec2(chop,foam)*.013-rings[i].xy,age,rings[i].w);
		}
	}
	if(rain>.006){
		strength += rain*(shower(mat2(vec2(2.01,.71),vec2(-.71,2.01))*world)+shower(world*3.18+1.81)*.65);
	}
	vec2 offset = vec2((chop-.5)*.005,flutter*.030)*(1.0+rain*3.3);
	strength.xy /= max(1.0,length(strength.xy));
	offset += strength.xy*vec2(.019,.073);
	vec2 uv = sample_base+offset;
	vec2 sky_uv = clamp(vec2(.5+(uv.x-.5)*.91,.09+uv.y*.82),vec2(.002),vec2(.998));
	vec3 dawn = texture(hills,sky_uv).rgb;
	float warm = memory*(1.0-.45*rain);
	vec3 water = mix(vec3(.014,.038,.051),vec3(.047,.079,.079),warm);
	float mist = grain(world*vec2(.55,3.0)+vec2(.06,.015)*t);
	float haze = exp(-max(z,0.0)*1.8)*(.54+.46*mist);
	float beam = exp(-pow(abs(uv.x-.254)*6.0,2.0))*(.52+.85*swell);
	vec3 reflected = dawn*mix(vec3(.22,.38,.51),vec3(1.0,.83,.67),warm);
	water += reflected*.55 + haze*mix(vec3(.027,.05,.062),vec3(.19,.096,.032),warm);
	water += beam*vec3(.146,.084,.031)*(.19+.81*warm);
	float sun = exp(-abs(uv.x-.132)*(27.0+42.0*flutter));
	float glint = smoothstep(.23,.395,flutter)*sun*(.14+warm);
	if(memory>.0001){
		vec2 read_uv = clamp(uv,vec2(.001),vec2(.999));
		vec2 blur = vec2(.00031,.0011)*(1.0+length(strength.xy)*4.2);
		vec4 hall = texture(pavilion,read_uv)*.54;
		hall += .23*(texture(pavilion,read_uv+blur)+texture(pavilion,read_uv-blur));
		float mask = smoothstep(0.0,.035,min(uv.y,1.0-uv.y));
		mask *= smoothstep(0.0,.032,min(uv.x,1.0-uv.x));
		float border = 1.035*memory-(.946-uv.y)-.11*(swell-.5)-.048*(foam-.5);
		float reveal = smoothstep(-.12,.11,border)*smoothstep(.0,.12,memory);
		float coverage = mask*reveal*hall.a;
		vec3 tint = hall.rgb*vec3(.74,.60,.50)+vec3(.005,.014,.016);
		tint += vec3(.044,.023,.009)*(mist+.61*beam);
		water = mix(water,tint,coverage*.973);
		glint += coverage*exp(-abs(border)*53.0)*.84;
	}
	vec3 silver = mix(vec3(.33,.54,.64),vec3(1.0,.71,.32),warm);
	water *= clamp(.99+.43*flutter+.06*(swell-.5),.56,1.36);
	water += silver*(min(.85,strength.z)*(.11+.11*foam)+glint*1.7);
	water += silver*smoothstep(.35,.452,flutter)*.24;
	float shore = smoothstep(.0,.162,z+.035*chop);
	water *= mix(.56,1.0,shore);
	water += vec3(.097,.119,.121)*exp(-z*58.0)*(.4+chop);
	float veil = exp(-z*1.8)*(.26+mist*.74);
	water = mix(water,vec3(.19,.131,.063),.31*veil*warm);
	water *= 1.0-.41*smoothstep(.31,.61,abs(uv.x-.5));
	ALBEDO = water;
}
