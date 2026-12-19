shader_type spatial;
render_mode cull_disabled, depth_draw_never, diffuse_lambert_wrap;
uniform sampler2D weather: repeat_enable,filter_linear_mipmap;
varying vec3 wp;
void vertex(){
	wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float t=UV.y-.71*TIME;
	VERTEX.x += .042*sin(14.*t+wp.x*4.)*UV.y;
	VERTEX.z += .056*cos(19.*t+wp.x*13.);
}
void fragment(){
	float t=UV.y-.82*TIME;
	float edge = min(UV.x,1.-UV.x);
	float u=wp.x+.02*cos(6.*t)+.032*sin(14.*t+37.*UV.x);
	float spray = texture(weather,vec2(4.5*u,t*4.9)).r;
	float thread = texture(weather,vec2(.59*u,UV.y*.17+TIME*.036)).r;
	float vein = texture(weather,vec2(u*.42,t*.18)).r;
	float churn = texture(weather,vec2(u*.99,t*.51)).r;
	float folds = texture(weather,vec2(u*.27,UV.y*.019)).r;
	float fibre = texture(weather,vec2(u*2.9,t*.86)).r;
	float body = smoothstep(.18,.83,vein*.68+churn*.29+.19*fibre);
	float density = smoothstep(.23,.71,folds*.38+.39*body+.28*thread+.25*spray);
	float mask = smoothstep(.00,.13,edge+(fibre-.54)*.08);
	mask *= smoothstep(.18,.40,thread*.60+.27*folds+.18*spray+.07*body);
	float churn_zone = 1.-smoothstep(.0,.38,UV.y);
	float foam= smoothstep(.64,.98,UV.y)+churn_zone*.52;
	vec3 c = mix(vec3(.081,.19,.194),vec3(.64,.81,.82),clamp(.61*body+.28*fibre+.46*foam,0.,1.));
	c *= .49+.29*spray+.17*fibre+.14*sin(u*180.+vein*17.);
	ALBEDO = c;
	EMISSION = c*(.11+.08*churn);
	SPECULAR = .31;
	ROUGHNESS = .24+.49*foam;
	NORMAL = normalize(NORMAL+vec3((vein-.5)*.55,.0,(fibre-.5)*.19));
	ALPHA = clamp(mask*(.08+.72*density+.14*foam)*COLOR.g,0.,.89);
}
