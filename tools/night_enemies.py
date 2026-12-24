"""Вторая волна врагов: паучиха, горгулья, скелет, некромант, слизень, ронин, глаз и палач."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit


def spider():
    """Паучиха: женский торс на теле паука."""
    j = {k: v for k, v in skeleton(sh=0.17, arm=1.12).items() if k[:4] not in ("thig", "shin", "foot")}
    j["tail"] = ("hips", V(0, 0.93, 0.3))
    for x, e in SIDES:
        for i in range(4):
            root = V(x * 0.15, 0.84, -0.08 + 0.12 * i)
            ang = (0.95, 0.3, -0.3, -0.95)[i]
            d = V(x * np.cos(ang), 0, -np.sin(ang))
            j[f"leg{i}{e}"] = ("hips", root)
            j[f"knee{i}{e}"] = (f"leg{i}{e}", root + d * 0.5 + V(0, 0.42, 0))
    m = Model("spider", j, 1.3)
    p = m.pos
    shell, pale, violet = (0.13, 0.1, 0.17), (0.6, 0.52, 0.6), (0.75, 0.25, 1.0)
    s = m.group("skin", k=0.022, bump=0.002, bump_freq=16)
    body(m, s, pale, bulk=0.8, limb=0.72, dark=shell, hands=1.3, torso=False, legs=False)
    s.add(cone(p["chest"], p["hips"], 0.105, 0.1), "spine", pale)
    head(m, s, pale, violet, 1.0, mouth=0.014, teeth=True, eye_size=1.1)
    claws(m, 0.12, 0.009, (0.1, 0.06, 0.12))
    eyes = m.group("eyes")
    for x, _ in SIDES:
        for i in range(2):
            eyes.add(ell(p["head"] + V(x * (0.024 + 0.026 * i), 0.125 + 0.02 * i, -0.09 + 0.012 * i), 0.0085), "head", violet)
    c = m.group("carapace", "metal", k=0.02, res=0.012, bump=0.006, bump_freq=12, keep=0.3)
    c.add(ell(V(0, 0.87, 0.08), V(0.2, 0.13, 0.26)), "hips", shell)
    c.add(ell(V(0, 1.0, 0.62), V(0.32, 0.3, 0.42)), "tail", shell)
    c.add(cone(V(0, 0.92, 0.3), V(0, 0.95, 0.42), 0.09, 0.12), "tail", shell)
    c.add(ell(p["chest"] + V(0, 0.03, -0.02), V(0.135, 0.12, 0.115)), "chest", shell)
    for i in range(5):
        c.add(cone(p["spine"] + V(0, 0.07 - i * 0.045, -0.085), p["spine"] + V(0, 0.055 - i * 0.045, -0.11), 0.045, 0.02), "spine", shell, 0.01)
    for x, e in SIDES:
        c.add(ell(p["arm" + e] + V(x * 0.02, 0.01, 0), V(0.07, 0.06, 0.07)), "arm" + e, shell)
        for i in range(4):
            root, knee = p[f"leg{i}{e}"], p[f"knee{i}{e}"]
            out = unit((knee - root) * V(1, 0, 1))
            foot = root + out * 1.12
            foot[1] = 0.02
            shin = knee * 0.45 + foot * 0.55 + out * 0.06
            c.add(cone(root, knee, 0.05, 0.04), f"leg{i}{e}", shell)
            c.add(ell(knee, 0.055), f"knee{i}{e}", (0.3, 0.16, 0.38))
            c.add(cone(knee, shin, 0.038, 0.027), f"knee{i}{e}", shell)
            c.add(cone(shin, foot, 0.027, 0.004), f"knee{i}{e}", (0.3, 0.16, 0.38))
            c.add(cone(knee, knee + V(0, 0.14, 0) + out * 0.03, 0.025, 0.002), f"knee{i}{e}", (0.3, 0.16, 0.38))
    marks = []
    for x, _ in SIDES:
        marks.append(("tail", [V(x * 0.02, 1.3, 0.55), V(x * 0.14, 1.27, 0.68), V(x * 0.02, 1.25, 0.8), V(x * 0.12, 1.16, 0.93)]))
        marks.append(("tail", [V(x * 0.2, 1.22, 0.48), V(x * 0.27, 1.14, 0.62), V(x * 0.24, 1.12, 0.8)]))
    veins(m, violet, 4.0, marks, 0.017)
    hair = m.group("hair", "cloth", k=0.02, res=0.011)
    hair.add(ell(p["head"] + V(0, 0.13, 0.025), V(0.085, 0.075, 0.09)), "head", (0.08, 0.05, 0.1))
    for i in range(13):
        a = np.pi * i / 12
        root = p["head"] + V(np.cos(a) * 0.07, 0.13, 0.02 + np.sin(a) * 0.06)
        hair.add(cone(root, root + V(np.cos(a) * 0.07, -0.38 - 0.06 * (i % 3), 0.07), 0.03, 0.005), "head", (0.08, 0.05, 0.1), 0.012)
    return m


def gargoyle():
    """Каменная горгулья с крыльями."""
    j = wing_bones(skeleton(sh=0.25, hunch=0.55, arm=1.2, spread=1.4, crouch=0.8), 0.95, 0.85)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.1))
    j["tail2"] = ("tail", h + V(0, -0.2, 0.4))
    m = Model("gargoyle", j, 1.45)
    p = m.pos
    rock, dark = (0.42, 0.42, 0.44), (0.28, 0.28, 0.32)
    s = m.group("stone", k=0.022, res=0.0125, bump=0.008, bump_freq=11)
    body(m, s, rock, bulk=1.15, limb=1.12, dark=dark, hands=1.35)
    head(m, s, rock, (1.0, 0.55, 0.1), 1.25, jaw=1.3, snout=0.045, ears=1.6, mouth=0.026, teeth=True, eye_size=1.2)
    claws(m, 0.14, 0.014, (0.2, 0.2, 0.22))
    horns(m, [(0.05, 0.16, -0.01), (0.14, 0.27, 0.02), (0.2, 0.28, 0.14), (0.17, 0.2, 0.24)], 0.03, (0.25, 0.24, 0.26), 1.2)
    wings(m, dark, (0.24, 0.23, 0.27), 0.95, 0.85, 1.2)
    for f in curve([p["tail"], p["tail"] + V(0, -0.1, 0.2), p["tail2"]], 0.05, 0.035, 5):
        s.add(f, "tail", dark)
    for f in curve([p["tail2"], p["tail2"] + V(0, -0.2, 0.25), p["tail2"] + V(0, 0.02, 0.45)], 0.035, 0.012, 6):
        s.add(f, "tail2", dark)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    b.add(crystal(p["tail2"] + V(0, 0, 0.42), p["tail2"] + V(0, 0.14, 0.58), 0.045), "tail2", dark)
    for i in range(8):
        t = i / 7
        at = p["hips"] * (1 - t) + p["neck"] * t + V(0, 0.05, 0.11)
        b.add(cone(at, at + V(0, 0.09, 0.09), 0.024, 0.002), "chest" if t > 0.5 else "spine", dark)
    veins(m, (1.0, 0.45, 0.08), 3.0, chest_cracks(m, 1.15, 0.14), 0.008)
    return m


def archer():
    """Скелет-лучник."""
    m = Model("archer", cape_bones(skeleton(hunch=0.05), 0.8), 1.05)
    p = m.pos
    bones_body(m, (0.74, 0.7, 0.6))
    skull(m, (0.3, 1.0, 0.45), 1.05)
    hood(m, (0.12, 0.2, 0.15), 1.08)
    cape(m, (0.1, 0.18, 0.13), 0.34, 0.85, rag=0.35)
    r = m.group("cloth")
    r.add(skirt(p["hips"] + V(0, 0.06, 0), p["hips"] + V(0, -0.36, 0), 0.115, 0.17, 7, 0.03, 1.2, 0.12), "skirt", (0.13, 0.2, 0.15))
    l = m.group("leather", k=0.01, res=0.01)
    l.add(belt(p["hips"] + V(0, 0.06, 0), 0.13, 0.115, 0.024), "hips", (0.3, 0.18, 0.09))
    l.add(cone(p["chest"] + V(0.07, 0.24, 0.17), p["spine"] + V(-0.1, -0.02, 0.15), 0.055, 0.045), "chest", (0.3, 0.18, 0.09))
    for i in range(5):
        a = p["chest"] + V(0.08 + 0.02 * (i % 3 - 1), 0.26, 0.17 + 0.018 * (i - 2))
        l.add(cone(a, a + V(0.05, 0.16, 0.0), 0.007, 0.014), "chest", (0.55, 0.5, 0.4), 0)
    w = p["hand_l"] + V(0, -0.06, -0.02)
    bow = m.group("bow", "leather", k=0.004, res=0.008, keep=0.5)
    for up in (-1, 1):
        for f in curve([w, w + V(0, 0.2 * up, -0.14), w + V(0, 0.52 * up, -0.04), w + V(0, 0.6 * up, 0.14)], 0.02, 0.008, 9):
            bow.add(f, "hand_l", (0.32, 0.2, 0.1))
        bow.add(cone(w + V(0, 0.6 * up, 0.14), w + V(0, 0.68 * up, 0.08), 0.009, 0.004), "hand_l", BONE)
    string = m.group("string", k=0, res=0.007, keep=0.6, glow=(0.3, 1.0, 0.45, 2.5))
    string.add(cone(w + V(0, 0.6, 0.14), w + V(0, -0.6, 0.14), 0.005, 0.005), "hand_l", (0.3, 1, 0.45))
    return m


def necromancer():
    """Некромант с посохом."""
    m = Model("necromancer", cape_bones(skeleton(sh=0.19, hunch=0.18)), 1.2)
    p = m.pos
    green = (0.3, 1.0, 0.45)
    s = m.group("bone", k=0.008, res=0.0095, keep=0.4)
    for x, e in SIDES:
        s.add(cone(p["fore" + e], p["hand" + e], 0.02, 0.017), "fore" + e, BONE)
        hand(m, s, x, e, BONE, 1.15)
    skull(m, green, 1.05)
    robe(m, (0.08, 0.1, 0.1), (0.35, 0.3, 0.16), bottom=0.02, wide=0.36, folds=13, rag=0.12)
    hood(m, (0.05, 0.08, 0.08), 1.1)
    cape(m, (0.05, 0.1, 0.09), 0.46, 1.35, rag=0.3)
    pauldron(m, (0.4, 0.38, 0.33), 1.05, 2)
    b = m.group("bone")
    for i in range(7):
        a = np.pi * (0.1 + 0.8 * i / 6)
        root = p["neck"] + V(np.cos(a) * 0.13, 0.0, np.sin(a) * 0.09)
        b.add(cone(root, root + V(np.cos(a) * 0.09, 0.2 + 0.08 * np.sin(a), 0.07), 0.018, 0.002), "chest", BONE)
    w = p["hand_r"] + V(0, -0.06, -0.02)
    wood = m.group("wood", "leather", k=0.008, res=0.009, bump=0.004, bump_freq=16)
    wood.add(cone(w + V(0, -0.72, 0.02), w + V(0, 0.95, -0.02), 0.018, 0.024), "hand_r", (0.2, 0.14, 0.1))
    top = w + V(0, 0.95, -0.02)
    for x, _ in SIDES:
        for f in curve([top, top + V(x * 0.14, 0.05, 0), top + V(x * 0.13, 0.22, 0), top + V(x * 0.03, 0.3, 0)], 0.022, 0.005, 8):
            wood.add(f, "hand_r", (0.2, 0.14, 0.1))
    fire = m.group("fire", k=0.02, res=0.01, keep=0.5, glow=(*green, 5.0))
    fire.add(ell(top + V(0, 0.13, 0), V(0.055, 0.06, 0.055)), "hand_r", green)
    for i in range(4):
        a = i * 1.57
        fire.add(cone(top + V(np.cos(a) * 0.03, 0.13, np.sin(a) * 0.03), top + V(np.cos(a + 0.5) * 0.04, 0.26 + 0.03 * i, np.sin(a + 0.5) * 0.04), 0.025, 0.002), "hand_r", green)
    veins(m, green, 4.0, chest_cracks(m, 1.0, 0.145), 0.007)
    return m


def slime():
    """Слизень, внутри которого тонут кости."""
    j = {"hips": (None, V(0, 0.35, 0)), "chest": ("hips", V(0, 0.75, 0)), "head": ("chest", V(0, 0.95, -0.2))}
    m = Model("slime", j, 1.0)
    green, dark = (0.25, 0.75, 0.2), (0.12, 0.45, 0.14)
    g = m.group("jelly", k=0.12, res=0.018, bump=0.02, bump_freq=4, keep=0.35)
    g.add(ell(V(0, 0.42, 0), V(0.62, 0.42, 0.6)), "hips", green)
    g.add(ell(V(0, 0.78, 0), V(0.42, 0.36, 0.42)), "chest", green)
    rng = np.random.RandomState(2)
    for i in range(13):
        a = i / 13 * 2 * np.pi
        r = rng.uniform(0.6, 0.85)
        g.add(ell(V(np.cos(a) * r, 0.07, np.sin(a) * r), V(0.17, rng.uniform(0.07, 0.13), 0.17)), "hips", dark)
        if i % 2:
            top = V(np.cos(a) * 0.5, rng.uniform(0.5, 0.75), np.sin(a) * 0.48)
            g.add(ell(top, rng.uniform(0.07, 0.12)), "hips", (0.45, 0.95, 0.3), 0.05)
    g.cut(ell(V(0, 0.68, -0.48), V(0.26, 0.11, 0.2)), 0.05)
    b = m.group("bone", k=0.004, res=0.01, keep=0.5)
    for i in range(-4, 5):
        x = i * 0.055
        b.add(cone(V(x, 0.79, -0.42 + abs(i) * 0.012), V(x, 0.68, -0.45 + abs(i) * 0.012), 0.022, 0.003), "chest", BONE)
        b.add(cone(V(x + 0.02, 0.56, -0.47 + abs(i) * 0.012), V(x + 0.02, 0.65, -0.48 + abs(i) * 0.012), 0.02, 0.003), "hips", BONE)
    b.add(cone(V(0.25, 0.75, 0.3), V(0.45, 1.12, 0.35), 0.03, 0.025), "chest", BONE)
    b.add(ell(V(0.46, 1.14, 0.35), V(0.05, 0.04, 0.04)), "chest", BONE)
    b.add(cone(V(-0.4, 0.4, 0.25), V(-0.72, 0.62, 0.3), 0.028, 0.022), "hips", BONE)
    e = m.group("eyes", res=0.012, keep=0.6, k=0, glow=(1.0, 0.95, 0.3, 4.0))
    for at, r in ((V(-0.16, 0.95, -0.35), 0.06), (V(0.17, 0.92, -0.36), 0.075), (V(0.02, 1.08, -0.24), 0.04)):
        e.add(ell(at, r), "chest", (1, 0.95, 0.3))
        g.add(ell(at + V(0, 0.02, 0.05), r * 1.35), "chest", green, 0.04)
    return m


def ronin():
    """Проклятый ронин в соломенной шляпе."""
    m = Model("ronin", cape_bones(skeleton(sh=0.2, hunch=0.08), 0.7), 1.12)
    p = m.pos
    teal = (0.25, 0.95, 0.85)
    s = m.group("skin", k=0.022, bump=0.002, bump_freq=16)
    body(m, s, (0.5, 0.44, 0.42), torso=False)
    head(m, s, (0.5, 0.06, 0.06), teal, 1.02, jaw=1.15, mouth=0.018, teeth=True, eye_size=1.3)
    b = m.group("bone")
    for x, _ in SIDES:
        b.add(cone(p["head"] + V(x * 0.04, 0.12, -0.09), p["head"] + V(x * 0.07, 0.2, -0.15), 0.012, 0.002), "head", BONE)
    robe(m, (0.12, 0.14, 0.22), (0.45, 0.12, 0.12), bottom=0.12, wide=0.32, folds=8, rag=0.05)
    straw = m.group("straw", "leather", k=0.004, res=0.01, bump=0.004, bump_freq=22, keep=0.35)
    o = p["head"]
    straw.add(skirt(o + V(0, 0.27, 0.01), o + V(0, 0.1, 0.01), 0.02, 0.29, 16, 0.006, 1.0, 0.012), "head", (0.55, 0.43, 0.24))
    straw.cut(ell(o + V(0, 0.02, 0), V(0.22, 0.15, 0.22)), 0.01)
    lamellar(m, p["arm_l"] + V(-0.075, 0.05, 0), "arm_l", 0.09, 4, (0.3, 0.1, 0.1), (0.6, 0.45, 0.18), 0.016, 0.04, (-1, 0.25, 0))
    cape(m, (0.42, 0.05, 0.06), 0.2, 0.75, rag=0.3)
    c = m.group("cloth")
    c.add(ell(p["neck"] + V(0, 0.01, 0), V(0.12, 0.055, 0.115)), "chest", (0.42, 0.05, 0.06), 0.01)
    blade_long(m, "hand_r", p["hand_r"] + V(-0.02, -0.07, -0.03), V(0.05, 0.35, -1), 0.95, 0.042, (*teal, 3.5))
    sheath = m.group("leather")
    sheath.add(cone(p["hips"] + V(-0.17, 0.12, -0.2), p["hips"] + V(-0.24, -0.12, 0.55), 0.024, 0.018), "hips", (0.3, 0.06, 0.08))
    return m


def eye():
    """Глаз бездны со щупальцами."""
    j = {"hips": (None, V(0, 1.0, 0)), "chest": ("hips", V(0, 1.05, 0))}
    for i in range(7):
        a = i / 7 * 2 * np.pi + 0.2
        d = V(np.cos(a), 0, np.sin(a))
        j[f"tent{i}"] = ("hips", V(0, 0.68, 0.05) + d * 0.17)
        j[f"tent{i}b"] = (f"tent{i}", V(0, 0.32, 0.05) + d * 0.27)
    m = Model("eye", j, 1.35)
    p = m.pos
    flesh, dark, violet = (0.45, 0.13, 0.25), (0.2, 0.06, 0.14), (0.85, 0.3, 1.0)
    c = p["hips"]
    s = m.group("skin", k=0.045, res=0.013, bump=0.012, bump_freq=8)
    s.add(ell(c, V(0.42, 0.4, 0.42)), "hips", flesh)
    s.cut(ell(c + V(0, 0.02, -0.4), V(0.27, 0.2, 0.2)), 0.04)
    for up in (-1, 1):
        for f in curve([c + V(-0.31, 0.02, -0.29), c + V(0, 0.02 + 0.42 * up, -0.42), c + V(0.31, 0.02, -0.29)], 0.045, 0.045, 12):
            s.add(f, "hips", dark, 0.03)
    ball = m.group("ball", "ice", k=0.0, res=0.01, keep=0.4)
    ball.add(ell(c + V(0, 0.02, -0.1), V(0.33, 0.33, 0.33)), "chest", (0.85, 0.8, 0.7))
    iris = m.group("iris", k=0, res=0.009, keep=0.5, glow=(*violet, 3.0))
    front = c + V(0, 0.02, -0.1)
    for i in range(20):
        a = i / 20 * 2 * np.pi
        d = V(np.cos(a), np.sin(a), 0)
        r = 0.15 if i % 2 else 0.17
        iris.add(cone(front + unit(d * 0.075 + V(0, 0, -0.32)) * 0.334, front + unit(d * r + V(0, 0, -0.32)) * 0.332, 0.016, 0.006), "chest", violet)
    pupil = m.group("pupil", "leather", k=0, res=0.008, keep=0.5)
    pupil.add(ell(front + V(0, 0, -0.32), V(0.03, 0.09, 0.025)), "chest", (0.01, 0.0, 0.02))
    b = m.group("bone", k=0.004, res=0.009, keep=0.5)
    rng = np.random.RandomState(6)
    for i in range(34):
        d = unit(rng.randn(3))
        if d[2] < -0.35 or d[1] < -0.55:
            continue
        root = c + d * V(0.4, 0.38, 0.4)
        b.add(cone(root, root + d * rng.uniform(0.08, 0.2) + V(0, 0.03, 0.04), 0.028, 0.002), "hips", (0.3, 0.2, 0.26))
    for i in range(7):
        a, q = p[f"tent{i}"], p[f"tent{i}b"]
        d = unit((q - a) * V(1, 0, 1))
        for f in curve([a + V(0, 0.1, 0), a * 0.5 + q * 0.5 + d * 0.08, q], 0.06, 0.042, 5):
            s.add(f, f"tent{i}", dark)
        for f in curve([q, q + V(0, -0.18, 0) + d * 0.02, q + V(0, -0.3, 0) + d * 0.2], 0.042, 0.006, 7):
            s.add(f, f"tent{i}b", flesh)
    return m


def executioner():
    """Палач с огромным топором, около 3.4 м."""
    m = Model("executioner", skeleton(sh=0.31, hunch=0.22, arm=1.2, spread=1.5, crouch=0.2), 1.8)
    p = m.pos
    col, red = (0.5, 0.36, 0.34), (1.0, 0.15, 0.1)
    s = m.group("skin", k=0.035, res=0.0125, bump=0.005, bump_freq=12)
    body(m, s, col, bulk=1.45, limb=1.5, dark=(0.2, 0.15, 0.16), hands=1.1)
    head(m, s, col, red, 1.15, jaw=1.3)
    sack = m.group("cloth", k=0.03, bump=0.006, bump_freq=9)
    o = p["head"]
    sack.add(ell(o + V(0, 0.1, -0.01), V(0.125, 0.165, 0.145)), "head", (0.13, 0.09, 0.1))
    sack.add(ell(o + V(0, 0.27, 0.05), V(0.05, 0.12, 0.06)), "head", (0.13, 0.09, 0.1), 0.06)
    sack.add(ell(p["neck"] + V(0, 0.0, -0.02), V(0.22, 0.09, 0.18)), "chest", (0.13, 0.09, 0.1))
    slits = m.group("eyes")
    for x, _ in SIDES:
        slits.add(ell(o + V(x * 0.05, 0.1, -0.138), V(0.03, 0.013, 0.02), basis(V(-x * 0.35, 1, 0))), "head", red)
    sack.add(skirt(p["hips"] + V(0, 0.1, 0), p["hips"] + V(0, -0.55, 0), 0.215, 0.29, 6, 0.03, 1.1, 0.1), "skirt", (0.22, 0.07, 0.07))
    l = m.group("leather", k=0.01, res=0.012)
    l.add(belt(p["hips"] + V(0, 0.1, 0), 0.235, 0.2, 0.05), "hips", (0.28, 0.15, 0.08))
    for x, e in SIDES:
        a, b = p["arm" + e] + V(0, 0.05, -0.05), p["hips"] + V(-x * 0.12, 0.12, -0.19)
        for i in range(10):
            t = i / 9
            l.add(ell(a * (1 - t) + b * t + V(0, 0, -0.17 * np.sin(np.pi * t)), V(0.036, 0.036, 0.018)), "chest" if t < 0.6 else "spine", (0.24, 0.13, 0.07), 0.02)
    pauldron(m, (0.3, 0.27, 0.28), 1.75, 4, spike_color=(0.45, 0.42, 0.4))
    iron = m.group("metal", k=0.008, res=0.01)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        iron.add(cone(f * 0.5 + w * 0.5, w, 0.09, 0.07), "fore" + e, (0.3, 0.27, 0.28))
        iron.add(cone(p["shin" + e], p["foot" + e], 0.1, 0.08), "shin" + e, (0.3, 0.27, 0.28))
    w = p["hand_r"] + V(-0.02, -0.08, -0.02)
    d = unit(V(0.05, 0.75, -0.75))
    iron.add(cone(w - d * 0.4, w + d * 0.75, 0.022, 0.026), "hand_r", (0.2, 0.13, 0.1))
    side = unit(np.cross(d, V(1, 0, 0)))
    top = w + d * 0.62
    for sign, grow in ((1, 1.0), (-1, 0.65)):
        edge = curve([top + d * 0.3 * grow + side * sign * 0.2 * grow, top + side * sign * 0.62 * grow, top - d * 0.32 * grow + side * sign * 0.2 * grow], 0.012, 0.012, 12)
        hot = m.group("blade", k=0.0, res=0.0115, keep=0.5, glow=(1.0, 0.2, 0.08, 3.0))
        for q in edge:
            hot.add(q, "hand_r", red)
        iron.add(ell(top + side * sign * 0.2 * grow, V(0.022, 0.2 * grow, 0.2 * grow), np.stack([np.cross(d, side), d, side])), "hand_r", (0.33, 0.3, 0.32))
        iron.add(ell(top + side * sign * 0.3 * grow, V(0.016, 0.26 * grow, 0.1 * grow), np.stack([np.cross(d, side), d, side])), "hand_r", (0.42, 0.38, 0.4))
    veins(m, red, 3.0, chest_cracks(m, 1.45, 0.14), 0.008)
    return m


ALL = [executioner, spider, gargoyle, necromancer, ronin, eye, archer, slime]
