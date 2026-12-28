// Листья и стебли, которые качает ветер: чем выше от корня, тем сильнее.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 color : source_color = vec3(0.2, 0.34, 0.1);
uniform vec3 tip_color : source_color = vec3(0.5, 0.42, 0.12);
uniform float bend = 0.09;

varying float height;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	height = UV.y;
	float wind = sin(TIME * 1.6 + root.x * 0.35 + root.z * 0.2) * 0.7 + sin(TIME * 3.7 + root.x + root.z) * 0.3;
	VERTEX.x += wind * bend * height * height;
}

void fragment() {
	// Лист у самых глаз не должен закрывать бой: вблизи он редеет до сетки.
	float near = length(VERTEX);
	float grid = fract(sin(dot(floor(FRAGCOORD.xy * 0.5), vec2(12.9898, 78.233))) * 43758.5453);
	if (near < 0.5 + grid * 0.9) {
		discard;
	}
	float shade = 0.45 + height * 0.75;
	ALBEDO = mix(color, tip_color, smoothstep(0.55, 1.0, height)) * shade;
	ROUGHNESS = 0.9;
	BACKLIGHT = color * 0.35;
}
