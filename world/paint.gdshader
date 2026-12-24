// Общий материал всех одноцветных деталей места: у каждой свой номер цвета в палитре,
// шероховатость, металл и свечение, поэтому они рисуются одним вызовом.
shader_type spatial;

uniform vec4 palette[128] : source_color;

varying flat vec3 color;
// x: шероховатость, y: металл, z: сила свечения.
varying flat vec3 finish;

void vertex() {
	finish = INSTANCE_CUSTOM.xyz;
	color = palette[int(INSTANCE_CUSTOM.w + 0.5)].rgb;
}

void fragment() {
	ALBEDO = color;
	ROUGHNESS = finish.x;
	METALLIC = finish.y;
	EMISSION = color * finish.z;
}
