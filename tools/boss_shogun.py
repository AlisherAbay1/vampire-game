"""Босс «Сёгун теней»: сёгун, óни, шестирукий асура."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, belt, box, cone, crystal, ell, skirt, unit

VIOLET, GOLD, LACQUER = (0.65, 0.25, 1.0), (0.7, 0.5, 0.2), (0.1, 0.07, 0.13)


def shogun1():
    """Сёгун в полном доспехе, около 3.7 м."""
    m = Model("shogun1", cape_bones(skeleton(sh=0.24, spread=1.3)), 1.9)
    p = m.pos
    s = m.group("skin", k=0.022)
    body(m, s, (0.16, 0.13, 0.18), torso=False)
    head(m, s, (0.35, 0.05, 0.08), VIOLET, 1.05, jaw=1.2, mouth=0.02, teeth=True, eye_size=1.5)
    samurai(m, LACQUER, (0.55, 0.1, 0.16), 1.05)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.05, 0), V(0, 0.32, 0), 0.13, 0.26, 8, 0.03, 1.2, 0.05), "skirt", (0.2, 0.05, 0.12))
    cape(m, (0.28, 0.04, 0.16), 0.5, 1.4, rag=0.25, back=0.17)
    blade_long(m, "hand_r", p["hand_r"] + V(-0.02, -0.08, -0.03), V(0.05, 0.45, -1), 1.15, 0.05, (*VIOLET, 4.5))
    sheath = m.group("leather", k=0.01, res=0.011)
    for i in range(2):
        a = p["hips"] + V(-0.22, 0.1 - 0.05 * i, -0.25)
        sheath.add(cone(a, a + V(-0.06, -0.2, 0.85), 0.024, 0.018), "hips", (0.3, 0.06, 0.12))
    return m


def shogun2():
    """Óни с шипастой палицей, около 5.4 м."""
    m = Model("shogun2", cape_bones(skeleton(sh=0.33, hunch=0.3, arm=1.22, spread=1.6, crouch=0.35)), 2.75)
    p = m.pos
    col, dark = (0.2, 0.15, 0.4), (0.14, 0.1, 0.26)
    s = m.group("skin", k=0.034, res=0.0125, bump=0.005, bump_freq=13)
    body(m, s, col, bulk=1.5, limb=1.55, dark=dark, hands=1.15)
    head(m, s, col, (1.0, 0.8, 0.25), 1.35, jaw=1.5, ears=1.0, mouth=0.03, teeth=True, eye_size=1.3)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    o = p["head"]
    for x, _ in SIDES:
        rib(m, [o + V(x * 0.06, 0.0, -0.13), o + V(x * 0.1, 0.03, -0.2), o + V(x * 0.09, 0.15, -0.18)], 0.021, 0.002, "head", BONE, 7)
    horns(m, [(0.05, 0.17, -0.07), (0.1, 0.3, -0.13), (0.17, 0.45, -0.1), (0.13, 0.62, 0.0)], 0.04, (0.55, 0.2, 0.18), 1.25)
    hair = m.group("hair", "cloth", k=0.012, res=0.012)
    rng = np.random.RandomState(3)
    for i in range(46):
        a = rng.uniform(-0.25, np.pi + 0.25)
        root = o + V(np.cos(a) * 0.1, 0.1 + 0.08 * rng.rand(), 0.02 + np.sin(a) * 0.1)
        d = V(np.cos(a) * 0.55, rng.uniform(-0.3, 0.35), 0.45 + 0.4 * np.sin(a))
        hair.add(cone(root, root + unit(d) * rng.uniform(0.2, 0.42), 0.034, 0.003), "head", (0.85, 0.8, 0.85))
    for x, e in SIDES:
        lamellar(m, p["arm" + e] + V(x * 0.13, 0.1, 0), "arm" + e, 0.14, 4, LACQUER, (0.55, 0.1, 0.16), 0.02, 0.05, (x, 0.35, 0))
        f, w = p["fore" + e], p["hand" + e]
        m.group("metal").add(cone(f * 0.5 + w * 0.5, w, 0.088, 0.07), "fore" + e, GOLD)
    for i in range(7):
        a = i / 7 * 2 * np.pi - np.pi / 2
        d = V(np.cos(a), 0, np.sin(a))
        bone = "thigh_l" if d[0] < -0.3 else "thigh_r" if d[0] > 0.3 else "hips"
        lamellar(m, p["hips"] + V(d[0] * 0.24, 0.02, d[2] * 0.21), bone, 0.09, 4, LACQUER, (0.55, 0.1, 0.16), out=d)
    rope = m.group("leather", k=0.01, res=0.012)
    for i in range(26):
        a = i / 26 * 2 * np.pi
        rope.add(ell(p["hips"] + V(np.cos(a) * 0.235, 0.1, np.sin(a) * 0.2), V(0.04, 0.05, 0.035)), "hips", (0.65, 0.56, 0.38) if i % 2 else (0.5, 0.42, 0.28))
    w = p["hand_r"] + V(-0.02, -0.09, -0.02)
    d = unit(V(0.05, 0.6, -0.8))
    club = m.group("metal")
    club.add(cone(w - d * 0.25, w + d * 0.2, 0.025, 0.03), "hand_r", (0.3, 0.1, 0.1))
    club.add(cone(w + d * 0.2, w + d * 1.0, 0.05, 0.1), "hand_r", (0.2, 0.18, 0.22))
    q = basis(d)
    for i in range(7):
        for k in range(6):
            a = k * 1.05 + i * 0.5
            r = 0.055 + 0.0065 * i
            root = w + d * (0.32 + 0.1 * i) + (q[0] * np.cos(a) + q[2] * np.sin(a)) * r
            club.add(cone(root, root + (root - w - d * (0.32 + 0.1 * i)) * 0.8, 0.02, 0.003), "hand_r", GOLD)
    lines = chest_cracks(m, 1.5, 0.14)
    for x, e in SIDES:
        a, f = p["arm" + e], p["fore" + e]
        lines.append(("arm" + e, [a + V(x * 0.05, -0.05, -0.1), a * 0.5 + f * 0.5 + V(x * 0.02, 0, -0.095), f + V(x * 0.03, 0.02, -0.065)]))
    veins(m, VIOLET, 5.0, lines, 0.01)
    return m


def shogun3():
    """Асура: три лица, шесть рук с клинками, около 7.4 м."""
    j = skeleton(sh=0.3, hunch=0.12, arm=1.15, spread=1.6, crouch=0.35)
    c = j["chest"][1]
    ups = {"2": (0.24, 0.2, 0.02), "3": (0.22, 0.02, 0.05)}
    for x, e in SIDES:
        for n, (dx, dy, dz) in ups.items():
            a = c + V(x * dx, dy, dz)
            high = n == "2"
            elbow = a + V(x * 0.3, 0.16 if high else -0.1, 0.02)
            j[f"arm{n}{e}"] = ("chest", a)
            j[f"fore{n}{e}"] = (f"arm{n}{e}", elbow)
            j[f"hand{n}{e}"] = (f"fore{n}{e}", elbow + (V(x * 0.1, 0.3, -0.06) if high else V(x * 0.24, 0.05, -0.2)))
    m = Model("shogun3", j, 3.6)
    p = m.pos
    col, dark = (0.24, 0.14, 0.32), (0.16, 0.09, 0.24)
    s = m.group("skin", k=0.032, res=0.013, bump=0.005, bump_freq=13)
    body(m, s, col, bulk=1.35, limb=1.3, dark=dark, hands=1.15)
    head(m, s, col, (1.0, 0.75, 0.3), 1.25, jaw=1.2, mouth=0.024, teeth=True, eye_size=1.4)
    mask = m.group("mask", "bone", k=0.012, res=0.0095)
    eyes = m.group("eyes")
    o = p["head"]
    for x, _ in SIDES:  # лица по бокам
        f = o + V(x * 0.1, 0.09, 0.02)
        mask.add(ell(f, V(0.045, 0.125, 0.095)), "head", (0.75, 0.7, 0.66))
        mask.add(cone(f + V(x * 0.04, 0.02, 0), f + V(x * 0.075, -0.02, 0), 0.012, 0.016), "head", (0.75, 0.7, 0.66))
        mask.cut(ell(f + V(x * 0.05, -0.07, 0), V(0.03, 0.016, 0.045)), 0.005)
        for z in (-0.036, 0.036):
            mask.add(cone(f + V(x * 0.035, 0.055, z * 0.4), f + V(x * 0.035, 0.075, z * 1.8), 0.012, 0.01), "head", (0.75, 0.7, 0.66))
            eyes.add(ell(f + V(x * 0.042, 0.035, z), V(0.012, 0.011, 0.02)), "head", (1, 0.75, 0.3))
    m.group("metal", k=0.004, res=0.01, keep=0.35)
    gold = m.groups["metal"]
    for i in range(9):  # венец
        a = i / 9 * 2 * np.pi - np.pi / 2
        root = o + V(np.cos(a) * 0.105, 0.2, np.sin(a) * 0.115)
        gold.add(cone(root, root + V(np.cos(a) * 0.05, 0.2 if i % 3 == 0 else 0.12, np.sin(a) * 0.05), 0.024, 0.003), "head", GOLD)
    gold.add(belt(o + V(0, 0.19, 0), 0.115, 0.125, 0.022), "head", GOLD)
    glow = (*VIOLET, 5.0)
    for x, e in SIDES:
        for n in ups:
            a, f, w = p[f"arm{n}{e}"], p[f"fore{n}{e}"], p[f"hand{n}{e}"]
            s.add(cone(c + V(x * 0.1, 0.08, 0.03), a, 0.1, 0.085), "chest", col)
            s.add(cone(a, f, 0.075, 0.054), f"arm{n}{e}", col)
            s.add(ell(a * 0.5 + f * 0.5, V(0.07, 0.12, 0.07), basis(f - a)), f"arm{n}{e}", col)
            s.add(cone(f, w, 0.062, 0.042), f"fore{n}{e}", dark)
            s.add(ell(w, V(0.052, 0.058, 0.052)), f"hand{n}{e}", dark)
            gold.add(cone(f * 0.35 + w * 0.65, w, 0.058, 0.055), f"fore{n}{e}", GOLD)
            d = V(x * 0.35, 1, -0.25) if n == "2" else V(x * 0.8, 0.45, -0.8)
            blade_long(m, f"hand{n}{e}", w, d, 0.95, 0.05, glow)
        blade_long(m, "hand" + e, p["hand" + e] + V(-x * 0.02, -0.08, -0.03), V(x * 0.15, 0.4, -1), 1.05, 0.055, glow)
        lamellar(m, p["arm" + e] + V(x * 0.1, 0.07, 0), "arm" + e, 0.12, 3, LACQUER, GOLD, 0.02, 0.045, (x, 0.35, 0))
        k, an = p["shin" + e], p["foot" + e]
        gold.add(cone(k * 0.7 + an * 0.3, an, 0.085, 0.07), "shin" + e, GOLD)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.1, 0), V(0, 0.4, 0), 0.19, 0.36, 9, 0.04, 1.15, 0.12), "skirt", (0.3, 0.05, 0.14))
    gold.add(belt(p["hips"] + V(0, 0.09, 0), 0.215, 0.185, 0.04), "hips", GOLD)
    beads = m.group("leather", k=0.004, res=0.012)
    for i in range(15):
        a = np.pi * (1 + i / 14)
        beads.add(ell(p["neck"] + V(np.cos(a) * 0.2, 0.0 + 0.24 * np.sin(a), -0.16 + 0.05 * abs(np.cos(a))), 0.036), "chest", (0.5, 0.1, 0.16))
    halo = m.group("core", k=0.01, res=0.012, keep=0.5, glow=glow)
    at = p["neck"] + V(0, 0.12, 0.26)
    ring = [at + V(np.cos(a), np.sin(a), 0) * 0.6 for a in np.linspace(0, 2 * np.pi, 41)]
    for a, b in zip(ring, ring[1:]):
        halo.add(cone(a, b, 0.018, 0.018), "chest", VIOLET)
    for i in range(16):
        a = i / 16 * 2 * np.pi
        d = V(np.cos(a), np.sin(a), 0)
        halo.add(cone(at + d * 0.6, at + d * (0.85 if i % 2 else 0.74) + V(d[1], -d[0], 0) * 0.06, 0.035, 0.002), "chest", VIOLET)
    veins(m, VIOLET, 5.0, chest_cracks(m, 1.35, 0.14), 0.012)
    return m


ALL = [shogun3, shogun2, shogun1]
