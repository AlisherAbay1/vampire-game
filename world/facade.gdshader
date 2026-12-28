shader_type spatial;
// Фасад здания. Окна, карнизы и кладка рисуются по мировым координатам.

const int FLATS = 0;
const int GLASS = 1;
const int GOTHIC = 2;
const int BRICK = 3;
// Глухая кладка из крупных блоков, без окон.
const int MASONRY = 4;

uniform int style = 0;
uniform vec3 wall_color : source_color = vec3(0.12, 0.11, 0.15);
uniform vec3 trim_color : source_color = vec3(0.25, 0.22, 0.24);
uniform vec3 light_color : source_color = vec3(1.0, 0.72, 0.38);
uniform float lit_share : hint_range(0.0, 1.0) = 0.28;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(hash(vec3(i, 3.0)), hash(vec3(i + vec2(1.0, 0.0), 3.0)), f.x);
	float b = mix(hash(vec3(i + vec2(0.0, 1.0), 3.0)), hash(vec3(i + vec2(1.0), 3.0)), f.x);
	return mix(a, b, f.y);
}

float boxed(vec2 f, vec2 lo, vec2 hi) {
	return step(lo.x, f.x) * step(f.x, hi.x) * step(lo.y, f.y) * step(f.y, hi.y);
}

// Стрельчатое окно: прямоугольник и острая арка сверху.
float arched(vec2 f, float grow) {
	float half_width = 0.2 + grow;
	float x = abs(f.x - 0.5);
	float top = 0.62 + grow;
	float body = step(x, half_width) * step(0.16 - grow, f.y) * step(f.y, top);
	float arch = step(length(vec2(x + half_width, f.y - top)), half_width * 2.0) * step(top, f.y);
	return max(body, arch);
}

vec3 bricks(vec2 at, vec3 color) {
	vec2 cell = at / vec2(0.62, 0.24);
	cell.x += 0.5 * mod(floor(cell.y), 2.0);
	vec2 f = fract(cell);
	float mortar = 1.0 - boxed(f, vec2(0.05, 0.12), vec2(0.95, 0.88));
	color *= 0.8 + 0.45 * hash(vec3(floor(cell), 5.0));
	return mix(color, color * 0.45, mortar);
}

void fragment() {
	vec3 n = abs(world_normal);
	bool faces_x = n.x > n.z;
	vec2 at = vec2(faces_x ? world_pos.z : world_pos.x, world_pos.y);
	float plane = faces_x ? world_pos.x : world_pos.z;
	float grime = noise(at * 0.35) * 0.35 + noise(at * 1.9) * 0.2;
	// К земле стены грязнее.
	float dirt = 0.7 + 0.3 * smoothstep(0.0, 5.0, world_pos.y);
	vec3 wall = wall_color * (0.75 + grime) * dirt;
	ROUGHNESS = 0.88;
	if (n.y > 0.5) {
		ALBEDO = wall * (style == MASONRY ? 0.9 : 0.6);
	} else if (style == MASONRY) {
		vec2 cell = at / vec2(2.3, 1.15);
		cell.x += 0.5 * mod(floor(cell.y), 2.0) + hash(vec3(floor(cell.y), 2.0, 8.0)) * 0.3;
		vec2 f = fract(cell);
		float seam = 1.0 - boxed(f, vec2(0.018, 0.035), vec2(0.982, 0.965));
		float worn = noise(at * 0.8) * 0.3 + noise(at * 5.0) * 0.25;
		ALBEDO = wall * (0.72 + 0.32 * hash(vec3(floor(cell), 4.0)) + worn);
		ALBEDO = mix(ALBEDO, wall * 0.35, seam);
		ROUGHNESS = 0.95;
	} else {
		vec2 size = vec2(1.9, 2.9);
		if (style == GLASS) {
			size = vec2(1.3, 1.6);
		} else if (style == GOTHIC) {
			size = vec2(2.3, 3.4);
		} else if (style == BRICK) {
			size = vec2(3.2, 4.2);
		}
		vec2 grid = vec2(at.x / size.x, (at.y - 0.7) / size.y);
		vec2 cell = floor(grid);
		vec2 f = fract(grid);
		float window;
		float frame;
		if (style == GOTHIC) {
			window = arched(f, 0.0);
			frame = arched(f, 0.045) - window;
			// Фахверк: балки поверх штукатурки.
			float beam = 1.0 - boxed(f, vec2(0.05, 0.05), vec2(0.95, 0.95));
			float cross_beam = step(abs(f.y - 0.16), 0.02);
			wall = mix(wall, trim_color * 0.35, max(beam, cross_beam));
		} else if (style == GLASS) {
			window = boxed(f, vec2(0.06, 0.05), vec2(0.94, 0.95));
			frame = 0.0;
		} else {
			window = boxed(f, vec2(0.24, 0.24), vec2(0.76, 0.8));
			frame = boxed(f, vec2(0.19, 0.18), vec2(0.81, 0.85)) - window;
			wall = style == BRICK || hash(vec3(floor(plane), 1.0, 2.0)) > 0.5 ? bricks(at, wall) : wall;
			wall = mix(wall, trim_color * 0.6, step(f.y, 0.045));
		}
		// Переплёт рамы.
		float bars = step(abs(f.x - 0.5), 0.012 + (style == GLASS ? 0.0 : 0.008));
		if (style == BRICK) {
			bars = max(bars, step(0.88, fract(f.x * 8.0)) + step(0.85, fract(f.y * 7.0)));
		} else if (style != GLASS) {
			bars = max(bars, step(abs(f.y - 0.52), 0.014));
		}
		window *= step(0.0, cell.y);
		frame *= step(0.0, cell.y);
		float rnd = hash(vec3(cell, floor(plane) + (faces_x ? 7.0 : 31.0)));
		float lit = step(1.0 - lit_share, rnd);
		float glass = window * (1.0 - min(bars, 1.0));
		ALBEDO = mix(wall, trim_color * dirt, max(frame, window * min(bars, 1.0)));
		ALBEDO = mix(ALBEDO, vec3(0.02, 0.025, 0.045), glass);
		ROUGHNESS = mix(0.88, style == GLASS ? 0.06 : 0.15, glass);
		METALLIC = style == GLASS ? glass * 0.6 : 0.0;
		// Свет сверху комнаты ярче, местами висят шторы.
		float shade = 0.45 + 0.55 * smoothstep(0.2, 0.8, f.y);
		shade *= hash(vec3(cell, 9.0)) > 0.6 ? 0.55 + 0.45 * step(0.35, abs(f.x - 0.5) * 2.0) : 1.0;
		vec3 tone = mix(light_color, light_color.zyx, step(0.93, fract(rnd * 91.0)) * 0.5);
		EMISSION = tone * glass * lit * shade * (0.35 + 0.95 * fract(rnd * 37.0));
	}
}
