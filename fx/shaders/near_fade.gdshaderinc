// Эффект вплотную к глазам тает, чтобы вампир видел, куда бьёт.
float near_fade(vec3 view_position) {
	return mix(0.12, 1.0, smoothstep(0.8, 4.5, length(view_position)));
}
