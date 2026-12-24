"""Часовщик: заводной господин, машина-паук и ходячая башня с курантами."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, plate_trim, strap
from sculpt import V, Model, basis, belt, box, cone, ell, skirt, turned, unit

BRASS = (0.68, 0.46, 0.2)
COPPER = (0.6, 0.3, 0.17)
IRON = (0.3, 0.3, 0.34)
PALE = (0.8, 0.76, 0.66)
GLOW = (0.35, 0.9, 1.0)


def cog(m, at, normal, r, bone, color=BRASS, teeth=12, spokes=5, name="cogs"):
    """Шестерня: обод, зубья, спицы и ось."""
    g = m.group(name, "metal", k=0.004, res=0.0105, keep=0.35)
    rot = basis(np.asarray(normal, float))
    x, y, z = rot
    ring = [at + (x * np.cos(a) + z * np.sin(a)) * r * 0.78 for a in np.linspace(0, 2 * np.pi, 21)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, r * 0.13, r * 0.13), bone, color)
    for i in range(teeth):
        a = i / teeth * 2 * np.pi
        out = x * np.cos(a) + z * np.sin(a)
        g.add(box(at + out * r * 0.95, V(r * 0.1, r * 0.1, r * 0.13), r * 0.03, np.stack([np.cross(y, out), y, out])), bone, color)
    for i in range(spokes):
        a = i / spokes * 2 * np.pi
        g.add(cone(at, at + (x * np.cos(a) + z * np.sin(a)) * r * 0.75, r * 0.075, r * 0.075), bone, np.array(color) * 0.8)
    g.add(ell(at, V(r * 0.22, r * 0.2, r * 0.22), rot), bone, np.array(color) * 1.2)


def dial(m, at, normal, r, bone, hour=1.0, minute=4.0):
    """Светящийся циферблат со стрелками и делениями."""
    rot = basis(np.asarray(normal, float), (0, 1, 0))
    x, y, z = rot
    face = m.group("dial", k=0, res=0.0115, keep=0.5, glow=(0.8, 0.62, 0.34, 0.55))
    face.add(turned(belt(V(0, 0, 0), r, r, 0.018), at, rot), bone, PALE)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    ring = [at + y * 0.012 + (x * np.cos(a) + z * np.sin(a)) * r * 1.05 for a in np.linspace(0, 2 * np.pi, 33)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, r * 0.085, r * 0.085), bone, BRASS)
    dark = m.group("hands", "leather", k=0.0, res=max(0.0065, r * 0.03), keep=0.5)
    for i in range(12):
        a = i / 12 * 2 * np.pi
        out = x * np.cos(a) + z * np.sin(a)
        dark.add(cone(at + y * 0.022 + out * r * 0.72, at + y * 0.022 + out * r * 0.9, r * 0.028, r * 0.028), bone, (0.04, 0.03, 0.03))
    for a, ln, w in ((hour, 0.5, 0.045), (minute, 0.78, 0.032)):
        out = x * np.cos(a) + z * np.sin(a)
        dark.add(cone(at + y * 0.03 - out * r * 0.12, at + y * 0.03 + out * r * ln, r * w, r * w * 0.4), bone, (0.04, 0.03, 0.03))
        dark.add(ell(at + y * 0.03 + out * r * ln * 0.72, r * w * 2.0), bone, (0.04, 0.03, 0.03))


def piston(m, a, b, r, bone):
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    g.add(cone(a, a * 0.45 + b * 0.55, r, r), bone, COPPER)
    g.add(cone(a * 0.5 + b * 0.5, b, r * 0.55, r * 0.55), bone, PALE)
    for t in (0.02, 0.5):
        g.add(ell(a * (1 - t) + b * t, V(r * 1.35, r * 0.5, r * 1.35), basis(b - a)), bone, BRASS)


def mask(m, size, col=PALE):
    """Фарфоровое лицо с моноклем и усами."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    f = m.group("mask", "ice", k=0.012, res=0.007, keep=0.4)
    f.add(ell(q(0, 0.09, 0), V(0.086, 0.115, 0.1) * size), "head", col)
    f.add(ell(q(0, 0.0, -0.04), V(0.042, 0.034, 0.044) * size), "head", col, 0.03)
    f.add(cone(q(0, 0.09, -0.095), q(0, 0.05, -0.12), 0.008 * size, 0.014 * size), "head", col)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*GLOW, 5.0))
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    for x, _ in SIDES:
        f.cut(ell(q(x * 0.037, 0.088, -0.1), V(0.024, 0.019, 0.03) * size), 0.004)
        eyes.add(ell(q(x * 0.036, 0.088, -0.078), V(0.015, 0.013, 0.012) * size), "head", GLOW)
        f.add(cone(q(x * 0.014, 0.118, -0.098), q(x * 0.062, 0.134, -0.075), 0.007 * size, 0.005 * size), "head", (0.12, 0.08, 0.06), 0.002)
        for w in curve([q(x * 0.004, 0.036, -0.112), q(x * 0.05, 0.015, -0.115), q(x * 0.085, 0.02, -0.09), q(x * 0.085, 0.055, -0.095)], 0.0115 * size, 0.003 * size, 8):
            f.add(w, "head", (0.12, 0.08, 0.06), 0.003)
        f.add(cone(q(x * 0.028, 0.0, -0.084), q(x * 0.03, -0.035, -0.06), 0.003 * size, 0.003 * size), "head", (0.1, 0.07, 0.06), 0.002)
    ring = [q(0.037 + np.cos(a) * 0.029, 0.088 + np.sin(a) * 0.029, -0.103) for a in np.linspace(0, 2 * np.pi, 17)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, 0.0055 * size, 0.0055 * size), "head", BRASS)
    chain(m, [q(0.066, 0.088, -0.1), q(0.095, 0.0, -0.05), m.pos["chest"] + V(0.09, 0.12, -0.14)], "head", 0.008 * size, BRASS)


def top_hat(m, size, tilt=0.0):
    o = m.pos["head"] + V(0, 0.185, 0) * size
    up = unit(V(tilt, 1, 0.06))
    rot = basis(up)
    h = m.group("hat", "leather", k=0.008, res=0.009)
    h.add(turned(belt(V(0, 0, 0), 0.17 * size, 0.17 * size, 0.011 * size), o, rot), "head", (0.2, 0.15, 0.17))
    h.add(turned(belt(V(0, 0, 0), 0.108 * size, 0.108 * size, 0.13 * size), o + up * 0.13 * size, rot), "head", (0.2, 0.15, 0.17))
    h.add(turned(belt(V(0, 0, 0), 0.113 * size, 0.113 * size, 0.022 * size), o + up * 0.035 * size, rot), "head", (0.5, 0.14, 0.1))
    cog(m, o + up * 0.08 * size + V(0.075, 0, -0.09) * size, V(0.55, 0, -1), 0.05 * size, "head", BRASS, 9, 4)
    cog(m, o + up * 0.13 * size + V(0.02, 0, -0.11) * size, V(0.1, 0, -1), 0.036 * size, "head", COPPER, 8, 4)


def clock_1():
    """Заводной господин с ключом в спине и стрелками вместо шпаг."""
    m = Model("clock_1", cape_bones(skeleton(sh=0.2, arm=1.2)), 1.8)
    p = m.pos
    coat, vest = (0.25, 0.16, 0.2), (0.48, 0.16, 0.13)
    c = m.group("cloth", k=0.022, res=0.0105, bump=0.003, bump_freq=9)
    c.add(ell(p["chest"] + V(0, 0.04, 0), V(0.18, 0.205, 0.128)), "chest", coat)
    c.add(cone(p["chest"], p["hips"], 0.135, 0.13), "spine", coat)
    c.add(skirt(p["hips"] + V(0, 0.1, 0.02), V(0, 0.4, 0.1), 0.14, 0.24, 8, 0.02, 1.1, 0.05), "skirt", coat)
    c.cut(box(V(0, 0.55, -0.22), V(0.12, 0.5, 0.17), 0.03), 0.02)
    v = m.group("vest", "cloth", k=0.02, res=0.0095)
    v.add(ell(p["chest"] + V(0, 0.0, -0.022), V(0.125, 0.19, 0.115)), "chest", vest)
    v.add(cone(p["chest"] + V(0, -0.05, -0.02), p["hips"] + V(0, 0.02, -0.02), 0.115, 0.12), "spine", vest)
    c.cut(cone(p["neck"] + V(0, 0, -0.17), p["spine"] + V(0, -0.05, -0.17), 0.075, 0.045), 0.015)
    t = m.group("trousers", "cloth", k=0.02, res=0.0105)
    t.add(ell(p["hips"], V(0.135, 0.1, 0.11)), "hips", (0.17, 0.15, 0.18))
    boots = m.group("leather")
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    for x, e in SIDES:
        a, f, w, th, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        c.add(cone(a, f, 0.068, 0.056), "arm" + e, coat)
        c.add(cone(f, f * 0.3 + w * 0.7, 0.055, 0.07), "fore" + e, coat)
        g.add(ell(a + V(x * 0.01, 0.05, 0), V(0.095, 0.03, 0.085)), "arm" + e, BRASS)
        for i in range(9):
            q = a + V(x * 0.075, 0.03, (i - 4) * 0.018)
            g.add(cone(q, q + V(x * 0.025, -0.085, 0), 0.008, 0.005), "arm" + e, BRASS)
        g.add(cone(f * 0.35 + w * 0.65, w, 0.03, 0.026), "fore" + e, COPPER)
        cog(m, f + V(x * 0.055, 0, 0), V(x, 0, 0), 0.062, "fore" + e, BRASS, 10)
        t.add(cone(th, k, 0.082, 0.058), "thigh" + e, (0.17, 0.15, 0.18))
        boots.add(cone(k + V(0, -0.02, 0), an, 0.064, 0.05), "shin" + e, (0.16, 0.1, 0.08))
        boots.add(cone(an + V(0, -0.045, 0.03), an + V(x * 0.02, -0.06, -0.17), 0.05, 0.03), "foot" + e, (0.16, 0.1, 0.08))
        cog(m, k + V(x * 0.05, 0, -0.02), V(x, 0, -0.4), 0.05, "shin" + e, COPPER, 9)
        hand(m, g, x, e, BRASS, 1.15)
        # Стрелки часов вместо шпаг.
        grip = w + V(0, -0.07, -0.03)
        d = unit(V(x * 0.12, 0.35, -1))
        q = basis(d, (1, 0, 0))
        ln = 1.05 if x > 0 else 0.72
        g.add(cone(grip - d * 0.12, grip + d * ln, 0.016, 0.009), "hand" + e, (0.5, 0.5, 0.55))
        for s1 in (-1, 1):
            for fc in curve([grip + d * ln * 0.55, grip + d * ln * 0.66 + q[2] * s1 * 0.12, grip + d * ln * 0.82], 0.013, 0.009, 7):
                g.add(fc, "hand" + e, (0.5, 0.5, 0.55))
        g.add(cone(grip + d * ln * 0.8, grip + d * (ln + 0.16), 0.036, 0.002), "hand" + e, (0.6, 0.6, 0.65))
        g.add(ell(grip - d * 0.13, 0.03), "hand" + e, BRASS)
    s = m.group("skin", "metal", k=0.012, res=0.009)
    s.add(cone(p["neck"] + V(0, -0.06, 0), p["head"] + V(0, 0.03, 0), 0.036, 0.034), "neck", COPPER)
    for i in range(4):
        s.add(ell(p["neck"] * (1 - i / 4) + p["head"] * i / 4, V(0.05, 0.009, 0.05)), "neck", BRASS, 0.003)
    mask(m, 1.12)
    top_hat(m, 1.12, 0.12)
    r = m.group("frill", "cloth", k=0.01, res=0.0095)
    for i in range(3):
        r.add(ell(p["neck"] + V(0, -0.03 - 0.05 * i, -0.105 - 0.012 * i), V(0.05 + 0.008 * i, 0.034, 0.022)), "chest", (0.75, 0.72, 0.66))
    dial(m, p["spine"] + V(0, 0.0, -0.15), V(0, 0.08, -1), 0.078, "spine")
    chain(m, [p["spine"] + V(0.08, 0.0, -0.15), p["spine"] + V(0.12, -0.12, -0.14), p["hips"] + V(0.13, 0.05, -0.09)], "spine", 0.011, BRASS)
    key = p["chest"] + V(0, 0.0, 0.13)
    g.add(cone(key, key + V(0, 0, 0.24), 0.02, 0.02), "chest", BRASS)
    for x in (-1, 1):
        ring = [key + V(x * 0.1 + np.cos(a) * 0.09, np.sin(a) * 0.075, 0.27) for a in np.linspace(0, 2 * np.pi, 17)]
        for a, b in zip(ring, ring[1:]):
            g.add(cone(a, b, 0.02, 0.02), "chest", BRASS)
    for i in range(5):
        g.add(ell(p["chest"] + V(0, 0.05 - 0.05 * i, -0.137 + 0.001 * i), 0.011), "chest" if i < 3 else "spine", BRASS)
    return m


def clock_2():
    """Машина-паук: торс Часовщика на восьми поршневых ногах."""
    j = {"hips": (None, V(0, 0.75, 0.28)), "spine": ("hips", V(0, 0.82, 0.02)), "chest": ("spine", V(0, 1.25, -0.2)),
         "neck": ("chest", V(0, 1.5, -0.23)), "head": ("neck", V(0, 1.59, -0.26)), "tail": ("hips", V(0, 0.8, 0.6))}
    for x, e in SIDES:
        j["arm" + e] = ("chest", V(x * 0.24, 1.42, -0.2))
        j["fore" + e] = ("arm" + e, V(x * 0.42, 1.14, -0.28))
        j["hand" + e] = ("fore" + e, V(x * 0.44, 0.98, -0.6))
    n = 0
    for i in range(4):
        for x, _ in SIDES:
            z = -0.26 + 0.19 * i
            j[f"leg{n}"] = ("spine", V(x * 0.24, 0.72, z))
            j[f"knee{n}"] = (f"leg{n}", V(x * 0.76, 1.12, z + (i - 1.5) * 0.22))
            n += 1
    m = Model("clock_2", j, 1.8)
    p = m.pos
    g = m.group("metal", k=0.006, res=0.0105, keep=0.35)
    g.add(ell(V(0, 0.76, 0.02), V(0.3, 0.18, 0.36)), "spine", IRON)
    g.add(ell(V(0, 0.85, 0.42), V(0.33, 0.3, 0.36)), "hips", COPPER)
    for i in range(5):
        z = 0.2 + 0.11 * i
        r = np.sqrt(max(0.05, 1 - ((z - 0.42) / 0.38) ** 2))
        ring = [V(np.cos(a) * 0.34 * r, 0.85 + np.sin(a) * 0.31 * r, z) for a in np.linspace(0, 2 * np.pi, 25)]
        for a, b in zip(ring, ring[1:]):
            g.add(cone(a, b, 0.02, 0.02), "hips", BRASS)
        for a in ring[::3]:
            g.add(ell(a, 0.028), "hips", PALE)
    dial(m, V(0, 0.92, 0.77), V(0, 0.15, 1), 0.2, "hips", 0.6, 3.6)
    for k in range(8):
        a, b = p[f"leg{k}"], p[f"knee{k}"]
        x = np.sign(a[0])
        foot = V(b[0] + x * 0.3, 0.0, b[2] + (b[2] - a[2]) * 0.5)
        piston(m, a, b, 0.055, f"leg{k}")
        piston(m, a + V(0, -0.09, 0), b * 0.75 + a * 0.25 + V(0, -0.05, 0), 0.028, f"leg{k}")
        cog(m, b, V(0, 0, 1), 0.105, f"knee{k}", BRASS if k % 4 < 2 else COPPER, 10)
        g.add(cone(b, foot, 0.048, 0.012), f"knee{k}", IRON)
        g.add(cone(b * 0.4 + foot * 0.6, foot, 0.036, 0.004), f"knee{k}", BRASS)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.205, 0.215, 0.15)), "chest", COPPER)
    for i in range(5):
        g.add(belt(V(0, 0.92 + 0.055 * i, -0.09 - 0.024 * i), 0.13 + 0.006 * i, 0.12, 0.02), "spine" if i < 3 else "chest", IRON if i % 2 else BRASS)
    chest = p["chest"] + V(0, 0.05, -0.15)
    dial(m, chest, V(0, 0.05, -1), 0.115, "chest", 2.2, 5.2)
    for i, (x, y, r) in enumerate(((-0.15, -0.1, 0.075), (0.15, -0.11, 0.07), (-0.16, 0.16, 0.06), (0.16, 0.15, 0.065), (0.0, -0.17, 0.07))):
        cog(m, p["chest"] + V(x, y, -0.13 + 0.02 * abs(x) * 5), V(x * 1.5, 0, -1), r, "chest", BRASS if i % 2 else COPPER, 10)
    c = m.group("cloth", k=0.02, res=0.0115, bump=0.003, bump_freq=9)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(ell(a + V(x * 0.03, 0.02, 0), V(0.12, 0.1, 0.12)), "arm" + e, BRASS)
        piston(m, a, f, 0.05, "arm" + e)
        cog(m, f, V(x, 0, 0), 0.085, "fore" + e, COPPER, 10)
        piston(m, f, w, 0.045, "fore" + e)
        for i in range(3):
            ang = i * 2.1 + 0.5
            out = V(np.cos(ang) * 0.09, np.sin(ang) * 0.09, 0)
            for q in curve([w, w + out + V(0, 0, -0.1), w + out * 0.9 + V(0, 0, -0.24), w + V(0, 0, -0.33)], 0.03, 0.004, 8):
                g.add(q, "hand" + e, PALE)
        for i in range(3):
            pipe = V(x * (0.09 + 0.08 * i), 1.0, 0.42 + 0.07 * i)
            g.add(cone(pipe, pipe + V(x * 0.06, 0.42 - 0.07 * i, 0.08), 0.042, 0.036), "hips", IRON)
            g.add(ell(pipe + V(x * 0.06, 0.43 - 0.07 * i, 0.08), V(0.058, 0.03, 0.058)), "hips", BRASS)
        for i in range(5):
            at = p["neck"] + V(x * (0.04 + 0.04 * i), -0.03, 0.12)
            c.add(cone(at, at + V(x * 0.09, -0.62 + 0.06 * i, 0.2), 0.04, 0.012), "chest", (0.45, 0.12, 0.1), 0.02)
    g.add(cone(p["neck"] + V(0, -0.06, 0), p["head"] + V(0, 0.04, 0), 0.045, 0.04), "neck", COPPER)
    mask(m, 1.25)
    top_hat(m, 1.25, -0.12)
    m.lighten(0.8)
    steam = m.group("coal", k=0.01, res=0.0115, keep=0.5, glow=(1.0, 0.45, 0.1, 4.0))
    for i in range(7):
        steam.add(box(V(-0.12 + 0.04 * i, 0.72, -0.335 + 0.012 * abs(i - 3)), V(0.011, 0.055, 0.012), 0.005), "spine", (1, 0.45, 0.1))
    return m


def clock_3():
    """Ходячая башня: куранты в груди, колокол и маятник."""
    m = Model("clock_3", skeleton(sh=0.38, arm=1.35, spread=2.1, crouch=0.2), 1.8)
    p = m.pos
    stone, dark = (0.42, 0.38, 0.4), (0.28, 0.25, 0.28)
    g = m.group("stone", k=0.008, res=0.0145, bump=0.006, bump_freq=12, keep=0.32)
    metal = m.group("metal", k=0.006, res=0.0115, keep=0.35)
    c = p["chest"]
    g.add(box(c + V(0, 0.02, 0.02), V(0.31, 0.29, 0.2), 0.03), "chest", stone)
    g.add(box(p["spine"] + V(0, -0.09, 0.01), V(0.24, 0.13, 0.17), 0.03), "spine", dark)
    g.add(box(p["hips"] + V(0, -0.03, 0.0), V(0.27, 0.09, 0.19), 0.03), "hips", stone)
    rng = np.random.RandomState(4)
    for i in range(46):
        x, y = rng.uniform(-0.29, 0.29), rng.uniform(-0.24, 0.27)
        front = i % 2
        g.add(box(c + V(x, y, -0.185 if front else 0.225), V(0.055, 0.028, 0.012), 0.008), "chest", np.array(stone) * rng.uniform(0.8, 1.25), 0.003)
    for x, e in SIDES:
        for z in (-0.17, 0.2):
            col = c + V(x * 0.31, 0, z)
            g.add(cone(col + V(0, -0.27, 0), col + V(0, 0.33, 0), 0.05, 0.045), "chest", stone)
            g.add(cone(col + V(0, 0.33, 0), col + V(0, 0.64, 0), 0.05, 0.003), "chest", (0.2, 0.26, 0.32))
            for i in range(3):
                metal.add(belt(col + V(0, -0.24 + 0.26 * i, 0), 0.062, 0.062, 0.016), "chest", BRASS)
        a, f, w, t, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        g.add(box(a + V(x * 0.08, 0.02, 0), V(0.14, 0.12, 0.15), 0.03), "arm" + e, stone)
        for i in range(4):
            metal.add(cone(a + V(x * 0.1, 0.12, (i - 1.5) * 0.08), a + V(x * (0.14 + 0.02 * i), 0.36, (i - 1.5) * 0.11), 0.03, 0.002), "arm" + e, IRON)
        cog(m, a + V(x * 0.23, 0.0, 0), V(x, 0, 0), 0.13, "arm" + e, BRASS, 12)
        piston(m, a + V(x * 0.05, -0.05, 0), f, 0.075, "arm" + e)
        cog(m, f + V(x * 0.09, 0, 0), V(x, 0, 0), 0.12, "fore" + e, COPPER, 12)
        g.add(box(f * 0.4 + w * 0.6, V(0.1, 0.16, 0.1), 0.03, basis(f - w)), "fore" + e, stone)
        for i in range(2):
            metal.add(turned(belt(V(0, 0, 0), 0.128, 0.128, 0.016), f * (0.72 - 0.5 * i) + w * (0.28 + 0.5 * i), basis(f - w)), "fore" + e, BRASS)
        # Кулаки: в правом молот-колокол, левый сжат.
        metal.add(ell(w + V(0, -0.09, -0.03), V(0.12, 0.12, 0.125)), "hand" + e, IRON)
        for i in range(4):
            metal.add(box(w + V((i - 1.5) * 0.062, -0.13, -0.14), V(0.027, 0.055, 0.04), 0.015), "hand" + e, BRASS)
        piston(m, t, k, 0.095, "thigh" + e)
        cog(m, k + V(x * 0.09, 0, 0), V(x, 0, 0), 0.125, "shin" + e, BRASS, 12)
        g.add(box(k * 0.42 + an * 0.58, V(0.115, 0.17, 0.12), 0.03), "shin" + e, stone)
        g.add(box(an + V(0, -0.045, -0.05), V(0.14, 0.055, 0.2), 0.025), "foot" + e, dark)
        for i in range(3):
            metal.add(cone(an + V((i - 1) * 0.085, -0.05, -0.22), an + V((i - 1) * 0.1, -0.08, -0.32), 0.032, 0.004), "foot" + e, BRASS)
    dial(m, c + V(0, 0.05, -0.2), V(0, 0, -1), 0.21, "chest", 0.9, 5.0)
    for i, (x, y, r) in enumerate(((-0.17, -0.12, 0.09), (0.0, -0.17, 0.1), (0.17, -0.12, 0.085))):
        cog(m, p["spine"] + V(x, y + 0.06, -0.2), V(0, 0, -1), r, "spine", BRASS if i % 2 else COPPER, 12)
    # Маятник качается вместе с тазом.
    metal.add(cone(p["hips"] + V(0, 0.02, -0.22), p["hips"] + V(0, -0.36, -0.24), 0.014, 0.014), "hips", BRASS)
    metal.add(ell(p["hips"] + V(0, -0.42, -0.24), V(0.095, 0.095, 0.03)), "hips", BRASS)
    lit = m.group("core", k=0, res=0.0105, keep=0.5, glow=(*GLOW, 5.0))
    lit.add(ell(p["hips"] + V(0, -0.42, -0.268), V(0.05, 0.05, 0.012)), "hips", GLOW)
    # Голова-колокольня: четыре столба, крыша и лицо под ней.
    o = p["head"]
    mask(m, 1.5)
    for x, _ in SIDES:
        for z in (-0.14, 0.16):
            g.add(cone(o + V(x * 0.175, -0.1, z), o + V(x * 0.175, 0.3, z), 0.032, 0.03), "head", stone)
    g.add(box(o + V(0, 0.32, 0.01), V(0.24, 0.03, 0.22), 0.012), "head", dark)
    g.add(box(o + V(0, -0.08, 0.03), V(0.21, 0.04, 0.17), 0.012), "head", dark)

    def roof(q):
        r = q - (o + V(0, 0.34, 0.01))
        t = np.clip(r[:, 1] / 0.55, 0, 1)
        return np.maximum(np.maximum(np.abs(r[:, 0]), np.abs(r[:, 2])) - 0.23 * (1 - t) ** 1.35, np.maximum(-r[:, 1], r[:, 1] - 0.55)) * 0.75
    slate = m.group("roof", "leather", k=0.004, res=0.0125, bump=0.005, bump_freq=26, keep=0.4)
    slate.add(roof, "head", (0.2, 0.28, 0.36))
    metal.add(cone(o + V(0, 0.8, 0.01), o + V(0, 1.08, 0.01), 0.016, 0.004), "head", BRASS)
    metal.add(ell(o + V(0, 0.9, 0.01), 0.032), "head", BRASS)
    bell = p["hand_r"] + V(0, -0.12, -0.05)
    d = unit(V(0.15, 0.55, -0.85))
    metal.add(cone(bell - d * 0.35, bell + d * 0.72, 0.032, 0.034), "hand_r", (0.26, 0.16, 0.1))
    q = basis(d)
    for i in range(9):
        t = i / 8
        r = 0.085 + 0.13 * t ** 2.2 + 0.03 * np.sin(np.pi * t)
        metal.add(turned(belt(V(0, 0, 0), r, r, 0.036), bell + d * (1.02 - 0.42 * t), q), "hand_r", np.array(BRASS) * (0.85 + 0.2 * (i % 2)), 0.02)
    metal.add(ell(bell + d * 0.53, 0.07), "hand_r", IRON)
    veins(m, GLOW, 4.0, [("arm" + e, [p["arm" + e] + V(x * 0.02, 0.05, -0.155), p["arm" + e] + V(x * 0.09, 0.0, -0.16), p["arm" + e] + V(x * 0.05, -0.08, -0.155)]) for x, e in SIDES], 0.012)
    return m


ALL = [clock_3, clock_2, clock_1]
