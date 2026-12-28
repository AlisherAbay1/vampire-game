shader_type spatial;
render_mode unshaded, cull_disabled;

// Раскалённый клинок в руке: тёмная сердцевина, жилы, бегущие к острию, и яркая кромка.
// Клинок твёрдый, поэтому рисунок держится на координатах модели: x поперёк, y вдоль.

#include "res://shaders/noise3.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0, 0.4, 0.05, 1.0);
// У выкованного оружия светится сама тонкая кромка, и она раскалена целиком.
uniform float heat = 0.0;

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec3 p = place;
	float flow = noise(vec3(p.x * 45.0, p.y * 11.0 - TIME * 3.0, p.z * 45.0));
	float vein = pow(1.0 - abs(flow * 2.0 - 1.0), 5.0);
	float edge = smoothstep(0.012, 0.045, abs(p.x) + (flow - 0.5) * 0.02);
	edge = max(edge * (1.0 - heat), heat * (0.35 + 0.5 * flow));
	vec3 hot = mix(tint.rgb, vec3(1.0), 0.5);
	vec3 body = tint.rgb * (0.12 + 0.3 * flow);
	ALBEDO = body + tint.rgb * vein * 0.9 + hot * edge * 0.95;
}
