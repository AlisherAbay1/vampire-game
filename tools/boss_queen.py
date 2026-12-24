"""Босс «Ледяная королева»: королева, вестница метели, ледяной дракон."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, belt, box, cone, crystal, ell, skirt, unit

ICE, SKIN, GLOW = (0.55, 0.82, 1.0), (0.6, 0.72, 0.86), (0.45, 0.85, 1.0)


def _gown(m, wide, bottom, rag):
    p = m.pos
    g = m.group("cloth", k=0.025, bump=0.003, bump_freq=8)
    blue, white = (0.12, 0.25, 0.5), (0.6, 0.75, 0.92)
    g.add(ell(p["chest"] + V(0, 0.02, -0.005), V(0.15, 0.15, 0.12)), "chest", blue)
    g.add(cone(p["chest"], p["hips"] + V(0, 0.08, 0), 0.125, 0.095), "spine", blue)
    g.add(skirt(p["hips"] + V(0, 0.14, 0), V(0, bottom, 0.1), 0.11, wide, 14, 0.035, 1.15, rag), "skirt", blue)
    g.add(skirt(p["hips"] + V(0, 0.12, 0), V(0, bottom + 0.45, 0.06), 0.13, wide * 0.72, 9, 0.04, 1.15, 0.2), "skirt", white, 0.006)
    m.group("metal", k=0.006, res=0.01).add(belt(p["hips"] + V(0, 0.12, 0), 0.125, 0.11, 0.02), "hips", (0.7, 0.75, 0.85))


def _hair(m, length, color=(0.86, 0.92, 1.0)):
    o = m.pos["head"]
    hair = m.group("hair", "cloth", k=0.02, res=0.011)
    hair.add(ell(o + V(0, 0.13, 0.025), V(0.086, 0.075, 0.092)), "head", color)
    for i in range(17):
        a = np.pi * i / 16
        root = o + V(np.cos(a) * 0.072, 0.12, 0.02 + np.sin(a) * 0.06)
        end = root + V(np.cos(a) * 0.09, -length - 0.07 * (i % 3), 0.08 + 0.05 * np.sin(a))
        hair.add(cone(root, end, 0.031, 0.006), "head", color, 0.012)


def queen1():
    """Королева в ледяной короне, около 3.6 м."""
    m = Model("queen1", cape_bones(skeleton(sh=0.18)), 1.85)
    p = m.pos
    s = m.group("skin", k=0.022)
    body(m, s, SKIN, bulk=0.85, limb=0.78, hands=1.15, torso=False)
    head(m, s, SKIN, GLOW, 1.0, jaw=0.85, eye_size=1.2)
    claws(m, 0.07, 0.007, ICE)
    _gown(m, 0.44, 0.03, 0.03)
    _hair(m, 0.55)
    ice_crown(m, ICE, 0.36, 11)
    c = m.group("ice")
    for i in range(13):
        a = np.pi * i / 12
        d = V(np.cos(a), 0, np.sin(a))
        root = p["neck"] + d * 0.1 + V(0, -0.04, 0.01)
        c.add(crystal(root, root + d * 0.18 + V(0, 0.2 + 0.18 * np.sin(a), 0), 0.03), "chest", ICE)
    for x, e in SIDES:
        for i in range(4):
            a = p["arm" + e] + V(x * 0.03, 0.03, (i - 1.5) * 0.035)
            c.add(crystal(a, a + V(x * 0.16, 0.14 - 0.03 * i, 0.03), 0.026), "arm" + e, ICE)
    cape(m, (0.5, 0.68, 0.92), 0.55, 1.5, rag=0.08)
    w = p["hand_r"] + V(0, -0.06, -0.02)
    staff = m.group("metal")
    staff.add(cone(w + V(0, -0.72, 0.02), w + V(0, 0.8, -0.02), 0.014, 0.018), "hand_r", (0.7, 0.75, 0.85))
    top = w + V(0, 0.8, -0.02)
    for i in range(6):
        a = i / 6 * 2 * np.pi
        c.add(crystal(top, top + V(np.cos(a) * 0.17, 0.12, np.sin(a) * 0.17), 0.026), "hand_r", ICE)
    gem = m.group("fire", k=0.0, res=0.01, keep=0.5, glow=(*GLOW, 5.0))
    gem.add(crystal(top, top + V(0, 0.38, 0), 0.05), "hand_r", GLOW)
    gem.add(ell(p["chest"] + V(0, 0.06, -0.115), V(0.025, 0.035, 0.015)), "chest", GLOW)
    return m


def queen2():
    """Вестница метели: ледяные крылья и маска, около 5 м."""
    m = Model("queen2", wing_bones(cape_bones(skeleton(sh=0.2, arm=1.15)), 1.15, 1.1), 2.5)
    p = m.pos
    m.group("ice", k=0.0, res=0.014, keep=0.3)
    s = m.group("skin", k=0.022)
    body(m, s, (0.42, 0.6, 0.8), bulk=0.92, limb=0.85, hands=1.4, torso=False, feet=False)
    head(m, s, SKIN, GLOW, 1.0, mouth=0.024, teeth=True, eye_size=1.6)
    claws(m, 0.2, 0.013, ICE)
    _gown(m, 0.34, -0.1, 0.3)
    _hair(m, 0.75)
    ice_crown(m, ICE, 0.55, 15, 1.05)
    ice_wings(m, ICE, 9, 1.2)
    c = m.group("ice")
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        for i in range(6):
            root = a + V(x * 0.02, 0.03, (i - 2.5) * 0.03)
            c.add(crystal(root, root + V(x * 0.2, 0.25 - 0.03 * i, 0.06), 0.034), "arm" + e, ICE)
        for i in range(5):
            root = f + (w - f) * i / 5
            c.add(crystal(root, root + V(x * 0.14, 0.1, 0.1), 0.028), "fore" + e, ICE)
        c.add(crystal(p["head"] + V(x * 0.05, 0.13, -0.09), p["head"] + V(x * 0.02, 0.0, -0.125), 0.028), "head", ICE)
    for i in range(7):
        c.add(crystal(p["chest"] + V(0, 0.13 - i * 0.05, -0.08), p["chest"] + V(0, 0.06 - i * 0.055, -0.17), 0.04), "chest" if i < 4 else "spine", ICE)
    veins(m, GLOW, 5.0, chest_cracks(m, 1.0, 0.135), 0.009)
    return m


def queen3():
    """Ледяной дракон, около 7 м."""
    j = wing_bones(skeleton(sh=0.34, hunch=0.5, arm=1.3, spread=1.75, crouch=0.6), 1.45, 1.3)
    h = j["hips"][1]
    j["tail"] = ("hips", h + V(0, 0, 0.12))
    j["tail2"] = ("tail", h + V(0, -0.35, 0.65))
    m = Model("queen3", j, 3.4)
    p = m.pos
    scale, belly = (0.16, 0.3, 0.52), (0.5, 0.68, 0.85)
    s = m.group("skin", k=0.034, res=0.0135, bump=0.009, bump_freq=13)
    body(m, s, scale, bulk=1.5, limb=1.5, dark=(0.12, 0.22, 0.42), hands=1.25)
    head(m, s, scale, GLOW, 1.55, jaw=1.2, snout=0.12, mouth=0.03, teeth=True, eye_size=1.4)
    s.add(cone(p["chest"] + V(0, 0.1, 0), p["head"] + V(0, 0.04, 0.03), 0.16, 0.1), "neck", scale)
    for i in range(7):
        t = i / 6
        at = p["chest"] * (1 - t) + p["hips"] * t + V(0, 0.08, -0.2 + 0.05 * t)
        s.add(ell(at, V(0.13, 0.035, 0.05)), "chest" if t < 0.4 else "spine", belly, 0.01)
    claws(m, 0.18, 0.019, ICE)
    wings(m, scale, (0.45, 0.7, 0.95), 1.45, 1.3, 1.3)
    c = m.group("ice", k=0.0, res=0.012, keep=0.4)
    rng = np.random.RandomState(9)
    for x, e in SIDES:
        for (a, b, z), ln in (((0.06, 0.17, 0.02), 0.62), ((0.09, 0.12, 0.04), 0.45), ((0.1, 0.05, 0.02), 0.3)):
            root = p["head"] + V(x * a, b, z) * 1.4
            c.add(crystal(root, root + unit(V(x * 0.5, 0.35, 0.8)) * ln, 0.055), "head", ICE)
        for i in range(8):
            root = p["arm" + e] + V(x * 0.05, 0.06, (i - 3.5) * 0.035)
            c.add(crystal(root, root + V(x * 0.3, 0.38, 0.05) * rng.uniform(0.6, 1.2), 0.05), "arm" + e, ICE)
        for i in range(5):
            root = p["fore" + e] + (p["hand" + e] - p["fore" + e]) * i / 5
            c.add(crystal(root, root + V(x * 0.17, 0.12, 0.17), 0.04), "fore" + e, ICE)
    for i in range(13):
        t = i / 12
        at = p["hips"] * (1 - t) + p["head"] * t + V(0, 0.08, 0.13)
        big = 0.25 + 0.3 * np.sin(np.pi * t)
        c.add(crystal(at, at + V(0.04 * (-1) ** i, 0.75, 0.6) * big, 0.05), "chest" if t > 0.4 else "spine", ICE)
    for q in curve([p["tail"], p["tail"] + V(0, -0.3, 0.3), p["tail2"]], 0.11, 0.07, 6):
        s.add(q, "tail", scale)
    for q in curve([p["tail2"], p["tail2"] + V(0, -0.2, 0.45), p["tail2"] + V(0, 0.2, 0.85)], 0.07, 0.015, 8):
        s.add(q, "tail2", scale)
    for i in range(5):
        a = p["tail2"] + V(0, 0.12 + 0.02 * i, 0.72 + 0.03 * i)
        c.add(crystal(a, a + V(0.16 * (i - 2), 0.2, 0.22), 0.05), "tail2", ICE)
    core = m.group("core", k=0.0, res=0.012, keep=0.5, glow=(*GLOW, 6.0))
    for i in range(6):
        a = i / 6 * 2 * np.pi
        o = p["chest"] + V(0, 0.05, -0.2)
        core.add(crystal(o, o + V(np.cos(a) * 0.16, np.sin(a) * 0.16, -0.05), 0.045), "chest", GLOW)
    veins(m, GLOW, 5.0, chest_cracks(m, 1.5, 0.137), 0.012)
    return m


ALL = [queen3, queen2, queen1]
