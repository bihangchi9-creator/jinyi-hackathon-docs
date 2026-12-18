shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform int kind;
uniform sampler2D fibre : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float noise_at(vec2 st, float f) {
	return 2.0 * texture(fibre, st * (f / 33.0)).r - 1.0;
}

float bell(float x, float scale) {
	return exp(-x*x/(scale*scale));
}

vec3 relief(vec3 pos, vec3 base, float h) {
	vec3 dx = dFdx(pos);
	vec3 dy = dFdy(pos);
	vec3 u = cross(dy,base);
	vec3 v = cross(base,dx);
	float det = dot(dx,u);
	return normalize(base - (dFdx(h)*u + dFdy(h)*v) * sign(det) / max(1e-10,abs(det)));
}

// Attenuate individual threads once their spacing drops below the pixel footprint.
float thread(float phase) {
	float fade = 1.0-smoothstep(1.3,4.5,fwidth(phase));
	return sin(phase)*fade;
}

void fragment() {
	vec2 q = p.xz + p.y*vec2(0.49,0.83);
	float speck = noise_at(q,383.0);
	float wear = noise_at(q,7.0);
	float fleck = noise_at(q.yx,107.0);
	float grain = noise_at(q,37.0);
	vec3 albedo = vec3(0.0);
	float height = 0.0;
	float rough = 0.7;
	SPECULAR = 0.32;
	if (kind < 2) {
		float bend = UV.x + UV.y*UV.y*0.077 + 0.024*grain;
		float knuckle = bell(bend-1.09,0.035) + bell(bend-2.16,0.044) + bell(bend-2.32,0.04);
		knuckle += 0.62*(bell(bend-0.99,0.026)+bell(bend-2.04,0.038)+bell(bend-3.91,0.053));
		float fold = COLOR.b*knuckle*bell(UV.y,0.85);
		float cuff = 1.0 - smoothstep(0.632,0.719,abs(p.x)+p.z*0.32);
		float ao = COLOR.g * (0.64+0.36*cuff);
		if (kind == 0) {
			vec2 nail_uv = abs(vec2((UV.x - 0.487)*2.75, UV.y*1.58));
			float edge = length(pow(nail_uv,vec2(1.51)));
			float nail = (1.0-smoothstep(0.89,1.04,edge))*COLOR.b;
			float cuticle = bell(edge-1.066,0.087)*COLOR.b;
			float blush = clamp(COLOR.r + wear*0.23 + grain*0.11,0.0,1.0);
			albedo = mix(vec3(0.428,0.201,0.102), vec3(0.435,0.134,0.070),blush);
			float back = smoothstep(0.521,0.602,-p.x)*smoothstep(0.137,0.162,p.y);
			float vein = bell(p.z-0.037 + 0.25*(p.x+0.612) + 0.012*wear + 0.002*grain,0.006);
			vein += bell(p.z-0.006 + 0.50*(p.x+0.612) + 0.009*wear + 0.002*grain,0.005);
			albedo *= mix(vec3(1.0),vec3(0.843,0.957,0.951),back*vein);
			albedo *= (1.0+0.095*grain+0.059*fleck+0.056*speck - 0.19*fold - 0.16*cuticle);
			float moon = smoothstep(0.705,0.864,bend) + 1.0-smoothstep(0.18,0.25,bend);
			vec3 horn = mix(vec3(0.56,0.298,0.214),vec3(0.657,0.458,0.332),moon);
			albedo = mix(albedo,horn*(1.0+0.07*fleck),nail)*ao;
			height = (speck*0.00012+fleck*0.00013+grain*0.00014)*(1.0-nail);
			height += 0.0007*back*vein + 0.00062*nail - 0.00042*cuticle - 0.00057*fold;
			rough = 0.61-0.19*nail+0.052*grain;
		} else {
			float knit = thread(1660.0*q.y+sin(1700.0*q.x)*0.8) + 0.48*thread(2330.0*q.x);
			float seam = COLOR.a;
			float dirt = smoothstep(-0.2,0.44,wear*0.8+grain*0.48-0.32*p.y);
			albedo = mix(vec3(0.752,0.730,0.693),vec3(0.553,0.510,0.428),dirt);
			albedo *= ao*(1.0 + 0.085*knit + 0.145*speck + 0.097*fleck + 0.09*seam - 0.097*fold);
			height = 0.00022*knit+0.00021*speck+0.00028*fleck+0.00117*seam-0.00065*fold;
			rough = 0.88;
		}
	} else if (kind <= 3) {
		bool old = kind == 2;
		float t = UV.x;
		float a = UV.y;
		float cuff = 1.0-smoothstep(0.092,0.105,t);
		float warp = thread((old ? 1680.0 : 2470.0)*t+0.87*grain+2.1*wear);
		float weft = thread((old ? 146.0 : 218.0)*a+0.4*grain+2.3*wear);
		float seam = bell(t-0.011,0.0017)+bell(t-0.081,0.0018);
		float stitch = seam*smoothstep(-0.5,0.1,cos(67.0*a));
		float faded = clamp(0.44+0.68*wear+0.42*grain+0.14*cuff,0.0,1.0);
		if (old) {
			albedo = mix(vec3(0.043,0.086,0.092),vec3(0.144,0.217,0.208),faded);
			albedo *= 1.0 + 0.121*(warp+weft) + 0.35*speck + 0.17*fleck;
		} else {
			albedo = mix(vec3(0.009,0.021,0.043),vec3(0.031,0.066,0.124),faded);
			albedo *= 1.0 + 0.078*(warp+weft) + 0.155*speck + 0.14*fleck;
		}
		albedo *= (0.16+0.84*COLOR.r) * (1.0 - 0.37*seam + 1.1*stitch);
		height = (old ? 0.00035 : 0.00021) * (warp + weft + speck + fleck);
		height += 0.00083*stitch-0.00048*seam;
		rough = old ? 0.92 : 0.76;
	} else {
		albedo = vec3(0.9,0.838,0.694)*(1.0+0.26*speck);
		height = speck*0.00026;
		rough = 0.84;
	}
	ALBEDO = max(vec3(0.0),albedo);
	ROUGHNESS = rough;
	NORMAL = relief(VERTEX,NORMAL,height);
}
