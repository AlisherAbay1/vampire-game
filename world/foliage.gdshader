// Крона: неровная поверхность с просветами между листьями.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 color : source_color = vec3(0.08, 0.17, 0.09);

varying vec3 leaf;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	float a = mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
		mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
		mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float bulge = noise(at * 1.7 + 20.0);
	VERTEX *= 0.72 + bulge * 0.62;
	VERTEX.x += sin(TIME * 1.3 + at.x + at.z) * 0.015;
	leaf = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float leaves = noise(leaf * 5.5) * 0.6 + noise(leaf * 12.0) * 0.4;
	float edge = 1.0 - abs(dot(NORMAL, VIEW));
	ALPHA = step(0.3 + edge * 0.28, leaves);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = color * (0.45 + leaves * 1.3);
	ROUGHNESS = 0.9;
	BACKLIGHT = color * 0.6;
}
