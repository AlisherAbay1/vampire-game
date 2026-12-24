// След на земле: трещины с жаром внутри или наледь. Растёт от середины вместе со spread.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise2.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.5, 0.1);
uniform float energy = 2.0;
uniform float fade = 1.0;
uniform float spread = 1.0;
uniform float radius = 7.0;
// 0 трещины, 1 наледь.
uniform float frost = 0.0;

// Расстояние до границы ближайших ячеек: из границ складываются трещины.
float cracks(vec2 p) {
	vec2 cell = floor(p);
	vec2 inside = fract(p);
	float first = 8.0;
	float second = 8.0;
	for (float y = -1.0; y <= 1.0; y++) {
		for (float x = -1.0; x <= 1.0; x++) {
			vec2 near = vec2(x, y);
			vec2 id = cell + near;
			vec2 point = near + vec2(hash(id), hash(id + 17.3)) - inside;
			float away = dot(point, point);
			if (away < first) {
				second = first;
				first = away;
			} else if (away < second) {
				second = away;
			}
		}
	}
	return sqrt(second) - sqrt(first);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	vec2 spot = p * radius;
	float ragged = away + (noise(spot * 0.9) - 0.5) * 0.35;
	float grown = smoothstep(spread, spread - 0.12, ragged);
	float web = cracks(spot * 0.55 + noise(spot) * 0.35);
	float gap = smoothstep(0.1 * (1.15 - away), 0.02, web);
	float glow = smoothstep(0.35, 0.0, web) * (1.0 - away);
	vec3 burnt = mix(tint * energy * 0.5 * glow, tint * energy, gap * (1.0 - away * 0.7));
	burnt = mix(burnt, vec3(0.01), gap * smoothstep(0.3, 0.9, away));
	float cover = clamp(gap + glow * 0.5, 0.0, 1.0);
	float needle = pow(1.0 - abs(noise(spot * 2.3) * 2.0 - 1.0), 6.0);
	vec3 rime = mix(tint * 0.35, vec3(0.85, 0.95, 1.0), noise(spot * 1.3) * 0.5 + needle * 0.5);
	rime += tint * smoothstep(0.08, 0.0, web) * 0.7;
	ALBEDO = mix(burnt, rime, frost);
	ALPHA = mix(cover, 0.8, frost) * grown * fade * smoothstep(1.0, 0.85, away);
}
