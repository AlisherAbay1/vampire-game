// Текучая вода: струи бегут вдоль UV.x, по гребню (UV.y у единицы) идёт пена.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_opaque, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "res://shaders/noise2.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.1, 0.45, 1.0);
uniform vec3 foam : source_color = vec3(1.0);
uniform vec2 grain = vec2(14.0, 5.0);
uniform float speed = 2.0;
uniform float fade = 1.0;
// Пена по гребню нужна волне, а у тела дракона её нет.
uniform float crest = 1.0;
// 1 вода, 0 густая кровь: она темнее и почти без пены.
uniform float clear = 1.0;
// 1 сводит концы незамкнутой волны на нет.
uniform float taper = 0.0;

void fragment() {
	vec2 flow = vec2(UV.x * grain.x - TIME * speed * 3.0, UV.y * grain.y);
	float wide = noise(flow + noise(flow * 0.6 + TIME) * 1.5);
	float fine = noise(flow * vec2(1.7, 3.6) - vec2(TIME * speed * 2.0, 0.0));
	float streak = wide * 0.6 + fine * 0.4;
	float facing = abs(dot(NORMAL, VIEW));
	float rim = pow(1.0 - facing, 2.0);
	float top = smoothstep(0.7, 0.98, UV.y + (fine - 0.5) * 0.35) * crest;
	float lace = smoothstep(0.62, 0.74, streak) * mix(0.25, 0.85, clear);
	float white = clamp(top + lace * 0.7 + rim * 0.35 * clear, 0.0, 1.0);
	vec3 body = mix(tint * 0.16, tint * 1.15, streak * streak * 1.5);
	ALBEDO = mix(body, foam * 1.25, white * mix(0.45, 1.0, clear));
	float torn = smoothstep(1.02, 0.86, UV.y + (wide - 0.5) * 0.3 * crest);
	float root = mix(1.0, smoothstep(0.0, 0.22, UV.y), crest);
	float ends = mix(1.0, smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x), taper);
	ALPHA = clamp(mix(0.72, smoothstep(0.3, 0.55, streak), crest * 0.8) + white * 0.4, 0.0, 1.0) * mix(1.0, torn, crest) * root * ends * fade * near_fade(VERTEX);
}
