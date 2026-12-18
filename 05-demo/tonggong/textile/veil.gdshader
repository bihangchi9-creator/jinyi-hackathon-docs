shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float gleam;
uniform float slide;
uniform sampler2D robe : source_color, filter_linear_mipmap, repeat_disable;

void fragment() {
	vec2 p = UV - .5;
	float ray = p.x + .5 + .12 * p.y - gleam;
	float light = exp(-46.0 * ray * ray);
	float edge = smoothstep(.44, .5, max(abs(p.x), abs(p.y)));
	vec2 silk = vec2(p.x * 2.68, p.y * 2.68 - .09) / vec2(2.56, 1.97) + .5;
	float shade = textureLod(robe, silk - vec2(.006, .01), 4.2).a;
	vec2 fibre = UV * vec2(1002.0, 1264.0);
	float thread = (sin(fibre.x) + sin(fibre.y)) / (1.0 + length(fwidth(fibre)) * .5);
	vec3 dye = mix(vec3(.008, .033, .037), vec3(.095, .162, .130), light * .53);
	ALBEDO = max(vec3(0.), dye * (1.0 - shade) + thread * .010);
	float beyond = smoothstep(2.35, 2.61, .25 + 1.5 * slide + p.x * 2.68);
	ALPHA = mix(.68 + .09 * edge + .18 * shade + .031 * thread, 1., beyond);
}
