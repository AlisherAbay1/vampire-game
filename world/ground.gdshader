shader_type spatial;
// Земля: мокрый асфальт, плитка, брусчатка или трава, по мировым координатам.

const int ASPHALT = 0;
const int TILES = 1;
const int COBBLES = 2;
const int GRASS = 3;

uniform int style = 0;
uniform vec3 color : source_color = vec3(0.08, 0.08, 0.1);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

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

float tile_gap(vec2 p, float gap) {
	vec2 f = abs(fract(p) - 0.5);
	return smoothstep(0.5 - gap, 0.5 - gap * 0.4, max(f.x, f.y));
}

void fragment() {
	vec2 p = world_pos.xz;
	float large = noise(p * 0.13) * 0.65 + noise(p * 0.5) * 0.35;
	float small = noise(p * 7.0) * 0.5 + noise(p * 19.0) * 0.5;
	vec3 albedo = color * (0.7 + large * 0.5) * (0.85 + small * 0.3);
	float rough = 0.85;
	float puddle = smoothstep(0.56, 0.68, large);
	if (style == TILES) {
		vec2 cell = p / 1.2;
		float gap = tile_gap(cell, 0.035);
		albedo *= 0.8 + 0.4 * hash(floor(cell));
		albedo = mix(albedo, color * 0.35, gap);
		puddle *= 0.7;
	} else if (style == COBBLES) {
		vec2 cell = p / vec2(0.55, 0.42);
		cell.x += 0.5 * mod(floor(cell.y), 2.0);
		vec2 f = fract(cell) - 0.5;
		float bump = 1.0 - smoothstep(0.3, 0.5, length(f * vec2(1.0, 1.05)));
		albedo *= (0.65 + 0.6 * hash(floor(cell))) * (0.35 + 0.65 * bump);
		rough = mix(0.95, 0.55, bump);
		puddle *= 0.6;
	} else if (style == GRASS) {
		float blades = noise(p * vec2(26.0, 11.0));
		albedo = color * (0.5 + large * 0.7) * (0.6 + blades * 0.8);
		puddle = 0.0;
		rough = 1.0;
	}
	ALBEDO = mix(albedo, albedo * 0.35, puddle);
	ROUGHNESS = mix(rough, 0.07, puddle);
	SPECULAR = mix(0.4, 0.8, puddle);
}
