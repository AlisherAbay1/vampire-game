"""Модели боссов: у каждого по три облика."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit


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


ALL = [boss3, boss2, boss1]
