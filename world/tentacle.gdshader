// Щупальце: изгибается по высоте, с одной стороны присоски. lean: -1 замах, 1 удар в сторону aim.
shader_type spatial;

uniform vec3 color : source_color = vec3(0.25, 0.08, 0.2);
uniform vec3 aim = vec3(0.0, 0.0, 1.0);
uniform float lean = 0.0;
uniform float phase = 0.0;

varying float share;
varying float around;

vec3 spine(float h) {
	float calm = 1.0 - abs(lean);
	float curl = h * h;
	vec3 sway = vec3(sin(TIME * 0.9 + phase + h * 3.0), 0.0, cos(TIME * 0.7 + phase * 1.7 + h * 2.4)) * curl * 0.3 * calm;
	float swing = lean * 1.45;
	vec3 at = vec3(0.0, h, 0.0) + sway;
	at.y -= curl * 0.16 * calm;
	vec3 fallen = aim * sin(swing * smoothstep(0.0, 0.35, h)) * h + vec3(0.0, cos(swing * smoothstep(0.0, 0.35, h)) * h, 0.0);
	return mix(at, fallen + sway, abs(lean));
}

void vertex() {
	share = UV.y;
	around = UV.x;
	vec3 out_dir = vec3(VERTEX.x, 0.0, VERTEX.z);
	vec3 along = normalize(spine(share + 0.02) - spine(share - 0.02));
	vec3 side = normalize(cross(along, vec3(0.0, 0.0, 1.0)));
	vec3 front = cross(side, along);
	VERTEX = spine(share) + side * out_dir.x + front * out_dir.z;
	NORMAL = normalize(side * NORMAL.x + front * NORMAL.z);
}

void fragment() {
	float belly = smoothstep(0.62, 0.7, around) * (1.0 - smoothstep(0.8, 0.88, around));
	vec2 cell = vec2((around - 0.75) * 9.0, fract(share * 26.0) - 0.5);
	float ring = smoothstep(0.42, 0.34, length(cell)) - smoothstep(0.24, 0.18, length(cell));
	float spots = step(0.7, fract(sin(dot(floor(vec2(around * 12.0, share * 30.0)), vec2(12.9, 78.2))) * 43758.5));
	vec3 skin = color * (0.6 + 0.5 * share) * (1.0 - spots * 0.35);
	ALBEDO = mix(skin, vec3(0.62, 0.42, 0.44), belly * (0.35 + ring * 0.65));
	ROUGHNESS = 0.16;
	SPECULAR = 0.7;
	RIM = 0.35;
	EMISSION = vec3(0.1, 0.9, 0.7) * ring * belly * 0.25;
}
