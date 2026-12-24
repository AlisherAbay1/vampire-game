// Лужица с рваными краями и брызгами. Высыхая, темнеет и пропадает.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 tint : source_color = vec3(0.6, 0.0, 0.03);
uniform float seed = 0.0;
uniform float spread = 0.0;
uniform float dry = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 57.0);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float shape = noise(p * 2.6 + seed) * 0.75 + noise(p * 8.0 + seed) * 0.35;
	float pool = smoothstep(0.04, 0.12, shape * spread - away * 0.75 + 0.12);
	float drops = smoothstep(0.78, 0.84, noise(p * 11.0 + seed * 2.0)) * step(away, 0.95 * spread);
	ALBEDO = tint * mix(0.55, 0.14, dry);
	ROUGHNESS = mix(0.08, 0.7, dry);
	SPECULAR = 0.7;
	ALPHA = max(pool, drops) * smoothstep(1.0, 0.85, away) * (1.0 - smoothstep(0.75, 1.0, dry)) * 0.94;
}
