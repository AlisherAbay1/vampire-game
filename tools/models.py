"""Все модели игры. Запуск: python tools/models.py [имя ...]

Нужны: pip install numpy scipy scikit-image fast-simplification
"""
import os
import sys
from multiprocessing import Pool

import numpy as np

from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "models")
SIDES = ((-1, "_l"), (1, "_r"))
BONE = (0.78, 0.72, 0.58)
STEEL = (0.32, 0.33, 0.38)


def skeleton(sh=0.2, hunch=0.0, arm=1.0, spread=1.0, crouch=0.0, extra=None):
    """Точки костей для фигуры ростом 1.8. hunch: наклон вперёд, crouch: согнутые колени."""
    h = lambda y, z=0.0: V(0, y - crouch * 0.12 - hunch * max(y - 1.0, 0) * 0.35, z - hunch * max(y - 0.95, 0) * 0.9)
    j = {"hips": (None, h(0.95)), "spine": ("hips", h(1.1)), "chest": ("spine", h(1.28)),
         "neck": ("chest", h(1.5)), "head": ("neck", h(1.59, -0.02 - hunch * 0.06))}
    for s, e in SIDES:
        a = h(1.44) + V(s * sh, 0, 0)
        elbow = a + V(s * 0.075, -0.28, 0.03 + hunch * 0.03) * arm
        wrist = elbow + V(s * 0.02, -0.25, -0.09 - hunch * 0.08) * arm
        j["arm" + e] = ("chest", a)
        j["fore" + e] = ("arm" + e, elbow)
        j["hand" + e] = ("fore" + e, wrist)
        hip = h(0.93) + V(s * 0.095 * spread, 0, 0)
        ankle = V(s * 0.12 * spread, 0.1, 0.04)
        j["thigh" + e] = ("hips", hip)
        j["shin" + e] = ("thigh" + e, V(s * 0.12 * spread, 0.51 - crouch * 0.06, -0.03 - crouch * 0.16))
        j["foot" + e] = ("shin" + e, ankle)
    for name, (parent, at) in (extra or {}).items():
        j[name] = (parent, V(*at))
    return j


def body(m, g, col, bulk=1.0, limb=1.0, dark=None, hands=1.0, feet=True, torso=True):
    """Мускулистое тело. torso=False, если грудь целиком закрыта одеждой."""
    p, d = m.pos, dark if dark is not None else np.array(col) * 0.7
    c = p["chest"]
    fwd = unit(p["neck"] - p["spine"])
    front = unit(V(0, fwd[2], -fwd[1]))
    g.add(ell(c + fwd * 0.05, V(0.165, 0.2, 0.115) * bulk, basis(fwd)), "chest", col)
    g.add(cone(p["spine"], p["hips"], 0.115 * bulk, 0.12 * bulk), "spine", col)
    g.add(ell(p["hips"], V(0.145, 0.11, 0.11) * bulk), "hips", d)
    g.add(cone(p["neck"] - fwd * 0.03, p["head"] + V(0, 0.03, 0), 0.062 * limb, 0.052 * limb), "neck", col)
    for i in range(3 if torso else 0):
        for s in (-1, 1):
            at = p["spine"] + fwd * (0.12 - i * 0.075) + front * 0.1 * bulk + V(s * 0.042 * bulk, 0, 0)
            g.add(ell(at, V(0.037, 0.034, 0.022) * bulk), "spine", col, 0.012)
    for s, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        if torso:
            g.add(ell(c + fwd * 0.1 + front * 0.085 * bulk + V(s * 0.078 * bulk, 0, 0), V(0.085, 0.062, 0.04) * bulk), "chest", col, 0.015)
        g.add(cone(p["neck"], a, 0.055 * bulk, 0.06 * bulk), "chest", col)
        if torso:
            g.add(ell(c - front * 0.07 * bulk + V(s * 0.09 * bulk, 0.02, 0), V(0.08, 0.15, 0.05) * bulk), "chest", col)
        g.add(ell(a + V(s * 0.012, -0.02, 0), V(0.068, 0.085, 0.068) * limb), "arm" + e, col, 0.02)
        g.add(cone(a, f, 0.05 * limb, 0.04 * limb), "arm" + e, col)
        g.add(ell(a * 0.5 + f * 0.5 + front * 0.014, V(0.047, 0.09, 0.05) * limb, basis(f - a)), "arm" + e, col, 0.015)
        g.add(ell(f * 0.7 + w * 0.3, V(0.048, 0.1, 0.045) * limb, basis(w - f)), "fore" + e, col, 0.02)
        g.add(cone(f, w, 0.04 * limb, 0.028 * limb), "fore" + e, col)
        if hands:
            hand(m, g, s, e, d, hands * limb)
        g.add(cone(t, k, 0.088 * limb, 0.056 * limb), "thigh" + e, d)
        g.add(ell(t * 0.55 + k * 0.45 + V(0, 0, -0.025), V(0.065, 0.14, 0.06) * limb, basis(k - t)), "thigh" + e, d, 0.02)
        g.add(cone(k, an, 0.052 * limb, 0.034 * limb), "shin" + e, d)
        g.add(ell(k * 0.68 + an * 0.32 + V(0, 0, 0.03), V(0.046, 0.11, 0.048) * limb, basis(an - k)), "shin" + e, d, 0.02)
        if feet:
            g.add(cone(an + V(0, -0.05, 0.02), an + V(s * 0.02, -0.065, -0.15), 0.046 * limb, 0.034 * limb), "foot" + e, d)


def hand(m, g, s, e, col, size, spread=1.0):
    w, f = m.pos["hand" + e], m.pos["fore" + e]
    d = unit(w - f + V(0, -0.05, -0.03))
    side = unit(np.cross(d, V(s, 0, 0)))  # вдоль ладони, от большого пальца
    palm = w + d * 0.045 * size
    g.add(ell(palm, V(0.02, 0.048, 0.04) * size, np.stack([unit(np.cross(d, side)), d, side])), "hand" + e, col, 0.012)
    tips = []
    inward = V(-s, 0, 0)
    for i in range(4):
        root = palm + d * 0.035 * size + side * (i - 1.5) * 0.021 * size
        mid = root + (d + side * (i - 1.5) * 0.14 * spread) * 0.045 * size
        tip = mid + (d * 0.75 + inward * 0.6 + side * (i - 1.5) * 0.1 * spread) * 0.045 * size
        g.add(cone(root, mid, 0.0125 * size, 0.011 * size), "hand" + e, col, 0.006)
        g.add(cone(mid, tip, 0.011 * size, 0.008 * size), "hand" + e, col, 0.004)
        tips.append((tip, unit(tip - mid)))
    sign = 1 if side[2] > 0 else -1
    root = palm - side * sign * 0.03 * size
    tip = root + (-side * sign * 0.7 + d * 0.8 + inward * 0.3) * 0.06 * size
    g.add(cone(root, tip, 0.014 * size, 0.009 * size), "hand" + e, col, 0.008)
    tips.append((tip, unit(tip - root)))
    m.tips = getattr(m, "tips", {})
    m.tips[e] = tips


def claws(m, length, width=0.009, color=BONE):
    g = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for _, e in SIDES:
        for tip, d in m.tips[e]:
            bend = tip + d * length * 0.55 + V(0, -0.1, 0) * length
            g.add(cone(tip - d * 0.01, bend, width, width * 0.75), "hand" + e, color)
            g.add(cone(bend, tip + d * length * 0.8 + V(0, -0.5, 0) * length, width * 0.75, 0.0015), "hand" + e, color)


def head(m, g, col, eye, size=1.0, jaw=1.0, snout=0.0, ears=0.0, mouth=0.008, teeth=False, eye_size=1.0):
    """Лицо со злым взглядом и светящимися глазами."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    a = lambda f, k=0.02, c=col: g.add(f, "head", c, k * size)
    a(ell(q(0, 0.1, 0.005), V(0.074, 0.092, 0.094) * size), 0.03)
    a(cone(q(0, 0.075, -0.04), q(0, 0.005, -0.05 - snout * 0.5), 0.056 * size, 0.036 * size))
    a(ell(q(0, -0.012, -0.056 - snout * 0.6), V(0.043 * jaw, 0.026 * jaw, 0.042 + snout * 0.4) * size))
    if snout:
        a(cone(q(0, 0.055, -0.07), q(0, 0.035, -0.09 - snout), 0.045 * size, 0.026 * size))
    else:
        a(cone(q(0, 0.088, -0.094), q(0, 0.05, -0.112), 0.008 * size, 0.013 * size), 0.012)
    for s, e in SIDES:
        a(ell(q(s * 0.047, 0.048, -0.066), V(0.02, 0.016, 0.022) * size), 0.018)
        a(cone(q(s * 0.012, 0.098, -0.098), q(s * 0.062, 0.122, -0.066), 0.013 * size, 0.011 * size), 0.012)
        g.cut(ell(q(s * 0.034, 0.08, -0.1), V(0.021, 0.013, 0.02) * size), 0.008 * size)
        if ears:
            a(cone(q(s * 0.07, 0.07, 0.01), q(s * (0.08 + 0.05 * ears), 0.1 + 0.09 * ears, 0.035), 0.02 * size, 0.004 * size), 0.012)
        glow = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*eye, 3.0))
        glow.add(ell(q(s * 0.034, 0.081, -0.081), V(0.016, 0.009, 0.012) * size * eye_size), "head", eye)
    z = -0.1 - snout
    g.cut(ell(q(0, 0.014, z), V(0.036 * jaw, mouth, 0.04 + snout * 0.6) * size), 0.006 * size)
    if teeth:
        b = m.group("bone", k=0.004, res=0.008, keep=0.5)
        for i in range(-3, 4):
            big = 1.7 if abs(i) == 2 else 1.0
            x, zz = i * 0.0095 * jaw, z + 0.012 + abs(i) * 0.005 + snout * 0.2
            b.add(cone(q(x, 0.014 + mouth, zz), q(x, 0.014 + mouth - 0.014 * big, zz - 0.003), 0.0055 * size, 0.0012 * size), "head", BONE)
            b.add(cone(q(x + 0.004, 0.014 - mouth, zz), q(x + 0.004, 0.014 - mouth + 0.011 * big, zz - 0.003), 0.005 * size, 0.0012 * size), "head", BONE)


def curve(points, r0, r1, n=10):
    """Гладкая сужающаяся дуга через опорные точки (Безье)."""
    pts = [np.asarray(x, float) for x in points]

    def at(t):
        q = pts
        while len(q) > 1:
            q = [a + (b - a) * t for a, b in zip(q, q[1:])]
        return q[0]
    line = [at(i / n) for i in range(n + 1)]
    rad = [r0 + (r1 - r0) * i / n for i in range(n + 1)]
    return [cone(line[i], line[i + 1], rad[i], rad[i + 1]) for i in range(n)]


def horns(m, points, r=0.022, color=(0.16, 0.13, 0.12), size=1.0, rings=True):
    g = m.group("horn", "bone", k=0.006, res=0.009, keep=0.35)
    for s, _ in SIDES:
        pts = [m.pos["head"] + V(x * s, y, z) * size for x, y, z in points]
        for i, f in enumerate(curve(pts, r, 0.002, 14)):
            g.add(f, "head", np.array(color) * (1.0 + 0.7 * i / 14 + (0.35 if rings and i % 2 else 0)))


def hood(m, col, size=1.0):
    g = m.group("cloth", k=0.03, bump=0.004, bump_freq=7)
    o = m.pos["head"]
    g.add(ell(o + V(0, 0.1, 0.02) * size, V(0.112, 0.135, 0.128) * size), "head", col)
    g.add(cone(o + V(0, 0.18, 0.05) * size, o + V(0, 0.17, 0.16) * size, 0.07 * size, 0.02 * size), "head", col)
    g.add(ell(m.pos["neck"] + V(0, 0.02, 0.01), V(0.17, 0.075, 0.13)), "chest", col)
    g.cut(ell(o + V(0, 0.062, -0.125) * size, V(0.074, 0.115, 0.13) * size), 0.012)


def robe(m, col, trim, bottom=0.08, wide=0.3, bulk=1.0, sleeves=True, folds=9, rag=0.04, drift=0.03):
    g = m.group("cloth", k=0.03, bump=0.004, bump_freq=7)
    p = m.pos
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.185, 0.215, 0.135) * bulk), "chest", col)
    g.add(cone(p["chest"], p["hips"], 0.14 * bulk, 0.135 * bulk), "spine", col)
    g.add(skirt(p["hips"] + V(0, 0.12, 0), V(0, bottom, drift), 0.14 * bulk, wide, folds, 0.03, 1.25, rag), "skirt", col)
    if sleeves:
        for s, e in SIDES:
            a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
            g.add(cone(a, f, 0.075 * bulk, 0.062), "arm" + e, col)
            g.add(cone(f, w, 0.06, 0.088), "fore" + e, col)
            g.cut(ell(w + unit(w - f) * 0.06, V(0.07, 0.07, 0.07)), 0.01)
    b = m.group("leather", k=0.01, res=0.011)
    y = p["hips"] + V(0, 0.09, 0)
    b.add(belt(y, 0.165 * bulk, 0.15 * bulk, 0.026), "hips", trim)
    b.add(box(y + V(0, 0, -0.145) * bulk, V(0.035, 0.036, 0.018), 0.008), "hips", BONE)


def cape(m, col, width=0.5, length=1.25, top=None, back=0.13, rag=0.12):
    """Рваный плащ на двух костях."""
    nu, nv = 25, 18
    top = m.pos["neck"] + V(0, 0.0, back) if top is None else top
    pts, t_all = [], []
    rng = np.random.RandomState(5)
    ragged = rng.rand(nu) * rag
    for j in range(nv):
        for i in range(nu):
            u, t = i / (nu - 1) * 2 - 1, j / (nv - 1)
            w = width * (0.62 + 0.5 * t)
            y = -t * (length - ragged[i])
            wrap = (1 - t) * 0.12 * u * u
            pts.append(top + V(u * w, y, 0.05 + t * 0.2 - wrap + 0.045 * t * np.sin(u * 11) + 0.02 * np.sin(u * 5)))
            t_all.append(t)
    tris = [q for j in range(nv - 1) for i in range(nu - 1)
            for q in ((j * nu + i, j * nu + i + 1, (j + 1) * nu + i), (j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i))]
    t = np.array(t_all)
    low = np.clip((t - 0.35) / 0.4, 0, 1)
    up = np.clip(t / 0.25, 0, 1)
    m.surface(pts, tris, {"chest": 1 - up, "cape": up * (1 - low), "cape2": up * low}, col)


def cape_bones(j, length=1.25):
    n = j["neck"][1]
    j["cape"] = ("chest", n + V(0, 0, 0.13))
    j["cape2"] = ("cape", n + V(0, -length * 0.5, 0.2))
    return j


def pauldron(m, col, size=1.0, spikes=0, mat="metal", spike_color=BONE):
    g = m.group(mat, k=0.008, res=0.01)
    for s, e in SIDES:
        a = m.pos["arm" + e]
        for i in range(3):
            at = a + V(s * (0.03 + 0.022 * i), 0.035 - 0.045 * i, 0) * size
            r = V(0.095 - 0.006 * i, 0.062, 0.1 - 0.006 * i) * size
            g.add(ell(at, r, basis(V(s * -0.35, 1, 0))), "arm" + e, np.array(col) * (1.1 - 0.12 * i), 0.004)
        for i in range(spikes):
            z = (i - (spikes - 1) / 2) * 0.06 * size
            b = m.group("bone", k=0.004, res=0.008, keep=0.5)
            root = a + V(s * 0.06 * size, 0.07 * size, z)
            b.add(cone(root, root + V(s * 0.1, 0.13, z * 0.8) * size, 0.022 * size, 0.002), "arm" + e, spike_color)


def wing_bones(j, reach=1.0, up=1.0):
    n = j["chest"][1]
    for s, e in SIDES:
        root = n + V(s * 0.07, 0.12, 0.11)
        j["wing" + e] = ("chest", root)
        j["wing2" + e] = ("wing" + e, root + V(s * 0.42 * reach, 0.42 * up, 0.16))
    return j


def wings(m, skin, membrane, reach=1.0, up=1.0, thick=1.0):
    g = m.group("wing", "skin", k=0.012, res=0.014, keep=0.3)
    for s, e in SIDES:
        root, wrist = m.pos["wing" + e], m.pos["wing2" + e]
        g.add(cone(root, wrist, 0.045 * thick, 0.03 * thick), "wing" + e, skin)
        ends = [(1.25, 0.55, 0.22), (1.35, -0.1, 0.3), (1.0, -0.62, 0.34), (0.5, -0.85, 0.3)]
        fingers = []
        for x, y, z in ends:
            tip = root + V(s * x * reach, y * up, z)
            mid = wrist * 0.5 + tip * 0.5 + V(s * 0.09, 0.14 * up, 0.04)
            line = [((1 - t) ** 2)[..., None] * wrist + (2 * t * (1 - t))[..., None] * mid + (t ** 2)[..., None] * tip
                    for t in [np.linspace(0, 1, 13)]][0]
            for i in range(12):
                r = lambda q: (0.022 * (1 - q / 12) + 0.005) * thick
                g.add(cone(line[i], line[i + 1], r(i), r(i + 1)), "wing2" + e, skin)
            fingers.append(line)
        g.add(cone(wrist, wrist + V(s * 0.02, 0.16, -0.05), 0.02 * thick, 0.002), "wing2" + e, BONE)
        base = np.linspace(root, root + V(s * 0.06, -0.55 * up, 0.12), 13)
        strips = [(fingers[i], fingers[i + 1], False) for i in range(3)] + [(fingers[3], base, True)]
        for a, b, inner in strips:
            n = 11
            pts, w = [], []
            for i in range(13):
                for k in range(n):
                    u = k / (n - 1)
                    t = i / 12 * (1 - 0.3 * np.sin(np.pi * u)) * 12
                    lo = min(int(t), 11)
                    fr = t - lo
                    pa = a[lo] * (1 - fr) + a[lo + 1] * fr
                    pb = b[lo] * (1 - fr) + b[lo + 1] * fr
                    pts.append(pa * (1 - u) + pb * u + V(0, 0, 0.05 * np.sin(np.pi * u)))
                    w.append(1 - u if inner else 1.0)
            tris = [q for i in range(12) for k in range(n - 1)
                    for q in ((i * n + k, i * n + k + 1, (i + 1) * n + k), (i * n + k + 1, (i + 1) * n + k + 1, (i + 1) * n + k))]
            w = np.array(w)
            m.surface(pts, tris, {"wing2" + e: w, "wing" + e: 1 - w}, membrane, "leather")


def veins(m, color, strength, lines, r=0.007):
    """Светящиеся трещины: ломаные линии по телу."""
    g = m.group("veins", k=0.004, res=0.009, keep=0.5, glow=(*color, strength))
    for bone, pts in lines:
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            g.add(cone(a, b, r * (1 - 0.12 * i), r * (0.88 - 0.12 * i)), bone, color)


def chest_cracks(m, bulk, depth):
    """Точки трещин на груди перед телом."""
    c = m.pos["chest"]
    z = -depth * bulk
    out = []
    for s in (-1, 1):
        out.append(("chest", [c + V(0, 0.05, z - 0.012), c + V(s * 0.05, 0.09, z), c + V(s * 0.075, 0.15, z + 0.02), c + V(s * 0.13, 0.17, z + 0.06)]))
        out.append(("chest", [c + V(0, 0.03, z - 0.01), c + V(s * 0.045, -0.02, z), c + V(s * 0.04, -0.09, z + 0.01), c + V(s * 0.09, -0.13, z + 0.04)]))
    return out


def sword(m, bone, grip, d, length, width, glow, col=STEEL):
    """Пылающий меч: тёмная рукоять и светящееся лезвие."""
    d = unit(d)
    rot = basis(d, (1, 0, 0))
    g = m.group("metal", k=0.008, res=0.01)
    g.add(cone(grip - d * 0.12, grip + d * 0.12, 0.018, 0.018), bone, (0.12, 0.07, 0.06))
    g.add(ell(grip - d * 0.14, V(0.03, 0.03, 0.03)), bone, col)
    side = rot[2]
    for s in (-1, 1):
        g.add(cone(grip + d * 0.13, grip + d * 0.18 + side * s * 0.13, 0.026, 0.01), bone, col)
    b = m.group("blade", k=0.0, res=0.012, keep=0.5, glow=glow)
    b.add(crystal_flat(grip + d * 0.13, grip + d * (0.13 + length), width, rot), bone, glow[:3])


def crystal_flat(a, b, w, rot):
    length = np.linalg.norm(b - a)

    def f(p):
        q = (p - a) @ rot.T
        t = q[:, 1] / length
        wave = 0.12 * w * np.sin(t * 26)
        width = w * np.where(t < 0.8, 1 - 0.25 * t, (1 - t) / 0.2 * 0.8)
        return np.maximum((np.abs(q[:, 0]) * 2.6 + np.abs(q[:, 2] + wave) - width) * 0.36, -q[:, 1])
    return f


# --- Обычные враги ---

def thug():
    """Культист с дубиной из костей."""
    m = Model("thug", cape_bones(skeleton(hunch=0.12), 0.9), 1.0)
    coat = (0.2, 0.17, 0.2)
    s = m.group("skin", k=0.025, bump=0.002, bump_freq=16)
    body(m, s, (0.52, 0.45, 0.42), dark=(0.42, 0.36, 0.34), torso=False)
    head(m, s, (0.55, 0.47, 0.44), (1.0, 0.12, 0.1), mouth=0.012, teeth=True)
    robe(m, coat, (0.25, 0.13, 0.07), bottom=0.42, wide=0.25)
    hood(m, (0.26, 0.05, 0.07))
    cape(m, (0.24, 0.04, 0.06), 0.3, 0.9)
    b = m.group("leather", k=0.01, res=0.011)
    for x, e in SIDES:
        k, a = m.pos["shin" + e], m.pos["foot" + e]
        b.add(cone(k * 0.6 + a * 0.4, a, 0.064, 0.05), "shin" + e, (0.16, 0.1, 0.07))
        b.add(cone(a + V(0, -0.045, 0.03), a + V(x * 0.02, -0.055, -0.16), 0.055, 0.044), "foot" + e, (0.16, 0.1, 0.07))
    w = m.pos["hand_r"] + V(0, -0.055, -0.03)
    g = m.group("bone", k=0.004, res=0.008, keep=0.5)
    d = unit(V(0.05, 0.35, -1))
    g.add(cone(w - d * 0.12, w + d * 0.42, 0.017, 0.03), "hand_r", (0.35, 0.22, 0.13))
    for i in range(9):
        root = w + d * (0.24 + 0.022 * i)
        out = basis(d)[0] * np.cos(i * 2.2) + basis(d)[2] * np.sin(i * 2.2)
        g.add(cone(root, root + out * 0.085, 0.012, 0.001), "hand_r", BONE)
    return m


def pyro():
    """Огненный колдун в мантии."""
    m = Model("pyro", cape_bones(skeleton()), 1.08)
    s = m.group("skin", k=0.022, bump=0.004, bump_freq=18)
    body(m, s, (0.2, 0.09, 0.07), limb=0.85, torso=False)
    head(m, s, (0.24, 0.1, 0.07), (1.0, 0.55, 0.08), mouth=0.014)
    robe(m, (0.42, 0.09, 0.03), (0.5, 0.3, 0.08), bottom=0.05, wide=0.34, folds=11)
    hood(m, (0.3, 0.05, 0.03))
    horns(m, [(0.06, 0.15, -0.03), (0.17, 0.2, -0.02), (0.17, 0.33, -0.05), (0.1, 0.4, -0.1)], 0.02, (0.12, 0.06, 0.05))
    pauldron(m, (0.4, 0.25, 0.09), 0.85)
    p = m.pos
    fire = m.group("fire", k=0.03, res=0.01, keep=0.5, glow=(1.0, 0.36, 0.05, 6.0))
    for x, e in SIDES:
        h = p["hand" + e] + V(0, -0.06, -0.02)
        fire.add(ell(h, V(0.055, 0.05, 0.055)), "hand" + e, (1, 0.4, 0))
        for i in range(5):
            a = i * 1.26
            fire.add(cone(h + V(np.cos(a), 0, np.sin(a)) * 0.03, h + V(np.cos(a + 0.6) * 0.05, 0.1 + 0.05 * (i % 3), np.sin(a + 0.6) * 0.05), 0.024, 0.002), "hand" + e, (1, 0.4, 0))
    veins(m, (1.0, 0.36, 0.05), 5.0, chest_cracks(m, 1.0, 0.142))
    return m


def runner():
    """Тощий упырь с длинными когтями."""
    j = skeleton(sh=0.18, hunch=0.75, arm=1.22, crouch=0.8, spread=1.25)
    m = Model("runner", j, 1.05)
    col = (0.3, 0.42, 0.5)
    s = m.group("skin", k=0.02, bump=0.004, bump_freq=16)
    body(m, s, col, bulk=0.82, limb=0.78, dark=(0.2, 0.28, 0.36), hands=1.25)
    head(m, s, col, (0.2, 0.85, 1.0), 1.1, jaw=1.1, snout=0.02, ears=1.3, mouth=0.024, teeth=True, eye_size=1.3)
    claws(m, 0.13)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    p = m.pos
    for i in range(9):
        t = i / 8
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.07 + 0.04 * np.sin(t * 3), 0.09 * (1 - 0.3 * t))
        b.add(cone(at, at + V(0, 0.09, 0.07) * (0.6 + np.sin(t * 3.1)), 0.016, 0.001), "chest" if t > 0.5 else "spine", (0.55, 0.62, 0.62))
    veins(m, (0.1, 0.7, 1.0), 4.0, [
        ("arm" + e, [p["arm" + e] + V(x * 0.05, 0.02, -0.03), p["arm" + e] * 0.6 + p["fore" + e] * 0.4 + V(x * 0.04, 0, -0.02), p["fore" + e] + V(x * 0.036, 0, -0.01)]) for x, e in SIDES], 0.008)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.05, 0), p["hips"] + V(0, -0.3, 0), 0.13, 0.17, 7, 0.03, 1.1, 0.09), "skirt", (0.1, 0.13, 0.2))
    return m


def brute():
    """Огр в цепях и железе."""
    m = Model("brute", skeleton(sh=0.29, hunch=0.35, arm=1.18, spread=1.6, crouch=0.35), 1.45)
    col = (0.3, 0.42, 0.22)
    s = m.group("skin", k=0.035, res=0.013, bump=0.005, bump_freq=12)
    body(m, s, col, bulk=1.45, limb=1.5, dark=(0.24, 0.33, 0.18), hands=1.15)
    s.add(ell(m.pos["spine"] + V(0, -0.02, -0.07), V(0.2, 0.17, 0.17)), "spine", (0.38, 0.47, 0.28))
    head(m, s, col, (0.6, 1.0, 0.2), 1.25, jaw=1.55, ears=0.8, mouth=0.018, teeth=True)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    o = m.pos["head"]
    for x, _ in SIDES:
        for f in curve([o + V(x * 0.05, 0.0, -0.12), o + V(x * 0.085, 0.02, -0.17), o + V(x * 0.08, 0.1, -0.16)], 0.017, 0.002, 6):
            b.add(f, "head", BONE)
    pauldron(m, (0.3, 0.27, 0.25), 1.7, 3)
    iron = m.group("metal", k=0.008, res=0.01)
    for x, e in SIDES:
        f, w = m.pos["fore" + e], m.pos["hand" + e]
        iron.add(cone(f * 0.45 + w * 0.55, w * 0.95 + f * 0.05, 0.082, 0.068), "fore" + e, (0.28, 0.26, 0.25))
    c = m.pos["chest"]
    for i in range(15):
        t = i / 14
        at = c + V(-0.24 + 0.46 * t, 0.2 - 0.4 * t, -0.17 - 0.1 * np.sin(t * np.pi))
        iron.add(ell(at, V(0.03, 0.017, 0.013), basis(V(0.7, 0.7 if i % 2 else -0.7, 0))), "chest" if t < 0.6 else "spine", (0.4, 0.38, 0.36))
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(m.pos["hips"] + V(0, 0.06, 0), m.pos["hips"] + V(0, -0.38, 0), 0.2, 0.28, 8, 0.03, 1.1, 0.08), "skirt", (0.24, 0.15, 0.09))
    return m


# --- Большие твари ---

def knight():
    """Адский рыцарь с пылающим мечом, около 2.9 м."""
    m = Model("knight", cape_bones(skeleton(sh=0.25, spread=1.35)), 1.5)
    dark, edge = (0.3, 0.29, 0.35), (0.55, 0.4, 0.28)
    p = m.pos
    g = m.group("metal", k=0.012, res=0.011, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.05, 0), V(0.225, 0.22, 0.17)), "chest", dark)
    g.add(cone(p["chest"] + V(0, 0.18, -0.13), p["spine"] + V(0, 0, -0.17), 0.05, 0.025), "chest", dark, 0.05)
    for i in range(4):
        g.add(box(p["spine"] + V(0, 0.07 - i * 0.055, 0), V(0.175 - i * 0.004, 0.036, 0.135), 0.03), "spine", np.array(dark) * (1.0 + 0.25 * (i % 2)), 0.004)
    g.add(box(p["hips"] + V(0, 0.03, 0), V(0.18, 0.045, 0.14), 0.03), "hips", edge)
    for a in range(8):
        ang = a * np.pi / 4 + 0.39
        at = p["hips"] + V(np.cos(ang) * 0.175, -0.13, np.sin(ang) * 0.145)
        g.add(box(at, V(0.066, 0.15, 0.016), 0.012, np.array([[np.sin(ang), 0, -np.cos(ang)], [0, 1, 0], [np.cos(ang), 0, np.sin(ang)]])), "skirt", np.array(dark) * 1.15, 0.004)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        g.add(cone(a, f, 0.075, 0.062), "arm" + e, dark)
        g.add(ell(f, V(0.075, 0.07, 0.075)), "fore" + e, edge)
        g.add(cone(f * 0.8 + w * 0.2, w, 0.066, 0.082), "fore" + e, dark)
        g.add(ell(w + V(0, -0.05, -0.02), V(0.05, 0.07, 0.06)), "hand" + e, dark)
        for i in range(4):
            g.add(cone(w + V(-x * 0.01, -0.1, -0.05 + i * 0.026), w + V(-x * 0.05, -0.12, -0.05 + i * 0.026), 0.018, 0.015), "hand" + e, edge, 0.004)
        g.add(cone(t, k, 0.11, 0.075), "thigh" + e, dark)
        g.add(ell(k + V(0, 0, -0.03), V(0.075, 0.09, 0.07)), "shin" + e, edge)
        g.add(cone(k + V(0, -0.02, -0.05), k + V(0, 0.08, -0.17), 0.03, 0.003), "shin" + e, edge)
        g.add(cone(k, an, 0.075, 0.062), "shin" + e, dark)
        g.add(cone(an + V(0, -0.04, 0.04), an + V(x * 0.02, -0.055, -0.19), 0.066, 0.035), "foot" + e, dark)
    o = p["head"]
    g.add(ell(o + V(0, 0.09, 0), V(0.095, 0.125, 0.115)), "head", dark)
    g.add(cone(o + V(0, 0.06, -0.07), o + V(0, -0.03, -0.1), 0.06, 0.025), "head", dark)
    g.add(cone(o + V(0, 0.22, 0.06), o + V(0, 0.09, -0.12), 0.014, 0.012), "head", edge, 0.006)
    g.add(cone(p["neck"], o, 0.09, 0.08), "neck", dark)
    slit = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(1.0, 0.35, 0.05, 7.0))
    for x, e in SIDES:
        g.cut(ell(o + V(x * 0.042, 0.088, -0.11), V(0.034, 0.011, 0.04), basis(V(-x * 0.3, 1, 0))), 0.004)
        slit.add(ell(o + V(x * 0.042, 0.088, -0.082), V(0.03, 0.01, 0.014)), "head", (1, 0.4, 0))
        for i in range(3):
            g.cut(cone(o + V(x * (0.012 + 0.014 * i), 0.03, -0.14), o + V(x * (0.012 + 0.014 * i), -0.005, -0.14), 0.0045, 0.0045), 0.002)
    horns(m, [(0.08, 0.14, 0), (0.24, 0.15, 0.02), (0.27, 0.32, -0.04), (0.19, 0.45, -0.14)], 0.032, (0.3, 0.22, 0.18))
    pauldron(m, edge, 1.45, 3, spike_color=(0.3, 0.28, 0.3))
    cape(m, (0.35, 0.03, 0.04), 0.4, 1.3, rag=0.25, back=0.17)
    veins(m, (1.0, 0.32, 0.04), 5.0, chest_cracks(m, 1.0, 0.172), 0.008)
    sword(m, "hand_r", p["hand_r"] + V(-0.03, -0.09, -0.02), V(0.05, 0.5, -1), 0.95, 0.075, (1.0, 0.4, 0.06, 5.0))
    return m


def golem():
    """Ледяной голем, около 3.7 м."""
    m = Model("golem", skeleton(sh=0.36, hunch=0.3, arm=1.3, spread=1.9, crouch=0.3), 1.95)
    p = m.pos
    rock, ice = (0.32, 0.39, 0.5), (0.5, 0.75, 0.9)
    g = m.group("stone", k=0.03, res=0.014, bump=0.016, bump_freq=8, keep=0.35)
    rng = np.random.RandomState(4)

    def boulder(at, r, bone, col=rock):
        q = basis(rng.randn(3))
        g.add(box(at, V(r, r * 0.85, r * 0.9), r * 0.45, q), bone, np.array(col) * rng.uniform(0.8, 1.25))
    boulder(p["chest"] + V(0, 0.08, 0.02), 0.27, "chest")
    boulder(p["chest"] + V(0.14, 0.12, 0.03), 0.21, "chest")
    boulder(p["chest"] + V(-0.14, 0.12, 0.03), 0.21, "chest")
    boulder(p["spine"], 0.18, "spine")
    boulder(p["hips"], 0.19, "hips")
    boulder(p["head"] + V(0, 0.03, -0.03), 0.105, "head")
    g.add(cone(p["head"] + V(-0.08, 0.1, -0.11), p["head"] + V(0.08, 0.1, -0.11), 0.035, 0.035), "head", rock)
    boulder(p["head"] + V(0, -0.05, -0.08), 0.075, "head")
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        boulder(a, 0.16, "arm" + e)
        boulder(a * 0.4 + f * 0.6, 0.11, "arm" + e)
        boulder(f * 0.75 + w * 0.25, 0.14, "fore" + e)
        boulder(w, 0.15, "fore" + e)
        boulder(w + V(0, -0.12, -0.05), 0.14, "hand" + e)
        for i in range(3):
            g.add(cone(w + V((i - 1) * 0.08, -0.2, -0.1), w + V((i - 1) * 0.085, -0.29, -0.06), 0.045, 0.03), "hand" + e, rock, 0.01)
        boulder(t * 0.6 + k * 0.4, 0.16, "thigh" + e)
        boulder(k, 0.12, "shin" + e)
        boulder(k * 0.6 + an * 0.4, 0.13, "shin" + e)
        boulder(an + V(0, -0.02, -0.04), 0.13, "foot" + e)
    c = m.group("ice", k=0.0, res=0.011, keep=0.4)
    for i in range(17):
        ang = -0.25 + i / 16 * (np.pi + 0.5)
        root = p["chest"] + V(np.cos(ang) * 0.24, 0.1 + 0.1 * np.sin(ang), 0.12 + 0.06 * (i % 3))
        d = unit(V(np.cos(ang) * 0.8, 0.9, 0.35 + 0.3 * (i % 2)))
        c.add(crystal(root, root + d * rng.uniform(0.25, 0.55), rng.uniform(0.035, 0.065)), "chest", np.array(ice) * rng.uniform(0.8, 1.1))
    for x, e in SIDES:
        for i in range(5):
            root = p["fore" + e] * (1 - i / 5) + p["hand" + e] * i / 5 + V(x * 0.09, 0, 0.02)
            c.add(crystal(root, root + V(x * 0.2, 0.13, 0.05), 0.035), "fore" + e, ice)
        for i in range(3):
            root = p["head"] + V(x * (0.03 + 0.035 * i), 0.1, 0.02)
            c.add(crystal(root, root + V(x * 0.09 * (i + 0.4), 0.2 - 0.04 * i, 0.03), 0.026), "head", ice)
    e = m.group("eyes", res=0.008, keep=0.6, k=0.01, glow=(0.35, 0.85, 1.0, 6.0))
    for x, _ in SIDES:
        e.add(ell(p["head"] + V(x * 0.047, 0.055, -0.125), V(0.024, 0.014, 0.025)), "head", (0.4, 0.9, 1))
    e.add(ell(p["chest"] + V(0, 0.06, -0.24), V(0.055, 0.075, 0.05)), "chest", (0.4, 0.9, 1))
    veins(m, (0.35, 0.85, 1.0), 4.0, chest_cracks(m, 1.0, 0.262), 0.014)
    return m


def storm():
    """Грозовой призрак: парит над землёй, около 2.8 м."""
    j = cape_bones(skeleton(sh=0.21, arm=1.25))
    m = Model("storm", j, 1.5)
    p = m.pos
    s = m.group("skin", k=0.02, bump=0.004, bump_freq=16)
    skin = (0.5, 0.5, 0.62)
    body(m, s, skin, bulk=0.85, limb=0.75, hands=1.35, feet=False, torso=False)
    head(m, s, skin, (0.85, 0.7, 1.0), 1.05, mouth=0.03, teeth=True, eye_size=1.4)
    robe(m, (0.17, 0.11, 0.3), (0.55, 0.5, 0.2), bottom=-0.05, wide=0.27, folds=13, rag=0.2, drift=0.12)
    hood(m, (0.12, 0.07, 0.22), 1.08)
    claws(m, 0.09)
    cape(m, (0.13, 0.08, 0.25), 0.42, 1.35, rag=0.45)
    pauldron(m, (0.5, 0.44, 0.24), 1.0, 1)
    g = m.group("halo", k=0.004, res=0.01, keep=0.5, glow=(0.62, 0.45, 1.0, 5.0))
    c = p["head"] + V(0, 0.12, 0.17)
    ring = [c + V(np.cos(a), np.sin(a), 0) * 0.27 for a in np.linspace(0, 2 * np.pi, 25)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.009, 0.009), "head", (0.7, 0.5, 1))
    for i in range(9):
        a = i / 9 * 2 * np.pi + np.pi / 2
        d = V(np.cos(a), np.sin(a), 0)
        side = V(-d[1], d[0], 0)
        q = [c + d * 0.27, c + d * 0.33 + side * 0.025, c + d * 0.35 - side * 0.02, c + d * 0.46]
        for u, v in zip(q, q[1:]):
            g.add(cone(u, v, 0.01, 0.006), "head", (0.7, 0.5, 1))
    for x, e in SIDES:
        g.add(ell(p["hand" + e] + V(0, -0.1, -0.07), 0.04), "hand" + e, (0.7, 0.5, 1))
    return m


def beast():
    """Оборотень-переросток, около 3.3 м."""
    j = skeleton(sh=0.29, hunch=0.8, arm=1.4, spread=1.5, crouch=0.9)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.1))
    j["tail2"] = ("tail", h + V(0, -0.12, 0.38))
    m = Model("beast", j, 2.15)
    p = m.pos
    fur, dark = (0.34, 0.25, 0.22), (0.24, 0.18, 0.17)
    s = m.group("skin", k=0.035, res=0.013, bump=0.007, bump_freq=16)
    body(m, s, (0.42, 0.29, 0.25), bulk=1.3, limb=1.25, dark=dark, hands=1.45)
    head(m, s, (0.36, 0.26, 0.23), (1.0, 0.75, 0.1), 1.45, jaw=1.15, snout=0.075, ears=1.4, mouth=0.024, teeth=True, eye_size=1.1)
    claws(m, 0.17, 0.014, (0.85, 0.8, 0.7))
    f = m.group("fur", "cloth", k=0.012, res=0.012, keep=0.3)
    rng = np.random.RandomState(8)
    for i in range(110):
        t = rng.rand()
        a = p["hips"] * (1 - t) + (p["head"] + V(0, 0.1, 0.02)) * t
        ang = rng.uniform(-1.5, 1.5)
        r = 0.09 + 0.09 * np.sin(np.pi * min(t * 1.15, 1))
        root = a + V(np.sin(ang) * r * 1.25, np.cos(ang) * r * 0.7 + 0.01, 0.05 + 0.04 * np.cos(ang))
        d = V(np.sin(ang) * 0.6, 0.35 + 0.3 * t, 0.75)
        ln = rng.uniform(0.1, 0.2) * (0.6 + 0.8 * np.sin(np.pi * min(t, 0.95)))
        f.add(cone(root - d * 0.03, root + unit(d) * ln, 0.036, 0.003), "head" if t > 0.88 else "chest" if t > 0.45 else "spine" if t > 0.2 else "hips", np.array(fur) * rng.uniform(0.6, 1.3))
    for x, e in SIDES:
        for i in range(12):
            u = rng.rand()
            root = p["fore" + e] * (1 - u * 0.7) + p["hand" + e] * u * 0.7 + V(x * 0.03, 0, 0.03)
            f.add(cone(root, root + V(x * 0.07, 0.03, 0.12), 0.03, 0.003), "fore" + e, np.array(fur) * rng.uniform(0.6, 1.2))
    a, b = p["tail"], p["tail2"]
    f.add(cone(a, b, 0.05, 0.065), "tail", fur)
    f.add(cone(b, b + V(0, 0.03, 0.36), 0.065, 0.006), "tail2", dark)
    veins(m, (1.0, 0.25, 0.08), 3.5, [("chest", [p["chest"] + V(x * 0.03, 0.13 - i * 0.06, -0.2 + 0.01 * i), p["chest"] + V(x * 0.15, 0.17 - i * 0.06, -0.15 + 0.01 * i)]) for x, _ in SIDES for i in range(3)], 0.009)
    return m


# --- Босс: три облика ---

def boss1():
    """Кровавый граф: доспех, корона, плащ. Около 3.8 м."""
    m = Model("boss1", cape_bones(skeleton(sh=0.225, spread=1.2)), 2.0)
    p = m.pos
    s = m.group("skin", k=0.022)
    pale = (0.68, 0.6, 0.62)
    body(m, s, pale, hands=1.25, torso=False)
    head(m, s, pale, (1.0, 0.05, 0.08), 1.05, ears=1.3, mouth=0.013, teeth=True, eye_size=1.2)
    claws(m, 0.12, 0.009, (0.12, 0.05, 0.06))
    robe(m, (0.13, 0.05, 0.08), (0.55, 0.4, 0.14), bottom=0.1, wide=0.33, bulk=1.05, folds=12)
    g = m.group("metal", k=0.01, res=0.01)
    gold, dark = (0.62, 0.44, 0.16), (0.2, 0.08, 0.1)
    g.add(ell(p["chest"] + V(0, 0.05, -0.012), V(0.195, 0.185, 0.152)), "chest", dark)
    g.cut(ell(p["neck"] + V(0, 0.03, 0), V(0.1, 0.09, 0.1)), 0.01)
    for x, e in SIDES:
        for f in curve([p["chest"] + V(x * 0.02, -0.1, -0.15), p["chest"] + V(x * 0.13, 0, -0.17), p["chest"] + V(x * 0.09, 0.19, -0.1)], 0.012, 0.009, 7):
            g.add(f, "chest", gold, 0.004)
        fr, w = p["fore" + e], p["hand" + e]
        g.add(cone(fr * 0.7 + w * 0.3, w, 0.068, 0.096), "fore" + e, dark)
        g.cut(ell(w + unit(w - fr) * 0.06, 0.08), 0.006)
    o = p["head"]
    for i in range(11):
        a = i / 11 * 2 * np.pi - np.pi / 2
        root = o + V(np.cos(a) * 0.083, 0.15, np.sin(a) * 0.1)
        tall = 0.2 if i % 2 == 0 else 0.11
        nxt = o + V(np.cos(a + 0.571) * 0.083, 0.15, np.sin(a + 0.571) * 0.1)
        g.add(cone(root, nxt, 0.014, 0.014), "head", gold, 0.004)
        g.add(cone(root, root + V(np.cos(a) * 0.045, tall, np.sin(a) * 0.045), 0.014, 0.002), "head", gold, 0.004)
    c = m.group("collar", "cloth", k=0.01, res=0.012, keep=0.4)
    for i in range(15):
        a = np.pi * (0.02 + i / 14 * 0.96)
        d = V(np.cos(a), 0, np.sin(a))
        root = p["neck"] + d * 0.12 + V(0, -0.03, 0)
        c.add(cone(root, root + d * 0.12 + V(0, 0.2 + 0.1 * np.sin(a), 0), 0.026, 0.017), "chest", (0.42, 0.02, 0.06) if i % 2 else (0.3, 0.01, 0.04))
    hair = m.group("hair", "cloth", k=0.02, res=0.011)
    for i in range(16):
        a = np.pi * (i / 15)
        root = o + V(np.cos(a) * 0.066, 0.13, 0.02 + np.sin(a) * 0.055)
        hair.add(cone(root, root + V(np.cos(a) * 0.03, -0.25 - 0.05 * (i % 3), 0.05), 0.026, 0.006), "head", (0.75, 0.73, 0.76), 0.012)
    hair.add(ell(o + V(0, 0.13, 0.02), V(0.082, 0.07, 0.09)), "head", (0.75, 0.73, 0.76))
    pauldron(m, dark, 1.3, 2, spike_color=gold)
    cape(m, (0.4, 0.015, 0.05), 0.5, 1.42, rag=0.1, back=0.17)
    gem = m.group("eyes")
    gem.add(ell(p["chest"] + V(0, 0.08, -0.16), V(0.032, 0.045, 0.02)), "chest", (1, 0, 0.1))
    return m


def boss2():
    """Крылатый демон, около 5.5 м."""
    j = wing_bones(skeleton(sh=0.29, hunch=0.22, arm=1.15, spread=1.45, crouch=0.35), 1.15, 1.1)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, -0.02, 0.1))
    j["tail2"] = ("tail", h + V(0, -0.35, 0.45))
    m = Model("boss2", j, 2.8)
    p = m.pos
    red, dark = (0.42, 0.07, 0.06), (0.16, 0.05, 0.06)
    s = m.group("skin", k=0.03, res=0.0125, bump=0.005, bump_freq=14)
    body(m, s, red, bulk=1.32, limb=1.32, dark=dark, hands=1.2)
    head(m, s, red, (1.0, 0.7, 0.1), 1.2, jaw=1.25, ears=1.5, mouth=0.026, teeth=True, eye_size=1.2)
    claws(m, 0.13, 0.013, (0.1, 0.07, 0.07))
    horns(m, [(0.05, 0.16, -0.02), (0.26, 0.26, 0.1), (0.36, 0.05, 0.02), (0.22, -0.06, -0.2), (0.3, 0.08, -0.32)], 0.042, (0.2, 0.15, 0.13), 1.2)
    wings(m, dark, (0.33, 0.04, 0.05), 1.15, 1.1)
    for f in curve([p["tail"], p["tail"] + V(0, -0.25, 0.2), p["tail2"]], 0.065, 0.04, 6):
        s.add(f, "tail", dark)
    for f in curve([p["tail2"], p["tail2"] + V(0, -0.2, 0.3), p["tail2"] + V(0, 0.05, 0.6)], 0.04, 0.015, 7):
        s.add(f, "tail2", dark)
    b = m.group("bone", k=0.004, res=0.009, keep=0.5)
    b.add(crystal(p["tail2"] + V(0, 0.03, 0.57), p["tail2"] + V(0, 0.2, 0.78), 0.055), "tail2", (0.2, 0.15, 0.13))
    for i in range(8):
        t = i / 7
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.02, 0.15)
        b.add(cone(at, at + V(0, 0.08, 0.13), 0.025, 0.002), "chest" if t > 0.5 else "spine", (0.2, 0.15, 0.13))
    pauldron(m, (0.16, 0.1, 0.11), 1.45, 3, spike_color=(0.25, 0.18, 0.16))
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.05, 0), p["hips"] + V(0, -0.5, 0), 0.18, 0.25, 9, 0.035, 1.1, 0.15), "skirt", (0.12, 0.03, 0.05))
    g = m.group("metal", k=0.008, res=0.01)
    g.add(belt(p["hips"] + V(0, 0.05, 0), 0.205, 0.17, 0.035), "hips", (0.5, 0.35, 0.14))
    lines = chest_cracks(m, 1.32, 0.137)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        lines.append(("arm" + e, [a + V(x * 0.05, 0, -0.08), a * 0.5 + f * 0.5 + V(x * 0.02, 0, -0.075), f + V(x * 0.03, 0.02, -0.05)]))
        lines.append(("fore" + e, [f + V(x * 0.04, 0, -0.045), f * 0.5 + w * 0.5 + V(x * 0.02, 0, -0.058), w + V(0, 0.02, -0.036)]))
        t, k = p["thigh" + e], p["shin" + e]
        lines.append(("thigh" + e, [t + V(x * 0.03, -0.06, -0.12), t * 0.5 + k * 0.5 + V(x * 0.02, 0, -0.105), k + V(0, 0.04, -0.075)]))
    veins(m, (1.0, 0.38, 0.05), 5.0, lines, 0.009)
    return m


def boss3():
    """Древний ужас: четыре руки, череп, пылающее ядро. Около 8 м."""
    j = wing_bones(skeleton(sh=0.36, hunch=0.42, arm=1.3, spread=1.8, crouch=0.5), 1.5, 1.35)
    for s, e in SIDES:
        a = j["chest"][1] + V(s * 0.24, -0.02, -0.03)
        j["arm2" + e] = ("chest", a)
        j["fore2" + e] = ("arm2" + e, a + V(s * 0.26, -0.18, -0.02))
        j["hand2" + e] = ("fore2" + e, a + V(s * 0.36, -0.2, -0.36))
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.12))
    j["tail2"] = ("tail", h + V(0, -0.35, 0.6))
    m = Model("boss3", j, 3.7)
    p = m.pos
    black, ash = (0.25, 0.17, 0.23), (0.36, 0.23, 0.28)
    s = m.group("skin", k=0.035, res=0.0135, bump=0.009, bump_freq=12)
    body(m, s, black, bulk=1.55, limb=1.6, dark=ash, hands=1.15)
    # Вторая пара рук
    for x, e in SIDES:
        a, f, w = p["arm2" + e], p["fore2" + e], p["hand2" + e]
        s.add(cone(a, f, 0.085, 0.06), "arm2" + e, black)
        s.add(cone(f, w, 0.065, 0.042), "fore2" + e, ash)
        s.add(ell(w, V(0.05, 0.05, 0.06)), "hand2" + e, ash)
        cl = m.group("bone", k=0.004, res=0.009, keep=0.5)
        for i in range(4):
            r = w + V((i - 1.5) * 0.03, (0.02 if i in (1, 2) else 0), -0.05)
            for q in curve([r, r + V((i - 1.5) * 0.05, 0.06, -0.12), r + V((i - 1.5) * 0.03, -0.06, -0.24)], 0.018, 0.002, 6):
                cl.add(q, "hand2" + e, (0.62, 0.55, 0.48))
    # Череп вместо лица
    skull = m.group("skull", "bone", k=0.018, res=0.01, bump=0.003, bump_freq=18)
    head(m, skull, (0.72, 0.66, 0.56), (1.0, 0.15, 0.35), 1.5, jaw=1.25, snout=0.045, mouth=0.03, teeth=True, eye_size=1.5)
    claws(m, 0.17, 0.018, (0.62, 0.55, 0.48))
    horns(m, [(0.05, 0.16, 0), (0.25, 0.25, 0.08), (0.42, 0.35, 0.05), (0.36, 0.66, -0.1)], 0.045, (0.22, 0.16, 0.17), 1.45)
    g = m.groups["horn"]
    for x, _ in SIDES:
        for shape in ([(0.07, 0.1, 0.03), (0.24, 0.1, 0.12), (0.33, -0.02, 0.0), (0.26, -0.08, -0.15)], [(0.03, 0.18, -0.02), (0.07, 0.34, 0.03), (0.12, 0.42, -0.05)]):
            for q in curve([p["head"] + V(a * x, b, c) * 1.45 for a, b, c in shape], 0.032, 0.002, 10):
                g.add(q, "head", (0.26, 0.19, 0.2))
    wings(m, black, (0.2, 0.03, 0.12), 1.5, 1.35, 1.3)
    b = m.groups["bone"]
    c = p["chest"]
    for x, e in SIDES:
        for i in range(5):  # рёбра наружу вокруг ядра
            y = 0.14 - i * 0.075
            for q in curve([c + V(x * 0.23, y + 0.05, -0.02), c + V(x * 0.25, y + 0.02, -0.2), c + V(x * 0.07, y - 0.02, -0.28 + 0.01 * i)], 0.024, 0.006, 8):
                b.add(q, "chest", (0.62, 0.55, 0.48))
        for i in range(4):
            root = p["arm" + e] + V(x * 0.03 * i, 0.08, (i - 1.5) * 0.06)
            for q in curve([root, root + V(x * 0.1, 0.17, 0.02), root + V(x * 0.05, 0.38 - 0.04 * i, 0.08)], 0.035, 0.002, 6):
                b.add(q, "arm" + e, (0.3, 0.22, 0.24))
    for i in range(10):
        t = i / 9
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.03, 0.17)
        b.add(cone(at, at + V(0, 0.12, 0.2) * (0.6 + np.sin(t * 3)), 0.034, 0.002), "chest" if t > 0.5 else "spine", (0.3, 0.22, 0.24))
    for q in curve([p["tail"], p["tail"] + V(0, -0.3, 0.25), p["tail2"]], 0.1, 0.06, 6):
        s.add(q, "tail", black)
    for q in curve([p["tail2"], p["tail2"] + V(0, -0.25, 0.4), p["tail2"] + V(0, 0.15, 0.8)], 0.06, 0.012, 7):
        s.add(q, "tail2", black)
    core = m.group("core", k=0.03, res=0.012, keep=0.5, glow=(1.0, 0.12, 0.3, 7.0))
    core.add(ell(c + V(0, 0.02, -0.19), V(0.095, 0.13, 0.06)), "chest", (1, 0.1, 0.3))
    lines = []
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        lines.append(("arm" + e, [a + V(x * 0.06, 0, -0.1), a * 0.5 + f * 0.5 + V(x * 0.02, 0, -0.095), f + V(x * 0.03, 0.02, -0.066)]))
        lines.append(("fore" + e, [f + V(x * 0.04, 0, -0.06), f * 0.5 + w * 0.5 + V(x * 0.02, 0, -0.07), w + V(0, 0.02, -0.046)]))
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        lines.append(("thigh" + e, [t + V(x * 0.03, -0.06, -0.145), t * 0.5 + k * 0.5 + V(x * 0.03, 0, -0.13), k + V(0, 0.04, -0.092)]))
        lines.append(("shin" + e, [k + V(0, -0.04, -0.082), k * 0.5 + an * 0.5 + V(x * 0.02, 0, -0.07), an + V(0, 0.04, -0.055)]))
    veins(m, (1.0, 0.12, 0.3), 5.5, lines, 0.011)
    halo = m.group("core")
    o = p["head"] + V(0, 0.3, 0.32)
    for i in range(14):
        a = i / 14 * 2 * np.pi
        d = V(np.cos(a), np.sin(a), 0)
        halo.add(crystal(o + d * 0.46, o + d * (0.6 + 0.12 * (i % 2)), 0.022), "head", (1, 0.1, 0.3), 0)
    return m


# --- Руки вампира для вида от первого лица ---

def arms():
    out = []
    for s, e in ((-1, "l"), (1, "r")):
        for fist in ((False, True) if s > 0 else (False,)):
            name = f"arm_{e}" + ("_grip" if fist else "")
            # Рука вытянута вперёд, запястье в начале координат.
            m = Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
            g = m.group("skin", k=0.014, res=0.0032, bump=0.0006, bump_freq=60, keep=0.2)
            skin, joint = (0.74, 0.68, 0.7), (0.62, 0.53, 0.57)
            nail = m.group("bone", k=0.002, res=0.0024, keep=0.4)
            g.add(cone((0, -0.005, 0.12), (0, 0, 0), 0.036, 0.027), "hand", skin)
            g.add(ell((0, 0, -0.05), (0.042, 0.017, 0.05)), "hand", skin)
            for i in range(4):
                x = (i - 1.5) * 0.021 * s * -1
                ln = (0.9, 1.05, 1.0, 0.8)[i]
                pts = [V(x, 0.004, -0.085)]
                bend = (0.0, 1.2, 2.5) if fist else (0.1, 0.55, 1.0)
                for seg, ang in zip((0.043, 0.03, 0.023), bend):
                    pts.append(pts[-1] + V(x * (0 if fist else 0.25), -np.sin(ang) * seg * ln, -np.cos(ang) * seg * ln))
                g.add(cone(V(x * 0.6, 0.007, -0.02), pts[0], 0.007, 0.0095), "hand", skin, 0.008)
                for q, (a, b) in enumerate(zip(pts, pts[1:])):
                    g.add(cone(a, b, 0.0098 - 0.0012 * q, 0.0088 - 0.0014 * q), "hand", skin, 0.004)
                    g.add(ell(b, 0.0092 - 0.0014 * q), "hand", joint, 0.004)
                d = unit(pts[-1] - pts[-2])
                tip = pts[-1] - d * 0.006
                nail.add(cone(tip, tip + d * 0.02, 0.0062, 0.0042), "hand", (0.16, 0.05, 0.07))
                nail.add(cone(tip + d * 0.02, tip + d * 0.036 + V(0, -0.008, 0), 0.0042, 0.0006), "hand", (0.16, 0.05, 0.07))
            t0 = V(-0.032 * s, -0.004, -0.03)
            t1 = t0 + (V(-0.012 * s, -0.034, -0.028) if fist else V(-0.03 * s, -0.012, -0.03))
            t2 = t1 + (V(0.03 * s, -0.018, -0.012) if fist else V(-0.008 * s, -0.012, -0.034))
            g.add(cone(t0, t1, 0.014, 0.011), "hand", skin)
            g.add(cone(t1, t2, 0.011, 0.0085), "hand", skin, 0.004)
            d = unit(t2 - t1)
            nail.add(cone(t2, t2 + d * 0.028, 0.0064, 0.0008), "hand", (0.16, 0.05, 0.07))
            c = m.group("cloth", k=0.012, res=0.0045, bump=0.0018, bump_freq=26, keep=0.3)
            c.add(cone((0, -0.05, 1.1), (0, -0.004, 0.09), 0.1, 0.052), "hand", (0.09, 0.07, 0.11))
            c.cut(cone((0, 0, 0.1), (0, 0.002, 0.0), 0.042, 0.05), 0.004)
            tr = m.group("metal", k=0.003, res=0.0035, keep=0.3)
            ring = [V(np.cos(a) * 0.054, np.sin(a) * 0.054 - 0.004, 0.088) for a in np.linspace(0, 2 * np.pi, 25)]
            for a, b in zip(ring, ring[1:]):
                tr.add(cone(a, b, 0.006, 0.006), "hand", (0.6, 0.42, 0.16))
            out.append(m)
    m = Model("sword", {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
    m.group("metal", k=0.004, res=0.004, keep=0.3)
    m.group("blade", k=0.0, res=0.0055, keep=0.4, glow=(1.0, 0.4, 0.06, 4.0))
    sword(m, "hand", V(0, 0, 0), V(0, 1, 0), 0.85, 0.052, (1.0, 0.4, 0.06, 4.0), (0.3, 0.24, 0.26))
    out.append(m)
    for name, blade, length, width in (("black_blade", (0.7, 0.04, 0.12, 1.2), 0.95, 0.085), ("eclipse_blade", (1.0, 0.13, 0.05, 5.0), 1.1, 0.085)):
        m = Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
        m.group("metal", k=0.004, res=0.004, keep=0.3)
        m.group("blade", k=0.0, res=0.0055, keep=0.4, glow=blade)
        sword(m, "hand", V(0, 0, 0), V(0, 1, 0), length, width, blade, (0.16, 0.12, 0.15))
        out.append(m)
    m = Model("scythe", {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
    pole = m.group("metal", k=0.004, res=0.0055, keep=0.3)
    pole.add(cone((0, -0.5, 0), (0, 0.95, 0), 0.016, 0.019), "hand", (0.14, 0.12, 0.13))
    pole.add(ell((0, 0.95, 0), (0.04, 0.05, 0.04)), "hand", (0.45, 0.42, 0.4))
    edge = m.group("blade", k=0.006, res=0.006, keep=0.4, glow=(0.45, 1.0, 0.7, 2.0))
    for f in curve([V(0, 0.95, 0), V(-0.35, 1.12, 0), V(-0.75, 0.85, 0)], 0.055, 0.004, 14):
        edge.add(f, "hand", (0.45, 1, 0.7))
    out.append(m)
    return out


MONSTERS = [boss3, boss2, beast, golem, knight, boss1, storm, brute, runner, pyro, thug, arms]


def make(name):
    made = globals()[name]()
    for m in made if isinstance(made, list) else [made]:
        m.save(OUT)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or [f.__name__ for f in MONSTERS]
    with Pool(4) as pool:
        pool.map(make, names, chunksize=1)
