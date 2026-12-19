shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform float clock;
uniform float burn;
uniform float spread;
varying vec2 tile;

void vertex() {
	tile = VERTEX.xz+vec2(0.,.242);
}

void fragment() {
	// Loose embers carried out from the curtain cross the paving. Keep
	// the roots below the silk: its actual depth can fully smother them.
	vec2 p = tile;
	float field = texture(weather,p*.47).r;
	float soot = texture(weather,p*vec2(1.69,2.37)).r;
	float fleck = texture(weather,p*vec2(8.71,11.36)).r;
	float draft = texture(weather,p*.63-vec2(.043*clock,.22*clock)).r;
	float pulse = .81+.15*sin(11.5*clock+7.*p.x)+.14*sin(6.7*clock-23.8*p.y);
	float ridge = .059+.051*sin(9.3*p.x)+.066*(field-.5);
	float face = abs(p.y-ridge);
	float hem = (1.-smoothstep(.58,.99,abs(p.x)))*(1.-smoothstep(.016,.226,face));
	float scatter = mix(.11,.61,spread);
	vec2 a = (p-vec2(-.472,.028+scatter*.64))/vec2(.167,.12+scatter*.63);
	vec2 b = (p-vec2(-.036,.095+scatter*.49))/vec2(.139,.15+scatter*.53);
	float fingers = 1.-smoothstep(.39,1.1,min(length(a),length(b)));
	float bed = max(hem,fingers);
	float fire = smoothstep(.30,.81,.18*field+.49*soot+.33*draft+.18*fleck);
	float cinder = smoothstep(.71,.865,fleck+.27*soot)*smoothstep(.19,.89,bed);
	float heat = max(fire*bed,cinder)*pulse;
	float glow = smoothstep(.0,.27,burn);
	vec3 base = mix(vec3(.031,.009,.004),vec3(1.74,.126,.012),heat);
	base += vec3(2.1,.77,.095)*smoothstep(.63,1.12,heat);
	// With the silk down, the breach shows an ashy bed with a few
	// live cinders. Use the recorded heat, never elapsed wall time.
	float air = smoothstep(.11,.46,burn);
	ALBEDO = base*(.45+.83*glow)*mix(.26+.29*cinder,1.,air);
	ALPHA = smoothstep(.0,.09,burn)*smoothstep(.04,.76,bed*(.54+soot)+cinder*.79)*(.58+.36*glow);
}
