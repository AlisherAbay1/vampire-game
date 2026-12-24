"""Слуги вампира: двойник, которого он призывает, исполинские жаба, змея и обезьяна."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, mane, strap
from rigs import SEGMENTS, scales, serpent_tail
from sculpt import V, Model, basis, belt, cone, ell, unit
from snow_beasts import coat


def double():
    """Двойник вампира: бледный граф в чёрном плаще с алым подбоем."""
    m = Model("double", cape_bones(skeleton(sh=0.2, spread=1.1)), 1.08)
    p = m.pos
    black, crimson, skin = (0.07, 0.05, 0.09), (0.45, 0.02, 0.06), (0.74, 0.68, 0.7)
    s = m.group("skin", k=0.022, bump=0.002, bump_freq=16)
    body(m, s, skin, dark=(0.08, 0.07, 0.1), torso=False, feet=False, limb=0.9)
    head(m, s, skin, (1.0, 0.08, 0.1), 0.98, ears=0.6, mouth=0.012, teeth=True, eye_size=1.05)
    claws(m, 0.07, 0.007, (0.16, 0.05, 0.07))
    robe(m, black, crimson, bottom=0.42, wide=0.24, folds=8, rag=0.03)
    cape(m, black, 0.4, 1.25, rag=0.14)
    c = m.group("collar", "cloth", k=0.012, res=0.009)
    o = p["neck"]
    for x, _ in SIDES:
        for i in range(5):
            a = 0.35 + i * 0.32
            root = o + V(x * np.sin(a) * 0.13, 0.0, np.cos(a) * 0.12)
            c.add(cone(root, root + V(x * np.sin(a) * 0.09, 0.24 - i * 0.025, np.cos(a) * 0.05), 0.045, 0.012), "chest", crimson)
    hair(m, 34, 0.34, (0.78, 0.76, 0.8), size=1.0, back=0.9)
    gold = m.group("metal", k=0.004, res=0.008, keep=0.4)
    gold.add(ell(p["chest"] + V(0, 0.16, -0.17), V(0.03, 0.036, 0.016)), "chest", (0.6, 0.42, 0.16))
    gold.add(belt(p["hips"] + V(0, 0.09, 0), 0.165, 0.135, 0.022), "hips", (0.6, 0.42, 0.16))
    gem = m.group("gem", res=0.008, keep=0.5, glow=(1.0, 0.05, 0.1, 4.0))
    gem.add(ell(p["chest"] + V(0, 0.16, -0.187), 0.017), "chest", (1, 0.05, 0.1))
    for _, e in SIDES:
        k, a = p["shin" + e], p["foot" + e]
        b = m.group("leather")
        b.add(cone(k, a, 0.066, 0.05), "shin" + e, black)
        b.add(cone(a + V(0, -0.045, 0.03), a + V(0, -0.055, -0.17), 0.052, 0.04), "foot" + e, black)
    return m


def toad():
    """Исполинская жаба: бугристая спина, рога, перевязь и трубка воина."""
    j = {"hips": (None, V(0, 0.5, 0.25)), "chest": ("hips", V(0, 0.78, -0.12)),
         "neck": ("chest", V(0, 1.0, -0.3)), "head": ("neck", V(0, 1.12, -0.42))}
    for x, e in SIDES:
        j["thigh" + e] = ("hips", V(x * 0.42, 0.5, 0.35))
        j["shin" + e] = ("thigh" + e, V(x * 0.85, 0.62, -0.12))
        j["foot" + e] = ("shin" + e, V(x * 0.78, 0.1, 0.28))
        j["arm" + e] = ("chest", V(x * 0.42, 0.72, -0.32))
        j["fore" + e] = ("arm" + e, V(x * 0.62, 0.42, -0.4))
        j["hand" + e] = ("fore" + e, V(x * 0.52, 0.1, -0.62))
    m = Model("toad", j, 1.0)
    p = m.pos
    hide, belly, dark = (0.5, 0.13, 0.08), (0.72, 0.6, 0.42), (0.28, 0.07, 0.06)
    s = m.group("skin", k=0.09, res=0.016, bump=0.012, bump_freq=9)
    s.add(ell(V(0, 0.62, 0.12), V(0.55, 0.5, 0.62)), "hips", hide)
    s.add(ell(V(0, 0.5, -0.12), V(0.47, 0.4, 0.45)), "chest", belly)
    s.add(ell(V(0, 1.02, -0.38), V(0.46, 0.25, 0.4)), "head", hide)
    s.add(ell(V(0, 0.86, -0.46), V(0.43, 0.17, 0.36)), "neck", belly)
    s.cut(ell(V(0, 0.94, -0.72), V(0.44, 0.022, 0.3)), 0.02)
    for x, e in SIDES:
        s.add(ell(V(x * 0.27, 1.24, -0.44), V(0.14, 0.14, 0.14)), "head", hide, 0.04)
        t, k, f = p["thigh" + e], p["shin" + e], p["foot" + e]
        s.add(ell(t * 0.5 + k * 0.5, V(0.2, 0.33, 0.21), basis(k - t)), "thigh" + e, hide)
        s.add(cone(k, f, 0.13, 0.085), "shin" + e, hide, 0.04)
        s.add(ell(f + V(0, -0.03, -0.12), V(0.13, 0.06, 0.22)), "foot" + e, dark, 0.03)
        a, b, h = p["arm" + e], p["fore" + e], p["hand" + e]
        s.add(cone(a, b, 0.16, 0.12), "arm" + e, hide)
        s.add(cone(b, h, 0.115, 0.08), "fore" + e, hide, 0.04)
        for root, bone in ((h, "hand" + e), (f + V(0, 0, -0.16), "foot" + e)):
            for i in range(4):
                turn = (i - 1.5) * 0.5
                tip = root + V(np.sin(turn) * 0.2, -0.055, -np.cos(turn) * 0.2)
                s.add(cone(root, tip, 0.045, 0.028), bone, dark, 0.02)
                s.add(ell(tip, 0.045), bone, dark, 0.02)
    rng = np.random.RandomState(4)
    for i in range(42):
        a, t = rng.uniform(-2.2, 2.2), rng.uniform(0.15, 1.0)
        at = V(np.sin(a) * 0.52 * np.sin(t * 1.6), 0.64 + 0.46 * np.cos(t * 1.3), 0.14 + np.cos(a) * 0.6 * np.sin(t * 1.5))
        s.add(ell(at, rng.uniform(0.035, 0.075)), "hips", dark, 0.03)
    horns(m, [(0.16, 0.2, 0.02), (0.24, 0.38, 0.08), (0.22, 0.52, 0.2)], 0.06, (0.5, 0.42, 0.3), 1.0)
    e = m.group("eyes", res=0.01, keep=0.6, k=0, glow=(1.0, 0.75, 0.1, 3.0))
    pupil = m.group("leather", k=0, res=0.01)
    for x, _ in SIDES:
        e.add(ell(V(x * 0.29, 1.27, -0.54), 0.085), "head", (1, 0.8, 0.15))
        pupil.add(ell(V(x * 0.295, 1.27, -0.612), V(0.055, 0.018, 0.025)), "head", (0.02, 0.01, 0.01))
    blue = (0.08, 0.14, 0.34)
    strap(m, [V(-0.46, 0.92, -0.15), V(-0.1, 0.62, -0.58), V(0.42, 0.36, -0.42)], "chest", 0.06, blue)
    strap(m, [V(0.46, 0.92, -0.15), V(0.1, 0.62, -0.58), V(-0.42, 0.36, -0.42)], "chest", 0.06, blue)
    chain(m, [V(-0.4, 0.86, -0.5), V(0, 0.7, -0.68), V(0.4, 0.86, -0.5)], "chest", 0.045, (0.6, 0.45, 0.18))
    w = m.group("pipe", "metal", k=0.004, res=0.01, keep=0.4)
    w.add(cone(V(0.14, 0.93, -0.76), V(0.24, 0.87, -1.16), 0.02, 0.024), "head", (0.24, 0.13, 0.08))
    w.add(cone(V(0.24, 0.85, -1.15), V(0.24, 0.98, -1.18), 0.045, 0.062), "head", (0.6, 0.45, 0.18))
    ember = m.group("ember", res=0.01, keep=0.5, glow=(1.0, 0.4, 0.05, 5.0))
    ember.add(ell(V(0.24, 0.99, -1.18), V(0.045, 0.02, 0.045)), "head", (1, 0.4, 0.05))
    return m


def snake():
    """Исполинская змея: поднятая шея с капюшоном, рога и фиолетовые узоры."""
    j = {"hips": (None, V(0, 0.42, 0.1)), "spine": ("hips", V(0, 0.8, 0.12)), "chest": ("spine", V(0, 1.2, 0.02)),
         "neck": ("chest", V(0, 1.58, -0.14)), "head": ("neck", V(0, 1.86, -0.3)), "jaw": ("head", V(0, 1.82, -0.36))}
    for i in range(SEGMENTS):
        t = i / (SEGMENTS - 1)
        at = V(0.42 * np.sin(t * 6.0) * (0.35 + t * 0.6), 0.2 - 0.1 * t, 0.4 + 2.7 * t)
        j[f"seg{i}"] = ("hips" if i == 0 else f"seg{i - 1}", at)
    m = Model("snake", j, 1.0)
    p = m.pos
    back, belly, mark = (0.27, 0.3, 0.4), (0.62, 0.55, 0.42), (0.3, 0.07, 0.45)
    tail = m.group("tail", "leather", k=0.03, res=0.0165, bump=0.005, bump_freq=16, keep=0.3)
    serpent_tail(m, tail, back, belly, 0.24)
    line = [p[n] for n in ("hips", "spine", "chest", "neck", "head")]
    s = m.group("skin", "leather", k=0.05, res=0.0135, bump=0.005, bump_freq=18, keep=0.3)
    radius = (0.24, 0.225, 0.2, 0.16, 0.13)
    names = ("hips", "spine", "chest", "neck")
    for i in range(4):
        s.add(cone(line[i], line[i + 1], radius[i], radius[i + 1]), names[i], back)
        along = unit(line[i + 1] - line[i])
        front = unit(V(0, 0, -1) - along * along[2] * -1)
        for k in range(5):
            t = (k + 0.5) / 5
            r = radius[i] + (radius[i + 1] - radius[i]) * t
            at = line[i] + (line[i + 1] - line[i]) * t
            s.add(ell(at + front * r * 0.42, V(r * 0.8, 0.045, r * 0.7), basis(along, front)), names[i], np.array(belly) * (0.85 + 0.3 * (k % 2)), 0.006)
    # Капюшон раскрыт в стороны, узор на нём похож на глаза.
    for x, _ in SIDES:
        s.add(ell(V(x * 0.2, 1.52, -0.04), V(0.23, 0.34, 0.07)), "neck", back, 0.06)
        s.add(ell(V(x * 0.22, 1.55, -0.098), V(0.1, 0.16, 0.03)), "neck", mark, 0.02)
        s.add(ell(V(x * 0.22, 1.56, 0.035), V(0.11, 0.17, 0.03)), "neck", mark, 0.02)
    o = p["head"]
    s.add(ell(o + V(0, 0.05, -0.02), V(0.17, 0.125, 0.2)), "head", back)
    s.add(ell(o + V(0, 0.03, -0.22), V(0.12, 0.075, 0.18)), "head", back, 0.05)
    s.add(ell(o + V(0, -0.1, -0.17), V(0.115, 0.04, 0.2)), "jaw", belly, 0.02)
    s.cut(ell(o + V(0, -0.045, -0.24), V(0.15, 0.022, 0.2)), 0.012)
    for x, _ in SIDES:
        s.add(ell(o + V(x * 0.1, 0.13, -0.09), V(0.06, 0.03, 0.1)), "head", back, 0.03)
    fang = m.group("bone", k=0.003, res=0.0085, keep=0.5)
    for x, _ in SIDES:
        fang.add(cone(o + V(x * 0.07, 0.0, -0.33), o + V(x * 0.075, -0.17, -0.3), 0.018, 0.002), "head", (0.92, 0.9, 0.82))
        fang.add(cone(o + V(x * 0.05, -0.08, -0.31), o + V(x * 0.05, -0.02, -0.33), 0.011, 0.002), "jaw", (0.92, 0.9, 0.82))
    horns(m, [(0.09, 0.15, 0.04), (0.14, 0.27, 0.12), (0.12, 0.38, 0.26)], 0.035, mark, 1.0)
    e = m.group("eyes", res=0.008, keep=0.6, k=0, glow=(1.0, 0.85, 0.1, 3.5))
    slit = m.group("slit", "leather", k=0, res=0.007)
    tongue = m.group("tongue", "skin", k=0.004, res=0.0075, keep=0.5)
    for x, _ in SIDES:
        e.add(ell(o + V(x * 0.118, 0.085, -0.15), 0.036), "head", (1, 0.85, 0.15))
        slit.add(ell(o + V(x * 0.15, 0.087, -0.165), V(0.008, 0.028, 0.008)), "head", (0.02, 0.01, 0.01))
        tongue.add(cone(o + V(0, -0.055, -0.44), o + V(x * 0.05, -0.07, -0.58), 0.009, 0.003), "jaw", (0.7, 0.05, 0.15))
    tongue.add(cone(o + V(0, -0.055, -0.2), o + V(0, -0.055, -0.45), 0.014, 0.009), "jaw", (0.7, 0.05, 0.15))
    points = []
    for i in range(120):
        t = (i % 30) / 29
        k = min(int(t * 4), 3)
        q = line[k] + (line[k + 1] - line[k]) * (t * 4 - k)
        r = radius[k] + (radius[k + 1] - radius[k]) * (t * 4 - k)
        a = 0.35 + 0.8 * (i // 30) + 0.4 * (i % 2)
        out = V(np.cos(a), 0.15, np.sin(a))
        points.append((q + V(np.cos(a), 0, np.sin(a)) * r * 0.97, out, names[k]))
    scales(m, "scales", points, 0.05, mark, 5, "leather")
    # Пояс-канат, как у священных зверей.
    rope = m.group("rope", "cloth", k=0.02, res=0.012, keep=0.4)
    for i in range(18):
        a = np.pi * 2 * i / 18
        at = p["spine"] + V(np.cos(a) * 0.25, 0.02 * np.sin(a * 9), np.sin(a) * 0.25)
        rope.add(ell(at, V(0.055, 0.045, 0.055)), "spine", (0.48, 0.2, 0.62))
    return m


def monkey():
    """Царь обезьян: белая грива, золотой обруч, красный пояс и железный посох."""
    m = Model("monkey", skeleton(sh=0.27, hunch=0.42, arm=1.32, spread=1.45, crouch=0.55), 1.3)
    p = m.pos
    hide, face, fur = (0.2, 0.13, 0.1), (0.62, 0.36, 0.28), (0.52, 0.32, 0.16)
    s = m.group("skin", k=0.035, res=0.0115, bump=0.003, bump_freq=14)
    body(m, s, hide, bulk=1.25, limb=1.3, dark=(0.12, 0.08, 0.07), hands=1.45)
    head(m, s, face, (1.0, 0.7, 0.1), 1.2, jaw=1.35, snout=0.05, ears=0, mouth=0.02, teeth=True, eye_size=1.1)
    o = p["head"]
    for x, _ in SIDES:
        s.add(ell(o + V(x * 0.15, 0.06, 0.02), V(0.035, 0.06, 0.045)), "head", face, 0.015)
    coat(m, 190, 0.13, fur, 6, 0.034, 1.3)
    mane(m, 64, 0.2, (0.86, 0.82, 0.76), 7, 0.17)
    hair(m, 40, 0.24, (0.86, 0.82, 0.76), size=1.25, back=0.6)
    tail = m.group("tail", "skin", k=0.02, res=0.0115)
    pts = [p["hips"] + v for v in (V(0, 0.02, 0.12), V(0.05, -0.12, 0.42), V(0.2, 0.05, 0.75), V(0.28, 0.42, 0.85), V(0.12, 0.62, 0.7))]
    for f in curve(pts, 0.045, 0.024, 16):
        tail.add(f, "hips", fur)
    gold, red = (0.78, 0.55, 0.16), (0.55, 0.05, 0.05)
    g = m.group("metal", k=0.004, res=0.009, keep=0.4)
    g.add(belt(o + V(0, 0.115, 0.0), 0.128, 0.135, 0.018), "head", gold)
    g.add(ell(o + V(0, 0.13, -0.135), V(0.035, 0.03, 0.014)), "head", gold)
    for _, e in SIDES:
        for t in (0.55, 0.8):
            at = p["fore" + e] * (1 - t) + p["hand" + e] * t
            g.add(belt(at, 0.082, 0.082, 0.022), "fore" + e, gold)
    c = m.group("sash", "cloth", k=0.015, res=0.0115, bump=0.003, bump_freq=20)
    c.add(belt(p["hips"] + V(0, 0.09, 0), 0.24, 0.2, 0.055), "hips", red)
    for x in (-0.05, 0.05):
        c.add(cone(p["hips"] + V(x, 0.05, -0.2), p["hips"] + V(x * 2.4, -0.42, -0.24), 0.04, 0.055), "hips", red)
    strap(m, [p["chest"] + V(-0.24, 0.16, -0.08), p["chest"] + V(0, 0.0, -0.22), p["hips"] + V(0.2, 0.14, -0.12)], "chest", 0.05, red)
    grip = p["hand_r"] + V(0, -0.07, -0.03)
    d = unit(V(0.05, 1, -0.2))
    staff = m.group("staff", "metal", k=0.004, res=0.0095, keep=0.35)
    staff.add(cone(grip - d * 0.8, grip + d * 1.05, 0.03, 0.03), "hand_r", (0.16, 0.05, 0.05))
    for a, b in ((-0.85, -0.6), (0.85, 1.1)):
        staff.add(cone(grip + d * a, grip + d * b, 0.045, 0.045), "hand_r", gold)
    return m


ALL = (double, toad, snake, monkey)
