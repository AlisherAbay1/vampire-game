// Поверхность живых существ и их доспехов. Мелкий рельеф рисуется по координатам
// модели в покое (UV и UV2), поэтому поры и царапины не плывут при движении.
// Подключается из creature.gdshader и creature_ash.gdshader.

const int SKIN = 0;
const int CLOTH = 1;
const int LEATHER = 2;
const int METAL = 3;
const int BONE = 4;
const int STONE = 5;
const int ICE = 6;
const int JELLY = 7;

uniform int style = 0;
uniform float roughness = 0.6;
uniform float metallic = 0.0;
// Дальше этого расстояния рельеф не виден и не считается.
uniform float detail_distance = 26.0;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	p += 40.0;
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
		mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
		mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

float ridge(vec3 p) {
	return 1.0 - abs(noise(p) * 2.0 - 1.0);
}

// Высота рельефа в точке, в условных единицах.
float relief(vec3 p) {
	if (style == SKIN) {
		float folds = pow(ridge(p * vec3(16.0, 30.0, 16.0)), 5.0);
		float veins = pow(ridge(p * 11.0 + noise(p * 24.0) * 0.6), 14.0);
		return noise(p * 130.0) * 0.35 + folds * 0.7 + veins * 0.5;
	}
	if (style == CLOTH) {
		float weave = sin(p.x * 620.0) * sin(p.y * 620.0 + p.z * 420.0);
		return weave * 0.18 + noise(p * vec3(60.0, 9.0, 60.0)) * 0.9 + noise(p * 16.0) * 0.8;
	}
	if (style == LEATHER) {
		return pow(ridge(p * 70.0), 3.0) * -0.8 + noise(p * 26.0) * 0.8;
	}
	if (style == METAL) {
		float dents = noise(p * 20.0) * 1.0;
		float scratches = pow(ridge(p * vec3(24.0, 160.0, 90.0)), 12.0);
		return dents - scratches * 0.7 + noise(p * 170.0) * 0.12;
	}
	if (style == BONE) {
		return noise(p * vec3(90.0, 14.0, 90.0)) - pow(ridge(p * 28.0), 16.0) * 1.2;
	}
	if (style == STONE) {
		return noise(p * 22.0) * 1.4 + noise(p * 60.0) * 0.7 - pow(ridge(p * 9.0), 14.0) * 2.0;
	}
	return noise(p * 14.0) * 0.6 + pow(ridge(p * 8.0), 10.0) * 0.5;
}

void fragment() {
	vec3 p = vec3(UV, UV2.x);
#ifdef ASH
	float grain = noise(p * 16.0) * 0.6 + noise(p * 45.0) * 0.4;
	if (grain < burnt) {
		discard;
	}
#endif
	float edge = UV2.y;
	vec3 base = COLOR.rgb;
	float distance_share = clamp(-VERTEX.z / detail_distance, 0.0, 1.0);
	float detail = 1.0 - distance_share * distance_share;
	float height = 0.5;
	if (detail > 0.02) {
		vec3 step_x = dFdx(p);
		vec3 step_y = dFdy(p);
		height = relief(p);
		float slope_x = relief(p + step_x) - height;
		float slope_y = relief(p + step_y) - height;
		// Поворот нормали по наклону рельефа (способ Миккельсена).
		vec3 across = cross(dFdy(VERTEX), NORMAL);
		vec3 along = cross(NORMAL, dFdx(VERTEX));
		float area = dot(dFdx(VERTEX), across);
		vec3 push = sign(area) * (slope_x * across + slope_y * along);
		NORMAL = normalize(abs(area) * NORMAL - push * 0.0035 * detail);
	}
	float large = noise(p * 5.0) * 0.6 + noise(p * 13.0) * 0.4;
	float rough = roughness;
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 3.0);
	vec3 albedo = base * (0.72 + large * 0.5);
	if (style == SKIN) {
		// Кровь под кожей теплее в складках, на выступах кожа светлее.
		albedo *= mix(vec3(0.82, 0.62, 0.62), vec3(1.08), smoothstep(0.0, 0.8, height));
		float gray = dot(albedo, vec3(0.3, 0.6, 0.1));
		albedo = mix(vec3(gray), albedo, 0.78);
		albedo = mix(albedo, albedo * vec3(1.35, 0.8, 0.75), smoothstep(0.55, 0.8, large) * 0.6);
		rough = mix(0.62, 0.34, smoothstep(0.4, 0.75, large));
		BACKLIGHT = base * vec3(0.5, 0.18, 0.14);
	} else if (style == CLOTH) {
		albedo *= 0.75 + height * 0.3;
		albedo = mix(albedo, vec3(0.05, 0.035, 0.03), smoothstep(0.62, 0.85, large) * 0.5);
	} else if (style == LEATHER) {
		albedo = mix(albedo, albedo * 1.9 + 0.02, edge * 0.7);
		rough = mix(0.45, 0.75, large);
	} else if (style == METAL) {
		vec3 rust = vec3(0.2, 0.08, 0.035) * (0.6 + large);
		float rusty = smoothstep(0.58, 0.78, large + (1.0 - edge) * 0.05);
		albedo = mix(albedo * 1.2, rust, rusty * 0.7);
		albedo = mix(albedo, vec3(0.72, 0.7, 0.68), edge * edge * 0.8);
		rough = mix(rough, 0.85, rusty);
	} else if (style == BONE) {
		albedo *= mix(vec3(0.5, 0.36, 0.24), vec3(1.05), smoothstep(-0.2, 0.7, height));
	} else if (style == STONE) {
		albedo *= 0.6 + height * 0.35;
		albedo = mix(albedo, albedo * 1.8 + 0.03, edge * 0.7);
	} else if (style == ICE) {
		rough = 0.06 + height * 0.15;
		albedo = mix(albedo, vec3(0.8, 0.93, 1.0), edge * 0.5);
		EMISSION = base * (0.12 + rim * 0.9);
	} else {
		EMISSION = base * (0.1 + rim * 0.7);
	}
	ALBEDO = albedo;
	METALLIC = style == METAL ? metallic * (1.0 - smoothstep(0.6, 0.8, large) * 0.6) : metallic;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	SPECULAR = 0.5;
	// Кромка света, чтобы силуэт читался ночью.
	RIM = 0.65;
	RIM_TINT = 0.4;
#ifdef ASH
	float ember = smoothstep(burnt + 0.09, burnt, grain) * smoothstep(0.0, 0.1, burnt);
	ALBEDO = mix(ALBEDO, vec3(0.02), smoothstep(0.0, 0.35, burnt));
	EMISSION = mix(EMISSION, vec3(1.0, 0.22, 0.05) * 5.0, ember);
#endif
}
