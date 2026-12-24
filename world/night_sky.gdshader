shader_type sky;
// Ночное небо: звёзды, рваные облака и огромная кровавая луна.

uniform vec3 top_color : source_color = vec3(0.012, 0.012, 0.05);
uniform vec3 horizon_color : source_color = vec3(0.3, 0.08, 0.17);
uniform vec3 moon_color : source_color = vec3(1.0, 0.34, 0.24);
uniform vec3 moon_direction = vec3(-0.35, 0.42, -0.84);
uniform float moon_size = 0.13;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
		mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
		mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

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
	sky_color = mix(sky_color, face * 1.7, disk);
	sky_color += moon_color * exp(-max(away - moon_size, 0.0) * 6.0) * 0.32 * (1.0 - disk);

	vec2 flow = dir.xz / max(dir.y + 0.12, 0.05);
	float cloud = layers(vec3(flow * 1.3 + TIME * 0.008, TIME * 0.01));
	cloud = smoothstep(0.48, 0.78, cloud) * smoothstep(0.02, 0.22, dir.y);
	vec3 cloud_color = mix(vec3(0.05, 0.03, 0.08), moon_color * 0.55, exp(-away * 2.6));
	COLOR = mix(sky_color, cloud_color, cloud * 0.8);
}
