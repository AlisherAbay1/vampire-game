"""Фараон: мумия в золоте, шакалоголовый судья и солнечный скарабей."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, feather_wings, plate_trim, wraps
from gear import skull as trophy
from sculpt import V, Model, basis, belt, box, cone, ell, skirt, turned, unit

GOLD = (0.78, 0.56, 0.18)
LAPIS = (0.16, 0.28, 0.75)
LINEN = (0.62, 0.54, 0.4)
SUN = (1.0, 0.68, 0.15)


def nemes(m, size, bone="head", neck="chest"):
    """Полосатый платок фараона с коброй."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    g = m.group("nemes", "leather", k=0.006, res=0.0085 * max(size, 1), keep=0.4)
    for i in range(9):
        t = i / 8
        col = np.array(GOLD) * 1.1 if i % 2 == 0 else LAPIS
        g.add(ell(q(0, 0.215 - 0.19 * t, 0.035), V(0.085 + 0.075 * np.sin(np.pi * 0.62 * t + 0.2), 0.0195, 0.1 - 0.02 * t) * size), bone, col, 0.004)
        for x, _ in SIDES:
            if t > 0.35:
                g.add(ell(q(x * (0.115 + 0.012 * t), 0.2 - 0.36 * t, -0.015 - 0.05 * t), V(0.034, 0.0245, 0.032) * size), bone, col, 0.004)
    g.cut(ell(q(0, 0.06, -0.09), V(0.071, 0.1, 0.085) * size), 0.004)
    g.add(belt(q(0, 0.162, 0.012), 0.092 * size, 0.103 * size, 0.011 * size), bone, GOLD, 0.002)
    for f in curve([q(0, 0.16, -0.09), q(0, 0.2, -0.15), q(0, 0.25, -0.1), q(0, 0.27, -0.145)], 0.012 * size, 0.011 * size, 8):
        g.add(f, bone, GOLD, 0.004)
    g.add(ell(q(0, 0.235, -0.112), V(0.026, 0.03, 0.008) * size), bone, GOLD, 0.004)


def collar(m, size=1.0):
    """Широкое ожерелье из рядов золота и лазурита."""
    n = m.pos["neck"]
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    for row in range(4):
        r = (0.105 + 0.035 * row) * size
        for i in range(20 + 3 * row):
            a = i / (20 + 3 * row) * 2 * np.pi
            at = n + V(np.cos(a) * r * 1.2, -0.015 - 0.026 * row - 0.02 * row * max(0, -np.sin(a)), np.sin(a) * r)
            g.add(ell(at, V(0.019, 0.017, 0.014) * size, basis(V(np.cos(a) * 0.5, 1, np.sin(a) * 0.5))), "chest", (GOLD, LAPIS, GOLD, (0.55, 0.12, 0.08))[row], 0.003)


def kilt(m, wide=0.26, low=0.46):
    r = m.group("cloth", k=0.015, bump=0.003)
    p = m.pos
    r.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, low, 0), 0.165, wide, 16, 0.014, 1.2, 0.03), "skirt", LINEN)
    g = m.groups["metal"]
    g.add(belt(p["hips"] + V(0, 0.09, 0), 0.178, 0.158, 0.026), "hips", GOLD)
    for i in range(7):
        y = p["hips"][1] + 0.03 - 0.065 * i
        g.add(box(V(0, y, -0.18 - 0.012 * i), V(0.045 + 0.005 * i, 0.028, 0.01), 0.006), "skirt", GOLD if i % 2 == 0 else LAPIS)


def ankh(m, at, size, bone, name="metal"):
    g = m.groups[name]
    ring = [at + V(np.cos(a) * 0.055, 0.075 + np.sin(a) * 0.075, 0) * size for a in np.linspace(0, 2 * np.pi, 17)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.014 * size, 0.014 * size), bone, GOLD)
    g.add(cone(at, at + V(0, -0.2, 0) * size, 0.015 * size, 0.022 * size), bone, GOLD)
    g.add(cone(at + V(-0.085, -0.015, 0) * size, at + V(0.085, -0.015, 0) * size, 0.019 * size, 0.019 * size), bone, GOLD)


def sun_disc(m, at, r, bone):
    """Солнечный диск с лучами."""
    lying = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)])
    lit = m.group("sun", k=0, res=0.0115, keep=0.5, glow=(*SUN, 2.6))
    lit.add(turned(belt(V(0, 0, 0), r, r, 0.022), at, lying), bone, SUN)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    ring = [at + V(np.cos(a), np.sin(a), 0) * r * 1.08 for a in np.linspace(0, 2 * np.pi, 33)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, r * 0.085, r * 0.085), bone, GOLD)
    for i in range(16):
        d = V(np.cos(i * np.pi / 8), np.sin(i * np.pi / 8), 0)
        g.add(cone(at + d * r * 1.1, at + d * r * (1.65 if i % 2 == 0 else 1.38), r * 0.09, 0.002), bone, GOLD)


def pharaoh_1():
    """Мумия царя с посохом и цепом."""
    m = Model("pharaoh_1", cape_bones(skeleton(sh=0.23, arm=1.12)), 1.8)
    p = m.pos
    s = m.group("skin", k=0.02, bump=0.004, bump_freq=16)
    body(m, s, (0.36, 0.3, 0.24), bulk=0.98, limb=0.92, hands=1.2, feet=False)
    head(m, s, (0.36, 0.3, 0.24), SUN, 1.08, jaw=1.05, mouth=0.012, teeth=True, eye_size=1.2)
    for _, e in SIDES:
        wraps(m, p["arm" + e], p["fore" + e], 0.066, 0.055, "arm" + e, LINEN, 9)
        wraps(m, p["fore" + e], p["hand" + e], 0.055, 0.042, "fore" + e, LINEN, 9)
        wraps(m, p["thigh" + e] + V(0, -0.1, 0), p["shin" + e], 0.092, 0.066, "thigh" + e, LINEN, 9)
        wraps(m, p["shin" + e], p["foot" + e], 0.062, 0.05, "shin" + e, LINEN, 10)
    w = m.group("wraps_cloth", "cloth", k=0.003, res=0.009, keep=0.4)
    for i in range(13):
        y = p["chest"][1] + 0.12 - 0.035 * i
        wide = 0.195 - 0.004 * i
        w.add(belt(V(0, y, 0.0), wide, wide * 0.72, 0.0155), "chest" if i < 5 else "spine" if i < 9 else "hips", np.array(LINEN) * (0.75 + 0.3 * (i % 2)), 0.002)
    rng = np.random.RandomState(3)
    for i in range(12):
        bone = ["fore_l", "fore_r", "arm_l", "arm_r", "chest", "spine"][i % 6]
        at = p[bone] + V(rng.uniform(-0.05, 0.05), 0, rng.uniform(-0.08, 0.08))
        for f in curve([at, at + V(rng.uniform(-0.1, 0.1), -0.15, 0.08), at + V(rng.uniform(-0.15, 0.15), -0.4, 0.15)], 0.017, 0.007, 6):
            w.add(f, bone, LINEN, 0.006)
    nemes(m, 1.1)
    m.group("metal", k=0.004, res=0.0095, keep=0.4)
    collar(m)
    kilt(m, 0.25, 0.5)
    g = m.groups["metal"]
    o = p["head"]
    g.add(cone(o + V(0, -0.03, -0.085), o + V(0, -0.17, -0.11), 0.014, 0.021), "head", GOLD)
    for x, e in SIDES:
        for t in (0.12, 0.88):
            g.add(belt(p["fore" + e] * (1 - t) + p["hand" + e] * t, 0.062, 0.062, 0.022), "fore" + e, GOLD)
        g.add(ell(p["arm" + e] + V(x * 0.02, 0.035, 0), V(0.1, 0.055, 0.1)), "arm" + e, GOLD)
    cape(m, (0.45, 0.36, 0.2), 0.42, 1.35, rag=0.3)
    grip = p["hand_r"] + V(0, -0.07, -0.03)
    d = unit(V(0.03, 1, -0.1))
    for i in range(14):
        at = grip + d * (-0.7 + 0.1 * i)
        g.add(cone(at, at + d * 0.1, 0.018, 0.018), "hand_r", GOLD if i % 2 else LAPIS)
    top = grip + d * 0.7
    for f in curve([top, top + V(0, 0.2, 0), top + V(0, 0.26, -0.22), top + V(0, 0.08, -0.2)], 0.02, 0.016, 10):
        g.add(f, "hand_r", GOLD)
    grip = p["hand_l"] + V(0, -0.07, -0.03)
    d = unit(V(-0.1, 0.55, -0.8))
    g.add(cone(grip - d * 0.15, grip + d * 0.35, 0.017, 0.017), "hand_l", GOLD)
    for i in range(3):
        end = grip + d * 0.35
        chain(m, [end, end + V((i - 1) * 0.08, -0.17, -0.06), end + V((i - 1) * 0.11, -0.4, -0.05)], "hand_l", 0.02, GOLD)
        g.add(ell(end + V((i - 1) * 0.11, -0.43, -0.05), V(0.028, 0.045, 0.028)), "hand_l", LAPIS)
    veins(m, SUN, 3.5, chest_cracks(m, 1.05, 0.14), 0.008)
    return m


def pharaoh_2():
    """Шакалоголовый судья мёртвых с весами душ и секирой."""
    m = Model("pharaoh_2", cape_bones(skeleton(sh=0.29, arm=1.18, spread=1.4, crouch=0.15)), 1.8)
    p = m.pos
    hide, dark = (0.22, 0.2, 0.25), (0.15, 0.13, 0.17)
    s = m.group("skin", k=0.024, res=0.0115, bump=0.002, bump_freq=16)
    body(m, s, hide, bulk=1.25, limb=1.18, dark=dark, hands=1.2)
    claws(m, 0.07, 0.009, GOLD)
    head(m, s, hide, SUN, 1.25, jaw=0.75, snout=0.15, ears=0, mouth=0.014, teeth=True, eye_size=1.1)
    o = p["head"]
    ear = m.group("ears", "skin", k=0.012, res=0.0095)
    for x, _ in SIDES:
        for i in range(8):
            t = i / 7
            ear.add(ell(o + V(x * (0.07 + 0.035 * t), 0.19 + 0.3 * t, 0.02 - 0.01 * t), V(0.044 * (1 - t) ** 0.7 + 0.006, 0.04, 0.02)), "head", hide)
        ear.cut(ell(o + V(x * 0.085, 0.28, -0.012), V(0.02, 0.11, 0.015)), 0.008)
    s.add(ell(o + V(0, 0.055, -0.305), 0.022), "head", (0.05, 0.04, 0.05), 0.004)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    for i in range(8):
        t = i / 7
        g.add(ell(o + V(0, 0.16 - 0.25 * t, 0.075 + 0.015 * t), V(0.11 + 0.05 * t, 0.017, 0.06)), "head", GOLD if i % 2 == 0 else LAPIS)
    collar(m, 1.35)
    kilt(m, 0.3, 0.44)
    pauldron(m, GOLD, 1.4, 0)
    for i in range(3):
        g.add(ell(p["chest"] + V(0, 0.01 - 0.09 * i, -0.09), V(0.17 - 0.015 * i, 0.045, 0.09)), "chest" if i < 2 else "spine", np.array(GOLD) * (0.8 + 0.2 * (i % 2)))
    for x, e in SIDES:
        a, f, w, k, an = (p[n + e] for n in ("arm", "fore", "hand", "shin", "foot"))
        g.add(cone(f * 0.7 + w * 0.3, w, 0.062, 0.058), "fore" + e, GOLD)
        g.add(belt(a * 0.4 + f * 0.6, 0.07, 0.07, 0.018), "arm" + e, GOLD)
        g.add(cone(k * 0.85 + an * 0.15, an, 0.074, 0.056), "shin" + e, GOLD)
        g.add(ell(k + V(0, 0, -0.03), V(0.062, 0.075, 0.055)), "shin" + e, LAPIS)
        for i in range(4):
            q = a + V(x * (0.05 + 0.03 * i), 0.1 - 0.02 * i, 0.02)
            g.add(ell(q + V(x * 0.05, 0.1, 0.03), V(0.02, 0.12, 0.009), basis(V(x * (0.3 + 0.15 * i), 1, 0.2))), "arm" + e, GOLD if i % 2 else LAPIS, 0.003)
    cape(m, (0.2, 0.26, 0.55), 0.5, 1.4, rag=0.15, back=0.18)
    sun_disc(m, o + V(0, 0.36, 0.12), 0.13, "head")
    grip = p["hand_r"] + V(0, -0.08, -0.03)
    d = unit(V(0.05, 0.95, -0.35))
    g.add(cone(grip - d * 0.75, grip + d * 0.95, 0.021, 0.023), "hand_r", LAPIS)
    q = basis(d, (1, 0, 0))
    top = grip + d * 0.8
    for i in range(13):
        a = -1.25 + 2.5 * i / 12
        at = top + q[2] * (0.06 + 0.2 * np.cos(a)) + d * 0.24 * np.sin(a)
        g.add(ell(at, V(0.012, 0.045, 0.07), q), "hand_r", np.array(GOLD) * 0.9, 0.01)
    lit = m.group("edge", k=0.004, res=0.0095, keep=0.5, glow=(*SUN, 4.0))
    for i in range(12):
        a, b = -1.25 + 2.5 * i / 12, -1.25 + 2.5 * (i + 1) / 12
        edge = lambda c: top + q[2] * (0.06 + 0.265 * np.cos(c)) + d * 0.29 * np.sin(c)
        lit.add(cone(edge(a), edge(b), 0.011, 0.011), "hand_r", SUN)
    g.add(cone(top + d * 0.1, top + d * 0.35, 0.03, 0.002), "hand_r", GOLD)
    grip = p["hand_l"] + V(0, -0.08, -0.05)
    g.add(cone(grip + V(-0.22, 0, 0), grip + V(0.22, 0, 0), 0.014, 0.014), "hand_l", GOLD)
    for x in (-1, 1):
        end = grip + V(x * 0.22, 0, 0)
        pan = end + V(0, -0.3 + 0.05 * x, 0)
        for i in range(3):
            a = i * 2.1
            chain(m, [end, pan + V(np.cos(a) * 0.07, 0.01, np.sin(a) * 0.07)], "hand_l", 0.011, GOLD)
        g.add(ell(pan, V(0.082, 0.018, 0.082)), "hand_l", GOLD)
        if x > 0:
            lit.add(ell(pan + V(0, 0.045, 0), 0.035), "hand_l", SUN)
        else:
            trophy(m, pan + V(0, 0.015, 0), 0.55, "hand_l")
    veins(m, SUN, 4.0, [("arm" + e, [p["arm" + e] + V(x * 0.05, -0.05, -0.07), p["arm" + e] * 0.6 + p["fore" + e] * 0.4 + V(x * 0.03, 0, -0.07)]) for x, e in SIDES], 0.008)
    return m


def pharaoh_3():
    """Скарабей-колосс: золотой панцирь, маска царя и солнце между крыльями."""
    j = {"hips": (None, V(0, 0.62, 0.32)), "spine": ("hips", V(0, 0.68, 0.05)), "chest": ("spine", V(0, 0.72, -0.26)),
         "neck": ("chest", V(0, 0.8, -0.5)), "head": ("neck", V(0, 0.86, -0.62)), "tail": ("hips", V(0, 0.6, 0.7))}
    for x, e in SIDES:
        j["arm" + e] = ("chest", V(x * 0.26, 0.6, -0.5))
        j["fore" + e] = ("arm" + e, V(x * 0.52, 0.78, -0.75))
        j["hand" + e] = ("fore" + e, V(x * 0.42, 0.45, -1.05))
        j["wing" + e] = ("chest", V(x * 0.1, 1.0, -0.12))
        j["wing2" + e] = ("wing" + e, V(x * 0.62, 1.42, 0.16))
    n = 0
    for i in range(4):
        for x, _ in SIDES:
            z = -0.26 + 0.2 * i
            j[f"leg{n}"] = ("spine", V(x * 0.3, 0.55, z))
            j[f"knee{n}"] = (f"leg{n}", V(x * 0.8, 0.86, z + (i - 1.5) * 0.2))
            n += 1
    m = Model("pharaoh_3", j, 1.8)
    p = m.pos
    s = m.group("shell", "metal", k=0.014, res=0.0135, bump=0.002, bump_freq=12, keep=0.35)
    deep = (0.1, 0.17, 0.42)
    s.add(ell(V(0, 0.62, 0.12), V(0.42, 0.3, 0.58)), "spine", deep)
    # Надкрылья: купол со швом и лазурными жилками.
    dome, size = V(0, 0.7, 0.2), V(0.45, 0.35, 0.56)
    s.add(ell(dome, size), "spine", GOLD, 0.004)

    def ridge(u, z):
        return dome + size * V(np.sin(u) * np.cos(z), np.cos(u) * np.cos(z), np.sin(z)) * 1.004
    s.cut(ell(dome + V(0, 0.33, 0.05), V(0.011, 0.07, 0.6)), 0.008)
    trim = m.group("trim", "metal", k=0.004, res=0.0115, keep=0.35)
    for x, _ in SIDES:
        for i in range(5):
            line = [ridge(x * (0.1 + 0.3 * i), z) for z in np.linspace(-0.95, 1.2, 15)]
            for a, b in zip(line, line[1:]):
                trim.add(cone(a, b, 0.017, 0.017), "spine", LAPIS if i % 2 == 0 else np.array(GOLD) * 1.2)
        for i in range(3):
            trim.add(ell(ridge(x * 0.55, -0.35 + 0.42 * i), V(0.05, 0.05, 0.05)), "spine", (0.7, 0.14, 0.1))
    s.add(ell(V(0, 0.72, -0.36), V(0.36, 0.25, 0.2)), "chest", LAPIS)
    for i in range(11):
        a = -0.2 + i * (np.pi + 0.4) / 10
        s.add(ell(V(np.cos(a) * 0.35, 0.74 + np.sin(a) * 0.24, -0.4), 0.034), "chest", GOLD)
    lit = m.group("joints", k=0.01, res=0.0125, keep=0.4, glow=(*SUN, 3.5))
    for k in range(8):
        a, b = p[f"leg{k}"], p[f"knee{k}"]
        x = np.sign(a[0])
        foot = V(b[0] + x * 0.34, 0.0, b[2] + (b[2] - a[2]) * 0.5)
        lit.add(ell(b, 0.052), f"knee{k}", SUN)
        s.add(cone(a, b, 0.075, 0.05), f"leg{k}", deep)
        s.add(ell((a + b) / 2 + V(0, 0.03, 0), V(0.07, 0.24, 0.065), basis(b - a)), f"leg{k}", GOLD)
        s.add(cone(b, foot, 0.052, 0.006), f"knee{k}", GOLD)
        for t in (0.25, 0.45, 0.65):
            q = b * (1 - t) + foot * t
            s.add(cone(q, q + V(x * 0.11, 0.06, 0), 0.022, 0.002), f"knee{k}", GOLD)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        s.add(cone(a, f, 0.08, 0.085), "arm" + e, GOLD)
        lit.add(ell(f, 0.08), "fore" + e, SUN)
        s.add(cone(f, w, 0.09, 0.06), "fore" + e, deep)
        for i in range(5):
            at = f * (1 - i / 5) + w * i / 5
            s.add(cone(at, at + V(-x * 0.1, -0.02, -0.12), 0.03, 0.002), "fore" + e, GOLD)
        for f2 in curve([w, w + V(-x * 0.02, -0.2, -0.12), w + V(-x * 0.16, -0.38, -0.08)], 0.062, 0.004, 8):
            s.add(f2, "hand" + e, GOLD)
    skin = m.group("mask", "metal", k=0.012, res=0.0095, keep=0.4)
    head(m, skin, GOLD, SUN, 1.75, jaw=1.0, mouth=0.006, eye_size=1.25)
    nemes(m, 1.8)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    o = p["head"]
    g.add(cone(o + V(0, -0.05, -0.14), o + V(0, -0.28, -0.18), 0.024, 0.036), "head", GOLD)
    for x, _ in SIDES:
        for f in curve([o + V(x * 0.1, -0.06, -0.1), o + V(x * 0.24, -0.16, -0.3), o + V(x * 0.05, -0.2, -0.42)], 0.045, 0.005, 9):
            s.add(f, "head", deep)
    feather_wings(m, (0.62, 0.45, 0.16), (0.12, 0.22, 0.6), 1.25, 3)
    c = V(0, 1.75, 0.1)
    for x in (-1, 1):
        for f in curve([V(x * 0.12, 1.02, -0.15), V(x * 0.42, 1.35, 0.05), V(x * 0.38, 1.85, 0.12), V(x * 0.12, 2.05, 0.1)], 0.05, 0.008, 12):
            g.add(f, "chest", GOLD)
    sun_disc(m, c, 0.21, "chest")
    lines = []
    for x, _ in SIDES:
        for i in range(4):
            at = V(x * (0.12 + 0.07 * i), 0.99 - 0.055 * i, 0.0 + 0.1 * i)
            lines.append(("spine", [at, at + V(x * 0.04, 0.0, 0.08), at + V(x * 0.01, -0.01, 0.16)]))
    veins(m, SUN, 4.0, lines, 0.012)
    return m


ALL = [pharaoh_3, pharaoh_2, pharaoh_1]
