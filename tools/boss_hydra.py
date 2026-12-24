"""Гидра: с каждой стадией у неё вырастают новые головы."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain
from gear import skull as trophy
from rigs import beast_legs, beast_trunk, long_neck, quadruped, scales, snake_head
from sculpt import V, Model, basis, cone, crystal, ell, unit

LOOKS = {
    1: dict(heads=3, hide=(0.3, 0.42, 0.24), belly=(0.62, 0.6, 0.36), eye=(1.0, 0.75, 0.1), horn=(0.55, 0.48, 0.32), size=1.3),
    2: dict(heads=5, hide=(0.2, 0.33, 0.42), belly=(0.55, 0.62, 0.55), eye=(0.45, 1.0, 0.25), horn=(0.35, 0.6, 0.5), size=1.3),
    3: dict(heads=7, hide=(0.34, 0.16, 0.3), belly=(0.65, 0.45, 0.42), eye=(1.0, 0.2, 0.55), horn=(0.62, 0.55, 0.5), size=1.35),
}


def necks(count, chest):
    """Опорные точки шей веером, средняя выше остальных и держит кость головы."""
    out = []
    for i in range(count):
        u = 0 if count == 1 else (i - (count - 1) / 2) / ((count - 1) / 2)
        rise = 1.12 - 0.42 * abs(u) + 0.1 * (i % 2)
        root = chest + V(u * 0.2, 0.12 - 0.05 * abs(u), -0.12)
        out.append([root, root + V(u * 0.28, 0.42, 0.12), root + V(u * 0.72, rise * 0.86, 0.16),
                    root + V(u * 0.86, rise * 1.18, -0.16), root + V(u * 0.8, rise * 0.95, -0.62 - 0.12 * (1 - abs(u)))])
    return out


def hydra(stage):
    look = LOOKS[stage]
    j = quadruped(0.85, -0.42, 0.5, 0.24, (0.3, -0.1), (0.9, -0.3))
    chest = j["chest"][1]
    lines = necks(look["heads"], chest)
    middle = look["heads"] // 2
    side = 0
    names = []
    for i, line in enumerate(lines):
        half = np.mean(line[1:4], axis=0)
        if i == middle:
            j["neck"], j["head"] = ("chest", line[0]), ("neck", half)
            names.append(("neck", "head"))
        else:
            j[f"tent{side}"], j[f"tent{side}b"] = ("chest", line[0]), (f"tent{side}", half)
            names.append((f"tent{side}", f"tent{side}b"))
            side += 1
    j["tail"], j["tail2"] = ("hips", V(0, 0.8, 0.72)), ("tail", V(0.12, 0.42, 1.25))
    m = Model(f"hydra_{stage}", j, 1.8)
    p = m.pos
    hide, belly, eye = np.array(look["hide"]), np.array(look["belly"]), look["eye"]
    s = m.group("skin", "leather", k=0.045, res=0.0145, bump=0.005, bump_freq=15, keep=0.28)
    beast_trunk(m, s, hide, 1.4, 0)
    s.add(ell(p["chest"] + V(0, 0.05, 0), V(0.34, 0.27, 0.3)), "chest", hide)
    s.add(ell(p["spine"] + V(0, -0.02, 0.05), V(0.29, 0.26, 0.38)), "spine", hide)
    beast_legs(m, s, hide, hide * 0.7, 1.55, 0.11, look["horn"])
    bone = m.group("bone", k=0.004, res=0.01, keep=0.4)
    plates = m.group("belly", "leather", k=0.006, res=0.0125, keep=0.25)
    for line, (low, high) in zip(lines, names):
        big = 1.0 if low == "neck" else 0.86
        face = snake_head(m, s, hide * 1.1, eye, look["size"] * big, True, look["horn"])

        def bite(at, d, _, face=face, high=high):
            face(at, d, high)
        long_neck(m, s, low, line, 0.135 * big, 0.072 * big, hide, lambda at, d, _: None, 16)
        # long_neck раздаёт кости name и nameb, у средней шеи вторая кость это голова.
        for q, prim in enumerate(s.prims):
            if prim[1] == "neckb":
                s.prims[q] = (prim[0], "head", *prim[2:])
        bite(line[-1], unit(line[-1] - line[-2]), None)
        ts = np.linspace(0.06, 0.95, 15)
        path = [sum(c * q for c, q in zip(((1 - t) ** 4, 4 * t * (1 - t) ** 3, 6 * t * t * (1 - t) ** 2, 4 * t ** 3 * (1 - t), t ** 4), line)) for t in ts]
        for k, (a, b) in enumerate(zip(path, path[1:])):
            d = unit(b - a)
            up = unit(np.cross(np.cross(d, V(0, 0.35, 1)), d))
            r = (0.135 - 0.063 * ts[k]) * big
            name = low if ts[k] < 0.5 else high
            plates.add(ell((a + b) / 2 - up * r * 0.55, V(r * 0.72, 0.045, r * 0.6), basis(d, up)), name, belly * (0.85 + 0.25 * (k % 2)))
            bone.add(cone((a + b) / 2 + up * r * 0.8, (a + b) / 2 + up * (r + 0.075 * (1.4 if stage == 3 else 1)) - d * 0.05, r * 0.26, 0.002), name, look["horn"])
    tail = curve([p["tail"] - V(0, 0, 0.2), p["tail"], p["tail2"], p["tail2"] + V(0.0, -0.36, 0.3), p["tail2"] + V(-0.4, -0.3, 0.75)], 0.2, 0.02, 18)
    for i, f in enumerate(tail):
        s.add(f, "tail" if i < 7 else "tail2", hide)
    for i in range(14):
        t = i / 13
        at = (p["chest"] + V(0, 0.3, -0.05)) * (1 - t) + (p["tail"] + V(0, 0.12, 0)) * t
        bone.add(cone(at, at + V(0, 0.18 - 0.08 * t, 0.12), 0.045, 0.003), "chest" if t < 0.3 else "spine" if t < 0.6 else "hips", look["horn"])
    rng = np.random.RandomState(stage)
    spots = []
    for _ in range(110):
        t, a = rng.rand(), rng.uniform(-2.0, 2.0)
        at = p["chest"] * (1 - t) + p["hips"] * t
        out = V(np.sin(a), np.cos(a), 0)
        spots.append((at + out * V(0.29, 0.25, 0), out + V(0, 0.15, 0), "chest" if t < 0.35 else "spine" if t < 0.7 else "hips"))
    scales(m, "scales", spots, 0.055, hide * 1.15, stage)
    if stage >= 2:
        ice = m.group("ice", k=0, res=0.0135, keep=0.45)
        for i in range(12):
            t = i / 11
            x = -1 if i % 2 else 1
            at = p["chest"] * (1 - t) + p["hips"] * t + V(x * 0.16, 0.2, 0)
            ice.add(crystal(at, at + V(x * 0.17, 0.3 - 0.1 * t, 0.1), 0.055), "chest" if t < 0.35 else "spine" if t < 0.7 else "hips", eye)
        for x, e in SIDES:
            chain(m, [p["thigh" + e] + V(x * 0.12, 0.1, -0.1), p["shin" + e] + V(x * 0.08, 0, -0.05), p["foot" + e] + V(x * 0.1, 0.0, 0.12)], "shin" + e, 0.045)
    lines = []
    for x, _ in SIDES:
        for i in range(3 + stage):
            at = p["spine"] + V(x * 0.28, 0.02, -0.36 + 0.15 * i)
            lines.append(("spine", [at, at + V(x * 0.0, -0.09, 0.05), at + V(-x * 0.05, -0.17, 0.0), at + V(-x * 0.11, -0.22, 0.04)]))
    veins(m, eye, 3.0 + stage * 0.7, lines, 0.012)
    if stage == 3:
        for i in range(5):
            trophy(m, p["chest"] + V(-0.24 + 0.12 * i, -0.08 - 0.06 * (2 - abs(i - 2)), -0.31), 1.15, "chest", (i - 2) * 0.3)
        fire = m.group("fire", k=0.02, res=0.0125, keep=0.4, glow=(*eye, 4.0))
        for i in range(24):
            t = i / 23
            at = (p["chest"] + V(rng.uniform(-0.1, 0.1), 0.26, 0)) * (1 - t) + (p["tail"] + V(0, 0.1, 0)) * t
            fire.add(cone(at, at + V(rng.uniform(-0.1, 0.1), 0.26, 0.2) * rng.uniform(0.7, 1.3), 0.042, 0.002), "chest" if t < 0.3 else "spine" if t < 0.6 else "hips", eye)
    m.lighten({1: 1.0, 2: 0.85, 3: 0.68}[stage])
    return m


def hydra_1():
    return hydra(1)


def hydra_2():
    return hydra(2)


def hydra_3():
    return hydra(3)


ALL = [hydra_3, hydra_2, hydra_1]
