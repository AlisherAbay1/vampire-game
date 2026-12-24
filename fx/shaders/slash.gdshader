// След удара: яркая кромка идёт за остриём и тает. UV.x вдоль взмаха, UV.y поперёк.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform vec3 tint : source_color = vec3(1.0, 0.2, 0.2);
uniform float head = 0.0;
uniform float fade = 1.0;
// Сколько отдельных полос: у когтей четыре, у клинка одна.
uniform float lines = 1.0;
uniform float energy = 3.0;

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
	float behind = head - UV.x;
	float tail = smoothstep(0.0, 0.03, behind) * exp(-behind * 2.6);
	float ends = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.86, UV.x);
	float across;
	float core;
	if (lines > 1.5) {
		float cell = abs(fract(UV.y * lines) - 0.5) * 2.0;
		across = smoothstep(0.55, 0.0, cell);
		core = smoothstep(0.22, 0.0, cell);
	} else {
		// Полумесяц: острая внешняя кромка и рваный шлейф внутрь.
		float streak = noise(vec2(UV.x * 3.0 - head * 2.0, UV.y * 26.0));
		across = pow(UV.y, 1.6) * smoothstep(1.0, 0.96, UV.y) * (0.35 + streak * 0.8);
		core = smoothstep(0.84, 0.95, UV.y) * smoothstep(1.0, 0.97, UV.y);
	}
	float hot = exp(-behind * 9.0);
	ALBEDO = mix(tint, vec3(1.0), clamp(core * 0.7 + hot * 0.35, 0.0, 1.0)) * energy;
	ALPHA = clamp((across + core) * tail * ends, 0.0, 1.0) * fade;
}
