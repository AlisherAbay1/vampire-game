// Падающая луна: кратеры, моря и зарево по краю.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.12, 0.15);
uniform float energy = 1.2;

varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

float crater(vec3 p, float scale) {
	vec3 cell = floor(p * scale);
	float mark = 0.0;
	for (float i = 0.0; i < 8.0; i++) {
		vec3 id = cell + vec3(mod(i, 2.0), mod(floor(i / 2.0), 2.0), floor(i / 4.0));
		float size = 0.18 + hash(id + 3.0) * 0.3;
		float away = length(p * scale - id - vec3(hash(id), hash(id + 5.0), hash(id + 9.0)) * 0.5) / size;
		mark += smoothstep(0.25, 0.0, abs(away - 1.0)) * 0.7 - smoothstep(1.0, 0.6, away) * 0.35;
	}
	return mark;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float sea = noise(local * 2.6) * 0.6 + noise(local * 6.0) * 0.4;
	float relief = crater(local, 2.4) + crater(local + 4.0, 5.0) * 0.6;
	float shade = clamp(0.55 + (sea - 0.5) * 0.9 + relief * 0.4, 0.05, 1.3);
	float rim = pow(1.0 - facing, 3.0);
	ALBEDO = tint * shade * (0.35 + facing * 0.65) * energy + tint * rim * energy * 1.5;
}
