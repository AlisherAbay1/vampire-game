shader_type spatial;
// Земля по мировым координатам: от асфальта до лавы. Стили те же, что в CityKit.Ground.

const int ASPHALT = 0;
const int TILES = 1;
const int COBBLES = 2;
const int GRASS = 3;
const int SNOW = 4;
const int ICE = 5;
const int BASALT = 6;
const int LAVA = 7;
const int WATER = 8;
const int SAND = 9;
const int DIRT = 10;
const int MOSS = 11;
const int PLANKS = 12;

uniform int style = 0;
uniform vec3 color : source_color = vec3(0.08, 0.08, 0.1);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

#include "res://shaders/noise2.gdshaderinc"

float tile_gap(vec2 p, float gap) {
	vec2 f = abs(fract(p) - 0.5);
	return smoothstep(0.5 - gap, 0.5 - gap * 0.4, max(f.x, f.y));
}

// Расстояние до границы ячеек: из него выходят трещины.
float cracks(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float first = 8.0;
	float second = 8.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 at = vec2(float(x), float(y));
			vec2 shift = vec2(hash(cell + at), hash(cell + at + 17.3));
			float d = length(at + shift - f);
			if (d < first) {
				second = first;
				first = d;
			} else {
				second = min(second, d);
			}
		}
	}
	return second - first;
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
	} else if (style == SNOW) {
		float sparkle = step(0.985, hash(floor(p * 38.0)));
		float drift = noise(p * vec2(0.9, 2.2));
		albedo = color * (0.72 + large * 0.22 + drift * 0.12);
		albedo += sparkle * 0.35;
		puddle = 0.0;
		rough = 0.95;
	} else if (style == ICE) {
		float line = 1.0 - smoothstep(0.0, 0.05, cracks(p * 0.45));
		albedo = mix(color * (0.6 + large * 0.6), vec3(0.75, 0.88, 0.95), line * 0.6);
		puddle = 0.0;
		rough = 0.08;
	} else if (style == BASALT) {
		float gap = cracks(p * 0.55 + noise(p * 0.8) * 0.5);
		float open = smoothstep(0.35, 0.65, noise(p * 0.09 + 4.0));
		float hot = (1.0 - smoothstep(0.0, 0.09, gap)) * open;
		albedo *= 0.75 + 0.5 * smoothstep(0.0, 0.3, gap);
		float pulse = 0.75 + 0.25 * sin(TIME * 1.4 + p.x * 0.3 + p.y * 0.2);
		EMISSION = mix(vec3(0.8, 0.06, 0.0), vec3(1.0, 0.5, 0.1), hot) * hot * 2.6 * pulse;
		puddle = 0.0;
	} else if (style == LAVA) {
		vec2 flow = p * 0.35 + vec2(noise(p * 0.6 + TIME * 0.12), noise(p * 0.6 - TIME * 0.1));
		float heat = noise(flow * 2.0 + TIME * 0.06) * 0.6 + noise(flow * 5.0) * 0.4;
		float crust = smoothstep(0.3, 0.62, heat);
		albedo = vec3(0.05, 0.02, 0.02);
		EMISSION = mix(color * 0.25, mix(color, vec3(1.0, 0.75, 0.25), crust), crust) * 2.8;
		puddle = 0.0;
	} else if (style == WATER) {
		// Рябь наклоняет поверхность, на гребнях остаётся пена.
		vec2 drift = vec2(TIME * 0.35, TIME * 0.22);
		float here = noise(p * 0.9 + drift) + noise(p * 2.3 - drift * 1.6) * 0.45;
		float east = noise((p + vec2(0.12, 0.0)) * 0.9 + drift) + noise((p + vec2(0.12, 0.0)) * 2.3 - drift * 1.6) * 0.45;
		float north = noise((p + vec2(0.0, 0.12)) * 0.9 + drift) + noise((p + vec2(0.0, 0.12)) * 2.3 - drift * 1.6) * 0.45;
		vec3 slope = normalize(vec3((here - east) * 2.2, 1.0, (here - north) * 2.2));
		NORMAL = normalize((VIEW_MATRIX * vec4(slope, 0.0)).xyz);
		float foam = smoothstep(1.02, 1.2, here);
		albedo = mix(color * (0.35 + here * 0.5), vec3(0.7, 0.82, 0.85), foam * 0.35);
		EMISSION = color * smoothstep(0.75, 1.2, here) * 0.18;
		puddle = 0.0;
		rough = mix(0.06, 0.5, foam);
	} else if (style == SAND) {
		// Ветер гонит по песку мелкие волны.
		float bend = noise(p * 0.16) * 9.0 + noise(p * 0.7) * 1.6;
		float ripple = sin(p.x * 2.6 + p.y * 5.2 + bend) * 0.5 + 0.5;
		albedo = color * (0.62 + large * 0.42 + ripple * 0.17) * (0.92 + small * 0.16);
		albedo += step(0.992, hash(floor(p * 42.0))) * 0.16;
		puddle = 0.0;
		rough = 1.0;
	} else if (style == DIRT) {
		float rut = noise(p * vec2(1.6, 1.4) + 9.0);
		float straw = smoothstep(0.74, 0.8, noise(p * vec2(17.0, 3.4))) * step(0.45, large);
		albedo = color * (0.5 + large * 0.6) * (0.65 + rut * 0.6) * (0.85 + small * 0.3);
		albedo = mix(albedo, vec3(0.42, 0.33, 0.14), straw * 0.55);
		puddle *= 0.55;
		rough = 1.0;
	} else if (style == MOSS) {
		float tuft = noise(p * 3.1) * 0.6 + noise(p * 11.0) * 0.4;
		float spores = smoothstep(0.8, 0.9, noise(p * 1.7 + 30.0)) * step(0.82, hash(floor(p * 9.0)));
		albedo = color * (0.4 + large * 0.75) * (0.55 + tuft * 0.85);
		EMISSION = vec3(0.2, 0.95, 0.75) * spores * (0.55 + 0.45 * sin(TIME * 1.1 + p.x + p.y));
		puddle *= 0.35;
		rough = 1.0;
	} else if (style == PLANKS) {
		vec2 cell = p / vec2(0.34, 4.2);
		cell.y += hash(vec2(floor(cell.x), 3.0));
		vec2 f = fract(cell);
		float seam = max(step(0.93, f.x), step(0.985, f.y));
		float grain = noise(p * vec2(34.0, 1.8));
		albedo = color * (0.65 + 0.55 * hash(floor(cell))) * (0.72 + grain * 0.5);
		albedo = mix(albedo, color * 0.15, seam);
		puddle *= 0.45;
		rough = 0.8;
	}
	ALBEDO = mix(albedo, albedo * 0.35, puddle);
	ROUGHNESS = mix(rough, 0.07, puddle);
	SPECULAR = mix(0.4, 0.8, puddle);
}
