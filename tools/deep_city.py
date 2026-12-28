"""Твари Алого города, которые выходят после первого босса."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, plate_trim, strap, wraps
from gear import skull as trophy
from sculpt import V, Model, basis, belt, box, cone, ell, plate, skirt, turned, unit

EMBER = (1.0, 0.45, 0.08)
BRASS = (0.62, 0.44, 0.18)


def bomber():
    """Подрывник: горбун в противогазе с пороховой бочкой на спине."""
    m = Model("bomber", skeleton(sh=0.24, hunch=0.5, arm=1.2, spread=1.5, crouch=0.5), 1.45)
    p = m.pos
    hide, coat = (0.42, 0.4, 0.3), (0.24, 0.17, 0.12)
    s = m.group("skin", k=0.028, bump=0.003, bump_freq=15)
    body(m, s, hide, bulk=1.15, limb=1.15, dark=coat, hands=1.3)
    head(m, s, hide, EMBER, 1.15, ears=1.2, mouth=0.01, eye_size=0.6)
    o = p["head"]
    mask = m.group("leather", k=0.012, res=0.0085, bump=0.002, bump_freq=24)
    mask.add(ell(o + V(0, 0.06, -0.06), V(0.09, 0.095, 0.075)), "head", coat)
    mask.add(cone(o + V(0, 0.01, -0.12), o + V(0, -0.05, -0.24), 0.046, 0.05), "head", (0.2, 0.2, 0.2))
    iron = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    glass = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*EMBER, 4.0))
    for x, _ in SIDES:
        at = o + V(x * 0.047, 0.09, -0.125)
        iron.add(ell(at, V(0.04, 0.04, 0.02)), "head", BRASS)
        glass.add(ell(at + V(0, 0, -0.014), V(0.028, 0.028, 0.012)), "head", EMBER)
        for f in curve([o + V(x * 0.04, -0.05, -0.22), o + V(x * 0.2, -0.2, -0.2), p["chest"] + V(x * 0.18, 0.0, 0.1)], 0.02, 0.02, 9):
            mask.add(f, "head", (0.16, 0.14, 0.13), 0.004)
    fwd = unit(p["neck"] - p["hips"])
    back = unit(V(0, -fwd[2], fwd[1]))
    keg = p["chest"] + back * 0.34 + V(0, 0.06, 0)
    rot = np.stack([V(1, 0, 0), fwd, np.cross(V(1, 0, 0), fwd)])
    wood = m.group("wood", "leather", k=0.006, res=0.0115, bump=0.003, bump_freq=16, keep=0.35)
    for i in range(12):
        a = i / 12 * 2 * np.pi
        out = rot[0] * np.cos(a) + rot[2] * np.sin(a)
        wood.add(box(keg + out * 0.19, V(0.05, 0.3, 0.03), 0.012, np.stack([np.cross(fwd, out), fwd, out])), "chest", (0.36, 0.2, 0.1) if i % 2 else (0.28, 0.15, 0.08), 0.01)
    for t in (-0.22, 0.0, 0.22):
        iron.add(turned(belt(V(0, 0, 0), 0.225, 0.225, 0.02), keg + fwd * t, rot), "chest", (0.3, 0.29, 0.3))
    iron.add(turned(belt(V(0, 0, 0), 0.17, 0.17, 0.015), keg + fwd * 0.29, rot), "chest", (0.3, 0.29, 0.3))
    wood.add(turned(belt(V(0, 0, 0), 0.15, 0.15, 0.02), keg + fwd * 0.28, rot), "chest", (0.3, 0.17, 0.09))
    trophy(m, keg + back * 0.2 + V(0, -0.02, 0), 1.5, "chest", np.pi)
    fuse = m.group("fire", k=0.006, res=0.0085, keep=0.5, glow=(*EMBER, 6.0))
    top = keg + fwd * 0.3
    line = [top, top + V(0.03, 0.12, 0.02), top + V(0.12, 0.16, 0.0), top + V(0.1, 0.27, -0.03)]
    for f in curve(line, 0.013, 0.012, 9):
        mask.add(f, "chest", (0.5, 0.42, 0.3))
    for i in range(9):
        a = i * 0.7
        fuse.add(cone(line[-1], line[-1] + V(np.cos(a), 0.5 + 0.5 * np.sin(i * 1.9), np.sin(a)) * 0.09, 0.016, 0.002), "chest", EMBER)
    for x, e in SIDES:
        strap(m, [p["neck"] + V(x * 0.12, 0.04, 0.06), p["chest"] + V(x * 0.14, 0.02, -0.2), p["hips"] + V(-x * 0.06, 0.12, -0.17)], "chest", 0.026, (0.2, 0.12, 0.07))
        wraps(m, p["fore" + e] * 0.6 + p["hand" + e] * 0.4, p["hand" + e], 0.058, 0.046, "fore" + e, (0.4, 0.34, 0.26), 5)
        for i in range(3):
            at = p["hips"] + V(x * (0.09 + 0.07 * i), 0.0, -0.19 + 0.05 * i)
            iron.add(ell(at, 0.048), "hips", (0.17, 0.16, 0.18))
            iron.add(cone(at + V(0, 0.04, 0), at + V(0, 0.065, 0), 0.016, 0.014), "hips", BRASS)
            fuse.add(ell(at + V(0, 0.085, 0), 0.012), "hips", EMBER)
    grip = p["hand_r"] + V(0, -0.1, -0.04)
    iron.add(ell(grip, 0.09), "hand_r", (0.17, 0.16, 0.18))
    iron.add(cone(grip + V(0, 0.07, 0), grip + V(0, 0.115, 0), 0.026, 0.022), "hand_r", BRASS)
    fuse.add(cone(grip + V(0, 0.115, 0), grip + V(0.01, 0.2, -0.02), 0.018, 0.002), "hand_r", EMBER)
    belt_g = m.group("cloth", k=0.02, bump=0.004)
    belt_g.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, 0.45, 0), 0.17, 0.25, 7, 0.03, 1.15, 0.12), "skirt", coat)
    return m


def tower_guard():
    """Осадный щитоносец: башенный щит выше человека и цеп в правой руке."""
    j = skeleton(sh=0.29, spread=1.5, arm=1.05, crouch=0.15)
    j["shield"] = ("fore_l", j["fore_l"][1] * 0.4 + j["hand_l"][1] * 0.6 + V(0.08, 0, -0.18))
    m = Model("tower_guard", j, 1.75)
    p = m.pos
    iron, trim, cloth = (0.3, 0.29, 0.33), (0.6, 0.46, 0.22), (0.38, 0.05, 0.07)
    s = m.group("skin", k=0.02)
    body(m, s, (0.12, 0.11, 0.12), torso=False, feet=False)
    g = m.group("metal", k=0.01, res=0.011, bump=0.002, bump_freq=14, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.03, 0), V(0.26, 0.24, 0.19)), "chest", iron)
    g.add(cone(p["spine"], p["hips"], 0.19, 0.18), "spine", iron)
    for i in range(3):
        g.add(belt(p["spine"] + V(0, 0.05 - i * 0.07, 0), 0.205, 0.18, 0.04), "spine", np.array(iron) * (0.85 + 0.25 * (i % 2)), 0.003)
    o = p["head"]
    g.add(cone(o + V(0, -0.03, 0), o + V(0, 0.2, 0), 0.115, 0.105), "head", iron, 0.02)
    g.add(ell(o + V(0, 0.2, 0), V(0.107, 0.04, 0.107)), "head", iron, 0.01)
    g.add(cone(o + V(0, 0.23, -0.02), o + V(0, -0.05, -0.12), 0.016, 0.02), "head", trim, 0.004)
    g.add(cone(o + V(-0.1, 0.105, -0.07), o + V(0.1, 0.105, -0.07), 0.021, 0.021), "head", trim, 0.006)
    g.cut(box(o + V(0, 0.105, -0.12), V(0.075, 0.009, 0.05), 0.003), 0.002)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(1.0, 0.3, 0.12, 7.0))
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.04, 0.105, -0.092), V(0.024, 0.008, 0.012)), "head", (1, 0.3, 0.12))
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(a, f, 0.085, 0.07), "arm" + e, iron)
        g.add(ell(f, V(0.085, 0.075, 0.09)), "fore" + e, trim)
        g.add(cone(f * 0.8 + w * 0.2, w, 0.07, 0.08), "fore" + e, iron)
        g.add(ell(w + V(0, -0.05, -0.02), V(0.056, 0.07, 0.062)), "hand" + e, iron)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(p["thigh" + e], k, 0.12, 0.085), "thigh" + e, iron)
        g.add(ell(k + V(0, 0, -0.03), V(0.082, 0.095, 0.075)), "shin" + e, trim)
        g.add(cone(k, an, 0.085, 0.07), "shin" + e, iron)
        g.add(cone(an + V(0, -0.04, 0.04), an + V(x * 0.02, -0.055, -0.2), 0.072, 0.045), "foot" + e, iron)
        plate_trim(m, a * 0.4 + f * 0.6, 0.086, 0.086, 0, "arm" + e, trim, 8)
    pauldron(m, iron, 1.7, 0)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.07, 0), V(0, 0.4, 0), 0.19, 0.28, 8, 0.03, 1.2, 0.14), "skirt", cloth)
    c = p["shield"] + V(0.02, 0.0, -0.1)
    face = m.group("shield", "metal", k=0.008, res=0.0125, bump=0.003, bump_freq=10, keep=0.35)
    for i in range(9):
        t = (i - 4) / 4
        bend = 0.09 * t * t
        rot = basis(V(0, 1, 0), (t * -0.45, 0, 1))
        face.add(box(c + V(t * 0.36, -0.08, bend), V(0.05, 0.74, 0.024), 0.012, rot), "shield", np.array(iron) * (1.05 if i % 2 else 0.8), 0.012)
    for y in (-0.72, -0.08, 0.56):
        for i in range(8):
            t0, t1 = (i - 4) / 4, (i - 3) / 4
            face.add(cone(c + V(t0 * 0.38, y, 0.09 * t0 * t0 - 0.03), c + V(t1 * 0.38, y, 0.09 * t1 * t1 - 0.03), 0.026, 0.026), "shield", trim)
    for x in (-1, 1):
        face.add(cone(c + V(x * 0.4, -0.78, 0.07), c + V(x * 0.4, 0.62, 0.07), 0.028, 0.028), "shield", trim)
    face.add(ell(c + V(0, -0.08, -0.03), V(0.13, 0.13, 0.07)), "shield", trim)
    for i in range(5):
        a = i / 5 * 2 * np.pi + np.pi / 2
        root = c + V(np.cos(a) * 0.11, np.sin(a) * 0.11 - 0.08, -0.05)
        face.add(cone(root, root + V(np.cos(a) * 0.09, np.sin(a) * 0.09, -0.1), 0.026, 0.002), "shield", (0.7, 0.66, 0.6))
    rune = m.group("rune", k=0.003, res=0.0095, keep=0.5, glow=(1.0, 0.18, 0.08, 3.5))
    for y in (0.28, -0.44):
        rune.add(cone(c + V(0, y + 0.14, -0.035), c + V(0, y - 0.14, -0.035), 0.013, 0.013), "shield", (1, 0.2, 0.1))
        rune.add(cone(c + V(-0.09, y + 0.05, -0.032), c + V(0.09, y + 0.05, -0.032), 0.013, 0.013), "shield", (1, 0.2, 0.1))
    grip = p["hand_r"] + V(0, -0.08, -0.03)
    d = unit(V(0.05, 0.45, -1))
    g.add(cone(grip - d * 0.25, grip + d * 0.45, 0.022, 0.024), "hand_r", (0.24, 0.14, 0.09))
    tip = grip + d * 0.5
    g.add(ell(tip, 0.1), "hand_r", iron)
    for i in range(14):
        y = 1 - 2 * (i + 0.5) / 14
        a = i * 2.4
        out = V(np.cos(a) * np.sqrt(1 - y * y), y, np.sin(a) * np.sqrt(1 - y * y))
        g.add(cone(tip + out * 0.08, tip + out * 0.18, 0.024, 0.002), "hand_r", (0.65, 0.62, 0.6))
    return m


def banner_lord():
    """Знаменосец: мёртвый капитан с горящим знаменем за спиной."""
    m = Model("banner_lord", cape_bones(skeleton(sh=0.24, spread=1.3, arm=1.05)), 1.6)
    p = m.pos
    iron, trim, red = (0.2, 0.17, 0.2), (0.66, 0.48, 0.2), (0.5, 0.05, 0.06)
    glow = (1.0, 0.55, 0.12)
    s = m.group("skin", k=0.02)
    body(m, s, (0.42, 0.36, 0.33), bulk=1.05, limb=1.05, hands=1.1, torso=False, feet=False)
    skull(m, glow, 1.1)
    horns(m, [(0.06, 0.16, -0.02), (0.2, 0.2, 0.0), (0.24, 0.36, -0.06), (0.2, 0.5, -0.02)], 0.032, (0.3, 0.24, 0.2), 1.1)
    g = m.group("metal", k=0.008, res=0.0105, bump=0.002, bump_freq=14, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.225, 0.21, 0.16)), "chest", iron)
    g.add(cone(p["spine"], p["hips"], 0.15, 0.15), "spine", iron)
    g.add(cone(p["chest"] + V(0, 0.18, -0.12), p["spine"] + V(0, 0, -0.15), 0.022, 0.014), "chest", trim, 0.01)
    o = p["head"]
    g.add(belt(o + V(0, 0.165, 0), 0.108, 0.115, 0.026), "head", trim)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(f * 0.85 + w * 0.15, w, 0.058, 0.066), "fore" + e, iron)
        g.add(cone(a, f, 0.07, 0.058), "arm" + e, iron)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(k, an, 0.07, 0.058), "shin" + e, iron)
        g.add(ell(k + V(0, 0, -0.03), V(0.065, 0.08, 0.06)), "shin" + e, trim)
        g.add(cone(an + V(0, -0.04, 0.03), an + V(x * 0.02, -0.055, -0.19), 0.058, 0.034), "foot" + e, iron)
        for i in range(5):
            at = p["chest"] + V(x * (0.03 + 0.035 * i), 0.1 - 0.012 * i * i, -0.165 + 0.012 * i)
            g.add(ell(at, 0.013), "chest", trim)
    pauldron(m, iron, 1.35, 2)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.1, 0), V(0, 0.22, 0), 0.165, 0.29, 9, 0.03, 1.2, 0.16), "skirt", red)
    cape(m, (0.2, 0.03, 0.05), 0.46, 1.25, rag=0.28)
    pole0, pole1 = p["hips"] + V(0.05, -0.1, 0.2), p["neck"] + V(0.05, 1.35, 0.3)
    g.add(cone(pole0, pole1, 0.024, 0.02), "chest", (0.25, 0.16, 0.1))
    g.add(cone(pole1 + V(-0.42, -0.06, 0), pole1 + V(0.42, -0.06, 0), 0.018, 0.018), "chest", (0.25, 0.16, 0.1))
    trophy(m, pole1 + V(0, 0.03, 0), 1.35, "chest")
    for x in (-1, 1):
        g.add(cone(pole1 + V(x * 0.42, -0.06, 0), pole1 + V(x * 0.5, 0.0, 0), 0.026, 0.003), "chest", trim)
    nu, nv = 15, 18
    pts, rng = [], np.random.RandomState(4)
    rag = rng.rand(nu) * 0.24
    for q in range(nv):
        for i in range(nu):
            u, t = i / (nu - 1) * 2 - 1, q / (nv - 1)
            tail = 0.16 * abs(u)
            pts.append(pole1 + V(u * 0.4, -0.07 - t * (0.92 + tail - rag[i] * 0.6), -0.03 + 0.05 * np.sin(t * 7 + u * 2)))
    tris = [q for j in range(nv - 1) for i in range(nu - 1)
            for q in ((j * nu + i, j * nu + i + 1, (j + 1) * nu + i), (j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i))]
    m.surface(pts, tris, {"chest": np.ones(len(pts))}, red)
    sign = m.group("sign", k=0.004, res=0.0095, keep=0.5, glow=(*glow, 4.0))
    c = pole1 + V(0, -0.5, -0.09)
    for y in (-1, 1):
        lid = [c + V(t * 0.24, y * 0.13 * np.cos(t * np.pi / 2), 0) for t in np.linspace(-1, 1, 11)]
        for a, b in zip(lid, lid[1:]):
            sign.add(cone(a, b, 0.014, 0.014), "chest", glow)
    sign.add(ell(c, V(0.022, 0.1, 0.012)), "chest", glow)
    for i in range(5):
        a = np.pi / 2 + (i - 2) * 0.42
        root = c + V(np.cos(a) * 0.2, np.sin(a) * 0.17, 0)
        sign.add(cone(root, root + V(np.cos(a), np.sin(a), 0) * 0.13, 0.018, 0.002), "chest", glow)
    grip = p["hand_r"] + V(0, -0.08, -0.03)
    sword(m, "hand_r", grip, V(0.05, 0.7, -0.9), 0.95, 0.07, (*glow, 1.8), trim)
    return m


def alley_stalker():
    """Ночной потрошитель: поджарый убийца в бинтах с ножами вместо пальцев."""
    m = Model("alley_stalker", cape_bones(skeleton(sh=0.2, hunch=0.45, arm=1.35, spread=1.2, crouch=0.45), 1.0), 1.5)
    p = m.pos
    skin, cloth, eye = (0.3, 0.28, 0.33), (0.1, 0.09, 0.13), (0.65, 0.3, 1.0)
    s = m.group("skin", k=0.02, bump=0.002, bump_freq=18)
    body(m, s, skin, bulk=0.92, limb=0.88, dark=cloth, hands=1.3)
    head(m, s, (0.45, 0.42, 0.45), eye, 1.0, jaw=1.1, mouth=0.02, teeth=True, eye_size=1.1)
    hood(m, cloth, 1.0)
    o = p["head"]
    veil = m.group("wrap", "cloth", k=0.008, res=0.0085)
    for i in range(4):
        veil.add(turned(belt(V(0, 0, 0), 0.088, 0.1, 0.012), o + V(0, 0.045 - 0.026 * i, -0.012), basis(V(0.1 * (-1) ** i, 1, 0.1))), "head", np.array((0.36, 0.32, 0.36)) * (0.8 + 0.3 * (i % 2)))
    eyes = m.groups["eyes"]
    for x, _ in SIDES:
        for i in range(2):
            eyes.add(ell(o + V(x * (0.022 + 0.03 * i), 0.118 + 0.012 * i, -0.094 + 0.012 * i), V(0.011, 0.007, 0.01)), "head", eye)
    cape(m, (0.07, 0.06, 0.1), 0.36, 1.05, rag=0.4)
    steel = m.group("metal", k=0.002, res=0.0085, keep=0.45)
    edge = m.group("edge", k=0, res=0.0085, keep=0.5, glow=(*eye, 3.0))
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        wraps(m, f, w, 0.046, 0.04, "fore" + e, (0.36, 0.32, 0.36), 7)
        wraps(m, p["shin" + e], p["foot" + e], 0.052, 0.042, "shin" + e, (0.28, 0.25, 0.29), 7)
        d = unit(w - f)
        side = unit(np.cross(d, V(x, 0, 0)))
        steel.add(cone(w - d * 0.1, w + d * 0.05, 0.05, 0.054), "hand" + e, (0.3, 0.29, 0.34))
        for i in range(4):
            root = w + d * 0.06 + side * (i - 1.5) * 0.034
            path = [root, root + d * 0.24 + side * (i - 1.5) * 0.02, root + d * 0.5 + side * (i - 1.5) * 0.045 + V(0, 0.02, -0.12)]
            for f0 in curve(path, 0.015, 0.002, 7):
                steel.add(f0, "hand" + e, (0.62, 0.62, 0.7))
            edge.add(cone(root + d * 0.12, path[-1] - d * 0.05, 0.005, 0.002), "hand" + e, eye)
        for i in range(3):
            at = p["thigh" + e] * (0.75 - 0.16 * i) + p["shin" + e] * (0.25 + 0.16 * i) + V(x * 0.085, 0, -0.02)
            steel.add(cone(at + V(0, 0.08, 0), at - V(0, 0.08, 0), 0.014, 0.003), "thigh" + e, (0.55, 0.55, 0.62))
    strap(m, [p["neck"] + V(-0.13, 0.0, -0.02), p["chest"] + V(0.0, 0, -0.17), p["hips"] + V(0.14, 0.08, -0.08)], "chest", 0.022)
    r = m.group("cloth")
    r.add(skirt(p["hips"] + V(0, 0.06, 0), V(0, 0.5, 0), 0.14, 0.2, 7, 0.03, 1.1, 0.24), "skirt", cloth)
    return m


def witch():
    """Ведьма шабаша: крючконосая старуха на метле с фонарём."""
    m = Model("witch", cape_bones(skeleton(sh=0.19, hunch=0.35, arm=1.2)), 1.35)
    p = m.pos
    skin, cloth, green = (0.42, 0.5, 0.32), (0.13, 0.08, 0.17), (0.5, 1.0, 0.25)
    s = m.group("skin", k=0.02, bump=0.003, bump_freq=18)
    body(m, s, skin, bulk=0.9, limb=0.85, hands=1.4, torso=False, feet=False)
    head(m, s, skin, green, 1.1, jaw=0.9, ears=0.8, mouth=0.018, teeth=True, eye_size=1.3)
    claws(m, 0.08, 0.008, (0.16, 0.2, 0.1))
    o = p["head"]
    nose = m.groups["face"]
    for f in curve([o + V(0, 0.085, -0.1), o + V(0, 0.085, -0.22), o + V(0, 0.0, -0.21)], 0.024, 0.007, 8):
        nose.add(f, "head", np.array(skin) * 0.9, 0.012)
    nose.add(ell(o + V(0.012, 0.06, -0.19), 0.011), "head", (0.3, 0.25, 0.16), 0.004)
    nose.add(cone(o + V(0, -0.02, -0.1), o + V(0, -0.05, -0.15), 0.024, 0.01), "head", skin, 0.012)
    robe(m, cloth, (0.35, 0.5, 0.2), bottom=0.12, wide=0.31, folds=10, rag=0.2, drift=0.12)
    cape(m, (0.09, 0.05, 0.12), 0.4, 1.15, rag=0.35)
    hair(m, 36, 0.5, (0.55, 0.55, 0.5), size=1.08, back=0.7)
    hat = m.group("hat", "leather", k=0.014, res=0.0095, bump=0.003, bump_freq=16)
    top = o + V(0, 0.2, 0)
    hat.add(turned(belt(V(0, 0, 0), 0.26, 0.26, 0.012), top, basis(V(0.08, 1, 0.1))), "head", cloth)
    for i, f in enumerate(curve([top, top + V(0, 0.22, 0.02), top + V(0.02, 0.4, 0.06), top + V(0.16, 0.42, 0.2)], 0.125, 0.012, 11)):
        hat.add(f, "head", np.array(cloth) * (1.0 + 0.25 * (i % 2)))
    hat.add(turned(belt(V(0, 0, 0), 0.127, 0.127, 0.022), top + V(0, 0.035, 0), basis(V(0.05, 1, 0.05))), "head", (0.35, 0.5, 0.2))
    wood = m.group("wood", "leather", k=0.006, res=0.0095, bump=0.003, bump_freq=20)
    a, b = V(0.0, 0.42, -0.75), V(0.0, 0.36, 0.55)
    wood.add(cone(a, (a + b) / 2 + V(0, 0.05, 0), 0.026, 0.03), "hips", (0.3, 0.19, 0.1))
    wood.add(cone((a + b) / 2 + V(0, 0.05, 0), b, 0.03, 0.03), "hips", (0.3, 0.19, 0.1))
    rng = np.random.RandomState(6)
    for i in range(46):
        ang = rng.uniform(0, 2 * np.pi)
        out = V(np.cos(ang), np.sin(ang), 0) * rng.uniform(0.03, 0.17)
        root = b + V(out[0] * 0.25, out[1] * 0.25, -0.05)
        wood.add(cone(root, b + out + V(0, 0, rng.uniform(0.35, 0.6)), 0.012, 0.003), "hips", np.array((0.5, 0.36, 0.18)) * rng.uniform(0.6, 1.3))
    chain(m, [b + V(np.cos(t) * 0.07, np.sin(t) * 0.07, 0.03) for t in np.linspace(0, 2 * np.pi, 9)], "hips", 0.018)
    chain(m, [a + V(0, -0.02, 0.05), a + V(0, -0.18, 0.05)], "hips", 0.016)
    lamp = a + V(0, -0.27, 0.05)
    fire = m.group("fire", k=0.01, res=0.0085, keep=0.5, glow=(*green, 5.0))
    fire.add(ell(lamp, V(0.045, 0.065, 0.045)), "hips", green)
    brass = m.group("metal", k=0.004, res=0.0085, keep=0.45)
    for y in (-0.085, 0.085):
        brass.add(belt(lamp + V(0, y, 0), 0.062, 0.062, 0.012), "hips", BRASS)
    for i in range(6):
        t = i / 6 * 2 * np.pi
        c = V(np.cos(t) * 0.062, 0, np.sin(t) * 0.062)
        brass.add(cone(lamp + c + V(0, -0.085, 0), lamp + c + V(0, 0.085, 0), 0.007, 0.007), "hips", BRASS)
    for x, _ in SIDES:
        for i in range(2):
            at = p["hips"] + V(x * (0.07 + 0.06 * i), 0.05, -0.16)
            fire.add(ell(at, V(0.024, 0.032, 0.024)), "hips", green)
            brass.add(cone(at + V(0, 0.03, 0), at + V(0, 0.055, 0), 0.012, 0.01), "hips", (0.4, 0.28, 0.16))
    return m


def automaton():
    """Паровой каратель: латунный котёл на ногах с шестиствольной рукой."""
    m = Model("automaton", skeleton(sh=0.4, arm=1.3, spread=2.0, crouch=0.35), 1.9)
    p = m.pos
    brass, iron, dark = (0.58, 0.4, 0.17), (0.3, 0.28, 0.28), (0.15, 0.13, 0.13)
    g = m.group("metal", k=0.008, res=0.0125, bump=0.003, bump_freq=12, keep=0.35)
    hot = m.group("core", k=0.01, res=0.0105, keep=0.4, glow=(*EMBER, 5.0))
    c = p["chest"] + V(0, 0.0, 0)
    g.add(ell(c + V(0, 0.04, 0), V(0.34, 0.31, 0.29)), "chest", brass)
    g.add(cone(p["spine"] + V(0, 0.03, 0), p["hips"], 0.23, 0.2), "spine", iron)
    g.add(ell(p["hips"], V(0.25, 0.13, 0.19)), "hips", brass)
    for y, r in ((0.2, 0.27), (0.04, 0.335), (-0.12, 0.3)):
        plate_trim(m, c, r, r * 0.86, y, "chest", iron, 18)
    g.cut(ell(c + V(0, 0.0, -0.29), V(0.13, 0.12, 0.09)), 0.01)
    hot.add(ell(c + V(0, 0.0, -0.21), V(0.12, 0.11, 0.05)), "chest", EMBER)
    for i in range(5):
        g.add(cone(c + V(-0.1 + 0.05 * i, -0.12, -0.285), c + V(-0.1 + 0.05 * i, 0.12, -0.285), 0.012, 0.012), "chest", dark)
    o = p["head"]
    g.add(ell(o + V(0, 0.07, 0), V(0.13, 0.12, 0.13)), "head", brass)
    g.add(belt(o + V(0, 0.05, 0), 0.138, 0.138, 0.028), "head", iron)
    g.add(box(o + V(0, -0.03, -0.08), V(0.08, 0.035, 0.06), 0.015), "head", iron)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*EMBER, 7.0))
    eyes.add(cone(o + V(-0.06, 0.065, -0.135), o + V(0.06, 0.065, -0.135), 0.018, 0.018), "head", EMBER)
    for x, e in SIDES:
        stack = c + V(x * 0.17, 0.26, 0.17)
        g.add(cone(stack, stack + V(x * 0.05, 0.5, 0.05), 0.062, 0.052), "chest", iron)
        g.add(cone(stack + V(x * 0.05, 0.5, 0.05), stack + V(x * 0.055, 0.58, 0.055), 0.052, 0.078), "chest", brass)
        hot.add(ell(stack + V(x * 0.055, 0.58, 0.055), V(0.05, 0.014, 0.05)), "chest", EMBER)
        a, f, w, t, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        g.add(ell(a, V(0.15, 0.14, 0.15)), "arm" + e, brass)
        g.add(cone(a, f, 0.07, 0.07), "arm" + e, iron)
        for z in (-0.07, 0.07):
            g.add(cone(a + V(0, -0.08, z), f + V(0, 0.02, z), 0.022, 0.016), "arm" + e, brass)
        g.add(ell(f, 0.098), "fore" + e, brass)
        g.add(cone(t, k, 0.1, 0.085), "thigh" + e, iron)
        g.add(cone(t + V(0, 0, 0.09), k + V(0, 0.03, 0.09), 0.03, 0.022), "thigh" + e, brass)
        g.add(ell(k, 0.112), "shin" + e, brass)
        g.add(cone(k, an, 0.095, 0.13), "shin" + e, iron)
        for y in (0.3, 0.6):
            plate_trim(m, k * (1 - y) + an * y, 0.115, 0.115, 0, "shin" + e, brass, 9)
        g.add(box(an + V(0, -0.05, -0.05), V(0.14, 0.05, 0.21), 0.03), "foot" + e, brass)
    fl, wl = p["fore_l"], p["hand_l"]
    g.add(cone(fl, wl, 0.1, 0.13), "fore_l", iron)
    plate_trim(m, wl, 0.135, 0.135, 0, "hand_l", brass, 10)
    for i in range(3):
        a = i / 3 * 2 * np.pi + 0.5
        root = wl + V(np.cos(a) * 0.09, -0.03, np.sin(a) * 0.09)
        for f0 in curve([root, root + V(np.cos(a) * 0.12, -0.12, np.sin(a) * 0.12), root + V(np.cos(a) * 0.02, -0.27, np.sin(a) * 0.02)], 0.04, 0.012, 6):
            g.add(f0, "hand_l", (0.4, 0.38, 0.38))
    fr, wr = p["fore_r"], p["hand_r"]
    d = unit(wr - fr + V(0, 0.1, -0.35))
    q = basis(d)
    g.add(cone(fr, fr + d * 0.26, 0.12, 0.13), "fore_r", iron)
    for i in range(6):
        a = i / 6 * 2 * np.pi
        out = (q[0] * np.cos(a) + q[2] * np.sin(a)) * 0.075
        g.add(cone(fr + d * 0.2 + out, fr + d * 0.82 + out, 0.03, 0.03), "hand_r", dark)
        hot.add(ell(fr + d * 0.825 + out, 0.021), "hand_r", EMBER)
    for t in (0.36, 0.58, 0.78):
        g.add(turned(belt(V(0, 0, 0), 0.112, 0.112, 0.018), fr + d * t, q), "hand_r", brass)
    belt_line = curve([fr + d * 0.2 + V(0.08, 0, 0), fr + V(0.3, -0.3, 0.2), c + V(0.3, -0.05, 0.2)], 0.03, 0.03, 14)
    for i, f0 in enumerate(belt_line):
        g.add(f0, "fore_r" if i < 6 else "chest", brass if i % 2 else dark, 0.002)
    return m


def blood_matriarch():
    """Кровавая графиня: платье из застывшей крови и щупальца за спиной."""
    j = skeleton(sh=0.18, arm=1.12)
    n = j["chest"][1]
    for i, (x, y) in enumerate(((-1, 0.55), (1, 0.55), (-1, 0.0), (1, 0.0), (-1, -0.45), (1, -0.45))):
        root = n + V(x * 0.06, 0.08 + y * 0.12, 0.12)
        j[f"tent{i}"] = ("chest", root)
        j[f"tent{i}b"] = (f"tent{i}", root + V(x * 0.45, 0.2 + y * 0.6, 0.3))
    m = Model("blood_matriarch", j, 1.6)
    p = m.pos
    skin, gown, blood = (0.72, 0.68, 0.7), (0.32, 0.02, 0.05), (1.0, 0.06, 0.12)
    s = m.group("skin", k=0.02, bump=0.0015, bump_freq=16)
    body(m, s, skin, bulk=0.92, limb=0.82, hands=1.15, torso=False, feet=False)
    head(m, s, skin, blood, 1.0, jaw=0.85, ears=0.7, mouth=0.012, teeth=True, eye_size=1.2)
    claws(m, 0.12, 0.008, (0.25, 0.02, 0.05))
    d = m.group("jelly", k=0.03, res=0.0115, bump=0.004, bump_freq=9)
    d.add(ell(p["chest"] + V(0, 0.03, 0), V(0.16, 0.18, 0.12)), "chest", gown)
    d.add(cone(p["chest"], p["hips"], 0.12, 0.13), "spine", gown)
    d.add(skirt(p["hips"] + V(0, 0.1, 0), V(0, 0.02, 0.05), 0.135, 0.42, 13, 0.05, 1.1, 0.1), "skirt", gown)
    for i in range(20):
        a = i / 20 * 2 * np.pi
        at = V(np.cos(a) * 0.4, 0.07, 0.05 + np.sin(a) * 0.37)
        d.add(cone(at, at + V(np.cos(a) * 0.1, -0.08 + 0.02 * (i % 3), np.sin(a) * 0.1), 0.035, 0.006), "skirt", np.array(gown) * 1.4)
    hair(m, 46, 0.8, (0.1, 0.05, 0.07), size=1.02, back=0.75)
    o = p["head"]
    glow = m.group("gem", k=0.004, res=0.008, keep=0.5, glow=(*blood, 4.5))
    gold = m.group("metal", k=0.004, res=0.0085, keep=0.4)
    crown = o + V(0, 0.17, -0.01)
    for i in range(11):
        a = -np.pi / 2 + (i - 5) * 0.32
        up = 0.24 - 0.028 * abs(i - 5)
        root = crown + V(np.cos(a) * 0.085, 0, np.sin(a) * 0.095)
        tip = root + V(np.cos(a) * 0.07, up, np.sin(a) * 0.05)
        gold.add(cone(root, tip, 0.012, 0.002), "head", (0.35, 0.05, 0.08))
        if i % 2:
            glow.add(ell(root + (tip - root) * 0.45, 0.013), "head", blood)
    collar = m.group("cloth", k=0.012, res=0.009)
    for x, e in SIDES:
        for i in range(7):
            a = 0.25 + i * 0.26
            root = p["neck"] + V(x * np.sin(a) * 0.12, -0.02, np.cos(a) * 0.11)
            collar.add(cone(root, root + V(x * np.sin(a) * 0.17, 0.33 - i * 0.035, np.cos(a) * 0.1), 0.036, 0.004), "chest", (0.22, 0.02, 0.05))
        f, w = p["fore" + e], p["hand" + e]
        gold.add(belt(f * 0.2 + w * 0.8, 0.036, 0.036, 0.02), "fore" + e, (0.6, 0.42, 0.18))
        d.add(cone(p["arm" + e], f, 0.056, 0.045), "arm" + e, gown)
        d.add(cone(f, w * 0.6 + f * 0.4, 0.045, 0.062), "fore" + e, gown)
    glow.add(ell(p["neck"] + V(0, -0.075, -0.115), V(0.024, 0.034, 0.014)), "chest", blood)
    for x, _ in SIDES:
        gold.add(cone(p["neck"] + V(0, -0.045, -0.115), p["neck"] + V(x * 0.09, 0.0, -0.06), 0.007, 0.006), "chest", (0.6, 0.42, 0.18))
    ten = m.group("blood", "jelly", k=0.02, res=0.0125, bump=0.005, bump_freq=10, keep=0.3)
    for i in range(6):
        a, b = p[f"tent{i}"], p[f"tent{i}b"]
        x = np.sign(b[0])
        end = b + V(x * 0.42, -0.05 - 0.1 * (i // 2), -0.45)
        path = curve([a, a + V(x * 0.3, 0.25, 0.25), b + V(x * 0.1, 0.12, 0.1), end], 0.05, 0.02, 14)
        for k, f0 in enumerate(path):
            ten.add(f0, f"tent{i}" if k < 7 else f"tent{i}b", np.array(gown) * (1.2 + 0.04 * k))
        tip = end + V(x * 0.03, -0.06, -0.24)
        glow.add(cone(end, tip, 0.03, 0.001), f"tent{i}b", blood)
    return m


ALL = [bomber, tower_guard, banner_lord, alley_stalker, witch, automaton, blood_matriarch]
