shader_type sky;
// Ночное небо: звёзды, рваные облака и огромная луна. Луна может закрыть солнце,
// облака затянуть всё, а над лесом играет сияние.

uniform vec3 top_color : source_color = vec3(0.012, 0.012, 0.05);
uniform vec3 horizon_color : source_color = vec3(0.3, 0.08, 0.17);
uniform vec3 moon_color : source_color = vec3(1.0, 0.34, 0.24);
uniform vec3 moon_direction = vec3(-0.35, 0.42, -0.84);
uniform float moon_size = 0.13;
// 1 значит затмение: чёрный диск в огненном венце.
uniform float eclipse : hint_range(0.0, 1.0) = 0.0;
uniform float cloudiness : hint_range(0.0, 1.0) = 0.0;
uniform float aurora : hint_range(0.0, 2.0) = 0.0;
uniform vec3 aurora_color : source_color = vec3(0.15, 1.0, 0.6);

#include "res://shaders/noise3.gdshaderinc"

float layers(vec3 p) {
	return noise(p) * 0.5 + noise(p * 2.1) * 0.27 + noise(p * 4.3) * 0.15 + noise(p * 8.7) * 0.08;
}

void sky() {
	vec3 dir = EYEDIR;
	float up = clamp(dir.y, 0.0, 1.0);
	vec3 sky_color = mix(horizon_color, top_color, pow(up, 0.42));

	vec3 cell = floor(dir * 160.0);
	float star = step(0.9965, hash(cell)) * smoothstep(0.08, 0.35, up);
	sky_color += vec3(0.8, 0.85, 1.0) * star * hash(cell + 5.0);

	vec3 moon = normalize(moon_direction);
	float away = acos(clamp(dot(dir, moon), -1.0, 1.0));
	float disk = 1.0 - smoothstep(moon_size * 0.97, moon_size, away);
	float craters = layers(dir * 14.0 + 3.0);
	float edge = sqrt(max(1.0 - pow(away / moon_size, 2.0), 0.0));
	vec3 face = moon_color * (0.45 + craters * 1.1) * (0.55 + 0.45 * edge);
	face = mix(face * 1.7, vec3(0.004, 0.002, 0.004), eclipse);
	sky_color = mix(sky_color, face, disk);
	if (eclipse > 0.0) {
		vec3 side = normalize(dir - moon * dot(dir, moon));
		float rays = layers(side * 5.0 + vec3(0.0, 0.0, TIME * 0.05));
		float corona = exp(-max(away - moon_size, 0.0) * mix(26.0, 7.0, rays)) * (1.0 - disk);
		sky_color += mix(moon_color, vec3(1.0, 0.93, 0.8), exp(-max(away - moon_size, 0.0) * 40.0)) * corona * 1.8 * eclipse;
	}
	sky_color += moon_color * exp(-max(away - moon_size, 0.0) * 6.0) * 0.32 * (1.0 - disk);

	vec2 flow = dir.xz / max(dir.y + 0.12, 0.05);
	float cloud = layers(vec3(flow * 1.3 + TIME * 0.008, TIME * 0.01));
	cloud = smoothstep(0.48 - cloudiness * 0.4, 0.78 - cloudiness * 0.25, cloud);
	cloud *= smoothstep(0.02, 0.22, dir.y);
	vec3 cloud_color = mix(vec3(0.05, 0.03, 0.08), moon_color * 0.55, exp(-away * 2.6));
	if (aurora > 0.0) {
		float wave = layers(vec3(flow.x * 0.55 + TIME * 0.02, flow.y * 0.22, TIME * 0.03));
		float curtain = exp(-abs(wave - 0.5) * 26.0) * smoothstep(0.08, 0.3, up) * (1.0 - smoothstep(0.65, 0.95, up));
		float folds = 0.6 + 0.4 * noise(vec3(flow * 9.0, TIME * 0.25));
		sky_color += mix(aurora_color, aurora_color.zyx, smoothstep(0.25, 0.7, up)) * curtain * folds * aurora;
	}
	COLOR = mix(sky_color, cloud_color, cloud * mix(0.8, 0.95, cloudiness));
}
