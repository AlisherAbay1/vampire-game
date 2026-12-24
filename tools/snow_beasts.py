"""Сильные твари Деревни Белой Луны."""
import numpy as np

from anatomy import *  # noqa: F403
from anatomy import skull as naked_skull
from gear import chain, hair, mane, plate_trim, strap, tufts, wraps
from gear import skull as trophy
from rigs import beast_legs, beast_trunk, quadruped, scales, serpent, serpent_tail
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, turned, unit

FROST = (0.45, 0.85, 1.0)


def coat(m, count, length, color, seed, width=0.032, bulk=1.0, limbs=True):
    """Шкура по всему двуногому телу."""
    p = m.pos
    rng = np.random.RandomState(seed)
    roots = []
    for _ in range(count):
        t, a = rng.rand(), rng.uniform(0, 2 * np.pi)
        at = p["neck"] * (1 - t) + p["hips"] * t
        out = V(np.cos(a), 0, np.sin(a))
        roots.append((at + out * V(0.17, 0, 0.13) * bulk, out * 0.6 + V(0, -0.9, 0), "chest" if t < 0.5 else "spine" if t < 0.8 else "hips"))
    if limbs:
        for _, e in SIDES:
            for a, b, r in (("arm", "fore", 0.075), ("fore", "hand", 0.06), ("thigh", "shin", 0.095), ("shin", "foot", 0.06)):
                for _ in range(count // 7):
                    t, g = rng.rand(), rng.uniform(0, 2 * np.pi)
                    out = V(np.cos(g), 0, np.sin(g))
                    roots.append((p[a + e] * (1 - t) + p[b + e] * t + out * r * bulk, out * 0.5 + V(0, -1, 0), a + e))
    tufts(m, "fur", roots, length, color, seed, width)


def wendigo():
    """Вендиго: истощённый великан с оленьим черепом."""
    m = Model("wendigo", skeleton(sh=0.23, hunch=0.65, arm=1.55, spread=1.4, crouch=0.6), 1.85)
    p = m.pos
    hide, dark = (0.42, 0.38, 0.36), (0.27, 0.23, 0.23)
    s = m.group("skin", k=0.02, res=0.012, bump=0.004, bump_freq=16)
    body(m, s, hide, bulk=0.95, limb=0.82, dark=dark, hands=1.75)
    claws(m, 0.17, 0.011, (0.2, 0.17, 0.16))
    s.cut(ell(p["spine"] + V(0, -0.02, -0.13), V(0.1, 0.1, 0.07)), 0.03)
    b = m.group("skull", "bone", k=0.014, res=0.0075, bump=0.0025, bump_freq=24, keep=0.4)
    o = p["head"]
    b.add(ell(o + V(0, 0.12, 0.0), V(0.09, 0.085, 0.11)), "head", BONE)
    b.add(cone(o + V(0, 0.1, -0.06), o + V(0, 0.01, -0.35), 0.075, 0.036), "head", BONE, 0.025)
    for x, _ in SIDES:
        b.add(cone(o + V(x * 0.055, 0.14, -0.07), o + V(x * 0.075, 0.08, -0.13), 0.026, 0.02), "head", BONE)
        b.cut(ell(o + V(x * 0.062, 0.095, -0.115), V(0.028, 0.028, 0.035)), 0.008)
        b.cut(ell(o + V(x * 0.016, 0.018, -0.36), V(0.01, 0.018, 0.045)), 0.005)
        b.add(cone(o + V(x * 0.055, 0.03, -0.04), o + V(x * 0.022, -0.05, -0.3), 0.02, 0.013), "head", BONE, 0.008)
        for i in range(7):
            z = -0.12 - 0.032 * i
            b.add(cone(o + V(x * (0.045 - 0.003 * i), 0.012 - 0.003 * i, z), o + V(x * (0.044 - 0.003 * i), -0.03 - 0.004 * i, z), 0.008, 0.0015), "head", BONE, 0.002)
        eye = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(1.0, 0.25, 0.1, 6.0))
        eye.add(ell(o + V(x * 0.055, 0.095, -0.105), 0.013), "head", (1, 0.25, 0.1))
    trunk = [(0.05, 0.17, 0.02), (0.22, 0.28, 0.12), (0.34, 0.42, 0.06), (0.32, 0.68, -0.05)]
    horns(m, trunk, 0.032, (0.3, 0.22, 0.16))
    for pts in ([(0.2, 0.31, 0.09), (0.32, 0.32, -0.04), (0.33, 0.46, -0.14)], [(0.27, 0.42, 0.07), (0.42, 0.44, 0.02), (0.48, 0.6, 0.0)], [(0.31, 0.53, 0.02), (0.24, 0.6, -0.06), (0.2, 0.72, -0.08)]):
        horns(m, pts, 0.02, (0.35, 0.26, 0.19))
    mane(m, 70, 0.28, (0.13, 0.11, 0.12), 4, 0.15)
    rng = np.random.RandomState(6)
    back = [(p["neck"] * (1 - t) + p["hips"] * t + V(rng.uniform(-0.12, 0.12), 0.02, 0.14), V(0, -0.35, 1), "chest" if t < 0.5 else "spine") for t in rng.rand(50)]
    tufts(m, "fur", back, 0.2, (0.13, 0.11, 0.12), 5)
    for x, e in SIDES:
        k, an = p["shin" + e], p["foot" + e]
        tufts(m, "fur", [(p["fore" + e] + V(0, 0, 0.05), V(0, -0.4, 1), "fore" + e) for _ in range(9)], 0.17, (0.13, 0.11, 0.12), 8)
        wraps(m, k * 0.6 + an * 0.4, an, 0.058, 0.048, "shin" + e, (0.3, 0.23, 0.18), 5)
    heart = m.group("heart", k=0, res=0.0095, keep=0.5, glow=(1.0, 0.2, 0.08, 4.0))
    heart.add(ell(p["chest"] + V(-0.02, -0.06, -0.11), V(0.034, 0.04, 0.03)), "chest", (1, 0.2, 0.08))
    for i in range(3):
        trophy(m, p["hips"] + V(-0.13 + 0.13 * i, 0.02, -0.16), 0.75, "hips", (i - 1) * 0.5)
    strap(m, [p["hips"] + V(-0.18, 0.07, -0.05), p["hips"] + V(0, 0.05, -0.24), p["hips"] + V(0.18, 0.07, -0.05)], "hips", 0.02)
    return m


def yeti():
    """Йети: белая гора шерсти с ледяными кулаками."""
    m = Model("yeti", skeleton(sh=0.35, hunch=0.42, arm=1.42, spread=1.7, crouch=0.35), 2.0)
    p = m.pos
    hide, face, fur = (0.42, 0.5, 0.58), (0.24, 0.32, 0.42), (0.82, 0.88, 0.95)
    s = m.group("skin", k=0.04, res=0.0135, bump=0.004, bump_freq=12)
    body(m, s, hide, bulk=1.55, limb=1.55, dark=face, hands=1.35)
    head(m, s, face, FROST, 1.45, jaw=1.55, mouth=0.024, teeth=True, eye_size=0.85)
    o = p["head"]
    b = m.group("bone")
    for x, _ in SIDES:
        b.add(cone(o + V(x * 0.045, 0.0, -0.17), o + V(x * 0.055, 0.1, -0.2), 0.016, 0.002), "head", BONE)
    horns(m, [(0.08, 0.2, 0.0), (0.24, 0.24, 0.05), (0.33, 0.36, -0.08), (0.24, 0.48, -0.18)], 0.045, (0.3, 0.4, 0.5))
    coat(m, 150, 0.2, fur, 3, 0.042, 1.55)
    mane(m, 60, 0.25, fur, 5, 0.2)
    rng = np.random.RandomState(8)
    crown = []
    for _ in range(46):
        a = rng.uniform(-0.3, np.pi + 0.3)
        out = V(np.cos(a), 0.4, np.sin(a))
        crown.append((o + V(0, 0.16, 0.02) + out * 0.11, out + V(0, 0.1, 0), "head"))
    for i in range(18):
        a = np.pi + np.pi * i / 17
        crown.append((o + V(np.cos(a) * 0.1, -0.03, np.sin(a) * 0.12), V(np.cos(a) * 0.4, -1, np.sin(a) * 0.4), "head"))
    tufts(m, "fur", crown, 0.15, fur, 9, 0.03)
    ice = m.group("ice", k=0, res=0.0125, keep=0.5)
    for x, e in SIDES:
        w = p["hand" + e]
        for i in range(9):
            a = i * 0.7
            out = unit(V(np.cos(a), 0.1 * (i % 3), np.sin(a)))
            root = w + V(0, 0.02 - 0.025 * (i % 3), 0) + out * 0.05
            ice.add(crystal(root, root + (out + V(0, 0.35, 0)) * (0.17 + 0.05 * (i % 2)), 0.045), "fore" + e, (0.6, 0.85, 1.0))
    for i in range(9):
        t = i / 8
        at = p["neck"] * (1 - t) + p["hips"] * t + V(0.1 * ((i % 3) - 1), 0.03, 0.2)
        ice.add(crystal(at, at + V(0.05 * ((i % 3) - 1), 0.17, 0.3) * (1.1 - 0.4 * t), 0.055), "chest" if t < 0.5 else "spine", (0.6, 0.85, 1.0))
    veins(m, FROST, 3.0, chest_cracks(m, 1.5, 0.155), 0.01)
    return m


def naga():
    """Снежная нага: женщина-змея с трезубцем."""
    m = Model("naga", serpent(sh=0.19, arm=1.15, reach=2.5), 1.55)
    p = m.pos
    skin, back, belly = (0.6, 0.72, 0.82), (0.16, 0.36, 0.5), (0.7, 0.82, 0.86)
    s = m.group("skin", k=0.02, bump=0.002, bump_freq=16)
    body(m, s, skin, bulk=0.92, limb=0.9, dark=back, hands=1.2, legs=False)
    head(m, s, skin, (0.4, 1.0, 1.0), 1.05, mouth=0.012, teeth=True, eye_size=1.3)
    claws(m, 0.09, 0.008, (0.2, 0.4, 0.5))
    tail = m.group("tail", "leather", k=0.03, res=0.0125, bump=0.004, bump_freq=18, keep=0.3)
    serpent_tail(m, tail, back, belly, 0.165, (0.55, 0.8, 0.95))
    plates = []
    for i in range(26):
        for x, _ in SIDES:
            t = i / 25
            at = p["chest"] * (1 - t) + p["hips"] * t
            a = 0.2 + 0.35 * (i % 5)
            plates.append((at + V(x * np.cos(a) * 0.135, 0, np.sin(a) * 0.1), V(x * np.cos(a), 0.4, np.sin(a)), "chest" if t < 0.4 else "spine" if t < 0.8 else "hips"))
    scales(m, "scales", plates, 0.036, back, 3)
    o = p["head"]
    fins = m.group("fins", "leather", k=0.006, res=0.0085, keep=0.35)
    for x, _ in SIDES:
        for i in range(5):
            tip = o + V(x * (0.2 + 0.05 * i), 0.3 - 0.11 * i, 0.12)
            fins.add(cone(o + V(x * 0.075, 0.13 - 0.02 * i, 0.02), tip, 0.014, 0.003), "head", (0.3, 0.75, 0.85))
            if i:
                prev = o + V(x * (0.15 + 0.05 * i), 0.41 - 0.11 * i, 0.12)
                fins.add(cone(o + V(x * 0.08, 0.13 - 0.02 * i, 0.03), (tip + prev) * 0.5 * 0.85 + o * 0.15, 0.022, 0.006), "head", (0.2, 0.5, 0.65))
    hair(m, 34, 0.75, (0.75, 0.9, 1.0), size=1.05, back=0.8)
    g = m.group("metal", k=0.006, res=0.009, keep=0.4)
    gold = (0.55, 0.62, 0.68)
    for x, e in SIDES:
        g.add(ell(p["chest"] + V(x * 0.05, 0.035, -0.04), V(0.12, 0.11, 0.092)), "chest", np.array(gold) * 0.75, 0.03)
        for t in (0.35, 0.6, 0.85):
            g.add(belt(p["fore" + e] * (1 - t) + p["hand" + e] * t, 0.05 - 0.01 * t, 0.05 - 0.01 * t, 0.012), "fore" + e, gold)
        g.add(ell(p["arm" + e] + V(x * 0.02, 0.03, 0), V(0.08, 0.05, 0.08)), "arm" + e, gold)
    g.add(belt(p["hips"] + V(0, 0.02, 0), 0.165, 0.145, 0.03), "hips", gold)
    crown = o + V(0, 0.165, -0.02)
    ice = m.group("ice", k=0, res=0.0115, keep=0.5)
    for i in range(7):
        a = -np.pi / 2 + (i - 3) * 0.4
        root = crown + V(np.cos(a) * 0.085, 0, np.sin(a) * 0.09)
        ice.add(crystal(root, root + V(np.cos(a) * 0.06, 0.2 - 0.035 * abs(i - 3), np.sin(a) * 0.03), 0.024), "head", (0.65, 0.9, 1.0))
    grip = p["hand_r"] + V(0, -0.07, -0.03)
    d = unit(V(0.04, 1, -0.12))
    g.add(cone(grip - d * 0.7, grip + d * 0.75, 0.017, 0.019), "hand_r", (0.25, 0.35, 0.42))
    top = grip + d * 0.75
    for x in (-1, 0, 1):
        g.add(cone(top, top + V(x * 0.11, 0.06, 0), 0.017, 0.015), "hand_r", gold)
        ice.add(crystal(top + V(x * 0.11, 0.04, 0), top + V(x * 0.12, 0.34 + 0.08 * (x == 0), 0), 0.034), "hand_r", (0.65, 0.9, 1.0))
    veins(m, FROST, 3.0, [("chest", [p["chest"] + V(0, 0.12, -0.13), p["chest"] + V(x * 0.05, 0.16, -0.12), p["chest"] + V(x * 0.11, 0.15, -0.09)]) for x, _ in SIDES], 0.006)
    return m


def kitsune():
    """Девятихвостая лиса с синим огнём на хвостах."""
    j = quadruped(0.8, -0.38, 0.36, 0.13, (0.2, -0.12), (0.32, -0.24))
    root = V(0, 0.86, 0.46)
    for i in range(9):
        a = (i - 4) * 0.33
        mid = root + V(np.sin(a) * 0.55, 0.3 + 0.35 * np.cos(a), 0.32)
        j[f"tent{i}"] = ("hips", root + V(np.sin(a) * 0.06, 0, 0))
        j[f"tent{i}b"] = (f"tent{i}", mid)
    m = Model("kitsune", j, 1.55)
    p = m.pos
    hide, dark, fur, fire = (0.58, 0.56, 0.6), (0.3, 0.1, 0.12), (0.6, 0.58, 0.63), (0.25, 0.6, 1.0)
    s = m.group("skin", k=0.04, res=0.0115, bump=0.003, bump_freq=16)
    beast_trunk(m, s, hide, 0.86, 0)
    beast_legs(m, s, hide, dark, 0.8, 0.06, (0.2, 0.1, 0.12))
    head(m, s, hide, (0.3, 0.75, 1.0), 1.15, jaw=0.72, snout=0.12, ears=0, mouth=0.012, teeth=True, eye_size=1.3)
    o = p["head"]
    ear = m.group("ears", "skin", k=0.01, res=0.0085)
    red = m.group("leather", k=0.003, res=0.0075, keep=0.5)
    for x, _ in SIDES:
        for i in range(6):
            t = i / 5
            ear.add(ell(o + V(x * (0.06 + 0.045 * t), 0.17 + 0.17 * t, 0.02 + 0.02 * t), V(0.044 * (1 - t) + 0.006, 0.035, 0.018)), "head", hide if t < 0.8 else dark)
        ear.cut(ell(o + V(x * 0.075, 0.21, -0.005), V(0.02, 0.06, 0.014)), 0.008)
        red.add(cone(o + V(x * 0.03, 0.12, -0.115), o + V(x * 0.075, 0.17, -0.075), 0.008, 0.003), "head", (0.7, 0.05, 0.06))
        red.add(cone(o + V(x * 0.055, 0.055, -0.085), o + V(x * 0.09, 0.05, -0.03), 0.007, 0.003), "head", (0.7, 0.05, 0.06))
        for i in range(3):
            at = o + V(x * 0.035, 0.03, -0.2)
            red.add(cone(at, at + V(x * 0.17, 0.03 - 0.03 * i, 0.03), 0.0035, 0.001), "head", (0.1, 0.06, 0.08))
    s.add(ell(o + V(0, 0.045, -0.24), 0.02), "head", (0.05, 0.03, 0.04), 0.004)
    red.add(ell(o + V(0, 0.165, -0.09), V(0.012, 0.024, 0.01)), "head", (0.7, 0.05, 0.06))
    rng = np.random.RandomState(12)
    roots = []
    for _ in range(120):
        t, a = rng.rand(), rng.uniform(0, 2 * np.pi)
        at = p["neck"] * (1 - t) + p["chest"] * t
        out = V(np.cos(a), np.sin(a), 0)
        roots.append((at + out * 0.1, out * 0.6 + V(0, -0.35, 0.6), "neck" if t < 0.5 else "chest"))
    for _ in range(70):
        t, a = rng.rand(), rng.uniform(-1.6, 1.6)
        at = p["chest"] * (1 - t) + p["hips"] * t
        out = V(np.sin(a), np.cos(a), 0)
        roots.append((at + out * V(0.13, 0.16, 0), out * 0.35 + V(0, -0.1, 1), "chest" if t < 0.35 else "spine" if t < 0.75 else "hips"))
    tufts(m, "fur", roots, 0.13, fur, 4, 0.024)
    flame = m.group("fire", k=0.02, res=0.0115, keep=0.4, glow=(*fire, 4.5))
    plume = m.group("plume", "cloth", k=0.02, res=0.0135, bump=0.006, bump_freq=16, keep=0.25)
    for i in range(9):
        a = (i - 4) * 0.33
        base, mid = p[f"tent{i}"], p[f"tent{i}b"]
        tip = mid + V(np.sin(a) * 0.42, 0.42 * np.cos(a) + 0.1, 0.12)
        path = [base, base + (mid - base) * 0.5 + V(0, -0.12, 0.16), mid, tip]
        line = [f for f in curve(path, 0.035, 0.035, 14)]
        pts = np.array([(1 - t) ** 3 * path[0] + 3 * t * (1 - t) ** 2 * path[1] + 3 * t * t * (1 - t) * path[2] + t ** 3 * path[3] for t in np.linspace(0, 1, 15)])
        for k in range(len(line)):
            t = k / 13
            r = 0.018 + 0.056 * np.sin(np.pi * min(t * 1.02, 1) ** 1.25)
            r2 = 0.018 + 0.056 * np.sin(np.pi * min((k + 1) / 13 * 1.02, 1) ** 1.25)
            plume.add(cone(pts[k], pts[k + 1], r, max(r2, 0.012)), f"tent{i}" if t < 0.5 else f"tent{i}b", np.array(fur) * (1.0 - 0.22 * (i % 2)) if t < 0.72 else (0.3, 0.45, 0.8), 0.012)
        d = unit(pts[-1] - pts[-3])
        flame.add(cone(pts[-2], pts[-1] + d * 0.12 + V(0, 0.06, 0), 0.04, 0.002), f"tent{i}b", fire)
    rope = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
    for i in range(18):
        a = i / 18 * 2 * np.pi
        at = p["neck"] + V(np.cos(a) * 0.135, np.sin(a) * 0.12 - 0.02, np.sin(a) * 0.07 + 0.02)
        rope.add(ell(at, 0.022), "neck", (0.65, 0.12, 0.1) if i % 3 else (0.7, 0.5, 0.2))
    for x, e in SIDES:
        for low in ("foot", "hand"):
            for i in range(4):
                a = i * 1.57
                at = p[low + e] + V(np.cos(a) * 0.035, 0, np.sin(a) * 0.035)
                flame.add(cone(at, at + V(np.cos(a) * 0.03, 0.12, 0.05), 0.017, 0.002), low + e, fire)
    return m


def frost_knight():
    """Рыцарь стужи: мёртвый паладин в ледяных латах с двуручным клинком."""
    m = Model("frost_knight", cape_bones(skeleton(sh=0.28, spread=1.4, arm=1.05)), 1.7)
    p = m.pos
    iron, trim, icy = (0.27, 0.33, 0.43), (0.5, 0.6, 0.7), (0.55, 0.85, 1.0)
    s = m.group("skin", k=0.02)
    body(m, s, (0.12, 0.14, 0.18), torso=False, feet=False)
    g = m.group("metal", k=0.01, res=0.011, bump=0.002, bump_freq=14, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.25, 0.23, 0.175)), "chest", iron)
    g.add(cone(p["chest"] + V(0, 0.2, -0.12), p["chest"] + V(0, -0.12, -0.19), 0.03, 0.02), "chest", trim, 0.015)
    for i in range(4):
        g.add(belt(p["spine"] + V(0, 0.07 - i * 0.055, 0), 0.185 - 0.004 * i, 0.155, 0.036), "spine", np.array(iron) * (0.8 + 0.3 * (i % 2)), 0.003)
    o = p["head"]
    g.add(ell(o + V(0, 0.095, 0), V(0.108, 0.135, 0.122)), "head", iron)
    g.add(cone(o + V(0, 0.2, -0.1), o + V(0, 0.04, -0.14), 0.014, 0.018), "head", trim, 0.006)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*FROST, 7.0))
    for x, e in SIDES:
        g.cut(ell(o + V(x * 0.047, 0.1, -0.115), V(0.036, 0.012, 0.045)), 0.003)
        eyes.add(ell(o + V(x * 0.045, 0.1, -0.09), V(0.026, 0.01, 0.012)), "head", FROST)
        for i in range(5):
            g.cut(cone(o + V(x * (0.02 + 0.013 * i), 0.055, -0.15), o + V(x * (0.02 + 0.013 * i), 0.0, -0.13), 0.004, 0.004), 0.002)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(a, f, 0.08, 0.064), "arm" + e, iron)
        g.add(ell(f, V(0.08, 0.07, 0.085)), "fore" + e, trim)
        g.add(cone(f * 0.8 + w * 0.2, w, 0.066, 0.086), "fore" + e, iron)
        g.add(ell(w + V(0, -0.05, -0.02), V(0.056, 0.072, 0.064)), "hand" + e, iron)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(p["thigh" + e], k, 0.112, 0.08), "thigh" + e, iron)
        g.add(ell(k + V(0, 0, -0.03), V(0.076, 0.09, 0.07)), "shin" + e, trim)
        g.add(cone(k, an, 0.078, 0.066), "shin" + e, iron)
        g.add(cone(an + V(0, -0.04, 0.04), an + V(x * 0.02, -0.055, -0.19), 0.068, 0.034), "foot" + e, iron)
        plate_trim(m, k * 0.3 + an * 0.7, 0.074, 0.074, 0, "shin" + e, trim, 8)
    pauldron(m, iron, 1.6, 0)
    ice = m.group("ice", k=0, res=0.012, keep=0.5)
    for x, e in SIDES:
        for i in range(7):
            a = p["arm" + e] + V(x * 0.08, 0.06, (i - 3) * 0.035)
            ice.add(crystal(a, a + V(x * (0.1 + 0.05 * (i % 2)), 0.26 + 0.1 * (i % 3), (i - 3) * 0.05), 0.04), "arm" + e, icy)
        for i in range(3):
            a = p["fore" + e] + V(x * 0.05, 0, 0.03)
            ice.add(crystal(a, a + V(x * 0.05, 0.05 + 0.05 * i, 0.16 + 0.03 * i), 0.026), "fore" + e, icy)
    for i in range(9):
        a = i / 9 * 2 * np.pi - np.pi / 2
        root = o + V(np.cos(a) * 0.095, 0.17, np.sin(a) * 0.105)
        ice.add(crystal(root, root + V(np.cos(a) * 0.06, 0.24 if i % 2 == 0 else 0.13, np.sin(a) * 0.06), 0.026), "head", icy)
    cape(m, (0.14, 0.24, 0.38), 0.5, 1.4, rag=0.35, back=0.18)
    mane(m, 50, 0.17, (0.6, 0.68, 0.76), 7, 0.17)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, 0.32, 0), 0.18, 0.28, 9, 0.03, 1.2, 0.16), "skirt", (0.13, 0.2, 0.32))
    grip = p["hand_r"] + V(-0.01, -0.08, -0.03)
    d = unit(V(0.1, 0.75, -0.75))
    sword(m, "hand_r", grip, d, 1.25, 0.1, (*FROST, 1.6), trim)
    q = basis(d, (1, 0, 0))
    for i in range(7):
        at = grip + d * (0.3 + 0.14 * i)
        ice.add(crystal(at, at + q[2] * (0.13 if i % 2 else -0.13) + d * 0.1, 0.03), "hand_r", icy)
    veins(m, FROST, 4.0, chest_cracks(m, 1.5, 0.118), 0.009)
    return m


def mammoth():
    """Мёртвый мамонт: бивни, ледяная броня и рёбра наружу."""
    j = quadruped(1.05, -0.46, 0.46, 0.24, (0.16, -0.12), (0.24, -0.36))
    m = Model("mammoth", j, 1.95)
    p = m.pos
    hide, dark, fur = (0.36, 0.28, 0.26), (0.27, 0.21, 0.2), (0.52, 0.34, 0.23)
    s = m.group("skin", k=0.06, res=0.0145, bump=0.007, bump_freq=11)
    s.add(ell(p["chest"] + V(0, 0.04, 0.02), V(0.32, 0.4, 0.36)), "chest", hide)
    s.add(ell(p["spine"] + V(0, 0.0, 0), V(0.3, 0.33, 0.36)), "spine", hide)
    s.add(ell(p["hips"] + V(0, -0.02, 0), V(0.29, 0.31, 0.27)), "hips", hide)
    for x, e in SIDES:
        for up, mid, low in (("thigh", "shin", "foot"), ("arm", "fore", "hand")):
            s.add(cone(p[up + e], p[mid + e], 0.155, 0.115), up + e, hide)
            s.add(cone(p[mid + e], p[low + e], 0.11, 0.105), mid + e, dark)
            s.add(cone(p[low + e], p[low + e] + V(0, -0.09, 0), 0.11, 0.125), low + e, dark)
            for i in range(4):
                a = -np.pi / 2 + (i - 1.5) * 0.5
                m.group("bone", k=0.004, res=0.0095, keep=0.5).add(ell(p[low + e] + V(np.cos(a) * 0.12, -0.085, np.sin(a) * 0.12), V(0.032, 0.026, 0.026)), low + e, (0.6, 0.52, 0.42))
    o = p["head"]
    s.add(cone(p["chest"] + V(0, 0.12, -0.15), o, 0.24, 0.2), "neck", hide)
    s.add(ell(o + V(0, 0.08, -0.02), V(0.19, 0.25, 0.19)), "head", hide)
    s.add(ell(o + V(0, 0.27, 0.0), V(0.13, 0.12, 0.13)), "head", hide)
    for i, f in enumerate(curve([o + V(0, 0.02, -0.17), o + V(0, -0.2, -0.34), o + V(0, -0.65, -0.26), o + V(0, -0.72, -0.55)], 0.1, 0.034, 16)):
        s.add(f, "head", np.array(hide) * (1.15 if i % 2 else 0.8), 0.012)
    b = m.group("tusk", "bone", k=0.004, res=0.0105, keep=0.4)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*FROST, 6.0))
    ear = m.group("ears", "skin", k=0.02, res=0.012)
    iron = m.group("metal", k=0.004, res=0.0105, keep=0.4)
    for x, _ in SIDES:
        path = [o + V(x * 0.12, -0.08, -0.14), o + V(x * 0.34, -0.45, -0.45), o + V(x * 0.42, -0.35, -1.05), o + V(x * 0.1, 0.12, -1.0)]
        for i, f in enumerate(curve(path, 0.055, 0.008, 18)):
            b.add(f, "head", np.array(BONE) * (0.85 + 0.2 * i / 18))
        for t in (4, 6):
            q = [((1 - u) ** 3) * path[0] + 3 * u * (1 - u) ** 2 * path[1] + 3 * u * u * (1 - u) * path[2] + u ** 3 * path[3] for u in (t / 18, (t + 1) / 18)]
            iron.add(cone(q[0], q[1], 0.062, 0.06), "head", (0.35, 0.34, 0.36))
        eyes.add(ell(o + V(x * 0.165, 0.08, -0.13), V(0.024, 0.02, 0.02)), "head", FROST)
        s.cut(ell(o + V(x * 0.18, 0.08, -0.14), V(0.03, 0.03, 0.03)), 0.015)
        ear.add(ell(o + V(x * 0.27, 0.05, 0.04), V(0.15, 0.17, 0.02), basis(V(0, 1, 0), (x * 0.4, 0, 1))), "head", dark)
    rng = np.random.RandomState(3)
    roots = []
    for _ in range(230):
        t, a = rng.rand(), rng.uniform(-2.2, 2.2)
        at = (p["chest"] + V(0, 0.03, -0.08)) * (1 - t) + (p["hips"] + V(0, -0.03, 0.1)) * t
        out = V(np.sin(a), np.cos(a), 0)
        roots.append((at + out * V(0.29, 0.35, 0), out * 0.4 + V(0, -1.0, 0.15), "chest" if t < 0.35 else "spine" if t < 0.72 else "hips"))
    for _ in range(40):
        a = rng.uniform(-1.5, 1.5)
        roots.append((o + V(np.sin(a) * 0.15, 0.27 + 0.08 * np.cos(a), 0.0), V(np.sin(a), 0.1, -0.2), "head"))
    tufts(m, "fur", roots, 0.27, fur, 5, 0.045)
    ice = m.group("ice", k=0, res=0.0135, keep=0.5)
    for i in range(15):
        t = i / 14
        at = (p["chest"] + V(0, 0.38, -0.1)) * (1 - t) + (p["hips"] + V(0, 0.26, 0.12)) * t + V(0.1 * ((i % 3) - 1), 0, 0)
        ice.add(crystal(at - V(0, 0.05, 0), at + V(0.1 * ((i % 3) - 1), 0.36 - 0.15 * t, 0.12), 0.065), "chest" if t < 0.35 else "spine" if t < 0.72 else "hips", (0.6, 0.85, 1.0))
    chain(m, [p["chest"] + V(np.cos(a) * 0.36, np.sin(a) * 0.42, -0.12) for a in np.linspace(0, 2 * np.pi, 20)], "chest", 0.045)
    s.add(cone(p["tail"], p["tail2"] + V(0, -0.5, -0.1), 0.045, 0.02), "tail", dark)
    return m


def raijin():
    """Райдзин: демон грома с кольцом барабанов на грозовой туче."""
    m = Model("raijin", skeleton(sh=0.27, arm=1.15, spread=1.5, crouch=0.5), 1.6)
    p = m.pos
    hide, dark, volt, gold = (0.2, 0.28, 0.48), (0.13, 0.17, 0.3), (0.6, 0.85, 1.0), (0.62, 0.46, 0.18)
    s = m.group("skin", k=0.026, bump=0.003, bump_freq=15)
    body(m, s, hide, bulk=1.25, limb=1.18, dark=dark, hands=1.3)
    head(m, s, hide, (0.9, 0.95, 1.0), 1.25, jaw=1.4, ears=1.3, mouth=0.022, teeth=True, eye_size=1.2)
    claws(m, 0.08, 0.009)
    horns(m, [(0.045, 0.18, -0.05), (0.09, 0.28, -0.1), (0.08, 0.4, -0.04)], 0.027, (0.6, 0.5, 0.3), 1.25)
    o = p["head"]
    rng = np.random.RandomState(4)
    roots = []
    for _ in range(60):
        a = rng.uniform(-0.2, np.pi + 0.2)
        out = V(np.cos(a) * 0.7, rng.uniform(0.7, 1.3), np.sin(a) * 0.8)
        roots.append((o + V(np.cos(a) * 0.09, 0.17, 0.02 + np.sin(a) * 0.09), out, "head"))
    tufts(m, "mane", roots, 0.32, (0.85, 0.88, 0.95), 6, 0.026)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    drum = m.group("drum", "leather", k=0.004, res=0.0105, keep=0.4)
    arc = m.group("arc", k=0.004, res=0.0095, keep=0.5, glow=(*volt, 5.0))
    c = p["chest"] + V(0, 0.16, 0.27)
    ring = [c + V(np.cos(a), np.sin(a), 0) * 0.62 for a in np.linspace(-0.6, np.pi + 0.6, 26)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.018, 0.018), "chest", (0.3, 0.16, 0.1))
    for i in range(8):
        a = -0.5 + i * (np.pi + 1.0) / 7
        at = c + V(np.cos(a), np.sin(a), 0) * 0.62
        lying = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)])
        drum.add(turned(belt(V(0, 0, 0), 0.125, 0.125, 0.06), at, lying), "chest", (0.55, 0.13, 0.1))
        drum.add(turned(belt(V(0, 0, 0), 0.102, 0.102, 0.012), at + V(0, 0, -0.06), lying), "chest", (0.8, 0.74, 0.62), 0)
        for k in range(10):
            b = k / 10 * 2 * np.pi
            g.add(ell(at + V(np.cos(b) * 0.113, np.sin(b) * 0.113, -0.058), 0.012), "chest", gold)
        for k in range(3):
            b = k / 3 * 2 * np.pi + 0.4
            q = at + V(np.cos(b) * 0.035, np.sin(b) * 0.035, -0.075)
            arc.add(cone(q, at + V(np.cos(b + 1.4) * 0.065, np.sin(b + 1.4) * 0.065, -0.075), 0.016, 0.003), "chest", volt)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.09, 0), V(0, 0.42, 0), 0.17, 0.27, 8, 0.03, 1.2, 0.14), "skirt", (0.62, 0.42, 0.12))
    stripes = m.group("leather")
    for i in range(12):
        a = i / 12 * 2 * np.pi
        stripes.add(cone(p["hips"] + V(np.cos(a) * 0.2, -0.02, np.sin(a) * 0.19), p["hips"] + V(np.cos(a + 0.2) * 0.245, -0.2, np.sin(a + 0.2) * 0.235), 0.016, 0.005), "skirt", (0.08, 0.05, 0.04))
    g.add(belt(p["hips"] + V(0, 0.1, 0), 0.18, 0.16, 0.03), "hips", gold)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        for t in (0.55, 0.75, 0.95):
            g.add(belt(f * (1 - t) + w * t, 0.066 - 0.012 * t, 0.066 - 0.012 * t, 0.014), "fore" + e, gold)
        g.add(belt(p["shin" + e] * 0.2 + p["foot" + e] * 0.8, 0.06, 0.06, 0.025), "shin" + e, gold)
        grip = w + V(0, -0.09, -0.03)
        d = unit(V(x * 0.15, 0.55, -1))
        g.add(cone(grip - d * 0.18, grip + d * 0.3, 0.021, 0.021), "hand" + e, (0.3, 0.16, 0.1))
        for end in (-0.2, 0.33):
            g.add(ell(grip + d * end, 0.05), "hand" + e, gold)
            for k in range(3):
                a = k / 3 * 2 * np.pi
                q = basis(d)
                out = q[0] * np.cos(a) + q[2] * np.sin(a)
                sgn = np.sign(end)
                at = grip + d * end
                for t in curve([at + out * 0.03, at + out * 0.1 + d * sgn * 0.09, at + d * sgn * 0.19], 0.017, 0.003, 5):
                    g.add(t, "hand" + e, gold)
        for q in curve([p["arm" + e] + V(x * 0.05, 0.05, 0.05), p["arm" + e] + V(x * 0.45, 0.25, 0.25), p["arm" + e] + V(x * 0.55, -0.2, 0.45)], 0.05, 0.01, 10):
            r.add(q, "arm" + e, (0.65, 0.65, 0.75), 0.02)
    cloud = m.group("cloud", "cloth", k=0.05, res=0.0165, bump=0.012, bump_freq=9, keep=0.3)
    for i in range(16):
        a = i * 2.4
        d = 0.1 + 0.026 * i
        cloud.add(ell(V(np.cos(a) * d, 0.02 + 0.05 * (i % 3) - 0.02 * (i % 2), np.sin(a) * d + 0.05), V(0.19, 0.1, 0.19) * (1.1 - 0.02 * i)), "hips", (0.24, 0.26, 0.36))
    for i in range(6):
        a = i * 1.05
        q = V(np.cos(a) * 0.33, 0.0, np.sin(a) * 0.33)
        arc.add(cone(q, q + V(0.06, -0.12, 0.02), 0.017, 0.012), "hips", volt)
        arc.add(cone(q + V(0.06, -0.12, 0.02), q + V(-0.02, -0.24, 0.0), 0.012, 0.002), "hips", volt)
    veins(m, volt, 4.0, chest_cracks(m, 1.25, 0.13), 0.008)
    return m


def gashadokuro():
    """Гасядокуро: исполинский скелет из костей павших."""
    m = Model("gashadokuro", skeleton(sh=0.27, hunch=0.55, arm=1.5, spread=1.5, crouch=0.35), 2.25)
    p = m.pos
    bone, ghost = (0.72, 0.68, 0.6), (0.6, 0.25, 1.0)
    bones_body(m, bone, 1.35)
    claws(m, 0.12, 0.013, (0.5, 0.45, 0.38))
    naked_skull(m, (0.75, 0.35, 1.0), 1.75)
    g = m.groups["bone"]
    for x, e in SIDES:
        a, f, w, t, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        for q0, q1, name, r in ((a, f, "arm", 0.034), (f, w, "fore", 0.028), (t, k, "thigh", 0.042), (k, an, "shin", 0.034)):
            g.add(cone(q0, q1, r, r * 0.8), name + e, bone)
            g.add(ell(q0, r * 1.6), name + e, bone)
            g.add(ell(q1, r * 1.5), name + e, bone)
        g.add(cone(an + V(0, -0.04, 0.03), an + V(0, -0.07, -0.18), 0.04, 0.026), "foot" + e, bone)
        g.add(ell(a + V(x * 0.03, 0.03, 0), V(0.09, 0.07, 0.08)), "arm" + e, bone)
        for i in range(3):
            trophy(m, a + V(x * (0.0 + 0.07 * i), 0.1 - 0.03 * i, 0.04 - 0.03 * i), 0.95, "arm" + e, x * 0.5 * i)
    for i in range(7):
        t = i / 6
        at = p["neck"] * (1 - t) + p["hips"] * t + V(0, 0, 0.07)
        g.add(cone(at, at + V(0, 0.05, 0.2 - 0.09 * t), 0.024, 0.003), "chest" if t < 0.45 else "spine" if t < 0.8 else "hips", bone)
    for i in range(5):
        trophy(m, p["hips"] + V(-0.18 + 0.09 * i, -0.01 - 0.02 * (i % 2), -0.13 - 0.03 * (2 - abs(i - 2))), 0.7, "hips", (i - 2) * 0.35)
    fire = m.group("fire", k=0.03, res=0.0125, keep=0.4, glow=(*ghost, 3.5))
    c = p["chest"] + V(0, -0.02, -0.03)
    fire.add(ell(c, V(0.075, 0.095, 0.065)), "chest", ghost)
    for i in range(7):
        a = i * 0.9
        q = c + V(np.cos(a) * 0.05, 0, np.sin(a) * 0.04)
        fire.add(cone(q, q + V(np.cos(a) * 0.05, 0.13 + 0.03 * (i % 3), np.sin(a) * 0.03), 0.032, 0.002), "chest", ghost)
    rags = m.group("cloth", k=0.012)
    rng = np.random.RandomState(2)
    for i in range(20):
        a = i / 20 * 2 * np.pi
        at = p["hips"] + V(np.cos(a) * 0.17, 0.03, np.sin(a) * 0.14)
        rags.add(cone(at, at + V(np.cos(a) * 0.06, -0.3 - 0.2 * rng.rand(), np.sin(a) * 0.05), 0.036, 0.008), "skirt", np.array((0.2, 0.14, 0.24)) * rng.uniform(0.7, 1.3), 0.012)
    chain(m, [p["neck"] + V(-0.22, 0.02, 0.0), p["chest"] + V(0, -0.02, -0.24), p["neck"] + V(0.22, 0.02, 0.0)], "chest", 0.03)
    for i in range(4):
        at = p["chest"] + V(-0.13 + 0.09 * i, 0.1, 0.13)
        d = unit(V(-0.3 + 0.2 * i, 0.9, 0.55))
        m.group("metal", k=0.004, res=0.0095, keep=0.4).add(cone(at, at + d * 0.42, 0.012, 0.012), "chest", (0.35, 0.3, 0.28))
        m.groups["metal"].add(cone(at + d * 0.3, at + d * 0.42, 0.018, 0.016), "chest", (0.3, 0.08, 0.08))
    return m


def kamaitachi():
    """Камаитати: ласка-вихрь с серпами вместо лап."""
    j = quadruped(0.62, -0.42, 0.44, 0.13, (0.2, -0.1), (0.3, -0.24))
    root = V(0, 0.68, 0.56)
    j["tent0"], j["tent0b"] = ("hips", root), ("tent0", root + V(0, 0.28, 0.42))
    m = Model("kamaitachi", j, 1.5)
    p = m.pos
    hide, belly, wind = (0.36, 0.22, 0.13), (0.72, 0.62, 0.5), (0.5, 1.0, 0.8)
    s = m.group("skin", k=0.04, res=0.0115, bump=0.003, bump_freq=16)
    beast_trunk(m, s, hide, 0.85, 0)
    s.add(cone(p["neck"] + V(0, -0.06, -0.08), p["spine"] + V(0, -0.1, 0), 0.07, 0.09), "chest", belly, 0.02)
    beast_legs(m, s, hide, (0.2, 0.11, 0.08), 0.85, 0.06)
    head(m, s, hide, wind, 1.15, jaw=0.85, snout=0.08, ears=0.7, mouth=0.018, teeth=True, eye_size=1.4)
    o = p["head"]
    mask = m.group("leather", k=0.006, res=0.0075, keep=0.5)
    steel = m.group("metal", k=0.0, res=0.0095, keep=0.5)
    edge = m.group("edge", k=0, res=0.0095, keep=0.5, glow=(*wind, 3.5))
    for x, e in SIDES:
        mask.add(cone(o + V(x * 0.025, 0.1, -0.125), o + V(x * 0.1, 0.125, -0.045), 0.014, 0.006), "head", (0.08, 0.05, 0.05))
        for low, up, size in (("hand", "fore", 1.0), ("foot", "shin", 0.75)):
            at = p[low + e] * 0.35 + p[up + e] * 0.65 + V(x * 0.05, 0, 0)
            path = [at, at + V(x * 0.16, 0.24, -0.02) * size, at + V(x * 0.22, 0.36, -0.42) * size, at + V(x * 0.1, 0.0, -0.72) * size]
            pts = np.array([(1 - t) ** 3 * path[0] + 3 * t * (1 - t) ** 2 * path[1] + 3 * t * t * (1 - t) * path[2] + t ** 3 * path[3] for t in np.linspace(0, 1, 15)])
            for i in range(14):
                w = 0.062 * size * np.sin(np.pi * min(0.18 + i / 14 * 0.82, 1)) + 0.004
                d = unit(pts[i + 1] - pts[i])
                inner = unit(np.cross(d, V(x, 0.2, 0))) * -1
                mid = (pts[i] + pts[i + 1]) / 2
                flat = np.stack([np.cross(d, inner), d, inner])
                steel.add(ell(mid, V(0.013, 0.05 * size, w), flat), up + e, (0.6, 0.64, 0.68), 0.004)
                edge.add(cone(pts[i] - inner * w * 0.9, pts[i + 1] - inner * w * 0.85, 0.006, 0.006), up + e, wind)
            steel.add(ell(at, 0.05 * size), up + e, (0.3, 0.28, 0.3))
    rng = np.random.RandomState(7)
    roots = []
    for _ in range(130):
        t, a = rng.rand(), rng.uniform(-1.9, 1.9)
        at = p["neck"] * (1 - t) + p["hips"] * t
        out = V(np.sin(a), np.cos(a), 0)
        roots.append((at + out * V(0.13, 0.155, 0), out * 0.4 + V(0, 0.05, 1), "neck" if t < 0.15 else "chest" if t < 0.4 else "spine" if t < 0.8 else "hips"))
    for _ in range(60):
        a, up = rng.uniform(0, 2 * np.pi), rng.uniform(0.02, 0.2)
        back = max(np.sin(a), -0.35)
        roots.append((o + V(np.cos(a) * 0.09, up, 0.02 + back * 0.1), V(np.cos(a) * 0.6, 0.3 - up, 0.5 + back), "head"))
    tufts(m, "fur", roots, 0.13, (0.42, 0.26, 0.15), 4, 0.024)
    plume = m.group("plume", "cloth", k=0.02, res=0.0125, bump=0.006, bump_freq=16, keep=0.25)
    path = [p["tent0"], p["tent0"] + V(0, 0.0, 0.3), p["tent0b"], p["tent0b"] + V(0, 0.5, 0.1)]
    for i, f in enumerate(curve(path, 0.055, 0.12, 9) + curve([path[-1] - V(0, 0.09, 0.02), path[-1] + V(0, 0.1, 0), path[-1] + V(0, 0.24, -0.1)], 0.115, 0.006, 5)):
        plume.add(f, "tent0" if i < 4 else "tent0b", (0.42, 0.26, 0.15) if i < 8 else belly, 0.03)
    wraps(m, p["chest"] + V(0, 0, -0.02), p["chest"] + V(0, 0, 0.14), 0.175, 0.17, "chest", (0.6, 0.55, 0.48), 3)
    for i in range(3):
        a0 = i * 2.1
        ring = [p["spine"] + V(np.cos(a) * 0.42, np.sin(a) * 0.42, (a - a0) * 0.09 - 0.25 + 0.2 * i) for a in np.linspace(a0, a0 + 2.6, 12)]
        for k, (a, b) in enumerate(zip(ring, ring[1:])):
            r = 0.012 * np.sin(np.pi * (k + 0.5) / 11) + 0.002
            edge.add(cone(a, b, r, r), "spine", wind)
    return m


def kappa():
    """Каппа-великан: черепаший панцирь, клюв и чаша с водой на темени."""
    m = Model("kappa", skeleton(sh=0.3, hunch=0.4, arm=1.35, spread=1.8, crouch=0.55), 1.8)
    p = m.pos
    hide, belly, dark, water = (0.2, 0.36, 0.22), (0.55, 0.56, 0.36), (0.13, 0.23, 0.16), (0.3, 0.8, 1.0)
    s = m.group("skin", k=0.035, res=0.0125, bump=0.005, bump_freq=14)
    body(m, s, hide, bulk=1.3, limb=1.32, dark=dark, hands=1.45)
    claws(m, 0.1, 0.012, (0.35, 0.33, 0.2))
    s.add(ell(p["spine"] + V(0, 0.02, -0.09), V(0.21, 0.25, 0.15)), "spine", belly)
    head(m, s, hide, (1.0, 0.85, 0.2), 1.3, jaw=1.2, mouth=0.01, eye_size=1.35)
    o = p["head"]
    b = m.group("beak", "bone", k=0.012, res=0.0085, keep=0.4)
    b.add(cone(o + V(0, 0.06, -0.1), o + V(0, 0.03, -0.27), 0.062, 0.016), "head", (0.6, 0.5, 0.2))
    b.add(cone(o + V(0, 0.03, -0.25), o + V(0, -0.03, -0.29), 0.018, 0.004), "head", (0.6, 0.5, 0.2))
    b.add(cone(o + V(0, -0.02, -0.09), o + V(0, -0.02, -0.23), 0.048, 0.015), "head", (0.5, 0.4, 0.17), 0.004)
    dish = m.group("dish", "bone", k=0.006, res=0.0085, keep=0.4)
    top = o + V(0, 0.235, 0.01)
    dish.add(ell(top, V(0.125, 0.04, 0.125)), "head", (0.62, 0.6, 0.5))
    dish.cut(ell(top + V(0, 0.035, 0), V(0.1, 0.035, 0.1)), 0.004)
    pool = m.group("water", k=0, res=0.0085, keep=0.5, glow=(*water, 2.2))
    pool.add(ell(top + V(0, 0.012, 0), V(0.095, 0.012, 0.095)), "head", water)
    hr = m.group("hair", "cloth", k=0.012, res=0.0095, keep=0.3)
    for i in range(30):
        a = i / 30 * 2 * np.pi
        root = top + V(np.cos(a) * 0.112, -0.015, np.sin(a) * 0.112)
        ln = 0.13 if np.sin(a) < -0.5 else 0.24
        hr.add(cone(root, root + V(np.cos(a) * 0.09, -ln, np.sin(a) * 0.09), 0.021, 0.004), "head", (0.07, 0.1, 0.08))
    shell = m.group("shell", "bone", k=0.02, res=0.0125, bump=0.006, bump_freq=10, keep=0.35)
    fwd = unit(p["neck"] - p["hips"])
    front = unit(V(0, fwd[2], -fwd[1]))
    c = (p["chest"] + p["hips"]) / 2 - front * 0.17
    rot = np.stack([V(1, 0, 0), fwd, -front])
    shell.add(ell(c, V(0.33, 0.4, 0.19), rot), "spine", (0.24, 0.2, 0.11))
    for row in range(4):
        for col in range(3 + (row % 2)):
            u, v = (col - (2 + row % 2) / 2) * 0.17, (row - 1.5) * 0.17
            h = 0.19 * np.sqrt(max(0.05, 1 - (u / 0.36) ** 2 - (v / 0.43) ** 2))
            at = c + rot[0] * u + rot[1] * v + rot[2] * (h - 0.005)
            q = np.stack([rot[0], rot[2], rot[1]])
            shell.add(ell(at, V(0.082, 0.045, 0.082), q), "spine", np.array((0.36, 0.3, 0.14)) * (0.8 + 0.3 * ((row + col) % 2)), 0.004)
            shell.add(cone(at + rot[2] * 0.03, at + rot[2] * 0.13 - rot[1] * 0.02, 0.026, 0.003), "spine", (0.5, 0.44, 0.28), 0.01)
    for i in range(24):
        a = i / 24 * 2 * np.pi
        at = c + rot[0] * np.cos(a) * 0.33 + rot[1] * np.sin(a) * 0.4
        shell.add(ell(at, V(0.05, 0.05, 0.03)), "spine", (0.45, 0.38, 0.2), 0.006)
    strap(m, [p["neck"] + V(-0.2, 0.03, -0.03), p["chest"] + V(0.0, -0.02, -0.27), p["hips"] + V(0.21, 0.06, -0.05)], "chest", 0.03)
    for x, e in SIDES:
        web = m.group("web", "skin", k=0.01, res=0.0105)
        an = p["foot" + e]
        for i in range(3):
            tip = an + V(x * 0.03 + (i - 1) * 0.1, -0.08, -0.26)
            web.add(cone(an + V(0, -0.055, -0.05), tip, 0.04, 0.014), "foot" + e, dark, 0.04)
            b.add(cone(tip, tip + V((i - 1) * 0.02, -0.01, -0.07), 0.015, 0.002), "foot" + e, (0.35, 0.33, 0.2))
        wraps(m, p["fore" + e] * 0.4 + p["hand" + e] * 0.6, p["hand" + e], 0.07, 0.056, "fore" + e, (0.5, 0.42, 0.28), 4)
    r = m.group("cloth", k=0.012)
    rng = np.random.RandomState(1)
    for i in range(34):
        a = i / 34 * 2 * np.pi
        at = p["hips"] + V(np.cos(a) * 0.21, 0.05, np.sin(a) * 0.18)
        r.add(cone(at, at + V(np.cos(a) * 0.09, -0.27 - 0.09 * rng.rand(), np.sin(a) * 0.08), 0.024, 0.005), "skirt", np.array((0.4, 0.36, 0.17)) * rng.uniform(0.6, 1.3), 0.006)
    return m


ALL = [mammoth, kitsune, wendigo, yeti, naga, frost_knight, raijin, gashadokuro, kamaitachi, kappa]
