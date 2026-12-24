shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// Кромка вокруг силуэта: дышит и бежит снизу вверх, как призрачный огонь.
uniform vec4 tint : source_color = vec4(0.25, 1.0, 0.5, 1.0);

varying float height;

void vertex() {
	height = VERTEX.y;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float flame = 0.65 + 0.35 * sin(height * 9.0 - TIME * 5.0);
	ALBEDO = tint.rgb * (rim * flame * 1.6 + 0.05);
}
