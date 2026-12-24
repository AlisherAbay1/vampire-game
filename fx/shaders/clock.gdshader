// Циферблат: риски, римские цифры, шестерни. Стрелки замедляются и встают.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.3);
uniform vec3 accent : source_color = vec3(1.0);
uniform float energy = 1.6;
uniform float fade = 1.0;
// Сколько оборотов уже прошла минутная стрелка.
uniform float hands = 0.0;

float stroke(vec2 p, vec2 a, vec2 b, float width) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float away = length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
	return smoothstep(width, width * 0.5, away);
}

vec2 turned(vec2 p, float angle) {
	return vec2(p.x * cos(angle) - p.y * sin(angle), p.x * sin(angle) + p.y * cos(angle));
}

float ring(float away, float radius, float width) {
	return smoothstep(width, width * 0.4, abs(away - radius));
}

// Римская цифра из палочек: сколько I, есть ли V или X.
float numeral(vec2 p, float number) {
	float ink = 0.0;
	float ones = mod(number, 5.0);
	float sign_kind = number >= 9.0 ? 2.0 : (number >= 4.0 ? 1.0 : 0.0);
	if (ones == 4.0) {
		ones = 1.0;
	}
	if (number >= 10.0) {
		ones = number - 10.0;
	}
	for (float i = 0.0; i < 3.0; i++) {
		if (i < ones) {
			float x = (i - (ones - 1.0) * 0.5) * 0.034 - (sign_kind > 0.0 ? 0.03 : 0.0);
			ink = max(ink, stroke(p, vec2(x, -0.05), vec2(x, 0.05), 0.009));
		}
	}
	if (sign_kind == 1.0) {
		ink = max(ink, stroke(p, vec2(0.01, 0.05), vec2(0.035, -0.05), 0.009));
		ink = max(ink, stroke(p, vec2(0.06, 0.05), vec2(0.035, -0.05), 0.009));
	} else if (sign_kind == 2.0) {
		ink = max(ink, stroke(p, vec2(0.01, 0.05), vec2(0.06, -0.05), 0.009));
		ink = max(ink, stroke(p, vec2(0.06, 0.05), vec2(0.01, -0.05), 0.009));
	}
	return ink;
}

float gear(vec2 p, float radius, float teeth, float spin) {
	float away = length(p);
	float tooth = smoothstep(-0.3, 0.3, sin(atan(p.y, p.x) * teeth + spin));
	return ring(away, radius + tooth * radius * 0.13, 0.012) + ring(away, radius * 0.45, 0.01);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	float away = length(p);
	float angle = atan(p.x, p.y);
	float ink = ring(away, 0.97, 0.02) + ring(away, 0.7, 0.012);
	float minute = abs(fract(angle / TAU * 60.0 + 0.5) - 0.5) / 60.0 * TAU * away;
	ink += smoothstep(0.009, 0.004, minute) * step(0.88, away) * step(away, 0.96);
	float hour = floor(angle / TAU * 12.0 + 0.5);
	float number = mod(hour + 11.0, 12.0) + 1.0;
	ink += numeral(turned(p, hour / 12.0 * TAU) - vec2(0.0, 0.79), number);
	ink += gear(p - vec2(0.24, 0.2), 0.2, 12.0, hands * 12.0) * 0.45;
	ink += gear(p - vec2(-0.22, -0.18), 0.26, 16.0, -hands * 9.0) * 0.45;
	float big = -hands * TAU;
	ink += stroke(turned(p, -big), vec2(0.0, -0.1), vec2(0.0, 0.66), 0.022) * 1.4;
	ink += stroke(turned(p, -big / 12.0 - 1.0), vec2(0.0, -0.08), vec2(0.0, 0.42), 0.034) * 1.4;
	ink += smoothstep(0.06, 0.05, away);
	float haze = smoothstep(1.0, 0.3, away) * 0.1;
	ALBEDO = mix(tint, accent, clamp(ink * 0.4, 0.0, 1.0)) * energy;
	ALPHA = clamp(ink + haze, 0.0, 1.0) * step(away, 1.0) * fade;
}
