shader_type spatial;
render_mode cull_disabled;

#define GHOST
// Доля точек, которых не видно: тело редеет сеткой и остаётся непрозрачным,
// поэтому не спорит с дымом и пламенем за порядок отрисовки.
instance uniform float fade = 0.0;

#include "creature.gdshaderinc"
