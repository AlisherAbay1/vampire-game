"""Твари Преисподней, которые выходят после первого босса."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, mane, strap, tufts
from gear import skull as trophy
from hell_beasts import flames
from rigs import beast_legs, beast_trunk, quadruped
from sculpt import V, Model, basis, belt, box, cone, ell, skirt, turned, unit

LAVA = (1.0, 0.35, 0.05)
SOUL = (0.25, 1.0, 0.55)
IRON = (0.2, 0.19, 0.21)


def _way(points, n):
    """Точки вдоль ломаной через равные доли."""
    points = [np.asarray(q, float) for q in points]
    lens = np.cumsum([0] + [np.linalg.norm(b - a) for a, b in zip(points, points[1:])])
    out = []
    for t in np.linspace(0, lens[-1], n):
        i = min(np.searchsorted(lens, t, side="right") - 1, len(points) - 2)
        out.append(points[i] + (points[i + 1] - points[i]) * (t - lens[i]) / (lens[i + 1] - lens[i]))
    return out


def chain_fiend():
    """Цепной палач: крюки на цепях, вросших в плечи, лицо в железной клетке."""
    j = skeleton(sh=0.27, hunch=0.3, arm=1.15, spread=1.4, crouch=0.3)
    c = j["chest"][1]
    for i, (x, y) in enumerate(((-1, 0.35), (1, 0.35), (-1, -0.12), (1, -0.12))):
        root = c + V(x * 0.14, 0.12 + y * 0.2, 0.14)
        j[f"tent{i}"] = ("chest", root)
        j[f"tent{i}b"] = (f"tent{i}", root + V(x * 0.42, y * 0.7, 0.22))
    m = Model("chain_fiend", j, 1.7)
    p = m.pos
    skin, dark = (0.4, 0.12, 0.1), (0.2, 0.06, 0.07)
    s = m.group("skin", k=0.028, bump=0.004, bump_freq=13)
    body(m, s, skin, bulk=1.2, limb=1.1, dark=dark, hands=1.25)
    head(m, s, skin, LAVA, 1.05, jaw=1.1, mouth=0.03, teeth=True)
    chest_cracks(m, 1.2, 0.012)
    claws(m, 0.06, 0.01, (0.15, 0.1, 0.1))
    g = m.group("metal", k=0.006, res=0.0095, bump=0.002, bump_freq=16, keep=0.4)
    o = p["head"]
    for y in (-0.03, 0.06, 0.16):
        g.add(belt(o + V(0, y, -0.01), 0.128, 0.138, 0.012), "head", IRON)
    for i in range(10):
        a = i / 10 * 2 * np.pi
        at = V(np.cos(a) * 0.13, 0, np.sin(a) * 0.14 - 0.01)
        g.add(cone(o + at + V(0, -0.04, 0), o + at + V(0, 0.17, 0), 0.0085, 0.0085), "head", IRON)
        g.add(cone(o + at + V(0, 0.17, 0), o + V(0, 0.27, 0), 0.01, 0.01), "head", IRON)
        g.add(cone(o + at * 0.95 + V(0, 0.16, 0), o + at * 1.45 + V(0, 0.26, 0), 0.012, 0.001), "head", (0.4, 0.37, 0.36))
    hot = m.group("hot", k=0.004, res=0.0095, keep=0.45, glow=(*LAVA, 3.2))
    for i in range(4):
        a, b = p[f"tent{i}"], p[f"tent{i}b"]
        x = np.sign(b[0])
        end = b + V(x * 0.3, -0.12 if i < 2 else -0.35, -0.5)
        way = _way([a, a + V(x * 0.22, 0.2 if i < 2 else 0.05, 0.16), b, b + V(x * 0.24, 0.02, -0.12), end], 13)
        half = len(way) // 2
        chain(m, way[: half + 1], f"tent{i}", 0.032, IRON)
        chain(m, way[half:], f"tent{i}b", 0.032, IRON)
        d = unit(end - way[-3])
        up = V(0, 1, 0)
        for f in curve([end, end + d * 0.14, end + d * 0.2 - up * 0.12, end + d * 0.05 - up * 0.19, end - d * 0.05 - up * 0.1], 0.026, 0.003, 10):
            g.add(f, f"tent{i}b", (0.45, 0.42, 0.4))
        hot.add(ell(a, 0.045), f"tent{i}", LAVA)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        way = [f * (1 - t) + w * t + V(np.cos(t * 20) * 0.075, 0, np.sin(t * 20) * 0.075) for t in np.linspace(0, 1, 17)]
        chain(m, way, "fore" + e, 0.02, IRON)
        k, a = p["shin" + e], p["foot" + e]
        g.add(belt(k * 0.25 + a * 0.75, 0.072, 0.078, 0.035), "shin" + e, IRON)
        for i in range(3):
            at = p["chest"] + V(x * (0.06 + 0.05 * i), 0.1 - 0.07 * i, -0.17 + 0.01 * i)
            g.add(turned(belt(V(0, 0, 0), 0.024, 0.024, 0.006), at, basis(V(1, 0.3, 0.2))), "chest", (0.45, 0.42, 0.4))
    grip = p["hand_l"] + V(0, -0.1, 0)
    chain(m, [grip, grip + V(0, -0.2, -0.05), grip + V(0.02, -0.4, -0.12)], "hand_l", 0.03, IRON)
    trophy(m, grip + V(0.02, -0.48, -0.14), 1.3, "hand_l")
    d = unit(V(0.05, 0.2, -1))
    grip = p["hand_r"] + V(0, -0.08, -0.03)
    g.add(cone(grip - d * 0.12, grip + d * 0.2, 0.021, 0.021), "hand_r", (0.25, 0.14, 0.09))
    q = np.stack([V(1, 0, 0), np.cross(d, V(1, 0, 0)), d])
    g.add(box(grip + d * 0.47 + V(0, -0.04, 0), V(0.012, 0.13, 0.27), 0.004, q), "hand_r", (0.42, 0.38, 0.37))
    for i in range(7):
        at = grip + d * (0.24 + 0.075 * i) + V(0, -0.17, 0)
        g.add(cone(at, at + V(0, -0.06, 0), 0.022, 0.002), "hand_r", (0.5, 0.46, 0.44))
    apron = m.group("leather", k=0.012, bump=0.004)
    apron.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, 0.34, 0), 0.18, 0.27, 7, 0.03, 1.2, 0.16), "skirt", (0.18, 0.08, 0.06))
    strap(m, [p["neck"] + V(-0.16, 0, 0), p["chest"] + V(0, -0.02, -0.21), p["hips"] + V(0.18, 0.08, -0.1)], "chest", 0.03)
    return m


def hell_mortar():
    """Адская мортира: живое орудие на восьми паучьих лапах."""
    j = {"hips": (None, V(0, 0.55, 0.28)), "spine": ("hips", V(0, 0.6, 0.05)), "chest": ("spine", V(0, 0.68, -0.12)),
         "neck": ("chest", V(0, 0.95, -0.18)), "head": ("neck", V(0, 1.2, -0.34))}
    n = 0
    for i in range(4):
        for x, _ in SIDES:
            z = -0.3 + 0.2 * i
            j[f"leg{n}"] = ("spine", V(x * 0.24, 0.5, z))
            j[f"knee{n}"] = (f"leg{n}", V(x * 0.72, 0.92, z + (i - 1.5) * 0.22))
            n += 1
    m = Model("hell_mortar", j, 1.9)
    p = m.pos
    hide, iron, brass = (0.24, 0.1, 0.09), (0.17, 0.16, 0.18), (0.5, 0.35, 0.15)
    s = m.group("skin", k=0.035, res=0.0125, bump=0.006, bump_freq=11)
    s.add(ell(V(0, 0.55, 0.05), V(0.36, 0.23, 0.46)), "spine", hide)
    s.add(ell(V(0, 0.62, 0.42), V(0.28, 0.26, 0.27)), "hips", np.array(hide) * 1.2)
    g = m.group("metal", k=0.008, res=0.0125, bump=0.002, bump_freq=14, keep=0.35)
    hot = m.group("core", k=0.012, res=0.0115, keep=0.4, glow=(*LAVA, 5.0))
    for k in range(8):
        a, b = p[f"leg{k}"], p[f"knee{k}"]
        x = np.sign(a[0])
        foot = V(b[0] + x * 0.24, 0.0, b[2] + (b[2] - a[2]) * 0.4)
        s.add(cone(a, b, 0.085, 0.052), f"leg{k}", hide)
        g.add(ell((a + b) / 2 + V(0, 0.035, 0), V(0.075, 0.19, 0.06), basis(b - a)), f"leg{k}", iron)
        hot.add(ell(b, 0.05), f"knee{k}", LAVA)
        s.add(cone(b, b * 0.5 + foot * 0.5, 0.055, 0.042), f"knee{k}", hide)
        g.add(cone(b * 0.55 + foot * 0.45, foot, 0.05, 0.005), f"knee{k}", iron)
        for t in (0.25, 0.45):
            q = b * (1 - t) + foot * t
            g.add(cone(q, q + V(x * 0.11, 0.07, 0), 0.02, 0.001), f"knee{k}", (0.4, 0.3, 0.26))
    base, tip = V(0, 0.72, 0.1), V(0, 1.55, -0.52)
    d = unit(tip - base)
    q = basis(d)
    g.add(cone(base, base + d * 0.75, 0.29, 0.22), "neck", iron)
    g.add(cone(base + d * 0.72, tip, 0.22, 0.27), "head", iron)
    for t, r, bone in ((0.1, 0.31, "neck"), (0.42, 0.275, "neck"), (0.7, 0.25, "neck"), (0.99, 0.305, "head")):
        g.add(turned(belt(V(0, 0, 0), r, r, 0.04), base + d * t, q), bone, brass)
        for i in range(12):
            a = i / 12 * 2 * np.pi
            g.add(ell(base + d * t + (q[0] * np.cos(a) + q[2] * np.sin(a)) * (r + 0.02), 0.02), bone, iron)
    g.cut(cone(base + d * 0.5, tip + d * 0.1, 0.15, 0.2), 0.012)
    hot.add(ell(base + d * 0.72, 0.15), "head", LAVA)
    fang = m.group("bone", k=0.004, res=0.0095, keep=0.5)
    for i in range(14):
        a = i / 14 * 2 * np.pi
        out = q[0] * np.cos(a) + q[2] * np.sin(a)
        at = tip + out * 0.24
        fang.add(cone(at, at + d * (0.2 if i % 2 else 0.13) - out * 0.07, 0.032, 0.002), "head", BONE)
    eyes = m.group("eyes", res=0.0085, keep=0.6, k=0, glow=(1.0, 0.75, 0.15, 6.0))
    face = V(0, 0.58, -0.42)
    s.add(ell(face + V(0, 0, 0.06), V(0.2, 0.15, 0.13)), "chest", hide)
    for x, _ in SIDES:
        for i in range(3):
            eyes.add(ell(face + V(x * (0.05 + 0.055 * i), 0.055 + 0.02 * i, -0.06 + 0.028 * i), 0.028 - 0.005 * i), "chest", (1, 0.75, 0.15))
        for f in curve([face + V(x * 0.1, -0.06, -0.04), face + V(x * 0.2, -0.13, -0.17), face + V(x * 0.04, -0.17, -0.24)], 0.045, 0.004, 7):
            fang.add(f, "chest", BONE)
        chain(m, [V(x * 0.26, 0.86, 0.12), V(x * 0.36, 0.7, 0.05), V(x * 0.34, 0.52, -0.1)], "spine", 0.03, iron)
        for i in range(3):
            at = V(x * (0.12 + 0.05 * i), 0.82 - 0.05 * i, 0.42 + 0.06 * i)
            g.add(ell(at, 0.085), "hips", iron)
            hot.add(ell(at + V(0, 0.07, 0.02), 0.035), "hips", LAVA)
    rng = np.random.RandomState(2)
    flames(m, [(tip - d * 0.2 + (q[0] * np.cos(a) + q[2] * np.sin(a)) * 0.11, d + rng.uniform(-0.2, 0.2, 3), "head") for a in np.linspace(0, 2 * np.pi, 9)[:-1]], 0.28, seed=4, width=0.045)
    return m


def locust(name="locust", size=0.9, lord=False):
    """Саранча: панцирь, жвала и две пары крыльев."""
    j = wing_bones(skeleton(sh=0.2, hunch=0.45, arm=1.0, spread=1.3, crouch=0.8), 0.95, 0.9)
    m = Model(name, j, size)
    p = m.pos
    shell, dark, eye = (0.26, 0.3, 0.1), (0.13, 0.12, 0.06), (1.0, 0.45, 0.1)
    s = m.group("shell", "bone", k=0.014, res=0.0115 if lord else 0.0145, bump=0.003, bump_freq=15, keep=0.35)
    s.add(ell(p["chest"] + V(0, 0.02, 0), V(0.16, 0.19, 0.16)), "chest", shell)
    s.add(cone(p["spine"], p["hips"], 0.1, 0.09), "spine", dark)
    tail = [p["hips"], p["hips"] + V(0, -0.08, 0.25), p["hips"] + V(0, -0.22, 0.48), p["hips"] + V(0, -0.45, 0.62)]
    for i, q in enumerate(_way(tail, 7)):
        s.add(ell(q, V(0.125 - 0.013 * i, 0.075, 0.1 - 0.008 * i), basis(V(0, 0.4, -1) if i < 4 else V(0, 1, -0.5))), "hips", np.array(shell) * (1.25 if i % 2 else 0.8))
    s.add(cone(tail[-1], tail[-1] + V(0, -0.24, -0.02), 0.03, 0.001), "hips", dark)
    o = p["head"]
    s.add(ell(o + V(0, 0.07, -0.02), V(0.095, 0.12, 0.1)), "head", shell)
    eyes = m.group("eyes", res=0.0095, keep=0.6, k=0, glow=(*eye, 4.0))
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.075, 0.1, -0.05), V(0.04, 0.062, 0.05)), "head", eye)
        for f in curve([o + V(x * 0.05, -0.02, -0.07), o + V(x * 0.09, -0.09, -0.15), o + V(x * 0.01, -0.13, -0.17)], 0.028, 0.004, 6):
            s.add(f, "head", dark)
        for f in curve([o + V(x * 0.03, 0.17, -0.06), o + V(x * 0.12, 0.36, -0.12), o + V(x * 0.22, 0.42, 0.08)], 0.011, 0.003, 9):
            s.add(f, "head", dark)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        s.add(cone(a, f, 0.04, 0.03), "arm" + e, shell)
        s.add(cone(f, w, 0.036, 0.022), "fore" + e, dark)
        s.add(cone(w, w + V(0, -0.2, -0.12), 0.026, 0.002), "hand" + e, dark)
        for i in range(4):
            at = f * (1 - i / 4) + w * (i / 4)
            s.add(cone(at, at + V(0, -0.02, -0.08), 0.013, 0.001), "fore" + e, (0.45, 0.4, 0.2))
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        s.add(ell(t * 0.5 + k * 0.5, V(0.06, 0.2, 0.08), basis(k - t)), "thigh" + e, shell)
        s.add(cone(k, an, 0.036, 0.02), "shin" + e, dark)
        s.add(cone(an, an + V(0, -0.05, -0.16), 0.026, 0.002), "foot" + e, dark)
    wings(m, dark, (0.55, 0.42, 0.14), 0.95, 0.9, 0.7)
    return m


def locust_lord():
    """Повелитель саранчи: насекомое в золотой короне и царской накидке."""
    m = locust("locust_lord", 1.75, True)
    p = m.pos
    eye, gold = (1.0, 0.45, 0.1), (0.72, 0.52, 0.18)
    g = m.group("metal", k=0.006, res=0.0095, bump=0.001, keep=0.4)
    o = p["head"]
    g.add(belt(o + V(0, 0.17, -0.02), 0.09, 0.095, 0.022), "head", gold)
    for i in range(9):
        a = i / 9 * 2 * np.pi
        at = o + V(np.cos(a) * 0.09, 0.18, np.sin(a) * 0.095 - 0.02)
        g.add(cone(at, at + V(np.cos(a) * 0.035, 0.15 if i % 2 else 0.09, np.sin(a) * 0.035), 0.016, 0.002), "head", gold)
    hot = m.group("gem", k=0.004, res=0.0095, keep=0.5, glow=(*eye, 4.0))
    hot.add(ell(o + V(0, 0.175, -0.125), 0.02), "head", eye)
    pauldron(m, gold, 0.95, 3)
    for i in range(5):
        at = p["chest"] + V(0, 0.12 - 0.07 * i, -0.15 + 0.01 * i)
        g.add(cone(at + V(-0.13 + 0.015 * i, 0.04, 0.03), at, 0.013, 0.016), "chest", gold)
        g.add(cone(at + V(0.13 - 0.015 * i, 0.04, 0.03), at, 0.013, 0.016), "chest", gold)
    hot.add(ell(p["chest"] + V(0, 0.03, -0.165), V(0.04, 0.055, 0.025)), "chest", eye)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.05, 0), V(0, 0.25, 0.06), 0.13, 0.25, 9, 0.03, 1.2, 0.22), "skirt", (0.4, 0.12, 0.05))
    staff = p["hand_r"] + V(0, -0.02, -0.03)
    d = unit(V(0.0, 1, -0.12))
    g.add(cone(staff - d * 0.75, staff + d * 0.8, 0.019, 0.019), "hand_r", (0.3, 0.2, 0.1))
    top = staff + d * 0.85
    for x in (-1, 1):
        for f in curve([top - d * 0.06, top + V(x * 0.17, 0.05, 0), top + V(x * 0.13, 0.27, 0), top + V(x * 0.02, 0.31, 0)], 0.028, 0.004, 9):
            g.add(f, "hand_r", gold)
    hot.add(ell(top + V(0, 0.13, 0), 0.062), "hand_r", eye)
    trophy(m, staff + d * 0.68 + V(0, 0, -0.03), 0.8, "hand_r")
    rng = np.random.RandomState(14)
    small = m.group("swarm", "bone", k=0.004, res=0.0115, keep=0.35)
    for i in range(16):
        a = rng.uniform(0, 2 * np.pi)
        at = p["chest"] + V(np.cos(a) * rng.uniform(0.4, 0.65), rng.uniform(-0.55, 0.65), np.sin(a) * 0.45 + 0.1)
        small.add(ell(at, V(0.018, 0.018, 0.045)), "chest", (0.2, 0.22, 0.08))
        for x in (-1, 1):
            small.add(ell(at + V(x * 0.035, 0.018, 0.01), V(0.035, 0.005, 0.016)), "chest", (0.5, 0.4, 0.16))
    return m


def bone_legate():
    """Костяной легат: скелет-полководец в проклятых латах."""
    m = Model("bone_legate", cape_bones(skeleton(sh=0.26, spread=1.35, arm=1.1), 1.1), 1.8)
    p = m.pos
    iron, gold, red = (0.16, 0.15, 0.18), (0.62, 0.44, 0.17), (0.4, 0.03, 0.05)
    bones_body(m, (0.72, 0.66, 0.54), 1.15)
    skull(m, SOUL, 1.15, col=(0.75, 0.68, 0.55))
    g = m.group("metal", k=0.008, res=0.0105, bump=0.003, bump_freq=13, keep=0.35)
    o = p["head"]
    dome = ell(o + V(0, 0.13, 0.015), V(0.128, 0.13, 0.14))
    g.add(dome, "head", iron)
    g.cut(ell(o + V(0, 0.03, -0.12), V(0.09, 0.12, 0.1)), 0.008)
    for x, e in SIDES:
        g.add(ell(o + V(x * 0.108, 0.02, -0.035), V(0.022, 0.085, 0.05)), "head", iron)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(k + V(0, 0, -0.01), an, 0.066, 0.054), "shin" + e, iron)
        g.add(ell(k + V(0, 0.02, -0.04), V(0.062, 0.08, 0.045)), "shin" + e, gold)
        f, w = p["fore" + e], p["hand" + e]
        g.add(cone(f * 0.8 + w * 0.2, w, 0.05, 0.058), "fore" + e, iron)
    g.add(belt(o + V(0, 0.115, 0.01), 0.128, 0.14, 0.018), "head", gold)
    crest = m.group("crest", "cloth", k=0.014, res=0.0105, bump=0.006, bump_freq=30)
    for i in range(13):
        a = -0.75 + i * 0.2
        at = o + V(0, 0.13 + 0.13 * np.cos(a), 0.015 + 0.14 * np.sin(a))
        crest.add(cone(at, at + V(0, np.cos(a) * 0.17, np.sin(a) * 0.17 + 0.03), 0.026, 0.03), "head", np.array(red) * (0.8 + 0.4 * (i % 2)))
    for i in range(4):
        y = 0.12 - 0.095 * i
        g.add(belt(p["chest"] + V(0, y, 0), 0.215 - 0.012 * i, 0.165 - 0.008 * i, 0.036), "chest" if i < 3 else "spine", iron)
        g.add(belt(p["chest"] + V(0, y - 0.04, 0), 0.219 - 0.012 * i, 0.169 - 0.008 * i, 0.008), "chest" if i < 3 else "spine", gold)
    g.cut(ell(p["chest"] + V(0.09, 0.0, -0.17), V(0.055, 0.1, 0.08)), 0.02)
    soul = m.group("core", k=0.012, res=0.0105, keep=0.4, glow=(*SOUL, 5.0))
    soul.add(ell(p["chest"] + V(0.02, -0.02, 0), V(0.085, 0.1, 0.07)), "chest", SOUL)
    trophy(m, p["chest"] + V(-0.06, 0.05, -0.175), 0.8, "chest")
    pauldron(m, iron, 1.45, 3)
    leather = m.group("leather", k=0.005, res=0.0105, bump=0.002, keep=0.35)
    for i in range(16):
        a = i / 16 * 2 * np.pi
        out = V(np.cos(a), 0, np.sin(a))
        at = p["hips"] + out * V(0.17, 0, 0.14)
        rot = basis(V(out[0] * 0.25, -1, out[2] * 0.25), out)
        leather.add(box(at + V(out[0] * 0.04, -0.17, out[2] * 0.04), V(0.03, 0.17, 0.008), 0.004, rot), "skirt", (0.22, 0.1, 0.07))
        g.add(ell(at + V(out[0] * 0.09, -0.3, out[2] * 0.09), V(0.022, 0.026, 0.012), basis(V(0, 1, 0), out)), "skirt", gold)
    g.add(belt(p["hips"] + V(0, 0.02, 0), 0.19, 0.16, 0.026), "hips", gold)
    cape(m, red, 0.5, 1.1, rag=0.3)
    grip = p["hand_r"] + V(0, -0.08, -0.03)
    sword(m, "hand_r", grip, V(0.05, 0.55, -1.0), 0.85, 0.085, (*SOUL, 2.0), gold)
    c = p["hand_l"] + V(0.1, 0.03, -0.09)
    q = np.stack([unit(V(0.45, 0, 1)), V(0, 1, 0), np.cross(unit(V(0.45, 0, 1)), V(0, 1, 0))])
    wood = m.group("wood", "metal", k=0.006, res=0.0125, bump=0.003, bump_freq=14, keep=0.35)
    disc = basis(q[2])
    wood.add(turned(ell(V(0, 0, 0), V(0.32, 0.035, 0.32)), c, disc), "hand_l", (0.2, 0.05, 0.06))
    wood.add(turned(belt(V(0, 0, 0), 0.315, 0.315, 0.026), c, disc), "hand_l", gold)
    wood.add(ell(c, 0.085), "hand_l", gold)
    for i in range(8):
        a = i / 8 * 2 * np.pi
        out = disc[0] * np.cos(a) + disc[2] * np.sin(a)
        for s in (-1, 1):
            wood.add(cone(c + out * 0.09 + q[2] * s * 0.036, c + out * 0.27 + q[2] * s * 0.028, 0.018, 0.004), "hand_l", gold)
    chain(m, [p["hips"] + V(0.16, 0, -0.1), p["hips"] + V(0.1, -0.12, -0.2), p["hips"] + V(-0.06, -0.1, -0.21), p["hips"] + V(-0.16, 0, -0.1)], "hips", 0.02, (0.35, 0.3, 0.2))
    return m


def behemoth():
    """Бегемот: бронированный зверь с каменными иглами и рогом-тараном."""
    j = quadruped(0.98, -0.5, 0.5, 0.29, (0.05, -0.18), (-0.02, -0.46))
    m = Model("behemoth", j, 2.35)
    p = m.pos
    hide, dark, stone = (0.24, 0.2, 0.22), (0.14, 0.11, 0.13), (0.36, 0.31, 0.3)
    s = m.group("skin", k=0.045, res=0.0135, bump=0.006, bump_freq=9)
    beast_trunk(m, s, hide, 1.65, 0)
    beast_legs(m, s, hide, dark, 1.95, 0.08, (0.3, 0.26, 0.24))
    o = p["head"]
    s.add(ell(o + V(0, 0.06, 0.05), V(0.22, 0.2, 0.22)), "head", hide)
    s.add(cone(o + V(0, 0.02, -0.08), o + V(0, -0.04, -0.33), 0.165, 0.13), "head", hide)
    s.add(cone(o + V(0, -0.11, 0.0), o + V(0, -0.17, -0.3), 0.11, 0.09), "head", dark, 0.014)
    s.cut(cone(o + V(0, -0.1, -0.15), o + V(0, -0.115, -0.5), 0.022, 0.03), 0.01)
    rock = m.group("stone", k=0.008, res=0.0135, bump=0.006, bump_freq=10, keep=0.3)
    horn = m.group("bone", k=0.004, res=0.0105, keep=0.45)
    hot = m.group("cracks", k=0.008, res=0.0115, keep=0.4, glow=(*LAVA, 3.5))
    eyes = m.group("eyes", res=0.0085, keep=0.6, k=0, glow=(*LAVA, 7.0))
    for f in curve([o + V(0, 0.09, -0.3), o + V(0, 0.27, -0.5), o + V(0, 0.58, -0.56)], 0.1, 0.008, 12):
        horn.add(f, "head", (0.42, 0.36, 0.3))
    rng = np.random.RandomState(4)
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.165, 0.1, -0.13), V(0.02, 0.018, 0.034)), "head", LAVA)
        for f in curve([o + V(x * 0.13, -0.12, -0.27), o + V(x * 0.25, -0.12, -0.42), o + V(x * 0.22, 0.09, -0.56)], 0.05, 0.004, 9):
            horn.add(f, "head", (0.6, 0.54, 0.44))
        for f in curve([o + V(x * 0.17, 0.18, 0.05), o + V(x * 0.38, 0.27, 0.05), o + V(x * 0.44, 0.2, -0.2)], 0.075, 0.008, 9):
            horn.add(f, "head", (0.42, 0.36, 0.3))
        rock.add(ell(o + V(x * 0.09, 0.2, -0.03), V(0.1, 0.05, 0.13)), "head", stone)
        for up, mid in (("arm", "fore"), ("thigh", "shin")):
            a, b = p[up + e], p[mid + e]
            rock.add(ell(a * 0.7 + b * 0.3 + V(x * 0.11, 0.04, 0), V(0.085, 0.2, 0.17), basis(b - a)), up + e, stone)
            for i in range(3):
                at = a * (0.95 - 0.25 * i) + b * (0.05 + 0.25 * i) + V(x * 0.17, 0.03, 0)
                rock.add(cone(at, at + V(x * 0.17, 0.09, 0.03), 0.05, 0.004), up + e, np.array(stone) * 1.25)
    for i in range(7):
        t = i / 6
        at = p["chest"] * (1 - t) + p["hips"] * t
        b = "chest" if t < 0.34 else "spine" if t < 0.7 else "hips"
        r = 0.32 - 0.05 * np.sin(t * np.pi)
        for w in np.linspace(-1.25, 1.25, 5):
            out = V(np.sin(w), np.cos(w), 0)
            rock.add(ell(at + out * V(r * 0.95, r * 1.05, 0), V(0.13, 0.05, 0.11), basis(out)), b, np.array(stone) * rng.uniform(0.8, 1.2))
            ln = (0.42 if abs(w) < 0.1 else 0.3) * (1.15 - 0.4 * abs(t - 0.4)) * rng.uniform(0.85, 1.15)
            rock.add(cone(at + out * r, at + out * (r + ln) + V(0, 0, 0.14), 0.062, 0.004), b, np.array(stone) * 1.3)
        if i < 6:
            for x in (-1, 1):
                q = at + V(0, 0, 0.085)
                pts = [q + V(x * np.sin(w) * r * 0.97, np.cos(w) * r * 1.02, 0.02 * (-1) ** k) for k, w in enumerate(np.linspace(0.1, 2.1, 7))]
                for u, v in zip(pts, pts[1:]):
                    hot.add(cone(u, v, 0.014, 0.012), b, LAVA)
    for i, f in enumerate(curve([p["hips"] + V(0, 0.1, 0.22), p["tail"] + V(0, -0.05, 0.12), p["tail2"] + V(0, -0.25, 0.1), p["tail2"] + V(0, -0.35, 0.38)], 0.13, 0.05, 12)):
        s.add(f, "tail" if i < 6 else "tail2", hide)
    club = p["tail2"] + V(0, -0.35, 0.42)
    rock.add(ell(club, V(0.14, 0.12, 0.15)), "tail2", stone)
    for i in range(12):
        a, y = i * 2.4, 1 - 2 * (i + 0.5) / 12
        out = V(np.cos(a) * np.sqrt(1 - y * y), y, np.sin(a) * np.sqrt(1 - y * y))
        rock.add(cone(club + out * 0.1, club + out * 0.27, 0.042, 0.003), "tail2", np.array(stone) * 1.3)
    return m


def baphomet():
    """Бафомет: козлиная голова, свеча между рогами, чёрные крылья."""
    j = wing_bones(skeleton(sh=0.3, hunch=0.12, arm=1.15, spread=1.4, crouch=0.35), 1.35, 1.1)
    m = Model("baphomet", j, 2.1)
    p = m.pos
    skin, fur, glow = (0.3, 0.2, 0.21), (0.09, 0.07, 0.08), (1.0, 0.12, 0.2)
    s = m.group("skin", k=0.03, bump=0.004, bump_freq=12)
    body(m, s, skin, bulk=1.2, limb=1.1, dark=(0.15, 0.09, 0.1), hands=1.35, feet=False)
    claws(m, 0.09, 0.012, (0.1, 0.08, 0.09))
    o = p["head"]
    h = m.group("head", "cloth", k=0.022, res=0.0095, bump=0.004, bump_freq=26)
    h.add(ell(o + V(0, 0.1, 0.01), V(0.095, 0.105, 0.11)), "head", fur)
    h.add(cone(o + V(0, 0.08, -0.05), o + V(0, -0.055, -0.23), 0.078, 0.046), "head", fur)
    h.add(ell(o + V(0, -0.06, -0.235), V(0.045, 0.036, 0.035)), "head", (0.2, 0.13, 0.14))
    h.add(cone(o + V(0, 0.0, 0.0), o + V(0, -0.105, -0.17), 0.056, 0.03), "head", fur, 0.01)
    h.cut(cone(o + V(0, -0.065, -0.12), o + V(0, -0.095, -0.28), 0.008, 0.012), 0.004)
    for f in curve([o + V(0, -0.12, -0.17), o + V(0, -0.24, -0.19), o + V(0, -0.36, -0.13)], 0.03, 0.003, 7):
        h.add(f, "head", (0.16, 0.13, 0.14))
    eyes = m.group("eyes", res=0.0065, keep=0.6, k=0, glow=(*glow, 7.0))
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.068, 0.085, -0.07), V(0.013, 0.014, 0.027), basis(V(0, 1, 0), (x * 0.5, 0, 1))), "head", glow)
        for f in curve([o + V(x * 0.085, 0.09, 0.02), o + V(x * 0.2, 0.08, 0.03), o + V(x * 0.27, 0.02, 0.0)], 0.033, 0.006, 7):
            h.add(f, "head", fur, 0.01)
    horns(m, [(0.055, 0.17, 0.0), (0.15, 0.33, 0.07), (0.3, 0.45, 0.1), (0.4, 0.62, 0.0), (0.34, 0.76, -0.08)], 0.045, (0.2, 0.17, 0.16), 1.0)
    wax = m.group("wax", "skin", k=0.01, res=0.0085)
    wax.add(cone(o + V(0, 0.19, -0.01), o + V(0, 0.42, -0.01), 0.034, 0.026), "head", (0.7, 0.62, 0.5))
    for i in range(6):
        a = i / 6 * 2 * np.pi
        at = o + V(np.cos(a) * 0.026, 0.41, np.sin(a) * 0.026 - 0.01)
        wax.add(cone(at, at + V(np.cos(a) * 0.012, -0.07 - 0.03 * (i % 3), np.sin(a) * 0.012), 0.011, 0.013), "head", (0.7, 0.62, 0.5))
    rng = np.random.RandomState(8)
    flames(m, [(o + V(0, 0.42, -0.01) + rng.uniform(-0.01, 0.01, 3), V(rng.uniform(-0.15, 0.15), 1, rng.uniform(-0.15, 0.15)), "head") for _ in range(4)], 0.19, seed=6, width=0.03)
    sign = m.group("sign", k=0.003, res=0.0085, keep=0.5, glow=(*glow, 4.5))
    star = [o + V(np.sin(i * 4 * np.pi / 5) * 0.034, 0.145 - np.cos(i * 4 * np.pi / 5) * 0.034, -0.104 + 0.012 * np.cos(i * 4 * np.pi / 5)) for i in range(6)]
    for a, b in zip(star, star[1:]):
        sign.add(cone(a, b, 0.006, 0.006), "head", glow)
    c = p["chest"] + V(0, 0.02, -0.225)
    ring = [c + V(np.cos(a) * 0.11, np.sin(a) * 0.11, 0.02 * abs(np.cos(a))) for a in np.linspace(0, 2 * np.pi, 17)]
    star = [c + V(np.sin(i * 4 * np.pi / 5) * 0.11, -np.cos(i * 4 * np.pi / 5) * 0.11, 0.01) for i in range(6)]
    for line in (ring, star):
        for a, b in zip(line, line[1:]):
            sign.add(cone(a, b, 0.01, 0.01), "chest", glow)
    legs = []
    hoof = m.group("bone", k=0.004, res=0.0085, keep=0.5)
    for x, e in SIDES:
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        for _ in range(60):
            a, w = rng.uniform(0, 2 * np.pi), rng.rand()
            out = V(np.cos(a), 0, np.sin(a))
            if rng.rand() < 0.6:
                legs.append((t * (1 - w) + k * w + out * (0.13 - 0.03 * w), out * 0.45 + V(0, -1, 0), "thigh" + e))
            else:
                legs.append((k * (1 - w) + an * w + out * (0.075 - 0.02 * w), out * 0.4 + V(0, -1, 0), "shin" + e))
        for side in (-1, 1):
            hoof.add(cone(an + V(side * 0.026, 0.0, -0.02), an + V(side * 0.036, -0.09, -0.09), 0.045, 0.05), "foot" + e, (0.08, 0.07, 0.07))
        g = m.group("metal", k=0.005, res=0.0095, keep=0.4)
        f, w = p["fore" + e], p["hand" + e]
        for i in range(3):
            g.add(belt(f * (0.65 - 0.2 * i) + w * (0.35 + 0.2 * i), 0.066 - 0.004 * i, 0.066 - 0.004 * i, 0.014), "fore" + e, (0.6, 0.42, 0.18))
    for i in range(60):
        a = rng.uniform(0, 2 * np.pi)
        out = V(np.cos(a), 0, np.sin(a))
        legs.append((p["hips"] + out * V(0.17, 0, 0.14) + V(0, rng.uniform(-0.05, 0.12), 0), out * 0.4 + V(0, -1, 0), "hips"))
    tufts(m, "fur", legs, 0.17, fur, 8, 0.034)
    mane(m, 40, 0.24, fur, 5, 0.14)
    wings(m, (0.12, 0.08, 0.09), (0.3, 0.04, 0.07), 1.35, 1.1, 1.15)
    grip = p["hand_r"] + V(0, -0.06, -0.03)
    d = unit(V(0, 1, -0.2))
    g = m.group("metal", k=0.005, res=0.0095, keep=0.4)
    g.add(cone(grip - d * 0.75, grip + d * 0.95, 0.021, 0.021), "hand_r", (0.12, 0.1, 0.11))
    top = grip + d * 0.95
    for x in (-1, 0, 1):
        for f in curve([top, top + V(x * 0.16, 0.06, 0), top + V(x * 0.17, 0.3, -0.03), top + V(x * 0.12, 0.44, -0.05)] if x else [top, top + d * 0.5], 0.026, 0.003, 8):
            g.add(f, "hand_r", (0.45, 0.4, 0.42))
        sign.add(cone(top + V(x * 0.165, 0.14, -0.02), top + V(x * 0.15, 0.36, -0.045), 0.01, 0.003), "hand_r", glow)
    trophy(m, top - d * 0.06 + V(0, 0, -0.03), 1.0, "hand_r")
    ball = p["hand_l"] + V(0, 0.09, -0.13)
    flames(m, [(ball + rng.uniform(-0.03, 0.03, 3), V(rng.uniform(-0.3, 0.3), 1, rng.uniform(-0.3, 0.3)), "hand_l") for _ in range(9)], 0.24, seed=3, width=0.05)
    return m


def totem():
    """Ритуальный тотем: столб из черепов и рогов с горящими рунами."""
    m = Model("totem", {"hips": (None, V(0, 0.2, 0)), "spine": ("hips", V(0, 0.7, 0)), "chest": ("spine", V(0, 1.2, 0)), "neck": ("chest", V(0, 1.5, 0)), "head": ("neck", V(0, 1.65, 0))}, 1.35)
    rock = m.group("stone", k=0.012, res=0.0125, bump=0.008, bump_freq=9)
    stone, bone = (0.2, 0.17, 0.18), (0.62, 0.55, 0.42)
    rock.add(cone(V(0, -0.05, 0), V(0, 0.18, 0), 0.4, 0.3), "hips", stone)
    rock.add(cone(V(0, 0.1, 0), V(0, 1.5, 0), 0.21, 0.15), "spine", stone)
    for i in range(9):
        a = i / 9 * 2 * np.pi
        root = V(np.cos(a) * 0.3, 0.02, np.sin(a) * 0.3)
        rock.add(cone(root, root + V(np.cos(a) * 0.14, 0.34, np.sin(a) * 0.14), 0.07, 0.004), "hips", np.array(stone) * 1.4)
    for i in range(3):
        for k in range(3):
            a = k / 3 * 2 * np.pi + i * 0.5
            out = V(np.sin(a), 0, -np.cos(a))
            trophy(m, V(0, 0.42 + 0.4 * i, 0) + out * (0.2 - 0.02 * i), 1.35, "spine" if i < 2 else "chest", a)
    horn = m.group("bone", k=0.004, res=0.0095, keep=0.45)
    for x, _ in SIDES:
        for f in curve([V(x * 0.1, 1.45, 0), V(x * 0.42, 1.55, 0), V(x * 0.5, 1.95, -0.05)], 0.07, 0.006, 10):
            horn.add(f, "head", bone)
        for f in curve([V(x * 0.14, 0.95, 0), V(x * 0.38, 1.0, 0.02), V(x * 0.44, 1.22, 0)], 0.045, 0.005, 8):
            horn.add(f, "chest", bone)
    fire = m.group("rune", k=0.006, res=0.0105, keep=0.45, glow=(*LAVA, 4.5))
    for i in range(3):
        fire.add(turned(belt(V(0, 0, 0), 0.215 - 0.02 * i, 0.215 - 0.02 * i, 0.012), V(0, 0.24 + 0.4 * i, 0), basis(V(0.12 * (-1) ** i, 1, 0.1))), "spine", LAVA)
    fire.add(ell(V(0, 1.72, 0), V(0.11, 0.14, 0.11)), "head", LAVA)
    flames(m, [(V(0, 1.75, 0), V(np.cos(a) * 0.35, 1, np.sin(a) * 0.35), "head") for a in np.linspace(0, 2 * np.pi, 7)[:-1]], 0.38, seed=2, width=0.06)
    return m


ALL = [totem, chain_fiend, hell_mortar, locust, locust_lord, bone_legate, behemoth, baphomet]
