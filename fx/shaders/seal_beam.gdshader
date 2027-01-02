// Столб света над печатью: виден поверх крыш через всю карту, поэтому туман его не гасит.
shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, shadows_disabled, fog_disabled;

#include "near_fade.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.75, 0.3);
uniform float energy = 1.0;

#include "res://shaders/hash2.gdshaderinc"

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float right = mod(i.x + 1.0, 8.0);
	return mix(mix(hash(vec2(mod(i.x, 8.0), i.y)), hash(vec2(right, i.y)), f.x),
		mix(hash(vec2(mod(i.x, 8.0), i.y + 1.0)), hash(vec2(right, i.y + 1.0)), f.x), f.y);
}

void fragment() {
	float up = 1.0 - UV.y;
	float threads = noise(vec2(UV.x * 8.0, up * 9.0 - TIME * 1.4));
	float facing = abs(dot(NORMAL, VIEW));
	float core = pow(facing, 2.5);
	ALBEDO = mix(tint, vec3(1.0), core * 0.35) * energy;
	ALPHA = core * (0.3 + threads * 0.45) * pow(1.0 - up, 1.3) * near_fade(VERTEX);
}
