// Клубящийся огонь на шаре: внутри раскалён, по краю рвётся языками.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "ramp.gdshaderinc"
#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.35, 0.05);
uniform vec3 accent : source_color = vec3(1.0, 0.85, 0.3);
uniform float energy = 2.0;
uniform float fade = 1.0;
uniform float white = 0.4;
// 1 раскалённый шар, 0 остывший камень с трещинами.
uniform float heat = 1.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
	float push = noise(normalize(VERTEX) * 3.0 + vec3(0.0, 0.0, TIME * 3.0)) - 0.4;
	VERTEX += NORMAL * push * 0.16 * heat;
}

void fragment() {
	vec3 p = normalize(local) * 3.2;
	float flow = noise(p + vec3(TIME * 0.9, -TIME * 1.6, TIME * 0.6)) * 0.6;
	flow += noise(p * 2.7 + vec3(-TIME * 1.4, TIME * 0.8, -TIME * 2.0)) * 0.4;
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float hot = facing * 0.55 + (flow - 0.5) * 1.5 + 0.2;
	float crack = smoothstep(0.1, 0.0, abs(flow - 0.5));
	vec3 stone = mix(vec3(0.035, 0.025, 0.025), vec3(0.12, 0.09, 0.08), flow) * (0.4 + facing);
	vec3 rock = stone + heat_ramp(crack, tint, accent, white) * energy * crack;
	ALBEDO = mix(rock, heat_ramp(hot, tint, accent, white) * energy, heat);
	float torn = smoothstep(0.05, 0.3, facing + (flow - 0.5) * 0.7);
	ALPHA = mix(1.0, torn, heat) * fade * near_fade(VERTEX);
}
