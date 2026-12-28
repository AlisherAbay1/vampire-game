// Алое око: веки расходятся, вокруг зрачка вращаются три капли.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise2.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.05, 0.1);
uniform float energy = 2.0;
uniform float fade = 1.0;
uniform float open = 1.0;
uniform float spin = 0.0;
// У чужого ока вместо капель узкий змеиный зрачок.
uniform float drops = 1.0;

// Капля с загнутым хвостом.
float drop(vec2 p) {
	float head = length(p) - 0.075;
	vec2 tail = p - vec2(0.075, 0.03);
	float curl = max(length(tail) - 0.15, -(length(tail - vec2(0.045, 0.05)) - 0.145));
	curl = max(curl, -tail.x - 0.02);
	return smoothstep(0.012, -0.004, min(head, max(curl, -p.y - 0.04)));
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, (1.0 - UV.y * 2.0) * 1.0);
	float lid = open * 0.52 * pow(max(1.0 - p.x * p.x, 0.0), 0.75);
	float inside = smoothstep(0.0, 0.03, lid - abs(p.y));
	float away = length(p);
	float angle = atan(p.y, p.x);
	float fibre = noise(vec2(angle * 14.0, away * 5.0));
	float iris = smoothstep(0.5, 0.47, away);
	vec3 white_part = vec3(0.32, 0.05, 0.06) * (0.6 + 0.6 * noise(p * 7.0));
	float vein = pow(1.0 - abs(noise(p * vec2(6.0, 9.0)) * 2.0 - 1.0), 14.0);
	white_part = mix(white_part, tint, vein * 0.7);
	vec3 red = tint * (0.45 + fibre * 0.7) * energy * smoothstep(0.05, 0.42, away);
	red += tint * energy * smoothstep(0.05, 0.0, abs(away - 0.3)) * 0.6;
	float pupil = mix(length(p * vec2(2.6, 0.42)), away, drops);
	float dark = smoothstep(0.12, 0.1, pupil) + smoothstep(0.03, 0.0, abs(away - 0.485));
	for (float i = 0.0; i < 3.0; i++) {
		float turn = spin + i * TAU / 3.0;
		vec2 q = vec2(p.x * cos(turn) - p.y * sin(turn), p.x * sin(turn) + p.y * cos(turn));
		dark = max(dark, drop(q - vec2(0.0, 0.3)) * drops);
	}
	red = mix(red, vec3(0.005, 0.0, 0.0), clamp(dark, 0.0, 1.0));
	vec3 paint = mix(white_part, red, iris);
	float lash = smoothstep(0.09, 0.0, abs(abs(p.y) - lid)) * step(abs(p.x), 0.98);
	float halo = exp(-max(abs(p.y) - lid, 0.0) * 6.0) * smoothstep(1.0, 0.4, abs(p.x));
	ALBEDO = mix(tint * energy, paint, inside) + tint * lash * energy;
	ALPHA = clamp(inside + lash + halo * 0.5, 0.0, 1.0) * fade * smoothstep(1.0, 0.9, abs(p.y));
}
