"""Третья волна врагов: охотники за крышами, твари деревни и преисподней."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, feather_wings, hair, mane, plate_trim, skull, strap, tufts, wraps
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit


def ghoul():
    """Вурдалак: сгорбленный скалолаз с огромной пастью и руками до земли."""
    m = Model("ghoul", skeleton(sh=0.23, hunch=1.0, arm=1.5, crouch=1.0, spread=1.6), 1.2)
    p = m.pos
    col = (0.56, 0.5, 0.45)
    s = m.group("skin", k=0.022, bump=0.005, bump_freq=15)
    body(m, s, col, bulk=0.98, limb=0.88, dark=(0.42, 0.32, 0.3), hands=1.55)
    head(m, s, col, (1.0, 0.85, 0.3), 1.35, jaw=1.45, snout=0.035, ears=1.0, mouth=0.034, teeth=True, eye_size=0.85)
    claws(m, 0.16, 0.012, (0.24, 0.18, 0.15))
    b = m.group("bone")
    for i in range(8):
        t = i / 7
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.08, 0.1 - 0.02 * t)
        b.add(cone(at, at + V(0, 0.07, 0.06), 0.026, 0.004), "chest" if t > 0.5 else "spine", (0.62, 0.52, 0.42))
    hair(m, 9, 0.3, (0.17, 0.14, 0.12), size=1.35)
    for x, e in SIDES:
        wraps(m, p["fore" + e] * 0.7 + p["hand" + e] * 0.3, p["hand" + e], 0.042, 0.034, "fore" + e, (0.36, 0.3, 0.22), 7)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.06, 0), p["hips"] + V(0, -0.32, 0), 0.15, 0.2, 7, 0.03, 1.1, 0.12), "skirt", (0.2, 0.13, 0.1))
    chain(m, [p["neck"] + V(-0.07, 0, -0.07), p["neck"] + V(0.02, -0.12, -0.17), p["neck"] + V(0.1, -0.3, -0.1)], "chest", 0.024)
    return m


def hunter():
    """Охотник на вампиров: широкополая шляпа, плащ и крюк на цепи."""
    m = Model("hunter", cape_bones(skeleton(sh=0.21, spread=1.2)), 1.1)
    p = m.pos
    coat, leather = (0.2, 0.15, 0.12), (0.26, 0.15, 0.08)
    s = m.group("skin", k=0.022, bump=0.002, bump_freq=16)
    body(m, s, (0.6, 0.48, 0.4), dark=(0.16, 0.13, 0.13), torso=False, feet=False)
    head(m, s, (0.6, 0.48, 0.4), (0.45, 0.9, 1.0), eye_size=0.8)
    robe(m, coat, leather, bottom=0.34, wide=0.27, folds=6, rag=0.02)
    cape(m, (0.15, 0.11, 0.1), 0.34, 1.15, rag=0.08)
    h = m.group("hat", "leather", k=0.012, res=0.009)
    o = p["head"]
    h.add(belt(o + V(0, 0.155, 0.0), 0.235, 0.23, 0.009), "head", leather)
    h.add(cone(o + V(0, 0.16, 0.005), o + V(0, 0.29, 0.02), 0.098, 0.075), "head", leather, 0.02)
    h.add(belt(o + V(0, 0.178, 0.004), 0.108, 0.108, 0.018), "head", (0.45, 0.07, 0.06))
    mask = m.group("cloth")
    mask.add(ell(o + V(0, 0.015, -0.045), V(0.068, 0.055, 0.075)), "head", (0.36, 0.06, 0.06))
    mask.add(ell(p["neck"] + V(0, 0.03, -0.01), V(0.115, 0.06, 0.1)), "chest", (0.36, 0.06, 0.06))
    c, w = p["chest"], p["hips"]
    for x, _ in SIDES:
        strap(m, [c + V(-0.15 * x, 0.18, -0.09), c + V(0, 0, -0.21), w + V(0.16 * x, 0.1, -0.1)], "chest", 0.02, leather)
    silver = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
    for i in range(6):
        at = c + V(-0.11 + 0.044 * i, 0.11 - 0.052 * i, -0.185)
        silver.add(cone(at, at + V(0.015, -0.07, 0), 0.011, 0.002), "chest", (0.75, 0.75, 0.8))
    for x, e in SIDES:
        k, a = p["shin" + e], p["foot" + e]
        b = m.group("leather")
        b.add(cone(k, a, 0.07, 0.054), "shin" + e, leather)
        b.add(cone(a + V(0, -0.045, 0.03), a + V(x * 0.02, -0.055, -0.17), 0.056, 0.044), "foot" + e, leather)
        plate_trim(m, k, 0.072, 0.074, 0.0, "shin" + e, (0.55, 0.45, 0.25), 8)
    hand = p["hand_r"] + V(0, -0.07, -0.03)
    chain(m, [hand, hand + V(0.02, -0.3, -0.04), hand + V(0.07, -0.42, -0.2)], "hand_r", 0.024, (0.6, 0.6, 0.64))
    tip = hand + V(0.07, -0.42, -0.2)
    for a in range(3):
        d = V(np.cos(a * 2.1), 0, np.sin(a * 2.1))
        for f in curve([tip, tip + V(0, -0.12, 0) + d * 0.06, tip + V(0, -0.1, 0) + d * 0.17, tip + V(0, 0.02, 0) + d * 0.17], 0.017, 0.002, 8):
            silver.add(f, "hand_r", (0.75, 0.75, 0.8))
    lamp = p["hips"] + V(-0.2, -0.04, -0.07)
    m.group("lamp", res=0.008, keep=0.5, glow=(1.0, 0.7, 0.3, 4.0)).add(ell(lamp, V(0.03, 0.045, 0.03)), "hips", (1, 0.7, 0.3))
    silver.add(cone(lamp + V(0, 0.05, 0), lamp + V(0, 0.09, 0), 0.036, 0.008), "hips", (0.4, 0.34, 0.2))
    silver.add(cone(lamp + V(0, -0.06, 0), lamp + V(0, -0.05, 0), 0.036, 0.036), "hips", (0.4, 0.34, 0.2))
    return m


def bird_legs(m, g, col, talon=(0.12, 0.1, 0.1)):
    """Чешуйчатые птичьи лапы вместо стоп."""
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for x, e in SIDES:
        an = m.pos["foot" + e]
        for i, a in enumerate((-0.5, 0.0, 0.5, np.pi)):
            d = V(np.sin(a) * x, -0.25, -np.cos(a))
            root = an + V(0, -0.02, 0)
            tip = root + unit(d) * (0.15 if i < 3 else 0.1)
            g.add(cone(root, tip, 0.021, 0.014), "foot" + e, col, 0.01)
            b.add(cone(tip, tip + unit(d + V(0, -0.6, 0)) * 0.07, 0.014, 0.001), "foot" + e, talon)


def harpy():
    """Гарпия: хищная птица с женским лицом."""
    j = wing_bones(skeleton(sh=0.17, hunch=0.35, arm=1.0, crouch=0.5), 1.0, 0.75)
    m = Model("harpy", j, 1.2)
    p = m.pos
    skin, plume, tip = (0.62, 0.52, 0.5), (0.3, 0.13, 0.16), (0.09, 0.05, 0.09)
    s = m.group("skin", k=0.02, bump=0.003, bump_freq=16)
    body(m, s, skin, bulk=0.84, limb=0.74, dark=(0.42, 0.32, 0.24), hands=1.3, feet=False, torso=False)
    head(m, s, skin, (1.0, 0.75, 0.15), 1.05, mouth=0.022, teeth=True, eye_size=1.25)
    claws(m, 0.1, 0.009, (0.12, 0.08, 0.08))
    bird_legs(m, s, (0.5, 0.36, 0.18))
    feather_wings(m, plume, tip, 1.0)
    roots = []
    for i in range(60):
        a, t = i * 2.4, i / 60
        out = V(np.cos(a), 0, np.sin(a))
        at = p["hips"] * (1 - t) + (p["chest"] + V(0, 0.1, 0)) * t
        roots.append((at + out * V(0.12, 0, 0.095), out * 0.5 + V(0, -1, 0), "chest" if t > 0.6 else "spine"))
    for x, e in SIDES:
        for i in range(16):
            a, t = i * 2.4, i / 16
            out = V(np.cos(a), 0, np.sin(a))
            at = p["thigh" + e] * (1 - t) + p["shin" + e] * t
            roots.append((at + out * 0.06, out * 0.4 + V(0, -1, 0), "thigh" + e))
    tufts(m, "plumage", roots, 0.13, plume, 5, 0.026)
    hair(m, 22, 0.4, (0.1, 0.05, 0.08), size=1.05, back=0.9)
    crest = [(p["head"] + V(0, 0.17, -0.03 + 0.03 * i), V(0, 1.0, 0.5 + 0.25 * i), "head") for i in range(5)]
    tufts(m, "crest", crest, 0.2, (0.75, 0.2, 0.12), 6, 0.016)
    tail = [(p["hips"] + V((i - 3) * 0.025, 0.02, 0.1), V((i - 3) * 0.12, -0.55, 1.0), "hips") for i in range(7)]
    tufts(m, "tailfeathers", tail, 0.42, tip, 7, 0.032)
    return m


def tengu():
    """Тэнгу: крылатый мечник с красной маской и длинным носом."""
    j = wing_bones(skeleton(sh=0.21, spread=1.25), 1.05, 0.8)
    m = Model("tengu", j, 1.18)
    p = m.pos
    red, cloth = (0.62, 0.07, 0.05), (0.13, 0.14, 0.22)
    s = m.group("skin", k=0.022, bump=0.003, bump_freq=16)
    body(m, s, red, bulk=1.0, limb=0.95, dark=(0.45, 0.05, 0.04), feet=False)
    head(m, s, red, (1.0, 0.85, 0.3), 1.12, jaw=1.1, ears=0.7, mouth=0.016, teeth=True)
    face = m.group("face")
    o = p["head"]
    face.add(cone(o + V(0, 0.075, -0.1) * 1.12, o + V(0, 0.09, -0.29) * 1.12, 0.023, 0.017), "head", red, 0.012)
    white = [(o + V(x * 0.05, 0.14, -0.09), V(x * 0.9, 0.5, -0.1), "head") for x, _ in SIDES for _ in range(4)]
    white += [(o + V((i - 3) * 0.016, -0.015, -0.085), V((i - 3) * 0.05, -1, -0.1), "head") for i in range(7)]
    tufts(m, "beard", white, 0.11, (0.72, 0.7, 0.66), 4, 0.012)
    hair(m, 20, 0.42, (0.7, 0.68, 0.64), size=1.12, back=0.8)
    feather_wings(m, (0.07, 0.07, 0.1), (0.03, 0.03, 0.06), 1.1)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.09, 0), V(0, 0.32, 0), 0.15, 0.25, 8, 0.03, 1.1, 0.03), "skirt", cloth)
    for x, e in SIDES:
        strap(m, [p["neck"] + V(x * 0.1, 0, -0.06), p["chest"] + V(x * 0.03, 0, -0.17), p["hips"] + V(-x * 0.08, 0.1, -0.13)], "chest", 0.03, cloth, False)
        for i in range(3):
            pom = p["chest"] + V(x * 0.085, 0.12 - 0.09 * i, -0.15)
            tufts(m, "beard", [(pom, V(np.cos(a), np.sin(a), -0.6), "chest") for a in np.linspace(0, 5.2, 6)], 0.035, (0.8, 0.72, 0.6), i, 0.014)
        wraps(m, p["shin" + e] * 0.75 + p["foot" + e] * 0.25, p["foot" + e], 0.058, 0.044, "shin" + e, (0.6, 0.56, 0.5), 7)
        a = p["foot" + e]
        wood = m.group("geta", "leather", k=0.004, res=0.01)
        wood.add(box(a + V(0, -0.06, -0.05), V(0.05, 0.014, 0.12), 0.008), "foot" + e, (0.3, 0.17, 0.09))
        wood.add(box(a + V(0, -0.09, -0.05), V(0.05, 0.03, 0.014), 0.006), "foot" + e, (0.3, 0.17, 0.09))
        s.add(cone(a + V(0, -0.03, 0.02), a + V(0, -0.03, -0.14), 0.036, 0.028), "foot" + e, red)
    b = m.group("belt", "cloth", k=0.004, res=0.0095)
    for i in range(9):
        b.add(ell(p["hips"] + V(np.cos(i * 0.7) * 0.155, 0.1, np.sin(i * 0.7) * 0.135), 0.036), "hips", (0.75, 0.68, 0.5), 0.02)
    blade_long(m, "hand_r", p["hand_r"] + V(-0.02, -0.07, -0.02), V(0.05, 0.5, -1), 0.9, 0.04, (0.75, 0.9, 1.0, 2.0))
    return m


def oni():
    """Они: рогатый великан с шипастой палицей."""
    m = Model("oni", skeleton(sh=0.31, hunch=0.3, arm=1.2, spread=1.7, crouch=0.35), 1.8)
    p = m.pos
    blue, dark = (0.2, 0.28, 0.5), (0.14, 0.19, 0.36)
    s = m.group("skin", k=0.032, res=0.0125, bump=0.005, bump_freq=12)
    body(m, s, blue, bulk=1.5, limb=1.55, dark=dark, hands=1.2)
    s.add(ell(p["spine"] + V(0, -0.02, -0.06), V(0.19, 0.16, 0.15)), "spine", blue)
    head(m, s, blue, (1.0, 0.8, 0.2), 1.4, jaw=1.6, ears=0.7, mouth=0.024, teeth=True)
    horns(m, [(0.05, 0.16, -0.06), (0.09, 0.26, -0.13), (0.07, 0.38, -0.12), (0.03, 0.46, -0.03)], 0.036, (0.62, 0.5, 0.32), 1.1)
    b = m.group("bone")
    for x, _ in SIDES:
        for f in curve([p["head"] + V(x * 0.055, 0.0, -0.13), p["head"] + V(x * 0.085, 0.03, -0.185), p["head"] + V(x * 0.075, 0.12, -0.17)], 0.018, 0.002, 6):
            b.add(f, "head", BONE)
    hair(m, 30, 0.5, (0.72, 0.68, 0.62), size=1.4, back=1.0)
    mane(m, 30, 0.2, (0.66, 0.62, 0.55), wide=0.2)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.07, 0), p["hips"] + V(0, -0.36, 0), 0.21, 0.3, 8, 0.03, 1.1, 0.07), "skirt", (0.62, 0.42, 0.12))
    rope = m.group("belt", "cloth", k=0.004, res=0.0105)
    for i in range(22):
        a = i / 22 * 2 * np.pi
        rope.add(ell(p["hips"] + V(np.cos(a) * 0.23, 0.08 + 0.012 * (i % 2), np.sin(a) * 0.2), V(0.05, 0.036, 0.036)), "hips", (0.7, 0.62, 0.42) if i % 2 else (0.55, 0.47, 0.3))
    skull(m, p["hips"] + V(0, 0.02, -0.23), 1.2, "hips")
    beads = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
    for i in range(15):
        a = np.pi * (1.05 + 0.9 * i / 14)
        beads.add(ell(p["neck"] + V(np.cos(a) * 0.2, -0.05 + 0.14 * np.sin(a), np.sin(a) * 0.23), 0.034), "chest", (0.5, 0.08, 0.06))
    for x, e in SIDES:
        plate_trim(m, p["fore" + e] * 0.3 + p["hand" + e] * 0.7, 0.085, 0.085, 0, "fore" + e, (0.6, 0.45, 0.18), 8)
        plate_trim(m, p["shin" + e] * 0.3 + p["foot" + e] * 0.7, 0.078, 0.08, 0, "shin" + e, (0.6, 0.45, 0.18), 8)
    grip = p["hand_r"] + V(0, -0.1, -0.03)
    d = unit(V(0.12, 0.35, -1))
    club = m.group("metal", k=0.006, res=0.0115)
    club.add(cone(grip - d * 0.18, grip + d * 0.2, 0.026, 0.03), "hand_r", (0.3, 0.1, 0.08))
    club.add(cone(grip + d * 0.2, grip + d * 0.95, 0.05, 0.1), "hand_r", (0.24, 0.23, 0.26))
    bx, _, bz = basis(d)
    for i in range(6):
        for k in range(6):
            a = k * np.pi / 3 + (i % 2) * 0.5
            root = grip + d * (0.32 + i * 0.115) + (bx * np.cos(a) + bz * np.sin(a)) * (0.052 + 0.0075 * i)
            club.add(cone(root, root + (bx * np.cos(a) + bz * np.sin(a)) * 0.055, 0.021, 0.002), "hand_r", (0.55, 0.52, 0.5))
    return m


def yuki():
    """Юки-онна: снежная дева, парит над сугробами."""
    m = Model("yuki", cape_bones(skeleton(sh=0.17, arm=1.05)), 1.12)
    p = m.pos
    skin, white, ice = (0.72, 0.78, 0.86), (0.62, 0.7, 0.82), (0.55, 0.8, 0.95)
    s = m.group("skin", k=0.02, bump=0.001, bump_freq=16)
    body(m, s, skin, bulk=0.78, limb=0.7, hands=1.05, feet=False, torso=False)
    head(m, s, skin, (0.4, 0.85, 1.0), 0.98, jaw=0.85, mouth=0.005, eye_size=1.15)
    robe(m, white, (0.24, 0.32, 0.6), bottom=-0.02, wide=0.3, bulk=0.88, folds=12, rag=0.05, drift=0.14)
    cape(m, (0.5, 0.62, 0.82), 0.36, 1.3, rag=0.3)
    collar = m.group("cloth")
    for x, _ in SIDES:
        collar.add(cone(p["neck"] + V(x * 0.09, 0.02, 0.03), p["chest"] + V(-x * 0.02, -0.02, -0.14), 0.026, 0.022), "chest", (0.24, 0.32, 0.6), 0.006)
    sash = m.group("leather")
    sash.add(belt(p["spine"] + V(0, 0.0, 0), 0.155, 0.135, 0.075), "spine", (0.22, 0.28, 0.52))
    sash.add(ell(p["spine"] + V(0, 0.03, 0.17), V(0.13, 0.08, 0.05)), "spine", (0.22, 0.28, 0.52))
    hair(m, 46, 0.85, (0.06, 0.08, 0.14), back=0.55)
    ice_crown(m, ice, 0.17, 7, 0.95)
    c = m.group("ice")
    rng = np.random.RandomState(6)
    for x, e in SIDES:
        for i in range(4):
            root = p["hand" + e] + V(0, -0.05, -0.02)
            d = unit(V(x * rng.uniform(0, 0.7), rng.uniform(-0.9, 0.3), rng.uniform(-1, 0)))
            c.add(crystal(root + d * 0.05, root + d * rng.uniform(0.14, 0.24), 0.016), "hand" + e, ice)
        for i in range(5):
            root = p["arm" + e] + V(x * 0.03 * i, 0.05 - 0.012 * i, 0.02)
            c.add(crystal(root, root + V(x * 0.06, 0.13 - 0.015 * i, 0.03), 0.018), "arm" + e, ice)
    return m


def imp():
    """Бес: мелкий, ушастый, с огнём в лапах."""
    j = wing_bones(skeleton(sh=0.19, hunch=0.5, arm=1.15, crouch=0.8, spread=1.3), 0.72, 0.7)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.09))
    j["tail2"] = ("tail", h + V(0, -0.16, 0.34))
    m = Model("imp", j, 0.82)
    p = m.pos
    red, dark = (0.55, 0.13, 0.07), (0.3, 0.07, 0.05)
    s = m.group("skin", k=0.022, bump=0.004, bump_freq=16)
    body(m, s, red, bulk=0.95, limb=0.88, dark=dark, hands=1.45)
    head(m, s, red, (1.0, 0.8, 0.15), 1.65, jaw=1.45, snout=0.01, ears=1.9, mouth=0.026, teeth=True, eye_size=1.3)
    horns(m, [(0.045, 0.17, -0.05), (0.09, 0.24, -0.06), (0.1, 0.32, -0.02), (0.06, 0.36, 0.05)], 0.028, (0.13, 0.08, 0.07), 1.3)
    claws(m, 0.09, 0.011, (0.12, 0.07, 0.06))
    wings(m, dark, (0.42, 0.1, 0.05), 0.72, 0.7, 0.8)
    for f in curve([p["tail"], p["tail"] + V(0, -0.15, 0.2), p["tail2"] + V(0, -0.05, 0.12), p["tail2"] + V(0, 0.14, 0.2)], 0.036, 0.014, 9):
        s.add(f, "tail2", red)
    s.add(cone(p["tail2"] + V(0, 0.12, 0.2), p["tail2"] + V(0, 0.27, 0.2), 0.045, 0.002), "tail2", dark)
    fire = m.group("fire", k=0.03, res=0.01, keep=0.5, glow=(1.0, 0.36, 0.05, 6.0))
    at = p["hand_r"] + V(0, -0.1, -0.05)
    fire.add(ell(at, 0.06), "hand_r", (1, 0.4, 0))
    for i in range(5):
        a = i * 1.26
        fire.add(cone(at + V(np.cos(a), 0, np.sin(a)) * 0.03, at + V(np.cos(a) * 0.05, 0.14, np.sin(a) * 0.05), 0.03, 0.002), "hand_r", (1, 0.4, 0))
    veins(m, (1.0, 0.36, 0.05), 4.0, chest_cracks(m, 0.9, 0.14), 0.009)
    return m


def hellhound():
    """Адская гончая: четыре лапы, пылающий загривок. Лапы идут парами костей ног и рук."""
    y, front, back = 0.82, -0.42, 0.42
    j = {"hips": (None, V(0, y, back)), "spine": ("hips", V(0, y + 0.03, 0.1)), "chest": ("spine", V(0, y + 0.05, front + 0.12)),
         "neck": ("chest", V(0, y + 0.18, front - 0.12)), "head": ("neck", V(0, y + 0.26, front - 0.3)),
         "tail": ("hips", V(0, y + 0.06, back + 0.16)), "tail2": ("tail", V(0, y + 0.18, back + 0.42))}
    for x, e in SIDES:
        j["thigh" + e] = ("hips", V(x * 0.15, y - 0.03, back))
        j["shin" + e] = ("thigh" + e, V(x * 0.17, 0.46, back + 0.13))
        j["foot" + e] = ("shin" + e, V(x * 0.17, 0.12, back + 0.03))
        j["arm" + e] = ("chest", V(x * 0.15, y - 0.03, front + 0.1))
        j["fore" + e] = ("arm" + e, V(x * 0.17, 0.43, front + 0.2))
        j["hand" + e] = ("fore" + e, V(x * 0.17, 0.12, front + 0.06))
    m = Model("hellhound", j, 1.15)
    p = m.pos
    hide, dark = (0.17, 0.1, 0.09), (0.1, 0.06, 0.06)
    s = m.group("skin", k=0.04, res=0.0115, bump=0.005, bump_freq=14)
    s.add(ell(p["chest"] + V(0, -0.02, 0), V(0.18, 0.22, 0.27)), "chest", hide)
    s.add(ell(p["spine"], V(0.14, 0.15, 0.26)), "spine", hide)
    s.add(ell(p["hips"], V(0.155, 0.17, 0.2)), "hips", hide)
    s.add(cone(p["chest"] + V(0, 0.08, -0.05), p["head"], 0.13, 0.085), "neck", hide)
    for i in range(6):
        for x, _ in SIDES:
            at = p["spine"] + V(x * 0.135, 0.05, -0.2 + 0.075 * i)
            s.add(cone(at, at + V(-x * 0.035, -0.15, 0.02), 0.016, 0.012), "chest" if i < 3 else "spine", hide, 0.012)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for x, e in SIDES:
        for up, mid, low, r in (("thigh", "shin", "foot", 1.15), ("arm", "fore", "hand", 1.0)):
            a, k, f = p[up + e], p[mid + e], p[low + e]
            s.add(ell(a * 0.65 + k * 0.35, V(0.07, 0.16, 0.1) * r, basis(k - a)), up + e, hide)
            s.add(cone(a, k, 0.075 * r, 0.048), up + e, hide)
            s.add(cone(k, f, 0.046, 0.034), mid + e, dark)
            s.add(ell(k, 0.05), mid + e, dark)
            s.add(ell(f + V(0, -0.06, -0.05), V(0.055, 0.04, 0.085)), low + e, dark)
            for i in range(4):
                toe = f + V((i - 1.5) * 0.026, -0.08, -0.12)
                b.add(cone(toe, toe + V(0, -0.03, -0.06), 0.013, 0.001), low + e, (0.3, 0.24, 0.2))
    head(m, s, hide, (1.0, 0.6, 0.1), 1.45, jaw=1.2, snout=0.115, ears=1.5, mouth=0.028, teeth=True, eye_size=1.1)
    horns(m, [(0.06, 0.13, 0.02), (0.13, 0.19, 0.06), (0.15, 0.24, 0.17), (0.1, 0.22, 0.28)], 0.026, (0.12, 0.09, 0.08), 1.3)
    fire = m.group("fire", k=0.02, res=0.0115, keep=0.4, glow=(1.0, 0.34, 0.04, 5.0))
    rng = np.random.RandomState(3)
    for i in range(34):
        t = i / 33
        at = (p["head"] + V(0, 0.08, 0.12)) * (1 - t) + (p["hips"] + V(0, 0.12, 0.1)) * t + V(rng.uniform(-0.05, 0.05), 0.09, 0)
        size = (1 - t * 0.6) * rng.uniform(0.7, 1.2)
        fire.add(cone(at, at + V(rng.uniform(-0.06, 0.06), 0.22, 0.16) * size, 0.036 * size, 0.002), "neck" if t < 0.25 else "chest" if t < 0.5 else "spine" if t < 0.8 else "hips", (1, 0.4, 0))
    for f in curve([p["tail"], p["tail"] + V(0, 0.1, 0.18), p["tail2"], p["tail2"] + V(0, 0.2, 0.12)], 0.04, 0.012, 9):
        s.add(f, "tail", hide)
    fire.add(cone(p["tail2"] + V(0, 0.12, 0.08), p["tail2"] + V(0, 0.36, 0.18), 0.05, 0.002), "tail2", (1, 0.4, 0))
    ring = [p["neck"] + V(np.cos(a) * 0.15, np.sin(a) * 0.13 + 0.0, np.sin(a) * 0.05 + 0.02) for a in np.linspace(0, 2 * np.pi, 13)]
    chain(m, ring, "neck", 0.03)
    chain(m, [ring[9], ring[9] + V(0.03, -0.28, -0.04)], "neck", 0.028)
    veins(m, (1.0, 0.3, 0.04), 4.0, [("chest" if i < 2 else "spine", [p["spine"] + V(x * 0.15, 0.1 - 0.02 * i, -0.3 + 0.16 * i), p["spine"] + V(x * 0.17, -0.02, -0.26 + 0.16 * i), p["spine"] + V(x * 0.13, -0.12, -0.3 + 0.16 * i)]) for x, _ in SIDES for i in range(4)], 0.01)
    return m


def demon():
    """Князь бездны: громадный рогатый демон с крыльями и пылающим нутром."""
    j = wing_bones(skeleton(sh=0.32, hunch=0.45, arm=1.35, spread=1.7, crouch=0.6), 1.25, 1.1)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.12))
    j["tail2"] = ("tail", h + V(0, -0.3, 0.45))
    m = Model("demon", j, 1.95)
    p = m.pos
    hide, dark = (0.27, 0.09, 0.08), (0.12, 0.06, 0.07)
    s = m.group("skin", k=0.032, res=0.0125, bump=0.006, bump_freq=13)
    body(m, s, hide, bulk=1.5, limb=1.45, dark=dark, hands=1.4)
    head(m, s, hide, (1.0, 0.65, 0.1), 1.45, jaw=1.35, snout=0.05, ears=1.2, mouth=0.03, teeth=True)
    horns(m, [(0.06, 0.15, -0.02), (0.24, 0.2, 0.05), (0.33, 0.36, 0.0), (0.24, 0.52, -0.16)], 0.045, (0.14, 0.1, 0.1), 1.15)
    horns(m, [(0.075, 0.09, 0.0), (0.16, 0.06, 0.03), (0.2, -0.03, -0.03), (0.14, -0.08, -0.12)], 0.026, (0.14, 0.1, 0.1), 1.15)
    claws(m, 0.17, 0.016, (0.12, 0.09, 0.09))
    wings(m, dark, (0.3, 0.05, 0.03), 1.25, 1.1, 1.4)
    for f in curve([p["tail"], p["tail"] + V(0, -0.25, 0.2), p["tail2"], p["tail2"] + V(0, 0.0, 0.4)], 0.07, 0.02, 10):
        s.add(f, "tail", dark)
    b = m.group("bone")
    for i in range(10):
        t = i / 9
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.1, 0.15)
        b.add(cone(at, at + V(0, 0.13, 0.12) * (0.7 + 0.6 * np.sin(t * 3)), 0.03, 0.002), "chest" if t > 0.5 else "spine", (0.2, 0.15, 0.14))
    for x, e in SIDES:
        for i in range(4):
            root = p["arm" + e] + V(x * (0.05 + 0.03 * i), 0.09 - 0.02 * i, 0.02 * (i % 2))
            b.add(cone(root, root + V(x * 0.09, 0.15 - 0.02 * i, 0.02), 0.028, 0.002), "arm" + e, (0.2, 0.15, 0.14))
        chain(m, [p["fore" + e] * 0.3 + p["hand" + e] * 0.7 + V(np.cos(a), 0, np.sin(a)) * 0.095 for a in np.linspace(0, 2 * np.pi, 9)], "fore" + e, 0.03)
        chain(m, [p["fore" + e] * 0.3 + p["hand" + e] * 0.7 + V(x * 0.09, 0, 0), p["hand" + e] + V(x * 0.12, -0.35, 0.03)], "fore" + e, 0.03)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.07, 0), p["hips"] + V(0, -0.42, 0), 0.21, 0.29, 8, 0.03, 1.1, 0.14), "skirt", (0.13, 0.05, 0.05))
    for i in range(3):
        skull(m, p["hips"] + V((i - 1) * 0.15, 0.05, -0.21 + 0.03 * abs(i - 1)), 1.1, "hips", -(i - 1) * 0.5)
    veins(m, (1.0, 0.32, 0.04), 5.0, chest_cracks(m, 1.35, 0.215), 0.014)
    glow = [("arm" + e, [p["arm" + e] + V(x * 0.09, 0, -0.05), p["arm" + e] * 0.5 + p["fore" + e] * 0.5 + V(x * 0.075, 0, -0.04), p["fore" + e] + V(x * 0.065, 0, -0.02)]) for x, e in SIDES]
    veins(m, (1.0, 0.32, 0.04), 5.0, glow, 0.012)
    return m


ALL = [demon, oni, hellhound, harpy, tengu, ghoul, yuki, hunter, imp]
