"""Кукурузный барон: бородач в железном шлеме, его полевой доспех и титан из початков."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, plate_trim, strap, tufts, wraps
from sculpt import V, Model, basis, belt, bounded, box, cone, ell, skirt, unit

CORN = (0.95, 0.66, 0.1)
HUSK = (0.33, 0.5, 0.13)
DRY = (0.62, 0.52, 0.26)
SHIRT = (0.17, 0.34, 0.22)
BEARD = (0.13, 0.095, 0.08)
SKIN = (0.7, 0.53, 0.42)
IRON = (0.42, 0.42, 0.45)
EYES = (1.0, 0.72, 0.12)
CORN_RES = {"corn_1": 0.0072, "corn_2": 0.0105, "corn_3": 0.0125}
LEAF_RES = {"corn_1": 0.0085, "corn_2": 0.0125, "corn_3": 0.0125}


def cob(m, a, b, r, bone, wrap=4, rows=11, color=CORN, open_=0.55):
    """Початок от a к острию b: ряды зёрен, под ними листья обёртки."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = unit(b - a)
    q = basis(d)
    length = np.linalg.norm(b - a)
    size = np.pi * r / rows
    rings = length / (size * 1.8)
    g = m.group("corn", "bone", k=0.002, res=CORN_RES.get(m.name, 0.009), keep=0.4)

    def f(p):
        """Веретено, на поверхности которого шахматным порядком сидят зёрна."""
        v = (p - a) @ q.T
        t = np.clip(v[:, 1] / length, 0, 1)
        core = r * 0.8 * np.sqrt(np.clip(1 - np.maximum(0, (t - 0.42) / 0.6) ** 2, 0.03, 1)) * (0.8 + 0.2 * np.minimum(t * 5, 1))
        line = t * rings
        around = np.arctan2(v[:, 2], v[:, 0]) / (2 * np.pi) * rows + 0.5 * (np.floor(line) % 2)
        across, along = 2 * (around % 1) - 1, 2 * (line % 1) - 1
        grain = np.sqrt(np.clip((1 - across ** 4) * (1 - along ** 4), 0, 1)) * core * 0.24
        over = np.maximum(v[:, 1] - length, -v[:, 1])
        side = np.hypot(v[:, 0], v[:, 2]) - core - grain
        return np.where(over > 0, np.hypot(np.maximum(side, 0), over), side) * 0.7
    g.add(bounded(f, (a + b) / 2, length / 2 + r), bone, color)
    leaves(m, a, d, r, length, bone, wrap, open_)


def husk(m):
    return m.group("husk", "leather", k=0.004, res=LEAF_RES.get(m.name, 0.01), bump=0.002, bump_freq=30, keep=0.25)


def leaves(m, a, d, r, length, bone, count, open_=0.55, color=HUSK):
    """Листья обёртки вокруг основания початка."""
    g = husk(m)
    q = basis(d)
    for i in range(count):
        ang = i / count * 2 * np.pi + 0.4
        out = q[0] * np.cos(ang) + q[2] * np.sin(ang)
        path = [a - d * r * 0.5, a + d * length * 0.16 + out * r * 1.25, a + d * length * 0.46 + out * r * (1.2 + open_), a + d * length * 0.5 + out * r * (1.6 + 2.2 * open_)]
        blade(g, path, r * 0.62, bone, np.array(color) * (0.8 + 0.4 * (i % 2)), out)


def blade(g, path, width, bone, color, out, n=7, thick=0.16):
    """Плоский лист вдоль дуги."""
    pts = [(1 - t) ** 3 * path[0] + 3 * t * (1 - t) ** 2 * path[1] + 3 * t * t * (1 - t) * path[2] + t ** 3 * path[3] for t in np.linspace(0, 1, n + 1)]
    for i in range(n):
        mid = (pts[i] + pts[i + 1]) / 2
        d = unit(pts[i + 1] - pts[i])
        side = unit(np.cross(d, out))
        t = (i + 0.5) / n
        w = width * (0.55 + 0.9 * np.sin(np.pi * min(t + 0.2, 1))) * (1 - 0.35 * t)
        g.add(ell(mid, V(max(w, 0.008), np.linalg.norm(pts[i + 1] - pts[i]) * 0.78, max(width * thick, 0.006)), np.stack([side, d, np.cross(side, d)])), bone, color, width * 0.14)


def popcorn(m, at, r, bone, seed=1):
    """Лопнувшее зерно: белые клубы и тёмная серёдка."""
    g = m.group("popcorn", "cloth", k=r * 0.12, res=max(0.009, r * 0.13), bump=r * 0.04, bump_freq=6 / max(r, 0.02), keep=0.3)
    rng = np.random.RandomState(seed)
    for i in range(6):
        d = unit(rng.normal(size=3))
        g.add(ell(at + d * r * 0.5, r * rng.uniform(0.42, 0.62)), bone, np.array((0.95, 0.9, 0.76)) * rng.uniform(0.88, 1.05))
    g.add(ell(at, r * 0.36), bone, (0.75, 0.5, 0.12))


def face(m, size, skin_group, beard=0.13, fury=0.0):
    """Лицо человека: тяжёлые брови, густая тёмная борода, короткая стрижка."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    head(m, skin_group, SKIN, EYES, size, jaw=1.18, mouth=0.006 + 0.012 * fury, teeth=fury > 0, ears=0.0, eye_size=0.8 + 0.4 * fury)
    f = m.groups["face"]
    f.add(cone(q(0, 0.09, -0.098), q(0, 0.047, -0.122), 0.0125 * size, 0.0175 * size), "head", SKIN, 0.012)
    b = m.group("beard", "cloth", k=0.012 * size, res=0.0075 * max(size, 1), bump=0.003, bump_freq=34, keep=0.35)
    b.add(ell(q(0, -0.018, -0.052), V(0.06, 0.042, 0.052) * size), "head", BEARD)
    for x, _ in SIDES:
        f.add(ell(q(x * 0.079, 0.075, 0.008), V(0.011, 0.028, 0.019) * size), "head", SKIN, 0.006)
        b.add(cone(q(x * 0.073, 0.095, -0.022), q(x * 0.062, 0.01, -0.045), 0.0125 * size, 0.024 * size), "head", BEARD)
        b.add(cone(q(x * 0.062, 0.01, -0.045), q(x * 0.02, -0.03, -0.09), 0.024 * size, 0.024 * size), "head", BEARD)
        b.add(cone(q(x * 0.002, 0.034, -0.121), q(x * 0.044, 0.014, -0.096), 0.0105 * size, 0.0085 * size), "head", BEARD, 0.006)
        b.add(cone(q(x * 0.013, 0.106, -0.105), q(x * 0.062, 0.121, -0.079), 0.0095 * size, 0.007 * size), "head", BEARD, 0.004)
        for i in range(8):
            b.add(cone(q(x * 0.082 - x * 0.002 * i, 0.12, 0.05 - 0.013 * i), q(x * 0.078, 0.08, 0.05 - 0.012 * i), 0.012 * size, 0.008 * size), "head", BEARD)
    rng = np.random.RandomState(8)
    roots = []
    for i in range(64):
        a = -np.pi / 2 + rng.uniform(-1.45, 1.45)
        y = rng.uniform(-0.045, 0.012)
        roots.append((q(np.cos(a) * 0.062, y, -0.035 + np.sin(a) * 0.058), V(np.cos(a) * 0.45, -1, np.sin(a) * 0.4), "head"))
    tufts(m, "beard", roots, beard * size, BEARD, 3, 0.0135 * size)
    b.cut(ell(q(0, 0.013, -0.118), V(0.026, 0.006 + 0.012 * fury, 0.03) * size), 0.003)


def helmet(m, size, dent=0.0):
    """Открытый железный шлем: купол из клёпаных полос, обод и нащёчники без забрала."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    g = m.group("helmet", "metal", k=0.006 * size, res=0.0082 * max(size, 1), bump=0.0015, bump_freq=22, keep=0.4)
    g.add(ell(q(0, 0.135, 0.008), V(0.102, 0.108, 0.118) * size), "head", IRON)
    g.cut(ell(q(0, 0.03, -0.075), V(0.083, 0.106, 0.11) * size), 0.006)
    g.cut(box(q(0, -0.02, 0), V(0.2, 0.095, 0.2) * size, 0.01), 0.006)
    g.add(cone(q(0, 0.225, 0.008), q(0, 0.285, 0.012), 0.035 * size, 0.008 * size), "head", IRON, 0.02)
    ring = [q(np.cos(a) * 0.105, 0.128 + 0.012 * max(0, -np.sin(a)), 0.008 + np.sin(a) * 0.121) for a in np.linspace(0, 2 * np.pi, 25)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.0145 * size, 0.0145 * size), "head", np.array(IRON) * 0.7, 0.003)
    for i, a in enumerate(ring[:-1]):
        g.add(ell(a + unit((a - o) * V(1, 0, 1)) * 0.013 * size, 0.0072 * size), "head", (0.75, 0.62, 0.32), 0.001)
    for turn in (0, np.pi / 2):
        band = [q(np.cos(turn) * np.cos(a) * 0.105, 0.135 + np.sin(a) * 0.111, 0.008 + np.sin(turn) * np.cos(a) * 0.121) for a in np.linspace(0.05, np.pi - 0.05, 15)]
        for a, b in zip(band, band[1:]):
            g.add(cone(a, b, 0.0115 * size, 0.0115 * size), "head", np.array(IRON) * 0.75, 0.003)
    for x, _ in SIDES:
        g.add(box(q(x * 0.094, 0.068, 0.02), V(0.009, 0.062, 0.036) * size, 0.006 * size), "head", IRON)
        g.add(ell(q(x * 0.104, 0.095, 0.02), 0.01 * size), "head", (0.75, 0.62, 0.32), 0.001)
        if dent:
            g.cut(cone(q(x * 0.05, 0.24, -0.09), q(x * 0.08, 0.16, -0.12), 0.008 * size, 0.005 * size), 0.002)


def clothes(m, bulk, torn=False):
    """Тёмно-зелёная рубашка нараспашку поверх белой майки, рукава закатаны до локтей."""
    p = m.pos
    c = p["chest"]
    tee = m.group("tee", "cloth", k=0.03, res=0.0105, bump=0.004, bump_freq=10, keep=0.35)
    tee.add(ell(c + V(0, 0.03, 0), V(0.18, 0.205, 0.13) * bulk), "chest", (0.82, 0.8, 0.76))
    tee.add(cone(c, p["hips"] + V(0, 0.02, 0), 0.142 * bulk, 0.142 * bulk), "spine", (0.82, 0.8, 0.76))
    tee.cut(ell(p["neck"] + V(0, 0.04, -0.05), V(0.065, 0.06, 0.07) * bulk), 0.01)
    s = m.group("shirt", "cloth", k=0.028, res=0.0105, bump=0.006, bump_freq=9, keep=0.35)
    s.add(ell(c + V(0, 0.035, 0.008), V(0.2, 0.222, 0.148) * bulk), "chest", SHIRT)
    s.add(cone(c, p["hips"] + V(0, -0.03, 0), 0.16 * bulk, 0.168 * bulk), "spine", SHIRT)
    s.add(skirt(p["hips"] + V(0, 0.05, 0.0), p["hips"] + V(0, -0.15, 0), 0.158 * bulk, 0.185 * bulk, 7, 0.02, 1.0, 0.2 if torn else 0.02), "hips", SHIRT)
    for x, e in SIDES:
        a, f = p["arm" + e], p["fore" + e]
        s.add(cone(p["neck"] + V(0, -0.03, 0.01), a, 0.065 * bulk, 0.075 * bulk), "chest", SHIRT)
        s.add(cone(a, a * 0.12 + f * 0.88, 0.078 * bulk, 0.066 * bulk), "arm" + e, SHIRT)
        d = f - a
        for i in range(3):
            s.add(ell(a + d * (0.8 + 0.065 * i), V(0.075 + 0.003 * i, 0.021, 0.075 + 0.003 * i) * bulk, basis(d)), "arm" + e, np.array(SHIRT) * (1.5 - 0.2 * i), 0.005)
    # Полы разведены: спереди видно майку.
    s.cut(box(c + V(0, -0.16, -0.21 * bulk), V(0.062, 0.42, 0.13) * V(bulk, 1, bulk), 0.02), 0.012)
    s.cut(ell(p["neck"] + V(0, 0.03, -0.06), V(0.075, 0.085, 0.09) * bulk), 0.012)
    for x, _ in SIDES:
        flap = np.stack([unit(V(1, 0, -x * 0.35)), unit(V(-x * 0.5, 1, 0)), V(0, 0, 1)])
        at = p["neck"] + V(x * 0.088, -0.035, -0.115) * V(bulk, 1, bulk)
        s.add(box(at, V(0.03, 0.062, 0.009) * bulk, 0.006, flap), "chest", np.array(SHIRT) * 1.3, 0.004)
        s.add(cone(p["neck"] + V(x * 0.072 * bulk, 0.02, -0.05), p["neck"] + V(x * 0.05 * bulk, 0.035, 0.07), 0.021, 0.024), "chest", np.array(SHIRT) * 1.5, 0.01)
        s.add(box(c + V(x * 0.115 * bulk, 0.045, -0.128 * bulk), V(0.04, 0.045, 0.008) * bulk, 0.006, basis(V(0, 1, 0), (1, 0, x * 0.5))), "chest", np.array(SHIRT) * 1.35, 0.004)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for i in range(6):
        b.add(ell(V(0.074 * bulk, c[1] + 0.1 - 0.075 * i, c[2] - 0.137 * bulk), 0.0085), "chest" if i < 3 else "spine", (0.7, 0.68, 0.6))


def trousers(m, bulk):
    p = m.pos
    t = m.group("trousers", "cloth", k=0.03, res=0.0115, bump=0.005, bump_freq=10, keep=0.35)
    col = (0.075, 0.075, 0.09)
    t.add(ell(p["hips"] + V(0, -0.02, 0), V(0.15, 0.115, 0.125) * bulk), "hips", col)
    boots = m.group("leather", k=0.012, res=0.0095)
    for x, e in SIDES:
        h, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        t.add(cone(h, k, 0.105 * bulk, 0.078 * bulk), "thigh" + e, col)
        t.add(cone(k, an + V(0, 0.08, 0), 0.078 * bulk, 0.07 * bulk), "shin" + e, col)
        boots.add(cone(an + V(0, 0.13, 0), an + V(0, -0.02, 0.005), 0.068 * bulk, 0.06 * bulk), "shin" + e, (0.2, 0.12, 0.07))
        boots.add(cone(an + V(0, -0.035, 0.03), an + V(x * 0.02, -0.045, -0.16), 0.058 * bulk, 0.05 * bulk), "foot" + e, (0.2, 0.12, 0.07))
        boots.add(box(an + V(x * 0.01, -0.085, -0.06), V(0.054, 0.014, 0.135) * bulk, 0.01), "foot" + e, (0.06, 0.05, 0.045))
    y = p["hips"] + V(0, 0.085, 0)
    boots.add(belt(y, 0.166 * bulk, 0.152 * bulk, 0.024), "hips", (0.18, 0.1, 0.06))
    g = m.group("metal", k=0.004, res=0.0085, keep=0.4)
    g.add(box(y + V(0, 0, -0.156 * bulk), V(0.036, 0.03, 0.01), 0.008), "hips", (0.7, 0.55, 0.25))
    return y


def watch(m, size):
    """Часы на левом запястье."""
    f, w = m.pos["fore_l"], m.pos["hand_l"]
    at = f * 0.13 + w * 0.87
    q = basis(w - f)
    g = m.group("metal", k=0.003, res=0.0075, keep=0.4)
    ring = [at + (q[0] * np.cos(a) + q[2] * np.sin(a)) * 0.037 * size for a in np.linspace(0, 2 * np.pi, 17)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.0105 * size, 0.0105 * size), "fore_l", (0.12, 0.12, 0.13))
    out = unit(V(-1, 0, 0) - unit(w - f) * np.dot(V(-1, 0, 0), unit(w - f)))
    disc = basis(out)
    g.add(ell(at + out * 0.045 * size, V(0.033, 0.013, 0.033) * size, disc), "fore_l", (0.6, 0.6, 0.63))
    lit = m.group("dial", res=0.006, keep=0.6, k=0, glow=(*EYES, 1.6))
    lit.add(ell(at + out * 0.055 * size, V(0.024, 0.005, 0.024) * size, disc), "fore_l", (0.95, 0.85, 0.6))


def corn_1():
    """Первая стадия: человек с двумя початками."""
    m = Model("corn_1", skeleton(sh=0.225, spread=1.35, arm=1.02), 1.8)
    p = m.pos
    s = m.group("skin", k=0.022, bump=0.0015, bump_freq=20)
    body(m, s, SKIN, bulk=1.12, limb=1.08, dark=np.array(SKIN) * 0.92, hands=1.12, feet=False, torso=False, legs=False)
    face(m, 1.13, s, beard=0.055)
    helmet(m, 1.13)
    clothes(m, 1.12)
    trousers(m, 1.1)
    watch(m, 1.12)
    for x, e in SIDES:
        grip = p["hand" + e] + V(-x * 0.012, -0.085, -0.03)
        d = unit(V(x * 0.16, 0.62, -0.75))
        cob(m, grip - d * 0.1, grip + d * 0.46, 0.07, "hand" + e, 6, 12)
    for i in range(3):
        at = p["hips"] + V(-0.15 + 0.035 * i, 0.02, 0.13 - 0.1 * i) + V(-0.03, 0, 0)
        cob(m, at, at + V(-0.02, -0.2, 0.01), 0.032, "hips", 3, 9)
    popcorn(m, p["hips"] + V(0.18, 0.02, -0.06), 0.035, "hips", 3)
    sack = m.group("sack", "cloth", k=0.02, res=0.0105, bump=0.004, bump_freq=16)
    sack.add(ell(p["hips"] + V(0.2, -0.07, 0.02), V(0.055, 0.085, 0.07)), "hips", (0.5, 0.4, 0.25))
    straw = husk(m)
    o = p["head"]
    for i in range(5):
        d = V(0.06 * (i - 2), 0.3 - 0.03 * abs(i - 2), 0.16)
        blade(straw, [o + V(0, 0.29, 0.02), o + V(0, 0.36, 0.05) + d * 0.2, o + V(0, 0.36, 0.05) + d * 0.8, o + V(0, 0.27, 0.1) + d * V(1.8, 0.7, 1.7)], 0.018, "head", np.array(HUSK) * (0.8 + 0.12 * i), V(0, 0.4, 1))
    return m


def husk_skirt(m, count, length, wide, bone="skirt", y=0.06, seed=4, width=0.045):
    g = husk(m)
    p = m.pos["hips"]
    rng = np.random.RandomState(seed)
    for i in range(count):
        a = i / count * 2 * np.pi + rng.uniform(-0.1, 0.1)
        out = V(np.cos(a), 0, np.sin(a))
        root = p + V(0, y, 0) + out * V(0.19, 0, 0.17)
        ln = length * rng.uniform(0.75, 1.15)
        color = np.array(HUSK if i % 3 else DRY) * rng.uniform(0.7, 1.2)
        blade(g, [root, root + out * wide * 0.8 - V(0, ln * 0.2, 0), root + out * wide - V(0, ln * 0.7, 0), root + out * wide * 1.7 - V(0, ln, 0)], width, bone, color, out)


def corn_2():
    """Вторая стадия: полевой доспех из початков и палица."""
    m = Model("corn_2", cape_bones(skeleton(sh=0.31, spread=1.6, arm=1.15, crouch=0.15)), 1.8)
    p = m.pos
    s = m.group("skin", k=0.026, bump=0.0025, bump_freq=16)
    body(m, s, SKIN, bulk=1.4, limb=1.42, dark=np.array(SKIN) * 0.9, hands=1.2, feet=False, torso=False, legs=False)
    face(m, 1.32, s, beard=0.13, fury=0.6)
    helmet(m, 1.32)
    clothes(m, 1.4, torn=True)
    trousers(m, 1.3)
    watch(m, 1.4)
    husk_skirt(m, 26, 0.42, 0.07)
    husk_skirt(m, 20, 0.26, 0.09, y=0.09, seed=9)
    o = p["head"]
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        for i in range(5):
            root = a + V(x * 0.03, 0.075, (i - 2) * 0.062)
            tip = root + V(x * (0.26 - 0.02 * abs(i - 2)), 0.17 - 0.05 * abs(i - 2), (i - 2) * 0.09)
            cob(m, root, tip, 0.056, "arm" + e, 3, 10)
        iron = m.group("metal", k=0.004, res=0.0095, keep=0.4)
        iron.add(ell(a + V(x * 0.03, 0.03, 0), V(0.135, 0.085, 0.15), basis(V(-x * 0.4, 1, 0))), "arm" + e, np.array(IRON) * 0.75)
        for i in range(6):
            ang = i / 6 * 2 * np.pi
            q = basis(w - f)
            out = q[0] * np.cos(ang) + q[2] * np.sin(ang)
            cob(m, f * 0.75 + w * 0.25 + out * 0.075, f * 0.08 + w * 0.92 + out * 0.07, 0.03, "fore" + e, 0, 8)
        for t in (0.3, 0.8):
            iron.add(belt(f * (1 - t) + w * t, 0.105, 0.105, 0.014), "fore" + e, np.array(IRON) * 0.8)
        k, an = p["shin" + e], p["foot" + e]
        for i in range(3):
            ang = -np.pi / 2 + (i - 1) * 0.75
            out = V(np.cos(ang), 0, np.sin(ang))
            cob(m, an + V(0, 0.06, 0) + out * 0.085, k + V(0, 0.03, 0) + out * 0.095, 0.034, "shin" + e, 0, 8)
        iron.add(belt(k * 0.65 + an * 0.35, 0.125, 0.125, 0.014), "shin" + e, np.array(IRON) * 0.8)
        cob(m, o + V(x * 0.11, 0.24, 0.02), o + V(x * 0.36, 0.52, -0.06), 0.052, "head", 5, 10)
    for i in range(3):
        cob(m, p["hips"] + V(-0.13 + 0.13 * i, 0.12, -0.215), p["hips"] + V(-0.14 + 0.14 * i, -0.12, -0.255), 0.04, "hips", 4, 9)
    chain(m, [p["neck"] + V(-0.26, 0.0, -0.06), p["chest"] + V(-0.02, -0.03, -0.25), p["hips"] + V(0.22, 0.12, -0.1)], "chest", 0.034)
    popcorn(m, p["chest"] + V(-0.02, -0.0, -0.27), 0.055, "chest", 5)
    # Плащ из листьев на костях накидки.
    g = husk(m)
    rng = np.random.RandomState(2)
    for row in range(4):
        for i in range(9):
            u = (i - 4 + 0.5 * (row % 2)) / 4.5
            root = p["neck"] + V(u * (0.3 + 0.05 * row), 0.02 - 0.29 * row, 0.17 + 0.045 * row - 0.06 * u * u)
            ln = 0.5 * rng.uniform(0.85, 1.2)
            blade(g, [root, root + V(0, -ln * 0.3, 0.07), root + V(u * 0.04, -ln * 0.7, 0.09), root + V(u * 0.12, -ln, 0.12 + 0.05 * rng.rand())], 0.058, "chest" if row == 0 else "cape" if row < 3 else "cape2", np.array(HUSK if (i + row) % 3 else DRY) * rng.uniform(0.6, 1.1), V(0, 0, 1))
    grip = p["hand_r"] + V(-0.01, -0.1, -0.03)
    d = unit(V(0.12, 0.8, -0.6))
    wood = m.group("wood", "leather", k=0.006, res=0.0095)
    wood.add(cone(grip - d * 0.4, grip + d * 0.4, 0.026, 0.032), "hand_r", (0.25, 0.15, 0.08))
    cob(m, grip + d * 0.34, grip + d * 1.12, 0.145, "hand_r", 7, 15)
    cob(m, p["hand_l"] + V(0.01, -0.09, 0.02), p["hand_l"] + V(-0.05, 0.12, -0.47), 0.082, "hand_l", 6, 12)
    veins(m, EYES, 3.5, [("fore" + e, [p["fore" + e] + V(x * 0.05, 0.02, -0.06), p["fore" + e] * 0.7 + p["hand" + e] * 0.3 + V(x * 0.03, 0, -0.08)]) for x, e in SIDES], 0.008)
    m.lighten(0.75)
    return m


def corn_3():
    """Третья стадия: титан поля, мышцы из початков, голова та же."""
    m = Model("corn_3", skeleton(sh=0.36, hunch=0.22, arm=1.35, spread=2.0, crouch=0.3), 1.8)
    p = m.pos
    o = p["head"]
    vine = m.group("vines", "leather", k=0.03, res=0.0135, bump=0.008, bump_freq=16, keep=0.3)
    green = (0.16, 0.24, 0.08)
    vine.add(ell(p["chest"], V(0.24, 0.23, 0.17)), "chest", green)
    vine.add(ell(p["spine"], V(0.19, 0.17, 0.15)), "spine", green)
    vine.add(ell(p["hips"], V(0.2, 0.13, 0.15)), "hips", green)
    s = m.group("skin", k=0.02, res=0.0115)
    s.add(cone(p["neck"] + V(0, -0.05, 0), o + V(0, 0.03, 0), 0.115, 0.095), "neck", SKIN)
    face(m, 1.62, s, beard=0.2, fury=1.0)
    helmet(m, 1.62, dent=1.0)
    for x, e in SIDES:
        # Грудь, живот и спина набраны из початков.
        for i in range(4):
            y = 0.17 - 0.085 * i
            cob(m, p["chest"] + V(x * 0.03, y - 0.03, -0.185), p["chest"] + V(x * (0.3 - 0.02 * i), y + 0.055, -0.085), 0.052, "chest", 0, 8)
            cob(m, p["chest"] + V(x * 0.05, y - 0.02, 0.17), p["chest"] + V(x * (0.3 - 0.02 * i), y + 0.08, 0.07), 0.054, "chest", 0, 8)
        for i in range(3):
            cob(m, p["spine"] + V(x * 0.055, 0.06 - 0.1 * i, -0.165), p["spine"] + V(x * 0.2, 0.09 - 0.1 * i, -0.07), 0.046, "spine", 0, 7)
        a, f, w, t, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        for q0, q1, r, bone, n, size in ((a, f, 0.08, "arm" + e, 6, 0.056), (f, w, 0.085, "fore" + e, 7, 0.056), (t, k, 0.1, "thigh" + e, 7, 0.062), (k, an, 0.08, "shin" + e, 6, 0.056)):
            rot = basis(q1 - q0)
            vine.add(cone(q0, q1, r * 0.95, r * 0.85), bone, green)
            for i in range(n):
                ang = i / n * 2 * np.pi
                out = rot[0] * np.cos(ang) + rot[2] * np.sin(ang)
                lift = 0.07 * (i % 2)
                cob(m, q0 * (0.95 - lift) + q1 * (0.05 + lift) + out * r * 0.8, q0 * (0.0 + lift * 0.5) + q1 * (1.0 - lift * 0.5) + out * r, size, bone, 0, 7)
            for j in range(2):
                ring = q0 * (0.75 - 0.5 * j) + q1 * (0.25 + 0.5 * j)
                turn = [ring + (rot[0] * np.cos(b) + rot[2] * np.sin(b)) * (r + size * 0.95) + rot[1] * 0.02 * np.sin(b) for b in np.linspace(0, 2 * np.pi, 13)]
                for c0, c1 in zip(turn, turn[1:]):
                    vine.add(cone(c0, c1, 0.016, 0.016), bone, HUSK, 0.004)
        for i in range(5):
            root = a + V(x * 0.02, 0.09, (i - 2) * 0.085)
            cob(m, root, root + V(x * (0.3 - 0.03 * abs(i - 2)), 0.36 - 0.07 * abs(i - 2), (i - 2) * 0.13), 0.072, "arm" + e, 5, 11)
        popcorn(m, a + V(x * 0.09, 0.0, -0.15), 0.075, "arm" + e, 7)
        popcorn(m, a + V(x * 0.13, -0.09, -0.1), 0.055, "arm" + e, 8)
        for i in range(4):
            root = w + V((i - 1.5) * 0.06, -0.03, -0.03)
            cob(m, root, root + V((i - 1.5) * 0.05, -0.25 + 0.03 * abs(i - 1.5), -0.1), 0.038, "hand" + e, 0, 7)
        root = w + V(-x * 0.09, 0.0, -0.05)
        cob(m, root, root + V(-x * 0.09, -0.14, -0.1), 0.036, "hand" + e, 0, 8)
        for i in range(6):
            ang = i / 6 * 2 * np.pi + 0.3
            tip = V(an[0] + np.cos(ang) * 0.2, 0.01, an[2] + np.sin(ang) * 0.2)
            for q in curve([an + V(0, 0.05, 0), an + V(np.cos(ang) * 0.12, 0.05, np.sin(ang) * 0.12), tip], 0.052, 0.008, 6):
                vine.add(q, "foot" + e, DRY, 0.02)
        cob(m, o + V(x * 0.15, 0.27, 0.04), o + V(x * 0.44, 0.62, 0.0), 0.062, "head", 5, 10)
        cob(m, o + V(x * 0.12, 0.33, 0.08), o + V(x * 0.22, 0.75, 0.12), 0.052, "head", 5, 10)
    husk_skirt(m, 26, 0.5, 0.08, "hips", 0.07, 4, 0.055)
    # Стебли растут из спины.
    g = husk(m)
    for i in range(7):
        u = (i - 3) / 3
        root = p["chest"] + V(u * 0.24, 0.06, 0.17)
        top = root + V(u * 0.3, 0.95 - 0.22 * abs(u), 0.28)
        for q in curve([root, root + V(u * 0.05, 0.4, 0.16), top], 0.026, 0.012, 8):
            vine.add(q, "chest", (0.3, 0.42, 0.13), 0.01)
        for j in range(5):
            at = root + (top - root) * (0.25 + 0.17 * j)
            side = 1 if (i + j) % 2 else -1
            blade(g, [at, at + V(side * 0.12, 0.13, 0.03), at + V(side * 0.25, 0.09, 0.07), at + V(side * 0.36, -0.1, 0.1)], 0.028, "chest", np.array(HUSK) * (0.7 + 0.12 * j), V(0, 1, 0.2))
        for j in range(5):
            tufts(m, "tassel", [(top, V((j - 2) * 0.28 + u * 0.2, 1, 0.1 * j), "chest")], 0.2, DRY, i * 5 + j, 0.011)
        cob(m, root + (top - root) * 0.55 + V(0, 0, -0.03), root + (top - root) * 0.55 + V(u * 0.05, 0.24, -0.12), 0.042, "chest", 4, 8)
    heart = m.group("heart", k=0.02, res=0.0115, keep=0.5, glow=(*EYES, 4.0))
    heart.add(ell(p["chest"] + V(0, 0.0, -0.17), V(0.05, 0.17, 0.05)), "chest", EYES)
    for i in range(5):
        popcorn(m, p["hips"] + V(-0.2 + 0.1 * i, 0.09, -0.17 - 0.03 * (2 - abs(i - 2))), 0.05, "hips", 11 + i)
    m.lighten(0.75)
    return m


ALL = [corn_3, corn_2, corn_1]
