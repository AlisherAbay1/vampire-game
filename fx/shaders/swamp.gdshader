shader_type spatial;
render_mode cull_disabled;

// Трясина: густая жижа медленно закручивается к середине и пускает пузыри.
uniform vec4 tint : source_color = vec4(0.3, 0.22, 0.12, 1.0);
uniform vec4 accent : source_color = vec4(0.45, 0.6, 0.2, 1.0);
uniform float radius = 6.0;

varying vec2 spot;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void vertex() {
	spot = VERTEX.xz;
}

void fragment() {
	float away = length(spot) / radius;
	float turn = TIME * 0.25 + (1.0 - away) * 2.5;
	vec2 swirl = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * spot;
	float mud = noise(swirl * 1.1) * 0.6 + noise(swirl * 2.7) * 0.4;
	vec2 cell = floor(spot * 1.4);
	float age = fract(TIME * 0.45 + hash(cell));
	vec2 middle = (fract(spot * 1.4) - 0.5) - (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.5;
	float bubble = smoothstep(0.05, 0.0, abs(length(middle) - age * 0.3)) * (1.0 - age);
	ALBEDO = mix(tint.rgb * 0.25, tint.rgb, mud) + accent.rgb * bubble * 0.4;
	EMISSION = accent.rgb * (bubble * 0.5 + smoothstep(0.62, 0.8, mud) * 0.22);
	ROUGHNESS = 0.12 + mud * 0.3;
	SPECULAR = 0.7;
	float edge = away + noise(spot * 2.2) * 0.14;
	ALPHA = smoothstep(1.02, 0.9, edge);
}
