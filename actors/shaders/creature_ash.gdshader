// Та же поверхность, но рассыпается пеплом: burnt идёт от 0 к 1.
shader_type spatial;
render_mode cull_disabled;

#define ASH
instance uniform float burnt = 0.0;
#include "creature.gdshaderinc"
