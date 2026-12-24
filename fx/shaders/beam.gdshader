// Поверхность луча: по ней вперёд бегут два слоя всполохов.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "near_fade.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 accent : source_color = vec3(1.0);
uniform float energy = 3.0;
uniform float length_scale = 10.0;
uniform float speed = 6.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 57.0);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float right = mod(i.x + 1.0, 12.0);
	return mix(mix(hash(vec2(mod(i.x, 12.0), i.y)), hash(vec2(right, i.y)), f.x),
		mix(hash(vec2(mod(i.x, 12.0), i.y + 1.0)), hash(vec2(right, i.y + 1.0)), f.x), f.y);
}

void fragment() {
	float along = UV.y * length_scale;
	float spiral = noise(vec2(UV.x * 12.0, along * 0.9 + TIME * speed + UV.x * 3.0));
	float fine = noise(vec2(UV.x * 12.0, along * 2.6 + TIME * speed * 2.2));
	float facing = abs(dot(NORMAL, VIEW));
	float power = smoothstep(0.35, 0.8, spiral * 0.65 + fine * 0.45);
	ALBEDO = mix(tint, accent, power) * energy;
	ALPHA = clamp(power * 0.8 + 0.22, 0.0, 1.0) * smoothstep(0.0, 0.7, facing) * near_fade(VERTEX);
}
