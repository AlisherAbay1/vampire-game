shader_type canvas_item;

uniform float amount = 0.0;
uniform float rage = 0.0;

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

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge = length(p * vec2(0.82, 0.78));
	float drips = noise(UV * vec2(26.0, 5.0)) * 0.35 + noise(UV * 13.0) * 0.4;
	float blood = smoothstep(0.62, 0.95, (edge + drips * 0.45) * (0.72 + amount * 0.45));
	float haze = smoothstep(0.55, 1.35, edge);
	vec3 red = mix(vec3(0.5, 0.0, 0.02), vec3(0.16, 0.0, 0.01), drips);
	vec3 fire = vec3(1.0, 0.25, 0.03);
	float cover = blood * amount * 0.85;
	float heat = haze * rage * (0.7 + 0.5 * noise(UV * 7.0 + vec2(0.0, TIME * 1.5)));
	COLOR = vec4(mix(red, fire, heat / (heat + cover + 0.001)), clamp(cover + heat * 0.6, 0.0, 0.92));
}
