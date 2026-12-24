// Сжатый вихрь: светлые нити обвивают шар и бегут быстрее у середины.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.2, 0.55, 1.0);
uniform vec3 accent : source_color = vec3(1.0);
uniform float energy = 2.0;
uniform float fade = 1.0;
uniform float speed = 9.0;
// Сколько света в середине: у сферы много, у купола вокруг героя почти нет.
uniform float core = 1.0;
// Верх купола прозрачен, чтобы вампир видел, что вокруг.
uniform float open_top = 0.0;

varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	float turn = TIME * speed + local.y * 5.0;
	mat2 twist = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 around = twist * local.xz;
	float threads = noise(vec3(around * 1.6, local.y * 9.0));
	float fine = noise(vec3(around * 3.0, local.y * 22.0) + 7.0);
	float line = pow(1.0 - abs(threads * 2.0 - 1.0), 5.0) + pow(1.0 - abs(fine * 2.0 - 1.0), 7.0) * 0.6;
	float facing = abs(dot(NORMAL, VIEW));
	float rim = pow(1.0 - facing, 2.5);
	float middle = pow(facing, 4.0) * core;
	float power = clamp(line * 0.8 + rim + middle, 0.0, 1.0);
	ALBEDO = mix(tint, accent, clamp(line * 0.7 + middle, 0.0, 1.0)) * energy;
	float top = mix(1.0, smoothstep(0.75, 0.1, local.y), open_top);
	ALPHA = clamp(power * mix(0.75, 1.0, core) + 0.3 * core, 0.0, 1.0) * top * fade * near_fade(VERTEX);
}
