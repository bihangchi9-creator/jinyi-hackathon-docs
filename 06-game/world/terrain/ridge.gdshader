shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://world/materials/surface.gdshaderinc"
varying vec3 wn;
uniform sampler2D strata : source_color, filter_linear_mipmap, repeat_enable;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	wn = NORMAL;
}
void fragment() {
	vec3 slope = normalize(wn);
	vec2 uv = vec2(wp.x+wp.z*.53,wp.z+wp.y*.92+wp.x*.17);
	float lichen = texture(weather, uv*.026).r;
	float rim = texture(weather, uv*.006).r;
	// Tri-planar rock veins and dark timber in the sheltered folds.
	vec3 w = pow(abs(slope), vec3(3.));
	w /= max(.0001, w.x+w.y+w.z);
	vec3 rock = wp * vec3(.022,.032,.022)/(1.+COLOR.r*1.48);
	rock.y += (wp.x*.14+wp.z*.23)*.019 + .11*rim;
	vec3 face = texture(strata, rock.zy).rgb*w.x + texture(strata, rock.xz).rgb*w.y + texture(strata, rock.xy).rgb*w.z;
	float grain = texture(weather,uv*.127).r;
	float glen = 1.-abs(slope.y)+COLOR.g*.43 + .49*lichen + grain*.22 + rim*.22;
	float exposure = smoothstep(.86,1.17,glen);
	vec3 grey = vec3(.258,.228,.211)*(.18+1.98*lum(face));
	vec3 wood = mix(vec3(.021,.033,.041),vec3(.078,.063,.043),lichen*lichen);
	vec3 shale = mix(wood,grey,exposure);
	shale *= (.22+.89*rim+.42*grain)*shade(wp.xz,TIME);
	ALBEDO = mix(shale,shale.bgr,0.21+COLOR.r*.46);
	ROUGHNESS = .96;
}
