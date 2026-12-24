"""Лепка моделей из гладких объёмов (SDF) с костями и запись в .glb.

Каждая модель состоит из групп (кожа, ткань, металл...). Внутри группы формы
плавно сливаются, между группами граница чёткая. Затенение в складках
запекается в цвет вершин. Персонажи смотрят в сторону -Z, как принято в Godot.
"""
import json
import struct

import fast_simplification
import numpy as np
from scipy.ndimage import map_coordinates
from skimage.measure import marching_cubes

_NOISE = np.random.RandomState(3).rand(32, 32, 32).astype(np.float32)


def noise(p, freq):
    return map_coordinates(_NOISE, (p * freq).T, order=1, mode="grid-wrap") * 2 - 1


def fbm(p, freq):
    return noise(p, freq) * 0.6 + noise(p + 7.1, freq * 2.1) * 0.3 + noise(p + 3.7, freq * 4.3) * 0.15


def V(*a):
    return np.array(a, float)


def unit(v):
    v = np.asarray(v, float)
    return v / max(np.linalg.norm(v), 1e-9)


def basis(direction, hint=(0, 0, 1)):
    """Матрица, у которой ось Y смотрит вдоль direction."""
    y = unit(direction)
    x = np.cross(y, hint)
    if np.linalg.norm(x) < 1e-3:
        x = np.cross(y, (1, 0, 0))
    x = unit(x)
    return np.stack([x, y, np.cross(x, y)])


# --- Формы: функция расстояния от точек P (N, 3) ---

def cone(a, b, r1, r2):
    a, b = np.asarray(a, float), np.asarray(b, float)
    ba = b - a
    l2 = max(ba @ ba, 1e-9)

    def f(p):
        t = np.clip((p - a) @ ba / l2, 0, 1)
        return np.linalg.norm(p - a - t[:, None] * ba, axis=1) - (r1 + (r2 - r1) * t)
    return f


def ell(c, r, rot=None):
    c, r = np.asarray(c, float), np.asarray(r, float) * np.ones(3)

    def f(p):
        q = p - c
        if rot is not None:
            q = q @ rot.T
        k0 = np.linalg.norm(q / r, axis=1)
        k1 = np.linalg.norm(q / (r * r), axis=1)
        return np.where(k0 < 1e-6, -r.min(), k0 * (k0 - 1) / np.maximum(k1, 1e-9))
    return f


def box(c, h, rnd=0.01, rot=None):
    c, h = np.asarray(c, float), np.asarray(h, float)

    def f(p):
        q = p - c
        if rot is not None:
            q = q @ rot.T
        q = np.abs(q) - (h - rnd)
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(axis=1), 0) - rnd
    return f


def belt(c, rx, rz, h, rnd=0.012):
    """Пояс: сплюснутый цилиндр вокруг талии."""
    c = np.asarray(c, float)

    def f(p):
        q = p - c
        r = np.hypot(q[:, 0] / rx, q[:, 2] / rz)
        side = (r - 1) * min(rx, rz) + rnd
        top = np.abs(q[:, 1]) - h + rnd
        out = np.hypot(np.maximum(side, 0), np.maximum(top, 0))
        return out + np.minimum(np.maximum(side, top), 0) - rnd
    return f


def crystal(a, b, w):
    """Гранёный кристалл от основания a до острия b."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    rot = basis(b - a)
    length = np.linalg.norm(b - a)

    def f(p):
        q = (p - a) @ rot.T
        x, z = np.abs(q[:, 0]), np.abs(q[:, 2])
        side = np.maximum(x * 0.866 + z * 0.5, z)
        t = q[:, 1] / length
        width = w * np.where(t < 0.55, 0.75 + 0.45 * t, (1 - t) / 0.45)
        return np.maximum((side - width) * 0.85, -q[:, 1])
    return f


def skirt(top, bottom, r0, r1, folds=9, amp=0.02, flat=1.25, rag=0.04):
    """Подол мантии со складками и рваным краем."""
    top, bottom = np.asarray(top, float), np.asarray(bottom, float)

    def f(p):
        t = np.clip((top[1] - p[:, 1]) / (top[1] - bottom[1]), 0, 1)
        c = top + t[:, None] * (bottom - top)
        x, z = p[:, 0] - c[:, 0], (p[:, 2] - c[:, 2]) * flat
        ang = np.arctan2(z, x)
        r = r0 + (r1 - r0) * t ** 0.8 + amp * t * np.cos(folds * ang + 2 * np.sin(ang * 2))
        edge = bottom[1] + rag * (np.abs(np.sin(ang * 5.5)) + 0.5 * np.sin(ang * 13))
        return np.maximum(np.maximum((np.hypot(x, z) - r) * 0.75, p[:, 1] - top[1]), edge - p[:, 1])
    return f


def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


# --- Материалы: металличность, шероховатость, свечение ---

MATERIALS = {
    "skin": (0.0, 0.55, None, 0), "cloth": (0.0, 0.9, None, 0), "leather": (0.0, 0.6, None, 0),
    "metal": (0.75, 0.38, None, 0), "bone": (0.0, 0.45, None, 0), "stone": (0.0, 0.85, None, 0),
    "ice": (0.1, 0.12, None, 0), "jelly": (0.0, 0.08, None, 0),
}


class Group:
    def __init__(self, mat, k, res, bump, bump_freq, keep, glow):
        self.mat, self.k, self.res = mat, k, res
        self.bump, self.bump_freq, self.keep, self.glow = bump, bump_freq, keep, glow
        self.prims = []

    def add(self, f, bone, color, k=None):
        self.prims.append((f, bone, np.array(color, float), self.k if k is None else k, False))
        return self

    def cut(self, f, k=0.01):
        self.prims.append((f, None, None, k, True))
        return self

    def sdf(self, p):
        d = np.full(len(p), 9.0)
        for f, _, _, k, cut in self.prims:
            e = f(p)
            d = -smin(-d, e, k) if cut else smin(d, e, k)
        if self.bump:
            d = d + self.bump * fbm(p, self.bump_freq)
        return d


class Model:
    def __init__(self, name, joints, scale=1.0):
        """joints: имя -> (родитель, точка)."""
        self.name, self.scale = name, scale
        # Ширина перехода между костями, в метрах.
        self.blend = 0.018
        self.bones = list(joints)
        self.parent = {n: j[0] for n, j in joints.items()}
        self.pos = {n: np.asarray(j[1], float) for n, j in joints.items()}
        self.groups, self.raw = {}, []

    def group(self, name, mat=None, k=0.03, res=0.0105, bump=0.0, bump_freq=10, keep=0.3, glow=None):
        if name not in self.groups:
            self.groups[name] = Group(mat or name, k, res, bump, bump_freq, keep, glow)
        return self.groups[name]

    def surface(self, points, tris, weights, color, mat="cloth"):
        """Тонкая двусторонняя поверхность (плащ, перепонка крыла)."""
        self.raw.append((np.asarray(points, float), np.asarray(tris, int), weights, np.asarray(color, float), mat))

    # --- Сборка ---

    def _mesh_group(self, g):
        solid = [q for q in g.prims if not q[4]]
        lo, hi = self._bounds(g, solid)
        n = np.maximum(np.ceil((hi - lo) / g.res).astype(int) + 1, 4)
        axes = [lo[i] + np.arange(n[i]) * g.res for i in range(3)]
        d = np.empty(n, np.float32)
        yy, zz = np.meshgrid(axes[1], axes[2], indexing="ij")
        for i in range(0, n[0], 16):
            xs = axes[0][i:i + 16]
            p = np.empty((len(xs), n[1], n[2], 3))
            p[..., 0] = xs[:, None, None]
            p[..., 1], p[..., 2] = yy, zz
            d[i:i + 16] = g.sdf(p.reshape(-1, 3)).reshape(len(xs), n[1], n[2])
        v, t, _, _ = marching_cubes(d, 0.0)
        v = v * g.res + lo
        if g.keep < 1 and len(t) > 600:
            v, t = fast_simplification.simplify(v.astype(np.float32), t.astype(np.int32), 1 - g.keep)
            v = v.astype(float)
        for _ in range(2):
            grad = self._gradient(g.sdf, v, g.res * 0.5)
            step = np.clip(g.sdf(v), -g.res, g.res)
            v = v - grad * step[:, None]
        normal = self._gradient(g.sdf, v, g.res * 0.6)
        # Невидимое под другими группами не храним.
        others = [o for o in self.groups.values() if o is not g]
        if others:
            hidden = np.min([o.sdf(v) for o in others], axis=0) < -0.014
            t = t[~hidden[t].all(axis=1)]
        used, t = np.unique(t, return_inverse=True)
        v, normal, t = v[used], normal[used], t.reshape(-1, 3)
        # Порядок вершин: наружу.
        face = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
        if (face * normal[t[:, 0]]).sum() < 0:
            t = t[:, ::-1]
        dist = np.stack([q[0](v) for q in solid])
        w = np.exp(-np.clip((dist - dist.min(0)) / self.blend, 0, 40))
        w /= w.sum(0)
        color = np.einsum("pv,pc->vc", w, np.stack([q[2] for q in solid]))
        color = color * (1 + 0.22 * fbm(v, 9))[:, None]
        return v, normal, t, color, self._weights(v, w, [q[1] for q in solid])

    def _bounds(self, g, solid):
        """Грубо ищем занятую область, затем сужаем."""
        pts = np.stack(list(self.pos.values()))
        lo, hi = pts.min(0) - 1.6, pts.max(0) + 1.6
        step = 0.06
        ax = [np.arange(lo[i], hi[i], step) for i in range(3)]
        p = np.stack(np.meshgrid(*ax, indexing="ij"), -1).reshape(-1, 3)
        inside = p[g.sdf(p) < step * 1.1]
        return inside.min(0) - step * 1.2, inside.max(0) + step * 1.2

    @staticmethod
    def _gradient(f, v, e):
        g = np.stack([f(v + e * a) - f(v - e * a) for a in np.eye(3)], 1)
        return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)

    def _weights(self, v, w, bones):
        out = np.zeros((len(v), len(self.bones)))
        for wi, bone in zip(w, bones):
            if bone == "skirt":
                top = self.pos["hips"][1]
                t = np.clip((top - v[:, 1]) / top, 0, 1) * 0.75
                left = np.clip(0.5 - v[:, 0] / 0.25, 0, 1)
                out[:, self.bones.index("hips")] += wi * (1 - t)
                out[:, self.bones.index("thigh_l")] += wi * t * left
                out[:, self.bones.index("thigh_r")] += wi * t * (1 - left)
            else:
                out[:, self.bones.index(bone)] += wi
        return out

    def _ao(self, v, n):
        occ = np.zeros(len(v))
        for h, weight in ((0.025, 0.3), (0.06, 0.3), (0.12, 0.25), (0.22, 0.15)):
            q = v + n * h
            d = np.min([g.sdf(q) for g in self.groups.values()], axis=0)
            occ += weight * np.clip((h - d) / h, 0, 1)
        return np.clip(1 - occ * 0.85, 0.2, 1)

    def _edge(self, v, n):
        """Насколько точка выпуклая: на рёбрах металла и камня видны потёртости."""
        h = 0.016
        inside = np.min([g.sdf(v - n * h) for g in self.groups.values()], axis=0)
        return np.clip((inside + h) / h * 1.6 - 0.25, 0, 1)

    def save(self, folder):
        parts = []
        self.groups = {name: g for name, g in self.groups.items() if g.prims}
        for g in self.groups.values():
            v, n, t, c, w = self._mesh_group(g)
            if len(t) == 0:  # группа целиком спрятана под другими
                continue
            c = c * self._ao(v, n)[:, None]
            parts.append((v, n, t, c, w, g.mat, g.glow, False, self._edge(v, n)))
        for v, t, w, color, mat in self.raw:
            n = np.zeros_like(v)
            f = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
            for i in range(3):
                np.add.at(n, t[:, i], f)
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
            full = np.zeros((len(v), len(self.bones)))
            for bone, value in w.items():
                full[:, self.bones.index(bone)] = value
            c = color * (1 + 0.3 * fbm(v, 6))[:, None]
            parts.append((v, n, t, c, full, mat, None, True, np.zeros(len(v))))
        path = f"{folder}/{self.name}.glb"
        self._write(path, parts)
        print(f"{self.name}: {sum(len(p[2]) for p in parts)} треугольников", flush=True)

    def _write(self, path, parts):
        blob, views, accessors = bytearray(), [], []

        def put(arr, kind, comp, target=None, bounds=False):
            while len(blob) % 4:
                blob.append(0)
            view = {"buffer": 0, "byteOffset": len(blob), "byteLength": arr.nbytes}
            if target:
                view["target"] = target
            blob.extend(arr.tobytes())
            views.append(view)
            acc = {"bufferView": len(views) - 1, "componentType": comp, "count": len(arr), "type": kind}
            if bounds:
                acc["min"], acc["max"] = arr.min(0).tolist(), arr.max(0).tolist()
            accessors.append(acc)
            return len(accessors) - 1

        mats, prims = [], []
        for v, n, t, c, w, mat, glow, double, edge in parts:
            w = np.pad(w, ((0, 0), (0, max(0, 4 - w.shape[1]))))
            top = np.argsort(-w, axis=1)[:, :4]
            tw = np.take_along_axis(w, top, 1)
            tw[tw < 0.02] = 0
            tw /= np.maximum(tw.sum(1, keepdims=True), 1e-9)
            top[tw == 0] = 0
            attributes = {
                "POSITION": put((v * self.scale).astype("<f4"), "VEC3", 5126, 34962, True),
                "NORMAL": put(n.astype("<f4"), "VEC3", 5126, 34962),
                "JOINTS_0": put(top.astype("<u2"), "VEC4", 5123, 34962),
                "WEIGHTS_0": put(tw.astype("<f4"), "VEC4", 5126, 34962),
            }
            if glow is None:
                rgb = np.clip(c * 1.35, 0, 1) ** 1.9
                rgba = np.hstack([rgb, np.ones((len(v), 1))])
                attributes["COLOR_0"] = put(rgba.astype("<f4"), "VEC4", 5126, 34962)
                # Координаты в покое и потёртость: по ним шейдер рисует мелкий рельеф.
                attributes["TEXCOORD_0"] = put(v[:, :2].astype("<f4"), "VEC2", 5126, 34962)
                attributes["TEXCOORD_1"] = put(np.stack([v[:, 2], edge], 1).astype("<f4"), "VEC2", 5126, 34962)
                metal, rough, _, _ = MATERIALS[mat]
                m = {"name": mat, "pbrMetallicRoughness": {"metallicFactor": metal, "roughnessFactor": rough}}
            else:
                rgb = (np.array(glow[:3], float) ** 2.2).tolist()
                m = {"name": "glow", "emissiveFactor": rgb,
                     "pbrMetallicRoughness": {"baseColorFactor": rgb + [1], "metallicFactor": 0, "roughnessFactor": 0.5},
                     "extensions": {"KHR_materials_emissive_strength": {"emissiveStrength": glow[3]}}}
            if double:
                m["doubleSided"] = True
            mats.append(m)
            prims.append({"attributes": attributes, "material": len(mats) - 1,
                          "indices": put(t.astype("<u4").reshape(-1), "SCALAR", 5125, 34963)})

        nodes, inverse = [], []
        for name in self.bones:
            parent = self.parent[name]
            origin = self.pos[parent] if parent else np.zeros(3)
            node = {"name": name, "translation": ((self.pos[name] - origin) * self.scale).tolist()}
            kids = [self.bones.index(b) for b in self.bones if self.parent[b] == name]
            if kids:
                node["children"] = kids
            nodes.append(node)
            m = np.eye(4)
            m[:3, 3] = -self.pos[name] * self.scale
            inverse.append(m.T.reshape(-1))
        count = len(self.bones)
        nodes.append({"name": "Body", "mesh": 0, "skin": 0})
        roots = [i for i, b in enumerate(self.bones) if self.parent[b] is None]
        ibm = put(np.array(inverse).astype("<f4"), "MAT4", 5126)
        doc = {
            "asset": {"version": "2.0", "generator": "tools/sculpt.py"},
            "extensionsUsed": ["KHR_materials_emissive_strength"],
            "scene": 0, "scenes": [{"nodes": roots + [count]}], "nodes": nodes,
            "meshes": [{"name": self.name, "primitives": prims}], "materials": mats,
            "skins": [{"joints": list(range(count)), "inverseBindMatrices": ibm, "skeleton": roots[0]}],
            "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(blob)}],
        }
        text = json.dumps(doc, separators=(",", ":")).encode()
        text += b" " * (-len(text) % 4)
        blob.extend(b"\0" * (-len(blob) % 4))
        with open(path, "wb") as out:
            out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob)))
            out.write(struct.pack("<I4s", len(text), b"JSON") + text)
            out.write(struct.pack("<I4s", len(blob), b"BIN\0") + blob)
