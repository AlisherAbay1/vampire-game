"""Слуги вампира: двойник, которого он призывает, и исполинская жаба."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, strap
from sculpt import V, Model, basis, belt, cone, ell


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


ALL = (double, toad)
