#include "res://world/sky/memory.gdshaderinc"
// Broad gusts follow the same valley axis on bark and foliage.
// At the base, both displacement and its derivative are zero.
vec3 branch_wind(vec3 world, float height, float flexibility, float phase_time) {
	phase_time = field_time(phase_time);
	vec2 flow = vec2(1.0, -0.35);
	float q = dot(world.xz, flow);
	float swell = sin(phase_time * 1.28 - q * .38 + world.y * .07);
	float flutter = sin(phase_time * 3.8 - q * 1.7 + world.z * 1.2 + world.y * .9);
	float strength = smoothstep(1.8, 15.0, height);
	float sway = (.060 * swell + .017 * flutter) * strength;
	sway += (.028 * swell + .026 * flutter) * flexibility;
	return vec3(flow.x * sway, .016 * flutter * flexibility, flow.y * sway);
}
