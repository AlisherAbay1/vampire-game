"""Владыка Рассвета: рыцарь солнца, шестикрылый и полуденный титан. И маяк, который зовёт его свиту."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import feather_wings, plate_trim
from sculpt import V, Model, basis, belt, box, cone, ell, plate, skirt, turned, unit

MARBLE = (0.82, 0.77, 0.68)
SHADOWED = (0.5, 0.44, 0.38)
GOLD = (0.86, 0.6, 0.2)
SUN = (1.0, 0.7, 0.22)
WHITE_HOT = (1.0, 0.9, 0.62)
CLOAK = (0.5, 0.07, 0.05)
MAGMA = (0.95, 0.4, 0.07)
COALS = (0.75, 0.16, 0.03)
FACING = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)])


def halo(m, at, r, bone, rays=12, long=1.75, short=1.38, thick=0.06, rim=True):
    """Солнечный венец: обод и лучи через один длиннее."""
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    if rim:
        ring = [at + V(np.cos(a), np.sin(a), 0) * r for a in np.linspace(0, 2 * np.pi, 37)]
        for a, b in zip(ring, ring[1:]):
            g.add(cone(a, b, r * thick, r * thick), bone, GOLD)
    for i in range(rays):
        a = (i + 0.5) / rays * 2 * np.pi
        d = V(np.cos(a), np.sin(a), 0)
        g.add(cone(at + d * r, at + d * r * (long if i % 2 == 0 else short), r * thick * 1.5, 0.002), bone, GOLD)


def ember(m, name="ember", strength=3.5, res=0.0105):
    """Раскалённое нутро, которое видно сквозь щели доспеха."""
    return m.group(name, k=0.02, res=res, keep=0.4, glow=(*SUN, strength))


def helm(m, size, slit=True, crest=True):
    """Глухой шлем с прорезью, из которой бьёт свет."""
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    g = m.group("helm", "metal", k=0.008, res=0.0075, keep=0.4)
    lit = m.group("visor", k=0, res=0.007, keep=0.6, glow=(*WHITE_HOT, 5.0))
    g.add(ell(q(0, 0.1, 0.005), V(0.098, 0.13, 0.115) * size), "head", MARBLE)
    g.add(cone(q(0, 0.06, -0.055), q(0, -0.045, -0.075), 0.072 * size, 0.045 * size), "head", MARBLE)
    g.add(cone(q(0, 0.24, 0.02), q(0, -0.03, -0.122), 0.009 * size, 0.013 * size), "head", GOLD)
    for x, _ in SIDES:
        g.add(ell(q(x * 0.09, 0.05, -0.01), V(0.022, 0.075, 0.07) * size), "head", GOLD)
        g.add(cone(q(x * 0.1, 0.09, 0.0), q(x * 0.17, 0.22, 0.05), 0.022 * size, 0.003 * size), "head", GOLD)
        if slit:
            g.cut(cone(q(x * 0.02, 0.08, -0.135), q(x * 0.088, 0.108, -0.098), 0.021 * size, 0.013 * size), 0.003)
            lit.add(cone(q(x * 0.018, 0.08, -0.101), q(x * 0.074, 0.103, -0.078), 0.016 * size, 0.011 * size), "head", WHITE_HOT)
        for i in range(3):
            g.cut(cone(q(x * (0.018 + 0.013 * i), 0.02, -0.14), q(x * (0.018 + 0.013 * i), -0.03, -0.14), 0.0038 * size, 0.0038 * size), 0.002)
    if crest:
        halo(m, q(0, 0.12, 0.085), 0.155 * size, "head", 13, 1.95, 1.45, 0.055)


def breastplate(m, bulk):
    """Мраморный панцирь с солнцем на груди и золотым кантом."""
    p = m.pos
    c = p["chest"]
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    shell = m.group("shell", "metal", k=0.01, res=0.0105, bump=0.0015, bump_freq=14, keep=0.35)
    shell.add(ell(c + V(0, 0.03, -0.012), V(0.195, 0.205, 0.145) * bulk), "chest", MARBLE)
    for x, _ in SIDES:
        shell.add(ell(c + V(x * 0.078, 0.065, -0.098) * bulk, V(0.085, 0.07, 0.05) * bulk), "chest", MARBLE, 0.016)
    for i in range(4):
        y = p["spine"][1] + 0.07 - 0.062 * i
        shell.add(belt(V(0, y, -0.005), (0.158 - 0.004 * i) * bulk, (0.125 - 0.002 * i) * bulk, 0.034), "spine" if i < 2 else "hips", MARBLE if i % 2 else SHADOWED, 0.003)
        g.add(belt(V(0, y - 0.03, -0.005), (0.163 - 0.004 * i) * bulk, (0.13 - 0.002 * i) * bulk, 0.007), "spine" if i < 2 else "hips", GOLD)
    boss = c + V(0, 0.06, -0.152) * bulk
    lit = ember(m, "sunstone", 4.5, 0.0085)
    lit.add(ell(boss, V(0.042, 0.042, 0.02) * bulk), "chest", WHITE_HOT)
    for i in range(12):
        d = V(np.cos(i * np.pi / 6), np.sin(i * np.pi / 6), 0)
        g.add(cone(boss + d * 0.046 * bulk, boss + d * (0.12 if i % 2 == 0 else 0.085) * bulk + V(0, 0, 0.022), 0.011 * bulk, 0.002), "chest", GOLD)
    plate_trim(m, p["neck"], 0.1 * bulk, 0.095 * bulk, -0.035, "chest", GOLD, 10)


def tassets(m, low=0.45, wide=0.27):
    """Пластины юбки поверх алой ткани."""
    p = m.pos
    m.group("cloth", k=0.015, bump=0.003).add(skirt(p["hips"] + V(0, 0.07, 0), V(0, low, 0), 0.16, wide, 15, 0.016, 1.2, 0.06), "skirt", CLOAK)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    shell = m.group("shell", "metal", k=0.01, res=0.0105, keep=0.35)
    g.add(belt(p["hips"] + V(0, 0.075, 0), 0.178, 0.155, 0.02), "hips", GOLD)
    for i in range(8):
        a = i / 8 * 2 * np.pi + np.pi / 8
        out = V(np.sin(a), 0, -np.cos(a) * 0.86)
        rot = basis(unit(V(0, 1, 0) - out * 0.28), unit(V(out[0], 0, out[2])))
        at = p["hips"] + out * 0.215 + V(0, -0.065, 0)
        shell.add(box(at, V(0.062, 0.125, 0.012), 0.008, rot), "skirt", MARBLE, 0.002)
        g.add(box(at + V(0, -0.118, 0) + out * 0.036, V(0.064, 0.012, 0.016), 0.005, rot), "skirt", GOLD)


def limbs(m, limb=1.0, greaves=True):
    """Наручи, налокотники и поножи."""
    p = m.pos
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    shell = m.group("shell", "metal", k=0.01, res=0.0105, keep=0.35)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        shell.add(cone(a * 0.55 + f * 0.45, f, 0.07 * limb, 0.06 * limb), "arm" + e, MARBLE)
        shell.add(cone(f * 0.85 + w * 0.15, w, 0.07 * limb, 0.055 * limb), "fore" + e, MARBLE)
        g.add(belt(w * 0.94 + f * 0.06, 0.062 * limb, 0.062 * limb, 0.014), "fore" + e, GOLD)
        g.add(ell(f + V(0, 0, 0.045) * limb, V(0.05, 0.055, 0.035) * limb), "fore" + e, GOLD)
        g.add(cone(f + V(0, 0, 0.06) * limb, f + V(x * 0.03, 0.07, 0.19) * limb, 0.03 * limb, 0.002), "fore" + e, GOLD)
        if not greaves:
            continue
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        shell.add(cone(t * 0.5 + k * 0.5, k, 0.098 * limb, 0.076 * limb), "thigh" + e, MARBLE)
        shell.add(cone(k, an + V(0, 0.02, 0), 0.078 * limb, 0.058 * limb), "shin" + e, MARBLE)
        g.add(ell(k + V(0, 0.01, -0.05) * limb, V(0.056, 0.07, 0.04) * limb), "shin" + e, GOLD)
        g.add(cone(k + V(0, 0.05, -0.06) * limb, k + V(0, 0.17, -0.11) * limb, 0.026 * limb, 0.002), "shin" + e, GOLD)
        shell.add(cone(an + V(0, -0.045, 0.03), an + V(x * 0.02, -0.06, -0.17), 0.058 * limb, 0.036 * limb), "foot" + e, MARBLE)
        for i in range(3):
            g.add(belt(k * (0.72 - 0.25 * i) + an * (0.28 + 0.25 * i), (0.074 - 0.005 * i) * limb, (0.074 - 0.005 * i) * limb, 0.009), "shin" + e, GOLD)


def sunblade(m, bone, grip, d, length, width):
    """Клинок из света в золотой крестовине."""
    d = unit(d)
    rot = basis(d, (1, 0, 0))
    side = rot[2]
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    g.add(cone(grip - d * 0.2, grip + d * 0.12, 0.02, 0.022), bone, (0.3, 0.07, 0.05))
    g.add(ell(grip - d * 0.22, 0.042), bone, GOLD)
    hub = grip + d * 0.15
    g.add(turned(belt(V(0, 0, 0), 0.07, 0.07, 0.026), hub, FACING if abs(d[2]) < 0.5 else basis(V(1, 0, 0))), bone, GOLD)
    for s in (-1, 1):
        for f in curve([hub, hub + side * s * 0.15 + d * 0.01, hub + side * s * 0.23 + d * 0.11], 0.027, 0.004, 7):
            g.add(f, bone, GOLD)
    lit = m.group("blade", k=0.0, res=0.0115, keep=0.5, glow=(*WHITE_HOT, 3.2))
    lit.add(crystal_flat(hub + d * 0.03, hub + d * length, width, rot), bone, WHITE_HOT)
    g.add(cone(hub, hub + d * length * 0.5, width * 0.34, width * 0.12), bone, GOLD)


def dawn_1():
    """Рыцарь солнца: мраморные латы, венец лучей, алый плащ и меч из света."""
    m = Model("dawn_1", cape_bones(skeleton(sh=0.27, arm=1.12, spread=1.25)), 1.8)
    p = m.pos
    under = m.group("skin", k=0.02)
    body(m, under, (0.2, 0.15, 0.13), bulk=1.1, limb=1.08, hands=1.25, feet=False, torso=False)
    helm(m, 1.18)
    breastplate(m, 1.14)
    pauldron(m, MARBLE, 1.55, 0)
    tassets(m, 0.42, 0.29)
    limbs(m, 1.12)
    g = m.groups["metal"]
    for x, e in SIDES:
        a = p["arm" + e]
        g.add(belt(a + V(x * 0.05, 0.0, 0), 0.155, 0.16, 0.011), "arm" + e, GOLD)
        for i in range(5):
            t = (i - 2) * 0.42
            root = a + V(x * 0.1, 0.09 - 0.02 * abs(i - 2), np.sin(t) * 0.12)
            g.add(cone(root, root + V(x * (0.13 + 0.05 * (2 - abs(i - 2))), 0.19 - 0.03 * abs(i - 2), np.sin(t) * 0.1), 0.026, 0.002), "arm" + e, GOLD)
    cape(m, CLOAK, 0.52, 1.36, rag=0.1, back=0.17)
    sunblade(m, "hand_r", p["hand_r"] + V(0, -0.07, -0.03), V(0.06, 0.74, -0.62), 1.25, 0.095)
    # Круглый щит, на нём солнце.
    f, w = p["fore_l"], p["hand_l"]
    c = f * 0.35 + w * 0.65 + V(-0.11, 0.0, -0.03)
    rot = basis(unit(V(-1, 0.05, -0.25)))
    shell = m.groups["shell"]
    shell.add(turned(belt(V(0, 0, 0), 0.3, 0.3, 0.02), c, rot), "fore_l", MARBLE, 0.002)
    g.add(turned(belt(V(0, 0, 0), 0.325, 0.325, 0.013), c, rot), "fore_l", SHADOWED)
    out, u, v = rot[1], rot[0], rot[2]
    rim = [c + (u * np.cos(t) + v * np.sin(t)) * 0.318 for t in np.linspace(0, 2 * np.pi, 41)]
    for a, b in zip(rim, rim[1:]):
        g.add(cone(a, b, 0.021, 0.021), "fore_l", GOLD)
    ember(m, "sunstone").add(ell(c + out * 0.026, V(0.085, 0.022, 0.085), rot), "fore_l", WHITE_HOT)
    for i in range(16):
        d = u * np.cos(i * np.pi / 8) + v * np.sin(i * np.pi / 8)
        g.add(cone(c + out * 0.028 + d * 0.095, c + out * 0.022 + d * (0.28 if i % 2 == 0 else 0.19), 0.021, 0.003), "fore_l", GOLD)
    return m


def dawn_2():
    """Шестикрылый: доспех треснул, из шлема льётся свет, в каждой руке по клинку."""
    j = wing_bones(skeleton(sh=0.245, arm=1.2), 1.3, 1.25)
    c = j["chest"][1]
    n = 0
    for x, _ in SIDES:
        for up in (0, 1):
            root = c + V(x * 0.06, 0.05 - 0.15 * up, 0.12)
            j[f"tent{n}"] = ("chest", root)
            j[f"tent{n}b"] = (f"tent{n}", root + V(x * 0.46, (0.1, -0.36)[up], 0.12))
            n += 1
    m = Model("dawn_2", j, 1.8)
    p = m.pos
    lit = ember(m, "ember", 3.0, 0.0115)
    body(m, lit, SUN, bulk=0.96, limb=0.9, dark=SUN, hands=1.15, torso=False)
    helm(m, 1.1, crest=False)
    breastplate(m, 1.0)
    tassets(m, 0.5, 0.24)
    limbs(m, 0.98)
    pauldron(m, MARBLE, 1.2, 0)
    halo(m, p["head"] + V(0, 0.13, 0.15), 0.27, "head", 18, 1.6, 1.28, 0.035)
    # Трещины: свет рвётся из-под панциря.
    veins(m, WHITE_HOT, 5.0, chest_cracks(m, 1.0, 0.158), 0.011)
    white, tip = (0.86, 0.82, 0.75), (0.95, 0.62, 0.2)
    feather_wings(m, white, tip, 1.42, 3)
    plume = m.groups["feathers"]
    n = 0
    for x, _ in SIDES:
        for up in (0, 1):
            root, mid = p[f"tent{n}"], p[f"tent{n}b"]
            end = mid + V(x * 0.46, (0.03, -0.4)[up], 0.05)
            plume.add(cone(root, mid, 0.036, 0.028), f"tent{n}", white)
            plume.add(cone(mid, end, 0.028, 0.01), f"tent{n}b", white)
            for i in range(12):
                t = i / 11
                at = root * (1 - t * 2) + mid * t * 2 if t < 0.5 else mid * (2 - t * 2) + end * (t * 2 - 1)
                ang = (-1.6 + 1.35 * t) if up == 0 else (-2.0 + 0.95 * t)
                d = unit(V(x * np.cos(ang), np.sin(ang), 0.15))
                ln = 0.34 + 0.42 * t
                flat = np.stack([unit(np.cross(d, V(0, 0, 1))), d, V(0, 0, 1)])
                shade = np.array(white) * (1 - t) + np.array(tip) * t
                plume.add(ell(at + d * ln * 0.5 + V(0, 0, 0.007 * (i % 2)), V(0.05, ln * 0.54, 0.0125), flat), f"tent{n}" if t < 0.5 else f"tent{n}b", shade * (0.85 + 0.3 * (i % 2)))
            n += 1
    for x, e in SIDES:
        sunblade(m, "hand" + e, p["hand" + e] + V(0, -0.06, -0.03), V(x * 0.22, 0.35, -0.9), 0.82, 0.062)
    return m


def crack(m, bone, points, width, seed=0):
    """Ломаная трещина в мраморе, на дне её виден жар."""
    lit = m.group("cracks", k=0.004, res=0.0105, keep=0.45, glow=(*WHITE_HOT, 3.0))
    rng = np.random.RandomState(seed)
    line = [np.asarray(points[0], float)]
    for a, b in zip(points, points[1:]):
        for t in (0.33, 0.66, 1.0):
            line.append(np.asarray(a) * (1 - t) + np.asarray(b) * t + rng.uniform(-0.022, 0.022, 3) * (t < 1))
    for i, (a, b) in enumerate(zip(line, line[1:])):
        wide, thin = (width * (1 - 0.6 * k / len(line)) for k in (i, i + 1))
        m.groups["shell"].cut(cone(a, b, wide, thin), 0.002)
        lit.add(cone(a, b, wide * 0.72, thin * 0.72), bone, WHITE_HOT)


def dawn_3():
    """Полуденный титан: пылающее тело в треснувшем мраморе, за спиной солнце, вместо ног пламя."""
    j = skeleton(sh=0.36, arm=1.28, spread=1.2)
    j["disc"] = ("chest", j["chest"][1] + V(0, 0.28, 0.34))
    m = Model("dawn_3", j, 1.8)
    p = m.pos
    core = m.group("core", k=0.035, res=0.013, keep=0.4, glow=(*MAGMA, 1.9))
    hot = m.group("flame", k=0.02, res=0.0125, keep=0.4, glow=(*SUN, 1.8))
    tips = m.group("tips", k=0.02, res=0.0115, keep=0.4, glow=(*COALS, 2.4))
    body(m, core, MAGMA, bulk=1.42, limb=1.3, dark=MAGMA, hands=1.35, legs=False, feet=False)
    # Тело сужается в столб пламени: сверху раскалено, к кончикам остывает.
    hip = p["hips"]
    core.add(cone(hip, V(0, 0.45, 0.06), 0.19, 0.13), "hips", MAGMA, 0.06)
    hot.add(cone(V(0, 0.6, 0.06), V(0, 0.08, 0.14), 0.15, 0.03), "hips", SUN, 0.06)
    for i in range(13):
        a = i / 13 * 2 * np.pi
        out = V(np.cos(a), 0, np.sin(a))
        low = V(0, 0.04 + 0.13 * (i % 3), 0.1)
        tongue = curve([hip + out * 0.15 + V(0, -0.02, 0), hip * 0.5 + out * (0.3 + 0.05 * (i % 2)), low + out * 0.15, low + out * 0.34 + V(0, -0.02, 0.05)], 0.05, 0.003, 9)
        for k, f in enumerate(tongue):
            (hot if k < 2 else core if k < 5 else tips).add(f, "hips", SUN if k < 2 else MAGMA if k < 5 else COALS, 0.02)
    # Лик: пустая маска, за ней свет.
    o = p["head"] + V(0, 0.04, 0)
    size = 1.5
    mask = m.group("helm", "stone", k=0.01, res=0.0085, keep=0.4)
    q = lambda x, y, z: o + V(x, y, z) * size
    core.add(ell(q(0, 0.09, 0.01), V(0.08, 0.11, 0.09) * size), "head", MAGMA)
    mask.add(ell(q(0, 0.085, -0.015), V(0.088, 0.128, 0.1) * size), "head", MARBLE)
    mask.add(cone(q(0, 0.16, -0.1), q(0, 0.05, -0.128), 0.011 * size, 0.016 * size), "head", MARBLE)
    for x, _ in SIDES:
        mask.add(cone(q(x * 0.012, 0.128, -0.108), q(x * 0.07, 0.145, -0.07), 0.013 * size, 0.01 * size), "head", MARBLE)
        mask.add(ell(q(x * 0.05, 0.045, -0.08), V(0.026, 0.03, 0.026) * size), "head", MARBLE)
    mask.cut(ell(q(0, 0.09, 0.09), V(0.12, 0.17, 0.11) * size), 0.01)
    face = m.group("visor", k=0, res=0.008, keep=0.6, glow=(*WHITE_HOT, 5.5))
    for x, _ in SIDES:
        mask.cut(ell(q(x * 0.037, 0.1, -0.115), V(0.027, 0.015, 0.045) * size, basis(V(x * 0.3, 1, 0))), 0.004)
        face.add(ell(q(x * 0.037, 0.1, -0.09), V(0.026, 0.016, 0.014) * size), "head", WHITE_HOT)
        # Слёзы света.
        mask.cut(cone(q(x * 0.04, 0.09, -0.118), q(x * 0.048, -0.02, -0.105), 0.007 * size, 0.003 * size), 0.002)
    mask.cut(ell(q(0, 0.008, -0.11), V(0.034, 0.008, 0.045) * size), 0.003)
    face.add(ell(q(0, 0.008, -0.088), V(0.034, 0.012, 0.014) * size), "head", WHITE_HOT)
    gold = m.group("metal", k=0.004, res=0.0105, keep=0.4)
    gold.add(belt(q(0, 0.185, -0.005), 0.09 * size, 0.1 * size, 0.013 * size), "head", GOLD)
    for i in range(11):
        a = -np.pi * 0.5 + (i - 5) * 0.34
        root = q(np.cos(a) * 0.088, 0.19, np.sin(a) * 0.098)
        tall = (0.3 - 0.026 * abs(i - 5)) * size
        gold.add(cone(root, root + V(np.cos(a) * 0.16, tall, np.sin(a) * 0.1), 0.02 * size, 0.002), "head", GOLD)
    # Треснувший панцирь поверх жара.
    shell = m.group("shell", "stone", k=0.012, res=0.0115, bump=0.002, bump_freq=12, keep=0.35)
    c = p["chest"]
    big = 1.42
    shell.add(ell(c + V(0, 0.03, -0.01), V(0.192, 0.21, 0.142) * big), "chest", MARBLE)
    for x, e in SIDES:
        shell.add(ell(c + V(x * 0.085, 0.075, -0.1) * big, V(0.092, 0.078, 0.052) * big), "chest", MARBLE, 0.014)
        for i in range(3):
            shell.add(ell(p["spine"] + V(x * 0.075, 0.03 - 0.1 * i, -0.13), V(0.068, 0.046, 0.045)), "spine" if i < 2 else "hips", MARBLE if i % 2 else SHADOWED, 0.004)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        shell.add(cone(a * 0.6 + f * 0.4, f * 0.95 + a * 0.05, 0.1, 0.082), "arm" + e, MARBLE)
        shell.add(cone(f * 0.86 + w * 0.14, w, 0.1, 0.076), "fore" + e, MARBLE)
        crack(m, "fore" + e, [f * 0.9 + w * 0.1 + V(0, 0, -0.1), f * 0.5 + w * 0.5 + V(x * 0.03, 0, -0.09), w + V(0, 0, -0.08)], 0.02, 3)
        crack(m, "fore" + e, [f * 0.9 + w * 0.1 + V(x * 0.1, 0, 0), f * 0.45 + w * 0.55 + V(x * 0.09, 0, 0.02)], 0.018, 5)
        crack(m, "arm" + e, [a * 0.6 + f * 0.4 + V(x * 0.09, 0, -0.04), f + V(x * 0.08, 0, -0.05)], 0.02, 7)
        for i in range(3):
            at = a + V(x * (0.05 + 0.045 * i), 0.085 - 0.075 * i, 0)
            shell.add(ell(at, V(0.155 - 0.016 * i, 0.07, 0.165 - 0.014 * i), basis(V(x * -0.45, 1, 0))), "arm" + e, MARBLE if i % 2 == 0 else SHADOWED, 0.004)
            gold.add(cone(at + V(x * 0.06, 0.05, 0), at + V(x * (0.25 + 0.03 * i), 0.26 - 0.1 * i, 0.02), 0.04, 0.003), "arm" + e, GOLD)
        gold.add(belt(w, 0.092, 0.092, 0.02), "fore" + e, GOLD)
        gold.add(belt(f * 0.86 + w * 0.14, 0.108, 0.108, 0.016), "fore" + e, GOLD)
    front = -0.142 * big
    crack(m, "chest", [c + V(0.02, 0.27, front + 0.06), c + V(-0.03, 0.1, front - 0.03), c + V(0.05, -0.06, front - 0.02), c + V(-0.02, -0.25, front + 0.05)], 0.034, 1)
    crack(m, "chest", [c + V(-0.03, 0.1, front - 0.03), c + V(-0.17, 0.02, front), c + V(-0.27, 0.06, front + 0.1)], 0.028, 2)
    crack(m, "chest", [c + V(0.05, -0.03, front - 0.03), c + V(0.17, 0.07, front - 0.02), c + V(0.26, 0.2, front + 0.1)], 0.028, 4)
    crack(m, "chest", [c + V(0.05, -0.08, front), c + V(0.2, -0.14, front + 0.06)], 0.022, 6)
    crack(m, "chest", [c + V(0.05, 0.26, 0.17), c + V(-0.06, 0.05, 0.2), c + V(0.04, -0.2, 0.17)], 0.034, 9)
    hip_line = [(-0.055, 0.07), (0.055, 0.07), (0.062, -0.08), (0.0, -0.17), (-0.062, -0.08)]
    for i in range(8):
        a = (i + 0.5) / 8 * 2 * np.pi
        out = V(np.sin(a), 0, -np.cos(a))
        up = unit(V(0, 1, 0) - out * 0.35)
        rot = np.stack([unit(np.cross(up, out)), up, unit(np.cross(unit(np.cross(up, out)), up))])
        at = hip + out * 0.235 + V(0, -0.05, 0)
        shell.add(turned(plate(np.array(hip_line) * 1.25, 0.016), at, rot), "hips", MARBLE if i % 2 == 0 else SHADOWED, 0.002)
        gold.add(ell(hip + out * 0.232 + V(0, 0.055, 0), 0.032), "hips", GOLD)
    gold.add(belt(hip + V(0, 0.07, 0), 0.212, 0.2, 0.022), "hips", GOLD)
    # Солнце за плечами: диск с лучами, обод и орбита из обломков.
    s = p["disc"]
    disc = m.group("disc", k=0, res=0.0135, keep=0.45, glow=(1.0, 0.5, 0.1, 1.5))
    disc.add(turned(belt(V(0, 0, 0), 0.43, 0.43, 0.016), s, FACING), "disc", MAGMA)
    bright = m.group("rays", k=0.003, res=0.0115, keep=0.45, glow=(*WHITE_HOT, 2.6))
    for r0 in (0.17, 0.3):
        ring = [s + V(np.cos(t), np.sin(t), 0) * r0 for t in np.linspace(0, 2 * np.pi, 33)]
        for a, b in zip(ring, ring[1:]):
            bright.add(cone(a, b, 0.024, 0.024), "disc", SUN)
    for i in range(16):
        d = V(np.cos(i * np.pi / 8), np.sin(i * np.pi / 8), 0)
        bright.add(cone(s + d * 0.17, s + d * (0.42 if i % 2 == 0 else 0.3), 0.024, 0.004), "disc", SUN)
    halo(m, s, 0.47, "disc", 22, 1.7, 1.34, 0.045)
    for i in range(9):
        a = (i + 0.5) / 9 * 2 * np.pi
        d = V(np.cos(a), np.sin(a), 0)
        at = s + d * (0.93 + 0.06 * (i % 2)) + V(0, 0, 0.03)
        side = V(-d[1], d[0], 0)
        shell.add(turned(plate(np.array([(-0.045, -0.09), (0.05, -0.07), (0.065, 0.05), (0.0, 0.12), (-0.06, 0.04)]), 0.026), at, np.stack([side, d, V(0, 0, 1)])), "disc", MARBLE if i % 2 else SHADOWED, 0.002)
    return m


def sun_beacon():
    """Солнечный маяк: мраморный столб, золотые когти и пойманное в них солнце."""
    m = Model("sun_beacon", {"hips": (None, V(0, 0.2, 0)), "spine": ("hips", V(0, 0.7, 0)), "chest": ("spine", V(0, 1.2, 0)), "neck": ("chest", V(0, 1.5, 0)), "head": ("neck", V(0, 1.68, 0))}, 1.9)
    rock = m.group("stone", k=0.008, res=0.0125, bump=0.003, bump_freq=10)
    gold = m.group("metal", k=0.004, res=0.0105, keep=0.4)
    for i in range(3):
        rock.add(belt(V(0, 0.03 + 0.085 * i, 0), 0.42 - 0.085 * i, 0.42 - 0.085 * i, 0.042, 0.01), "hips", np.array(MARBLE) * (1 - 0.1 * (i % 2)))
    # Витой столб из трёх жил.
    for k in range(3):
        line = [V(np.cos(t * 4.5 + k * 2.094) * 0.085, 0.26 + 1.12 * t, np.sin(t * 4.5 + k * 2.094) * 0.085) for t in np.linspace(0, 1, 15)]
        for i, (a, b) in enumerate(zip(line, line[1:])):
            rock.add(cone(a, b, 0.088 - 0.0015 * i, 0.088 - 0.0015 * (i + 1)), "spine" if i < 8 else "chest", MARBLE, 0.006)
    for y, r, bone in ((0.3, 0.2, "hips"), (0.82, 0.19, "spine"), (1.36, 0.2, "chest")):
        gold.add(belt(V(0, y, 0), r, r, 0.022), bone, GOLD)
    orb = V(0, 1.72, 0)
    for k in range(5):
        a = k / 5 * 2 * np.pi
        out = V(np.cos(a), 0, np.sin(a))
        for f in curve([V(0, 1.36, 0) + out * 0.14, V(0, 1.5, 0) + out * 0.42, orb + out * 0.34, orb + out * 0.13 + V(0, 0.33, 0)], 0.04, 0.005, 11):
            gold.add(f, "chest", GOLD)
        gold.add(cone(V(0, 0.28, 0) + out * 0.2, V(0, 0.2, 0) + out * 0.5, 0.035, 0.003), "hips", GOLD)
    lit = ember(m, "orb", 4.0)
    lit.add(ell(orb, 0.17), "head", WHITE_HOT)
    runes = m.group("rune", k=0, res=0.0105, keep=0.45, glow=(*SUN, 4.0))
    for i in range(8):
        a = i / 8 * 2 * np.pi
        out = V(np.sin(a), 0, -np.cos(a))
        runes.add(box(V(0, 0.118, 0) + out * 0.335, V(0.016, 0.02, 0.02), 0.004, basis(V(0, 1, 0), out)), "hips", SUN)
    return m


ALL = [dawn_3, dawn_2, dawn_1, sun_beacon]
