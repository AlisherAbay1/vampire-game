// Кольцо ударной волны с рваным, пылающим краем.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "near_fade.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 accent : source_color = vec3(1.0);
uniform float fade = 1.0;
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
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float angle = atan(p.y, p.x);
	float ragged = noise(vec2(cos(angle), sin(angle)) * 5.0 + 20.0 + fade * 2.0);
	float front = 0.9 + ragged * 0.09;
	float body = smoothstep(0.45, front, away) * smoothstep(front + 0.02, front, away);
	float rays = noise(vec2(angle * 14.0, fade * 3.0)) * smoothstep(0.2, 0.9, away);
	float edge = smoothstep(front - 0.12, front - 0.01, away) * smoothstep(front + 0.02, front, away);
	ALBEDO = mix(tint, accent, edge) * energy;
	ALPHA = clamp(body * body * (0.35 + rays * 0.7) + edge, 0.0, 1.0) * fade * near_fade(VERTEX);
}
