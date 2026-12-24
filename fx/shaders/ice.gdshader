// Лёд: холодная кромка, белёсые прожилки внутри, иней к основанию.
shader_type spatial;
render_mode cull_back;

#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.45, 0.8, 1.0);

varying vec3 local;

void vertex() {
	local = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.0);
	float vein = 1.0 - abs(noise(local * 3.0) * 2.0 - 1.0);
	vein = pow(vein, 9.0);
	float cloud = noise(local * 1.6 + 9.0);
	ALBEDO = mix(tint * 0.35, vec3(0.85, 0.95, 1.0), cloud * 0.5 + vein * 0.5);
	EMISSION = tint * (0.16 + rim * 0.9 + vein * 0.5) + vec3(0.9, 0.97, 1.0) * rim * rim * 0.5;
	ROUGHNESS = 0.08 + cloud * 0.2;
	SPECULAR = 0.8;
}
