// Магический круг: кольца, многоконечная звезда и бегущие по кругу знаки.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 tint : source_color = vec3(1.0, 0.2, 0.3);
uniform vec3 accent : source_color = vec3(1.0);
uniform float fade = 1.0;
uniform float energy = 2.5;
uniform float points = 5.0;
uniform float seed = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 57.0);
}

float line(float distance_to, float width) {
	return smoothstep(width, width * 0.25, abs(distance_to));
}

float segment(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

// Звезда из хорд между точками на окружности.
float star(vec2 p, float radius, float spin) {
	float best = 1.0;
	float hop = floor(points * 0.5);
	for (float i = 0.0; i < points; i++) {
		float a = (i / points) * TAU + spin;
		float b = ((i + hop) / points) * TAU + spin;
		best = min(best, segment(p, vec2(cos(a), sin(a)) * radius, vec2(cos(b), sin(b)) * radius));
	}
	return best;
}

// Кольцо знаков: в каждой ячейке свой узор из чёрточек.
float glyphs(vec2 p, float radius, float width, float count, float spin) {
	float angle = fract((atan(p.y, p.x) + spin) / TAU + 1.0) * count;
	float away = (length(p) - radius) / width;
	if (abs(away) > 0.5) {
		return 0.0;
	}
	vec2 cell = vec2(fract(angle), away + 0.5);
	float id = floor(angle) + seed;
	float ink = 0.0;
	for (float i = 0.0; i < 3.0; i++) {
		vec2 a = vec2(hash(vec2(id, i)), hash(vec2(id, i + 9.0))) * 0.6 + 0.2;
		vec2 b = vec2(hash(vec2(id + 3.0, i)), hash(vec2(id + 5.0, i))) * 0.6 + 0.2;
		ink = max(ink, smoothstep(0.09, 0.04, segment(cell, a, b)));
	}
	return ink;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float rings = line(away - 0.96, 0.018) + line(away - 0.77, 0.012) + line(away - 0.34, 0.012);
	float mark = glyphs(p, 0.865, 0.15, 26.0, TIME * 0.7);
	mark += glyphs(p, 0.43, 0.12, 12.0, -TIME * 1.1);
	float web = smoothstep(0.02, 0.005, star(p, 0.76, -TIME * 0.5));
	float haze = smoothstep(1.0, 0.2, away) * 0.12;
	float outer = smoothstep(0.96, 1.0, away);
	float power = (rings + mark * 0.9 + web + haze) * (1.0 - outer);
	ALBEDO = mix(tint, accent, clamp(mark + web * 0.35, 0.0, 1.0)) * energy;
	ALPHA = clamp(power, 0.0, 1.0) * fade;
}
