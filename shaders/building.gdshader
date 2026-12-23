shader_type spatial;
// Фасад здания: сетка окон рисуется по мировым координатам, часть окон светится.

uniform vec3 wall_color : source_color = vec3(0.12, 0.11, 0.15);
uniform vec3 light_color : source_color = vec3(1.0, 0.72, 0.38);
uniform float lit_share : hint_range(0.0, 1.0) = 0.28;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	vec3 n = abs(world_normal);
	ALBEDO = wall_color;
	ROUGHNESS = 0.85;
	if (n.y < 0.5) {
		bool faces_x = n.x > n.z;
		float along = faces_x ? world_pos.z : world_pos.x;
		float plane = faces_x ? world_pos.x : world_pos.z;
		vec2 grid = vec2(along / 1.9, (world_pos.y - 0.8) / 2.8);
		vec2 cell = floor(grid);
		vec2 f = fract(grid);
		float window = step(0.22, f.x) * step(f.x, 0.78) * step(0.25, f.y) * step(f.y, 0.8);
		window *= step(0.0, cell.y);
		float rnd = hash(vec3(cell, floor(plane) + (faces_x ? 7.0 : 31.0)));
		float lit = step(1.0 - lit_share, rnd);
		ALBEDO = mix(wall_color, vec3(0.03, 0.035, 0.06), window);
		ROUGHNESS = mix(0.85, 0.2, window);
		EMISSION = light_color * window * lit * (0.35 + 0.8 * fract(rnd * 37.0));
	}
}
