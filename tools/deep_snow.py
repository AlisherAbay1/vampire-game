"""Твари Снежного города, которые выходят после первого босса."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, mane, tufts, wraps
from gear import skull as trophy
from rigs import SEGMENTS, beast_legs, beast_trunk, quadruped, scales, snake_head
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, turned, unit

FROST = (0.35, 0.8, 1.0)
PAPER = (0.9, 0.88, 0.8)
SEAL = (0.75, 0.05, 0.05)


def _sheet(m, name, at, along, side, length, width, bone, color, rows=6, bend=0.12, mat="cloth"):
    """Полоска бумаги, чуть изогнутая по длине."""
    pts, tris = [], []
    along, side = unit(np.asarray(along, float)), unit(np.asarray(side, float))
    up = np.cross(along, side)
    for q in range(rows):
        t = q / (rows - 1)
        for i in range(3):
            u = i - 1
            pts.append(at + along * length * t + side * u * width * 0.5 + up * bend * length * np.sin(t * 2.6) * (1 - 0.25 * u * u))
    for q in range(rows - 1):
        for i in range(2):
            a, b, c, d = q * 3 + i, q * 3 + i + 1, q * 3 + i + 3, q * 3 + i + 4
            tris += [(a, b, c), (b, d, c)]
    m.surface(pts, tris, {bone: np.ones(len(pts))}, color)


def shikigami():
    """Бумажный сикигами: бумажный журавль-человек из сложенных талисманов."""
    m = Model("shikigami", skeleton(sh=0.2, arm=1.15), 1.35)
    p = m.pos
    g = m.group("paper", "cloth", k=0.004, res=0.0095, bump=0.001, keep=0.4)
    o = p["head"]
    g.add(cone(p["neck"] + V(0, 0.02, 0), p["hips"] + V(0, 0.02, 0), 0.11, 0.055), "chest", PAPER)
    g.add(box(p["chest"] + V(0, 0.02, 0), V(0.16, 0.13, 0.055), 0.004, basis(V(0, 1, 0.1), (0.0, 0, 1))), "chest", PAPER)
    g.add(cone(o + V(0, 0.2, 0), o + V(0, -0.03, -0.02), 0.045, 0.11), "head", PAPER)
    g.add(box(o + V(0, 0.08, -0.06), V(0.1, 0.13, 0.014), 0.003), "head", (0.96, 0.94, 0.86))
    ink = m.group("ink", "cloth", k=0.002, res=0.0075, keep=0.5)
    seal = m.group("eyes", res=0.0065, keep=0.6, k=0, glow=(1.0, 0.12, 0.08, 5.0))
    seal.add(cone(o + V(0, 0.17, -0.078), o + V(0, 0.0, -0.078), 0.011, 0.008), "head", SEAL)
    for y, w in ((0.14, 0.06), (0.09, 0.045), (0.04, 0.062)):
        ink.add(cone(o + V(-w, y, -0.077), o + V(w, y + 0.008, -0.077), 0.009, 0.006), "head", (0.05, 0.04, 0.05))
    for x, e in SIDES:
        seal.add(ell(o + V(x * 0.045, 0.115, -0.08), V(0.018, 0.011, 0.007)), "head", SEAL)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(a, f, 0.045, 0.03), "arm" + e, PAPER)
        g.add(cone(f, w, 0.035, 0.018), "fore" + e, PAPER)
        for i in range(8):
            t = i / 7
            root = a * (1 - t) + w * t + V(0, 0, 0.02)
            _sheet(m, "leaf", root, V(x * (0.9 - 0.25 * t), -0.55 - 0.3 * t, 0.35), V(0, 0.35, 1), 0.36 + 0.26 * t, 0.085, ("arm" if t < 0.5 else "fore") + e, np.array(PAPER) * (0.86 + 0.14 * (i % 2)), bend=0.1)
        for i in range(3):
            d = V(x * 0.05 * (i - 1), -1, -0.25)
            _sheet(m, "leaf", w, d, V(1, 0, 0.2 * (i - 1)), 0.24, 0.04, "hand" + e, PAPER, rows=4, bend=0.06)
    for i in range(18):
        a = i / 18 * 2 * np.pi
        out = V(np.cos(a), 0, np.sin(a))
        at = p["hips"] + out * V(0.075, 0, 0.055) + V(0, 0.1 - 0.05 * (i % 2), 0)
        _sheet(m, "leaf", at, out * 0.35 + V(0, -1, 0.12), np.cross(out, V(0, 1, 0)), 0.72 + 0.2 * (i % 3), 0.1, "skirt" if "skirt" in p else "hips", np.array(PAPER) * (0.8 + 0.1 * (i % 3)), bend=0.07)
        if i % 3 == 0:
            q = at + (out * 0.35 + V(0, -1, 0.12)) * 0.32 + out * 0.03
            seal.add(cone(q + V(0, 0.06, 0), q - V(0, 0.06, 0), 0.01, 0.007), "skirt" if "skirt" in p else "hips", SEAL)
    rope = m.group("rope", "leather", k=0.01, res=0.0095)
    for i in range(14):
        a = i / 14 * 2 * np.pi
        at = p["hips"] + V(np.cos(a) * 0.1, 0.13, np.sin(a) * 0.08)
        rope.add(ell(at, V(0.03, 0.026, 0.024), basis(V(np.sin(a), 0.5, np.cos(a)))), "hips", (0.62, 0.5, 0.28))
    return m


def nue():
    """Нуэ: морда обезьяны, тело тигра, хвост-змея и грозовая грива."""
    j = quadruped(0.86, -0.42, 0.42, 0.17, (0.2, -0.12), (0.28, -0.3))
    j["tail"] = ("hips", V(0, 0.96, 0.62))
    j["tail2"] = ("tail", V(0, 1.45, 0.72))
    m = Model("nue", j, 1.75)
    p = m.pos
    fur, stripe, face = (0.27, 0.18, 0.11), (0.08, 0.06, 0.07), (0.55, 0.2, 0.17)
    bolt = (0.6, 0.75, 1.0)
    s = m.group("skin", k=0.03, bump=0.004, bump_freq=16)
    beast_trunk(m, s, fur, 1.05)
    beast_legs(m, s, fur, (0.24, 0.14, 0.09), 1.15, 0.09)
    o = p["head"]
    s.add(ell(o + V(0, 0.07, 0.02), V(0.125, 0.13, 0.13)), "head", fur)
    f = m.group("face", "skin", k=0.018, res=0.0085, bump=0.002, bump_freq=20)
    f.add(ell(o + V(0, 0.04, -0.08), V(0.1, 0.11, 0.07)), "head", face)
    f.add(ell(o + V(0, -0.02, -0.13), V(0.075, 0.06, 0.07)), "head", np.array(face) * 1.15)
    f.add(cone(o + V(-0.08, 0.115, -0.125), o + V(0.08, 0.115, -0.125), 0.026, 0.026), "head", np.array(face) * 0.7)
    f.add(cone(o + V(0, 0.09, -0.14), o + V(0, 0.0, -0.2), 0.018, 0.03), "head", (0.75, 0.16, 0.12))
    f.cut(ell(o + V(0, -0.055, -0.19), V(0.055, 0.017, 0.045)), 0.008)
    eyes = m.group("eyes", res=0.0065, keep=0.6, k=0, glow=(*bolt, 7.0))
    bone = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.044, 0.083, -0.143), V(0.022, 0.013, 0.013)), "head", bolt)
        for i in range(3):
            f.add(cone(o + V(x * (0.05 + 0.02 * i), 0.045 - 0.03 * i, -0.13), o + V(x * (0.1 + 0.012 * i), 0.02 - 0.035 * i, -0.07), 0.013, 0.01), "head", (0.3, 0.42, 0.75), 0.004)
        bone.add(cone(o + V(x * 0.04, -0.045, -0.195), o + V(x * 0.045, 0.035, -0.225), 0.013, 0.001), "head", BONE)
        bone.add(cone(o + V(x * 0.028, -0.04, -0.2), o + V(x * 0.03, -0.1, -0.205), 0.01, 0.001), "head", BONE)
        s.add(ell(o + V(x * 0.13, 0.08, 0.0), V(0.03, 0.055, 0.04)), "head", face)
    dark = m.group("stripe", "cloth", k=0.004, res=0.0095, keep=0.3)
    for i in range(8):
        t = i / 7
        at = p["chest"] * (1 - t) + p["hips"] * t
        r, h = np.interp(t, (0, 0.5, 1), (0.19, 0.148, 0.16)), np.interp(t, (0, 0.5, 1), (0.22, 0.163, 0.175))
        b = "chest" if t < 0.3 else "spine" if t < 0.7 else "hips"
        for x, _ in SIDES:
            pts = [at + V(x * r * np.sin(a), h * np.cos(a) - 0.01, 0.03 * np.sin(a * 3 + i)) for a in np.linspace(0.15, 1.9, 6)]
            for q in curve(pts, 0.02, 0.004, 7):
                dark.add(q, b, stripe)
    rng = np.random.RandomState(9)
    roots = []
    for _ in range(170):
        a, t = rng.uniform(0, 2 * np.pi), rng.rand()
        at = p["neck"] * (1 - t) + p["head"] * t + V(0, 0.02, 0.05)
        out = V(np.cos(a), np.sin(a), 0.5)
        roots.append((at + out * V(0.12, 0.13, 0.04), out + V(0, 0.2, 0.9), "neck" if t < 0.6 else "head"))
    tufts(m, "mane", roots, 0.3, (0.13, 0.13, 0.2), 9, 0.04)
    arc = m.group("bolt", k=0.002, res=0.0085, keep=0.5, glow=(*bolt, 5.0))
    for i in range(9):
        a = i / 9 * 2 * np.pi
        at = p["neck"] + V(np.cos(a) * 0.19, 0.06 + np.sin(a) * 0.19, 0.0)
        for k in range(4):
            to = at + V(np.cos(a) * 0.05, np.sin(a) * 0.05, 0.075) + rng.uniform(-0.045, 0.045, 3)
            arc.add(cone(at, to, 0.0085 - 0.0015 * k, 0.007 - 0.0015 * k), "neck", bolt)
            at = to
    snake = m.group("snake", "skin", k=0.014, res=0.0105, bump=0.003, bump_freq=24)
    green = (0.2, 0.36, 0.16)
    line = [p["hips"] + V(0, 0.05, 0.12), p["tail"], V(0.1, 1.15, 0.85), p["tail2"], V(-0.05, 1.7, 0.5), V(0, 1.68, 0.28)]
    for i, q in enumerate(curve(line, 0.075, 0.05, 20)):
        snake.add(q, "tail" if i < 9 else "tail2", np.array(green) * (1.0 + 0.5 * (i % 2)))
    snake_head(m, snake, green, (0.9, 1.0, 0.2), 1.0)(line[-1], V(0, -0.15, -1), "tail2")
    return m


def onryo():
    """Онрё: мокрая утопленница в саване, волосы закрывают лицо."""
    m = Model("onryo", skeleton(sh=0.18, hunch=0.3, arm=1.35), 1.4)
    p = m.pos
    skin, shroud, cold = (0.62, 0.68, 0.72), (0.72, 0.76, 0.78), (0.55, 0.85, 1.0)
    s = m.group("skin", k=0.02, bump=0.002, bump_freq=18)
    body(m, s, skin, bulk=0.85, limb=0.75, dark=(0.35, 0.4, 0.48), hands=1.5, torso=False, feet=False)
    head(m, s, skin, cold, 1.0, jaw=1.4, mouth=0.05, teeth=False, eye_size=1.4)
    claws(m, 0.07, 0.007, (0.16, 0.17, 0.22))
    robe(m, shroud, (0.5, 0.56, 0.62), bottom=0.02, wide=0.27, folds=11, rag=0.26, drift=0.2)
    o = p["head"]
    black = m.group("hair", "cloth", k=0.008, res=0.0085, bump=0.002, bump_freq=30)
    rng = np.random.RandomState(13)
    ink = (0.045, 0.05, 0.07)
    black.add(ell(o + V(0, 0.1, 0.015), V(0.108, 0.125, 0.115)), "head", ink)
    for i in range(80):
        a = rng.uniform(-np.pi, np.pi)
        front = np.cos(a) > 0.55
        gap = front and abs(np.sin(a)) < 0.18
        if gap:
            continue
        out = V(np.sin(a), 0, -np.cos(a))
        root = o + V(0, 0.16, 0.0) + out * V(0.085, 0, 0.09)
        ln = rng.uniform(0.35, 0.62) if front else rng.uniform(0.55, 1.05)
        path = [root, root + out * 0.045 + V(0, -ln * 0.3, 0), root + out * 0.05 + V(rng.uniform(-0.04, 0.04), -ln, rng.uniform(-0.02, 0.05))]
        for k, f in enumerate(curve(path, 0.016, 0.003, 6)):
            black.add(f, "head" if k < 4 else "neck", np.array(ink) * rng.uniform(0.8, 1.7))
    cord = m.group("rope", "leather", k=0.008, res=0.0095)
    for i in range(16):
        a = i / 16 * 2 * np.pi
        cord.add(ell(p["neck"] + V(np.cos(a) * 0.062, 0.012, np.sin(a) * 0.066), V(0.02, 0.017, 0.017), basis(V(np.sin(a), 0.6, np.cos(a)))), "neck", (0.4, 0.34, 0.22))
    for f in curve([p["neck"] + V(0.05, 0, -0.06), p["chest"] + V(0.1, 0.02, -0.17), p["hips"] + V(0.14, 0.05, -0.2)], 0.017, 0.012, 10):
        cord.add(f, "chest", (0.4, 0.34, 0.22))
    ice = m.group("ice", k=0.004, res=0.0095, keep=0.4, glow=(*cold, 1.6))
    for i in range(22):
        a = rng.uniform(0, 2 * np.pi)
        at = V(np.cos(a) * 0.23, rng.uniform(0.05, 0.4), 0.1 + np.sin(a) * 0.22)
        ice.add(cone(at, at + V(np.cos(a) * 0.03, -rng.uniform(0.1, 0.26), 0.02), 0.02, 0.002), "skirt", cold)
    wisps = m.group("wisp", k=0.02, res=0.0115, keep=0.35, glow=(*cold, 4.5))
    for x, side in ((-1, 0.0), (1, 0.18)):
        at = p["chest"] + V(x * 0.42, 0.25 + side, 0.15)
        wisps.add(ell(at, V(0.05, 0.055, 0.05)), "chest", cold)
        for f in curve([at, at + V(x * 0.03, 0.1, 0.04), at + V(-x * 0.03, 0.22, 0.06)], 0.042, 0.002, 7):
            wisps.add(f, "chest", cold)
    return m


def frost_worm():
    """Ледяной червь: сегментная глотка с кольцами зубов и ледяным гребнем."""
    line = [V(0, 0.32, 0.42), V(0, 0.25, 0.75)]
    for i in range(SEGMENTS - 2):
        t = (i + 1) / (SEGMENTS - 2)
        line.append(V(0.3 * np.sin(t * 5.0) * t, 0.25 - 0.14 * t, 0.75 + 1.9 * t))
    j = {"hips": (None, V(0, 0.42, 0.15)), "spine": ("hips", V(0, 0.75, -0.05)), "chest": ("spine", V(0, 1.12, -0.12)),
         "neck": ("chest", V(0, 1.42, -0.25)), "head": ("neck", V(0, 1.58, -0.48))}
    for i, at in enumerate(line):
        j[f"seg{i}"] = ("hips" if i == 0 else f"seg{i - 1}", at)
    m = Model("frost_worm", j, 1.9)
    p = m.pos
    hide, belly, glow = (0.42, 0.55, 0.66), (0.75, 0.8, 0.82), FROST
    s = m.group("skin", k=0.03, res=0.0135, bump=0.006, bump_freq=9)
    ring = m.group("ring", "bone", k=0.014, res=0.0135, bump=0.004, bump_freq=12, keep=0.3)
    ice = m.group("ice", k=0.004, res=0.0125, keep=0.4, glow=(*glow, 1.4))
    chainb = [("head", p["head"]), ("neck", p["neck"]), ("chest", p["chest"]), ("spine", p["spine"]), ("hips", p["hips"])]
    chainb += [(f"seg{i}", p[f"seg{i}"]) for i in range(SEGMENTS)]
    chainb.append((f"seg{SEGMENTS - 1}", p[f"seg{SEGMENTS - 1}"] + V(0.1, -0.03, 0.5)))
    n = len(chainb) - 1
    fat = [0.24, 0.23, 0.25, 0.27, 0.28, 0.27, 0.25, 0.23, 0.2, 0.17, 0.14, 0.1, 0.07, 0.02]
    for i in range(n):
        (_, a), (bone, b) = chainb[i], chainb[i + 1]
        bone = chainb[i][0]
        s.add(cone(a, b, fat[i], fat[i + 1]), bone, hide)
        d = unit(b - a)
        q = basis(d)
        up = unit(V(0, 1, 0.4) - d * np.dot(V(0, 1, 0.4), d))
        for k in range(3):
            t = (k + 0.3) / 3
            r = fat[i] * (1 - t) + fat[i + 1] * t
            at = a * (1 - t) + b * t
            ring.add(turned(belt(V(0, 0, 0), r * 1.03, r * 1.03, r * 0.16), at, q), bone, np.array(belly) * (0.75 + 0.2 * (k % 2)))
            if r > 0.08:
                for w in (-0.5, 0.0, 0.5):
                    out = unit(up + np.cross(d, up) * w)
                    ice.add(cone(at + out * r * 0.9, at + out * r * (1.75 - abs(w) * 0.5) + d * 0.09, r * 0.17, 0.003), bone, glow)
    o = p["head"]
    d = unit(V(0, -0.12, -1))
    q = basis(d)
    s.add(cone(o + d * -0.05, o + d * 0.2, 0.24, 0.27), "head", hide)
    maw = m.group("maw", "jelly", k=0.01, res=0.0105, bump=0.004, bump_freq=16)
    s.cut(cone(o + d * 0.05, o + d * 0.4, 0.1, 0.24), 0.02)
    core = m.group("core", k=0.01, res=0.0105, keep=0.4, glow=(*glow, 5.0))
    core.add(ell(o + d * 0.03, 0.085), "head", glow)
    tooth = m.group("bone", k=0.004, res=0.0085, keep=0.5)
    for row, (z, r, size, count) in enumerate(((0.2, 0.225, 0.14, 14), (0.13, 0.17, 0.1, 12), (0.07, 0.12, 0.07, 9))):
        for i in range(count):
            a = (i + 0.5 * row) / count * 2 * np.pi
            out = q[0] * np.cos(a) + q[2] * np.sin(a)
            at = o + d * z + out * r
            tooth.add(cone(at, at - out * size * 0.85 + d * size * 0.75, 0.021 - 0.004 * row, 0.001), "head", (0.86, 0.9, 0.92))
    for i in range(4):
        a = np.pi / 4 + i * np.pi / 2
        out = q[0] * np.cos(a) + q[2] * np.sin(a)
        path = [o + d * 0.13 + out * 0.26, o + d * 0.3 + out * 0.38, o + d * 0.52 + out * 0.27, o + d * 0.62 + out * 0.1]
        for f in curve(path, 0.062, 0.006, 9):
            ring.add(f, "head", np.array(belly) * 0.8)
        maw.add(cone(path[0] - out * 0.03, path[1] - out * 0.05, 0.05, 0.03), "head", (0.35, 0.1, 0.2))
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*glow, 7.0))
    for x, _ in SIDES:
        for i in range(3):
            eyes.add(ell(o + V(x * (0.2 + 0.02 * i), 0.13 - 0.06 * i, -0.02 + 0.06 * i), 0.03 - 0.005 * i), "head", glow)
    return m


def byakko():
    """Байкоку, белый тигр: ледяные клыки, колокол и буря в шерсти."""
    j = quadruped(0.92, -0.46, 0.46, 0.18, (0.14, -0.16), (0.18, -0.42))
    j["tail2"] = ("tail", V(0, 1.2, 0.95))
    m = Model("byakko", j, 1.85)
    p = m.pos
    fur, stripe, glow = (0.6, 0.63, 0.7), (0.04, 0.045, 0.08), (0.3, 0.7, 1.0)
    s = m.group("skin", k=0.032, bump=0.003, bump_freq=16)
    beast_trunk(m, s, fur, 1.12, 0)
    beast_legs(m, s, fur, (0.45, 0.48, 0.56), 1.3, 0.1, (0.35, 0.55, 0.7))
    o = p["head"]
    light = (0.8, 0.82, 0.86)
    f0 = m.group("face", "skin", k=0.016, res=0.0085, bump=0.002, bump_freq=22, keep=0.4)
    s.add(ell(o + V(0, 0.05, 0.04), V(0.15, 0.145, 0.14)), "head", fur)
    f0.add(cone(o + V(0, 0.09, -0.02), o + V(0, 0.045, -0.2), 0.105, 0.05), "head", fur)
    f0.add(ell(o + V(0, -0.07, -0.1), V(0.062, 0.035, 0.1)), "head", light, 0.01)
    f0.add(ell(o + V(0, 0.04, -0.235), V(0.034, 0.02, 0.02)), "head", (0.32, 0.12, 0.15), 0.004)
    f0.cut(ell(o + V(0, -0.045, -0.2), V(0.07, 0.013, 0.09)), 0.006)
    nose = m.group("ink", "skin", k=0.004, res=0.0075, keep=0.5)
    eyes = m.group("eyes", res=0.0065, keep=0.6, k=0, glow=(*glow, 7.0))
    fang = m.group("ice", k=0.003, res=0.0085, keep=0.5, glow=(*glow, 0.9))
    for x, e in SIDES:
        f0.add(ell(o + V(x * 0.036, 0.0, -0.19), V(0.045, 0.036, 0.05)), "head", light, 0.012)
        f0.add(cone(o + V(x * 0.02, 0.135, -0.125), o + V(x * 0.115, 0.165, -0.05), 0.024, 0.02), "head", fur, 0.012)
        eyes.add(ell(o + V(x * 0.066, 0.108, -0.122), V(0.03, 0.013, 0.02), basis(V(-x * 0.35, 1, 0))), "head", glow)
        nose.add(cone(o + V(x * 0.035, 0.085, -0.15), o + V(x * 0.105, 0.125, -0.09), 0.011, 0.008), "head", stripe)
        for i in range(3):
            nose.add(cone(o + V(x * (0.09 + 0.012 * i), 0.06 - 0.035 * i, -0.1 + 0.012 * i), o + V(x * (0.15 + 0.008 * i), 0.055 - 0.045 * i, 0.0), 0.011, 0.004), "head", stripe)
            nose.add(cone(o + V(x * 0.008, 0.2 - 0.03 * i, -0.055 - 0.03 * i), o + V(x * (0.075 - 0.01 * i), 0.215 - 0.03 * i, -0.02 - 0.03 * i), 0.01, 0.004), "head", stripe)
        for f in curve([o + V(x * 0.05, -0.02, -0.2), o + V(x * 0.062, -0.14, -0.225), o + V(x * 0.05, -0.25, -0.17)], 0.02, 0.001, 7):
            fang.add(f, "head", (0.7, 0.9, 1.0))
        s.add(ell(o + V(x * 0.115, 0.185, 0.03), V(0.05, 0.055, 0.025)), "head", fur, 0.015)
        nose.add(ell(o + V(x * 0.115, 0.19, 0.008), V(0.03, 0.036, 0.014)), "head", stripe)
        for i in range(5):
            at = o + V(x * (0.13 + 0.01 * i), -0.05 + 0.03 * i, -0.02 + 0.02 * i)
            s.add(cone(at, at + V(x * 0.11, -0.05 + 0.02 * i, 0.08), 0.035, 0.004), "head", fur, 0.02)
        for up, mid in (("thigh", "shin"), ("arm", "fore")):
            for i in range(4):
                t = 0.15 + 0.2 * i
                at = p[up + e] * (1 - t) + p[mid + e] * t
                r = 0.15 - 0.07 * t
                for f in curve([at + V(x * r * np.sin(a) * 0.9, 0.02 * np.sin(i), -r * np.cos(a) * 1.25) for a in np.linspace(0.3, 2.5, 5)], 0.013, 0.004, 5):
                    m.group("stripe", "cloth", k=0.004, res=0.0095, keep=0.3).add(f, up + e, stripe)
    dark = m.group("stripe", "cloth", k=0.004, res=0.0095, keep=0.3)
    for i in range(10):
        t = i / 9
        at = p["chest"] * (1 - t) + p["hips"] * t + V(0, 0, -0.06)
        r, h = np.interp(t, (0, 0.5, 1), (0.205, 0.158, 0.172)), np.interp(t, (0, 0.5, 1), (0.235, 0.175, 0.188))
        b = "chest" if t < 0.3 else "spine" if t < 0.7 else "hips"
        for x, _ in SIDES:
            pts = [at + V(x * r * np.sin(a), h * np.cos(a) - 0.01, 0.035 * np.sin(a * 3 + i)) for a in np.linspace(0.1, 1.5 + 0.4 * (i % 2), 6)]
            for q in curve(pts, 0.021, 0.004, 7):
                dark.add(q, b, stripe)
    for i, f in enumerate(curve([p["hips"] + V(0, 0.08, 0.14), p["tail"], V(0, 0.92, 0.85), p["tail2"], V(0, 1.5, 1.05)], 0.055, 0.035, 18)):
        s.add(f, "tail" if i < 9 else "tail2", stripe if i % 4 == 3 else fur, 0.012)
    rng = np.random.RandomState(5)
    roots = []
    for _ in range(130):
        a, t = rng.uniform(-0.6, np.pi + 0.6), rng.rand()
        at = p["chest"] * (1 - t) + p["head"] * t
        out = V(np.cos(a), np.sin(a), 0.2)
        roots.append((at + out * V(0.15, 0.15, 0.05), out * 0.7 + V(0, 0, 1.0), "neck" if t > 0.4 else "chest"))
    tufts(m, "mane", roots, 0.24, (0.55, 0.62, 0.75), 5, 0.04)
    rope = m.group("rope", "leather", k=0.008, res=0.0105)
    c = p["neck"] + V(0, 0.02, -0.02)
    for i in range(18):
        a = i / 18 * 2 * np.pi
        rope.add(ell(c + V(np.cos(a) * 0.185, np.sin(a) * 0.19, -0.03 * np.sin(a)), V(0.042, 0.033, 0.033), basis(V(-np.sin(a), np.cos(a), 0.5))), "neck", (0.55, 0.08, 0.08))
    bell = m.group("metal", k=0.006, res=0.0095, keep=0.4)
    bell.add(ell(c + V(0, -0.24, 0), 0.062), "neck", (0.75, 0.55, 0.2))
    bell.add(belt(c + V(0, -0.24, 0), 0.064, 0.064, 0.01), "neck", (0.5, 0.35, 0.12))
    bell.cut(box(c + V(0, -0.29, 0), V(0.05, 0.03, 0.008), 0.003), 0.003)
    return m


def gaki():
    """Гаки: вечно голодный обжора с пастью во весь живот."""
    m = Model("gaki", skeleton(sh=0.28, hunch=0.35, arm=1.3, spread=2.1, crouch=0.6), 1.8)
    p = m.pos
    skin, dark, glow = (0.5, 0.4, 0.38), (0.26, 0.18, 0.2), (1.0, 0.5, 0.15)
    s = m.group("skin", k=0.035, bump=0.004, bump_freq=12)
    body(m, s, skin, bulk=1.1, limb=0.95, dark=dark, hands=1.6)
    head(m, s, skin, glow, 1.05, jaw=1.2, ears=0.7, mouth=0.02, teeth=True, eye_size=0.9)
    claws(m, 0.08, 0.01)
    gut = p["spine"] + V(0, -0.03, -0.2)
    s.add(ell(gut, V(0.35, 0.33, 0.31)), "spine", skin, 0.08)
    s.add(ell(p["hips"] + V(0, -0.02, 0.05), V(0.27, 0.2, 0.24)), "hips", skin, 0.06)
    mouth = gut + V(0, 0.0, -0.27)
    s.cut(ell(mouth, V(0.235, 0.135, 0.16)), 0.02)
    inner = m.group("maw", "jelly", k=0.01, res=0.0105, bump=0.004, bump_freq=16)
    for y in (-1, 1):
        lip = [mouth + V(np.sin(a) * 0.25, y * np.cos(a) * 0.15, 0.03 + 0.12 * np.sin(a) ** 2 - 0.03) for a in np.linspace(-1.5, 1.5, 11)]
        for a, b in zip(lip, lip[1:]):
            inner.add(cone(a, b, 0.031, 0.031), "spine", (0.45, 0.12, 0.14))
    tooth = m.group("bone", k=0.004, res=0.0085, keep=0.5)
    for y in (-1, 1):
        for i in range(11):
            a = -1.25 + 0.25 * i
            at = mouth + V(np.sin(a) * 0.235, y * np.cos(a) * 0.13, 0.0 + 0.11 * np.sin(a) ** 2)
            tooth.add(cone(at, at + V(-np.sin(a) * 0.02, -y * (0.13 if i % 2 else 0.09), -0.035), 0.024, 0.002), "spine", BONE)
    for f in curve([mouth + V(0, -0.05, 0.1), mouth + V(0.03, -0.1, -0.13), mouth + V(0.09, -0.27, -0.2), mouth + V(0.03, -0.42, -0.13)], 0.072, 0.022, 12):
        inner.add(f, "spine", (0.6, 0.14, 0.2), 0.03)
    core = m.group("core", k=0.01, res=0.0125, keep=0.35, glow=(*glow, 2.2))
    core.add(ell(gut + V(0, 0, -0.05), V(0.14, 0.09, 0.08)), "spine", glow)
    rng = np.random.RandomState(3)
    for i in range(12):
        a = rng.uniform(0, 2 * np.pi)
        at = p["chest"] + V(np.cos(a) * 0.17, rng.uniform(-0.02, 0.18), 0.05 + np.sin(a) * 0.13)
        s.add(ell(at, rng.uniform(0.025, 0.045)), "chest", np.array(skin) * 1.15, 0.015)
    horns(m, [(0.06, 0.17, -0.03), (0.11, 0.25, -0.05), (0.1, 0.33, -0.09)], 0.026, (0.3, 0.22, 0.2), 1.0)
    chain(m, [p["neck"] + V(np.cos(a) * 0.16, 0.02 - 0.05 * np.sin(-a), np.sin(a) * 0.15) for a in np.linspace(0, 2 * np.pi, 15)], "chest", 0.026)
    for i in range(3):
        trophy(m, p["neck"] + V(-0.1 + 0.1 * i, -0.1 - 0.03 * (i == 1), -0.175), 0.55, "chest")
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.02, 0.02), V(0, 0.38, 0.02), 0.24, 0.31, 9, 0.03, 1.1, 0.2), "skirt", (0.35, 0.28, 0.22))
    for x, e in SIDES:
        wraps(m, p["fore" + e], p["hand" + e], 0.052, 0.045, "fore" + e, (0.5, 0.44, 0.36), 5)
        chain(m, [p["hand" + e] + V(0, 0.03, 0), p["hand" + e] + V(x * 0.05, -0.12, 0.05), p["hand" + e] + V(x * 0.06, -0.28, 0.03)], "hand" + e, 0.022)
    return m


def ryujin():
    """Рюдзин: длинный восточный дракон бури с жемчужиной в лапе."""
    line = [V(0.0, 1.05, 0.25), V(0.2, 0.98, 0.6), V(0.12, 0.92, 1.0), V(-0.2, 0.95, 1.35), V(-0.22, 1.1, 1.75), V(0.08, 1.2, 2.1), V(0.22, 1.12, 2.5), V(0.02, 1.05, 2.9)]
    j = {"hips": (None, V(-0.05, 1.15, -0.1)), "spine": ("hips", V(-0.1, 1.3, -0.4)), "chest": ("spine", V(0.0, 1.45, -0.7)),
         "neck": ("chest", V(0.05, 1.68, -0.98)), "head": ("neck", V(0, 1.78, -1.32))}
    for i, at in enumerate(line):
        j[f"seg{i}"] = ("hips" if i == 0 else f"seg{i - 1}", at)
    for x, e in SIDES:
        j["arm" + e] = ("chest", V(x * 0.16, 1.36, -0.66))
        j["fore" + e] = ("arm" + e, V(x * 0.42, 1.14, -0.6))
        j["hand" + e] = ("fore" + e, V(x * 0.4, 0.98, -0.88))
    m = Model("ryujin", j, 1.7)
    p = m.pos
    hide, belly, gold, bolt = (0.07, 0.3, 0.36), (0.72, 0.62, 0.38), (0.75, 0.56, 0.22), (0.45, 0.85, 1.0)
    s = m.group("skin", k=0.03, res=0.0125, bump=0.003, bump_freq=16)
    path = [("neck", p["head"] + V(0, 0.0, 0.1)), ("neck", p["neck"]), ("chest", p["chest"]), ("spine", p["spine"]), ("hips", p["hips"])]
    path += [(f"seg{i}", at) for i, at in enumerate(line)] + [("seg7", line[-1] + V(-0.1, -0.02, 0.5))]
    n = len(path) - 1
    fat = np.array([0.125, 0.14, 0.175, 0.185, 0.185, 0.18, 0.17, 0.155, 0.14, 0.12, 0.1, 0.075, 0.05, 0.012])
    plates = m.group("belly", "bone", k=0.006, res=0.0115, keep=0.3)
    fin = m.group("fin", "cloth", k=0.004, res=0.0105, keep=0.35)
    spots = []
    rng = np.random.RandomState(8)
    for i in range(n):
        a, b, bone = path[i][1], path[i + 1][1], path[i + 1][0] if i < 4 else path[i][0]
        d = unit(b - a)
        s.add(cone(a, b, fat[i], fat[i + 1]), bone, hide)
        side = unit(np.cross(d, V(0, 1, 0)))
        up = np.cross(side, d)
        q = np.stack([side, d, np.cross(side, d)])
        for k in range(5):
            t = (k + 0.5) / 5
            r = fat[i] * (1 - t) + fat[i + 1] * t
            at = a * (1 - t) + b * t
            plates.add(ell(at - up * r * 0.55, V(r * 0.75, 0.034, r * 0.6), q), bone, np.array(belly) * (0.8 + 0.3 * (k % 2)))
            if r > 0.03:
                fin.add(cone(at + up * r * 0.85, at + up * r * 2.1 + d * 0.13, 0.03, 0.003), bone, (0.75, 0.25, 0.1))
            for w in np.linspace(-1.5, 1.5, 7):
                out = up * np.cos(w) + side * np.sin(w)
                spots.append((at + out * r * 0.97 + d * 0.03 * (int(w * 3) % 2), out, bone))
    scales(m, "scales", spots, 0.036, (0.1, 0.42, 0.48), 8)
    o = p["head"]
    s.add(ell(o + V(0, 0.03, 0.02), V(0.135, 0.12, 0.16)), "head", hide)
    s.add(cone(o + V(0, 0.03, -0.08), o + V(0, 0.0, -0.34), 0.098, 0.07), "head", hide)
    s.add(ell(o + V(0, 0.035, -0.35), V(0.078, 0.052, 0.055)), "head", hide)
    s.add(cone(o + V(0, -0.09, 0.0), o + V(0, -0.145, -0.28), 0.066, 0.045), "head", hide, 0.012)
    s.cut(cone(o + V(0, -0.055, -0.08), o + V(0, -0.075, -0.42), 0.022, 0.034), 0.008)
    tooth = m.group("bone", k=0.004, res=0.0085, keep=0.5)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*bolt, 8.0))
    whisk = m.group("whisker", "bone", k=0.006, res=0.0085, keep=0.5)
    roots = []
    for x, e in SIDES:
        eyes.add(ell(o + V(x * 0.098, 0.082, -0.085), V(0.016, 0.018, 0.03)), "head", bolt)
        s.add(cone(o + V(x * 0.095, 0.115, -0.02), o + V(x * 0.07, 0.115, -0.17), 0.026, 0.016), "head", (0.05, 0.2, 0.25), 0.01)
        for i in range(6):
            z = -0.13 - 0.045 * i
            tooth.add(cone(o + V(x * 0.062, -0.028, z), o + V(x * 0.06, -0.095 - 0.03 * (i == 4), z - 0.004), 0.011, 0.001), "head", BONE)
            tooth.add(cone(o + V(x * 0.046, -0.105 - 0.004 * i, z + 0.02), o + V(x * 0.048, -0.055, z + 0.02), 0.009, 0.001), "head", BONE)
        horn = [o + V(x * 0.075, 0.11, 0.07), o + V(x * 0.15, 0.26, 0.2), o + V(x * 0.17, 0.33, 0.42)]
        for f in curve(horn, 0.034, 0.007, 9):
            tooth.add(f, "head", gold)
        for f in curve([horn[1], horn[1] + V(x * 0.08, 0.11, 0.0), horn[1] + V(x * 0.1, 0.22, 0.06)], 0.02, 0.003, 5):
            tooth.add(f, "head", gold)
        for f in curve([o + V(x * 0.07, 0.04, -0.36), o + V(x * 0.26, 0.1, -0.5), o + V(x * 0.42, -0.06, -0.3), o + V(x * 0.5, 0.05, 0.0), o + V(x * 0.62, -0.02, 0.2)], 0.014, 0.003, 18):
            whisk.add(f, "head", gold)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        s.add(cone(a, f, 0.075, 0.05), "arm" + e, hide)
        s.add(cone(f, w, 0.05, 0.036), "fore" + e, hide)
        for i in range(4):
            t = (i - 1.5) * 0.5
            mid = w + V(np.sin(t) * 0.09, -0.02, -np.cos(t) * 0.09)
            s.add(cone(w, mid, 0.028, 0.022), "hand" + e, hide, 0.01)
            tooth.add(cone(mid, mid + V(np.sin(t) * 0.04, -0.1, -np.cos(t) * 0.05), 0.017, 0.001), "hand" + e, gold)
        for i in range(12):
            a0 = 0.3 + i * 0.2
            roots.append((o + V(x * 0.12 * np.sin(a0), 0.1 * np.cos(a0), 0.1), V(x * np.sin(a0) * 0.8, np.cos(a0) * 0.6, 1.3), "head"))
            roots.append((p["neck"] + V(x * 0.13 * np.sin(a0), 0.13 * np.cos(a0), 0.05), V(x * np.sin(a0) * 0.7, np.cos(a0) * 0.6, 1.2), "neck"))
        for i in range(4):
            roots.append((o + V(x * 0.03 * (i - 1), -0.14, -0.2 + 0.05 * i), V(x * 0.15, -1, 0.35), "head"))
        for i in range(5):
            roots.append((f + V(0, 0.0, 0.03), V(x * 0.4, 0.3 - 0.2 * i, 1), "fore" + e))
    tufts(m, "mane", roots, 0.36, (0.85, 0.3, 0.1), 7, 0.045)
    end = line[-1] + V(-0.1, -0.02, 0.45)
    tufts(m, "mane", [(end, V(np.cos(a) * 0.6, np.sin(a) * 0.6, 1), "seg7") for a in np.linspace(0, 2 * np.pi, 13)[:-1]], 0.4, (0.85, 0.3, 0.1), 8, 0.045)
    pearl = m.group("pearl", k=0.01, res=0.0095, keep=0.5, glow=(*bolt, 5.0))
    pearl.add(ell(p["hand_r"] + V(0, -0.11, -0.05), 0.085), "hand_r", bolt)
    arc = m.group("bolt", k=0.002, res=0.0095, keep=0.5, glow=(*bolt, 5.0))
    for i in range(16):
        k = rng.randint(3, n - 2)
        a, b, bone = path[k][1], path[k + 1][1], path[k][0]
        at = a + (b - a) * rng.rand()
        w = rng.uniform(-1.2, 1.2)
        out = V(np.sin(w), np.cos(w), 0)
        at = at + out * fat[k]
        for q in range(4):
            to = at + unit(b - a) * 0.07 + out * 0.03 + rng.uniform(-0.05, 0.05, 3)
            arc.add(cone(at, to, 0.009 - 0.0015 * q, 0.0075 - 0.0015 * q), bone, bolt)
            at = to
    return m


ALL = [shikigami, nue, onryo, frost_worm, byakko, gaki, ryujin]
