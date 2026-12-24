"""Модели обычных врагов."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, mane, plate_trim, skull, strap, wraps
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit


def thug():
    """Культист с дубиной из костей."""
    m = Model("thug", cape_bones(skeleton(hunch=0.12), 0.9), 1.0)
    coat = (0.2, 0.17, 0.2)
    s = m.group("skin", k=0.025, bump=0.002, bump_freq=16)
    body(m, s, (0.52, 0.45, 0.42), dark=(0.42, 0.36, 0.34), torso=False, feet=False)
    head(m, s, (0.55, 0.47, 0.44), (1.0, 0.12, 0.1), mouth=0.012, teeth=True)
    robe(m, coat, (0.25, 0.13, 0.07), bottom=0.42, wide=0.25)
    hood(m, (0.26, 0.05, 0.07))
    cape(m, (0.24, 0.04, 0.06), 0.3, 0.9)
    b = m.group("leather", k=0.01, res=0.011)
    for x, e in SIDES:
        k, a = m.pos["shin" + e], m.pos["foot" + e]
        b.add(cone(k * 0.6 + a * 0.4, a, 0.064, 0.05), "shin" + e, (0.16, 0.1, 0.07))
        b.add(cone(a + V(0, -0.045, 0.03), a + V(x * 0.02, -0.055, -0.16), 0.055, 0.044), "foot" + e, (0.16, 0.1, 0.07))
        wraps(m, m.pos["fore" + e] * 0.4 + m.pos["hand" + e] * 0.6, m.pos["hand" + e], 0.086, 0.06, "fore" + e, (0.38, 0.32, 0.26), 4)
    c, h = m.pos["chest"], m.pos["hips"]
    for i in range(7):
        a = np.pi * (1.08 + 0.84 * i / 6)
        skull(m, m.pos["neck"] + V(np.cos(a) * 0.15, -0.11 + 0.05 * np.sin(a), np.sin(a) * 0.16), 0.36, "chest", -(a - 1.5 * np.pi))
    skull(m, h + V(0.12, 0.0, -0.15), 0.75, "hips", 0.3)
    strap(m, [c + V(-0.16, 0.17, -0.08), c + V(0.0, 0.0, -0.21), h + V(0.16, 0.1, -0.1)], "chest")
    chain(m, [h + V(-0.16, 0.08, -0.08), h + V(-0.1, -0.06, -0.19), h + V(0.05, 0.05, -0.19)], "hips", 0.016)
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
    gold = (0.62, 0.42, 0.14)
    plate_trim(m, p["hips"], 0.17, 0.155, 0.13, "hips", gold)
    skull(m, p["hips"] + V(0, 0.1, -0.17), 0.7, "hips")
    chain(m, [p["neck"] + V(-0.12, -0.03, -0.1), p["chest"] + V(0, 0.0, -0.17), p["neck"] + V(0.12, -0.03, -0.1)], "chest", 0.014, gold)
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
    for x, e in SIDES:
        wraps(m, p["fore" + e] * 0.55 + p["hand" + e] * 0.45, p["hand" + e], 0.034, 0.03, "fore" + e, (0.33, 0.3, 0.27), 5)
        wraps(m, p["shin" + e] * 0.5 + p["foot" + e] * 0.5, p["foot" + e], 0.045, 0.034, "shin" + e, (0.33, 0.3, 0.27), 5)
    hair(m, 16, 0.32, (0.12, 0.15, 0.2), size=1.1)
    chain(m, [p["neck"] + V(-0.05, 0.02, -0.055), p["neck"] + V(0.05, 0.02, -0.055), p["neck"] + V(0.06, 0.03, 0.05), p["neck"] + V(-0.05, 0.02, -0.055)], "neck", 0.017)
    chain(m, [p["neck"] + V(0.0, 0.0, -0.075), p["neck"] + V(0.02, -0.22, -0.14)], "chest", 0.017)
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
    h, n = m.pos["hips"], m.pos["neck"]
    for i in range(5):
        a = -0.9 + 0.45 * i
        skull(m, h + V(np.sin(a) * 0.23, 0.04, -np.cos(a) * 0.2), 1.05, "hips", -a)
    belt_ring = [h + V(np.cos(a) * 0.22, 0.09, np.sin(a) * 0.19) for a in np.linspace(0, 2 * np.pi, 17)]
    chain(m, belt_ring, "hips", 0.028)
    mane(m, 46, 0.2, (0.2, 0.14, 0.09), wide=0.17)
    for x, e in SIDES:
        wraps(m, m.pos["shin" + e] * 0.6 + m.pos["foot" + e] * 0.4, m.pos["foot" + e], 0.085, 0.062, "shin" + e, (0.24, 0.16, 0.1), 5, "leather")
    ring = m.group("chain")
    nose = m.pos["head"] + V(0, 0.028, -0.165)
    for i in range(12):
        a, b = i / 12 * 2 * np.pi, (i + 1) / 12 * 2 * np.pi
        ring.add(cone(nose + V(np.cos(a), np.sin(a), 0) * 0.026, nose + V(np.cos(b), np.sin(b), 0) * 0.026, 0.006, 0.006), "head", (0.7, 0.55, 0.25))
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
    plate_trim(m, p["chest"], 0.215, 0.165, -0.08, "chest", edge)
    plate_trim(m, p["hips"], 0.2, 0.16, 0.05, "hips", edge, 16)
    skull(m, p["hips"] + V(0, 0.03, -0.17), 0.95, "hips")
    chain(m, [p["hips"] + V(-0.19, 0.03, -0.06), p["hips"] + V(-0.14, -0.16, -0.17), p["hips"] + V(0.02, 0.0, -0.18)], "hips", 0.02)
    mane(m, 40, 0.17, (0.16, 0.12, 0.12), wide=0.18)
    for x, e in SIDES:
        plate_trim(m, p["fore" + e] * 0.25 + p["hand" + e] * 0.75, 0.084, 0.084, 0.0, "fore" + e, edge, 8)
        plate_trim(m, p["shin" + e] * 0.4 + p["foot" + e] * 0.6, 0.072, 0.074, 0.0, "shin" + e, edge, 8)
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
    chain(m, [p["neck"] + V(-0.14, -0.02, -0.1), p["chest"] + V(0, -0.06, -0.17), p["neck"] + V(0.14, -0.02, -0.1)], "chest", 0.02, (0.55, 0.5, 0.3))
    skull(m, p["chest"] + V(0, -0.08, -0.17), 0.7, "chest")
    for x, e in SIDES:
        chain(m, [p["hand" + e], p["hand" + e] + V(x * 0.03, -0.42, 0.04)], "hand" + e, 0.02)
        wraps(m, p["fore" + e] * 0.35 + p["hand" + e] * 0.65, p["hand" + e] * 1.0, 0.088, 0.06, "fore" + e, (0.4, 0.36, 0.45), 4)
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


ALL = [beast, golem, knight, storm, brute, runner, pyro, thug]
