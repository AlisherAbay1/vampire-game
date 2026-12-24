// Цвет жара: от кромки к середине. white задаёт, белеет ли самая горячая часть.
vec3 heat_ramp(float heat, vec3 edge, vec3 middle, float white) {
	vec3 ramp = mix(edge * 0.35, edge, smoothstep(0.0, 0.35, heat));
	ramp = mix(ramp, middle, smoothstep(0.3, 0.7, heat));
	return mix(ramp, vec3(1.0), smoothstep(0.75, 1.0, heat) * white);
}
