"""Бледный жнец: коса в тумане, всадник на мёртвом коне и ангел из костей."""
import numpy as np

from anatomy import *  # noqa: F403
from anatomy import skull as naked_skull
from gear import chain, feather_wings, wraps
from gear import skull as trophy
from rigs import centaur
from sculpt import V, Model, basis, belt, cone, ell, skirt, unit

SOUL = (0.35, 0.75, 1.0)
SHROUD = (0.24, 0.25, 0.31)
PALE = (0.76, 0.74, 0.68)


def scythe(m, bone, grip, d, length, blade, side=1.0):
    """Коса с позвонками на древке и светящейся кромкой."""
    d = unit(d)
    q = basis(d, (1, 0, 0))
    b = m.group("shaft", "bone", k=0.006, res=0.0095, keep=0.4)
    count = int(length / 0.09)
    for i in range(count):
        at = grip + d * (-length * 0.45 + length * i / count)
        b.add(cone(at, at + d * length / count, 0.021, 0.025), bone, np.array(PALE) * (0.5 + 0.18 * (i % 2)))
    top = grip + d * length * 0.55
    trophy(m, top - d * 0.02, 1.15, bone)
    steel = m.group("steel", "metal", k=0.006, res=0.0105, keep=0.4)
    edge = m.group("edge", k=0.003, res=0.0095, keep=0.5, glow=(*SOUL, 4.0))
    out = q[2] * side
    path = [top, top + d * 0.2 * blade - out * 0.35 * blade, top + d * 0.05 * blade - out * 0.8 * blade, top - d * 0.38 * blade - out * 1.0 * blade]
    pts = [(1 - t) ** 3 * path[0] + 3 * t * (1 - t) ** 2 * path[1] + 3 * t * t * (1 - t) * path[2] + t ** 3 * path[3] for t in np.linspace(0, 1, 19)]
    for i in range(18):
        a, c = pts[i], pts[i + 1]
        along = unit(c - a)
        across = unit(np.cross(along, q[0]))
        if across @ d > 0:
            across = -across
        w = 0.1 * blade * (1 - i / 18) ** 0.6 + 0.006
        steel.add(ell((a + c) / 2 + across * w * 0.5, V(0.012, np.linalg.norm(c - a) * 0.8, w), np.stack([np.cross(along, across), along, across])), bone, (0.42, 0.45, 0.52), 0.01)
        edge.add(cone(a + across * w * 1.42, c + across * (0.1 * blade * (1 - (i + 1) / 18) ** 0.6 + 0.006) * 1.42, 0.009, 0.009), bone, SOUL)
    for i in range(3):
        at = top - d * (0.02 + 0.05 * i)
        steel.add(cone(at, at + out * (0.18 - 0.04 * i) + d * 0.05, 0.022, 0.002), bone, (0.42, 0.45, 0.52))


def wisps(m, count, center, spread, length, bone, seed=1):
    """Души: огоньки с хвостом."""
    g = m.group("souls", k=0.02, res=0.0115, keep=0.4, glow=(*SOUL, 3.5))
    rng = np.random.RandomState(seed)
    for i in range(count):
        a = i / count * 2 * np.pi
        at = center + V(np.cos(a) * spread, rng.uniform(-0.15, 0.15), np.sin(a) * spread)
        g.add(ell(at, 0.036), bone, SOUL)
        for f in curve([at, at + V(-np.sin(a) * 0.5, 0.25, np.cos(a) * 0.5) * length, at + V(-np.sin(a) * 0.7, 0.9, np.cos(a) * 0.7) * length], 0.03, 0.002, 6):
            g.add(f, bone, SOUL)


def reaper_1():
    """Жнец в саване, парит над землёй."""
    m = Model("reaper_1", cape_bones(skeleton(sh=0.23, arm=1.3)), 1.8)
    p = m.pos
    bones_body(m, PALE, 1.0)
    claws(m, 0.08, 0.008, PALE)
    robe(m, SHROUD, (0.16, 0.13, 0.12), bottom=-0.1, wide=0.34, folds=13, rag=0.32, drift=0.2)
    m.groups["cloth"].cut(ell(p["chest"] + V(0, 0.0, -0.2), V(0.08, 0.21, 0.13)), 0.02)
    naked_skull(m, SOUL, 1.12, col=PALE)
    hood(m, SHROUD, 1.22)
    cape(m, (0.17, 0.18, 0.23), 0.5, 1.6, rag=0.5)
    r = m.groups["cloth"]
    rng = np.random.RandomState(4)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        for i in range(8):
            at = f + (w - f) * (0.15 + i * 0.12)
            r.add(cone(at, at + V(x * 0.03, -0.25 - 0.15 * rng.rand(), 0.08), 0.034, 0.004), "fore" + e, np.array(SHROUD) * rng.uniform(0.7, 1.2), 0.02)
        for i in range(4):
            trophy(m, p["arm" + e] + V(x * (-0.05 + 0.05 * i), 0.09 - 0.012 * i, 0.03 - 0.05 * (i % 2)), 0.85, "arm" + e, x * 0.25 * i)
    chain(m, [p["neck"] + V(-0.14, 0.0, -0.08), p["chest"] + V(0, -0.06, -0.2), p["neck"] + V(0.14, 0.0, -0.08)], "chest", 0.026)
    chain(m, [p["hips"] + V(-0.17, 0.08, -0.05), p["hips"] + V(-0.1, -0.2, -0.24), p["hips"] + V(0.16, 0.07, -0.08)], "hips", 0.026)
    lamp = p["hand_l"] + V(0, -0.32, -0.04)
    chain(m, [p["hand_l"] + V(0, -0.08, -0.03), lamp + V(0, 0.12, 0)], "hand_l", 0.018)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    for y, rr in ((0.1, 0.05), (-0.1, 0.062)):
        g.add(belt(lamp + V(0, y, 0), rr, rr, 0.014), "hand_l", (0.3, 0.28, 0.27))
    for i in range(6):
        a = i * np.pi / 3
        g.add(cone(lamp + V(np.cos(a) * 0.052, 0.1, np.sin(a) * 0.052), lamp + V(np.cos(a) * 0.06, -0.1, np.sin(a) * 0.06), 0.007, 0.007), "hand_l", (0.3, 0.28, 0.27))
    souls = m.group("souls", k=0.02, res=0.0115, keep=0.4, glow=(*SOUL, 3.5))
    souls.add(ell(lamp, V(0.036, 0.06, 0.036)), "hand_l", SOUL)
    souls.add(ell(p["chest"] + V(0, 0.0, -0.03), V(0.05, 0.07, 0.04)), "chest", SOUL)
    scythe(m, "hand_r", p["hand_r"] + V(0, -0.07, -0.03), V(-0.1, 1, -0.08), 2.35, 1.0)
    wisps(m, 5, p["hips"] + V(0, -0.45, 0.05), 0.42, 0.25, "hips", 2)
    return m


def dead_horse(m):
    """Полуистлевший конь: рёбра, череп и грива из душ."""
    p = m.pos
    hide, dark = (0.42, 0.42, 0.45), (0.24, 0.24, 0.28)
    s = m.group("skin", k=0.03, res=0.0125, bump=0.005, bump_freq=14)
    s.add(ell(V(0, 1.0, -0.27), V(0.19, 0.24, 0.17)), "hips", hide, 0.05)
    s.add(ell(V(0, 1.03, 0.5), V(0.2, 0.2, 0.22)), "hips", hide, 0.05)
    s.add(cone(V(0, 1.12, -0.3), V(0, 1.12, 0.5), 0.12, 0.12), "hips", dark, 0.05)
    b = m.group("bone", k=0.008, res=0.0095, bump=0.002, bump_freq=20, keep=0.4)
    for i in range(7):
        z = -0.13 + 0.085 * i
        for x, _ in SIDES:
            rib(m, [V(0, 1.18, z), V(x * 0.3, 1.14, z + 0.01), V(x * 0.25, 0.8, z), V(x * 0.03, 0.78, z - 0.02)], 0.02, 0.014, "hips", PALE, 9)
    for i in range(12):
        z = -0.35 + 0.085 * i
        b.add(cone(V(0, 1.2, z), V(0, 1.3, z + 0.04), 0.024, 0.008), "hips", PALE)
    throat = [V(0, 1.14, -0.34), V(0, 1.32, -0.6), V(0, 1.52, -0.78)]
    for f in curve(throat, 0.13, 0.07, 8):
        s.add(f, "hips", hide, 0.03)
    o = V(0, 1.52, -0.82)
    h = m.group("horse_skull", "bone", k=0.014, res=0.0085, keep=0.4)
    h.add(ell(o, V(0.082, 0.09, 0.1)), "hips", PALE)
    h.add(cone(o + V(0, 0.0, -0.05), o + V(0, -0.2, -0.3), 0.07, 0.04), "hips", PALE, 0.02)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*SOUL, 6.0))
    for x, _ in SIDES:
        h.cut(ell(o + V(x * 0.075, 0.0, -0.07), V(0.03, 0.028, 0.034)), 0.006)
        eyes.add(ell(o + V(x * 0.062, 0.0, -0.068), 0.017), "hips", SOUL)
        h.cut(ell(o + V(x * 0.022, -0.2, -0.33), V(0.012, 0.022, 0.03)), 0.004)
        h.add(cone(o + V(x * 0.055, -0.08, -0.02), o + V(x * 0.024, -0.26, -0.25), 0.024, 0.015), "hips", PALE, 0.006)
        for i in range(6):
            t = 0.35 + 0.1 * i
            at = (o + V(0, 0, -0.05)) * (1 - t) + (o + V(0, -0.2, -0.3)) * t
            h.add(cone(at + V(x * 0.034, -0.03, 0.01), at + V(x * 0.032, -0.07, 0.03), 0.01, 0.007), "hips", (0.8, 0.76, 0.62), 0.002)
    for x, e in SIDES:
        for up, mid, low, r in (("thigh", "shin", "foot", 1.2), ("fleg", "fshin", "fhoof", 1.0)):
            a, k, f = p[up + e], p[mid + e], p[low + e]
            s.add(ell(a * 0.75 + k * 0.25, V(0.08, 0.17, 0.1) * r, basis(k - a)), up + e, hide)
            s.add(cone(a, k, 0.075 * r, 0.04), up + e, hide)
            b.add(ell(k, 0.048), mid + e, PALE)
            b.add(cone(k, f, 0.027, 0.024), mid + e, PALE)
            b.add(ell(f + V(0, 0.02, 0), 0.04), low + e, PALE)
            b.add(cone(f + V(0, -0.02, 0), f + V(0, -0.1, -0.025), 0.045, 0.064), low + e, (0.16, 0.16, 0.19))
    souls = m.group("souls", k=0.02, res=0.0115, keep=0.4, glow=(*SOUL, 3.5))
    rng = np.random.RandomState(6)
    for i in range(20):
        t = i / 19
        at = throat[2] * t + V(0, 1.24, -0.36) * (1 - t) + V(rng.uniform(-0.02, 0.02), 0.06, 0.06)
        souls.add(cone(at, at + V(rng.uniform(-0.06, 0.06), 0.1, 0.32) * rng.uniform(0.7, 1.2), 0.034, 0.002), "hips", SOUL)
    for i in range(13):
        at = p["tail"] + V(rng.uniform(-0.04, 0.04), 0, -0.05)
        souls.add(cone(at, at + V(rng.uniform(-0.15, 0.15), rng.uniform(-0.55, -0.1), rng.uniform(0.25, 0.55)), 0.033, 0.002), "tail", SOUL)
    for x, e in SIDES:
        for low in ("foot", "fhoof"):
            for i in range(4):
                a = i * 1.57
                at = p[low + e] + V(np.cos(a) * 0.05, -0.02, np.sin(a) * 0.05)
                souls.add(cone(at, at + V(np.cos(a) * 0.06, 0.13, 0.1), 0.021, 0.002), low + e, SOUL)
    return throat, o


def reaper_2():
    """Всадник на бледном коне."""
    m = Model("reaper_2", centaur(sh=0.25, arm=1.25), 1.8)
    p = m.pos
    bones_body_top(m)
    throat, o = dead_horse(m)
    naked_skull(m, SOUL, 1.18, col=PALE)
    hood(m, SHROUD, 1.28)
    c = m.groups["cloth"]
    c.add(ell(p["chest"] + V(0, 0.05, 0.02), V(0.19, 0.2, 0.13)), "chest", SHROUD)
    c.add(cone(p["chest"], V(0, 1.2, 0.02), 0.145, 0.2), "spine", SHROUD)
    c.cut(ell(p["chest"] + V(0, -0.02, -0.18), V(0.085, 0.2, 0.13)), 0.02)
    rng = np.random.RandomState(8)
    # Саван накрывает круп коня, полы развеваются.
    for i in range(30):
        a = i / 30 * 2 * np.pi
        at = V(np.cos(a) * 0.17, 1.24, 0.08 + np.sin(a) * 0.22)
        ln = rng.uniform(0.4, 0.75)
        for f in curve([at, at + V(np.cos(a) * 0.13, 0.0, np.sin(a) * 0.1 + 0.03), at + V(np.cos(a) * 0.17, -ln, np.sin(a) * 0.14 + 0.13)], 0.062, 0.012, 6):
            c.add(f, "hips", np.array(SHROUD) * rng.uniform(0.75, 1.15), 0.03)
    for i in range(16):
        u = (i - 7.5) / 7.5
        at = p["neck"] + V(u * 0.2, -0.02, 0.12)
        for f in curve([at, at + V(u * 0.14, -0.25, 0.3), at + V(u * 0.3, -0.45 - 0.3 * rng.rand(), 0.75)], 0.055, 0.008, 8):
            c.add(f, "chest", np.array(SHROUD) * rng.uniform(0.6, 1.0), 0.03)
    g = m.group("metal", k=0.008, res=0.0105, keep=0.35)
    iron = (0.34, 0.36, 0.42)
    pauldron(m, iron, 1.5, 3)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        c.add(cone(p["arm" + e], f, 0.074, 0.062), "arm" + e, SHROUD)
        g.add(cone(f, w, 0.052, 0.062), "fore" + e, iron)
        knee = V(x * 0.27, 0.95, -0.2)
        g.add(cone(V(x * 0.14, 1.2, -0.1), knee, 0.085, 0.072), "hips", iron)
        g.add(cone(knee, V(x * 0.27, 0.55, -0.06), 0.066, 0.05), "hips", iron)
        g.add(cone(V(x * 0.27, 0.52, -0.03), V(x * 0.28, 0.5, -0.23), 0.048, 0.03), "hips", iron)
        chain(m, [o + V(x * 0.05, -0.15, -0.16), V(x * 0.14, 1.3, -0.5), V(x * 0.15, 1.28, -0.2)], "hips", 0.02)
        for i in range(3):
            trophy(m, V(x * 0.25, 1.0 - 0.03 * i, 0.22 + 0.14 * i), 0.95, "hips", x * 1.4)
    crown = p["head"] + V(0, 0.24, 0.0)
    for i in range(9):
        a = i / 9 * 2 * np.pi - np.pi / 2
        root = crown + V(np.cos(a) * 0.12, 0, np.sin(a) * 0.13)
        g.add(cone(root, root + V(np.cos(a) * 0.05, 0.2 if i % 2 == 0 else 0.12, np.sin(a) * 0.05), 0.022, 0.002), "head", iron)
    g.add(belt(crown + V(0, 0.0, 0), 0.122, 0.135, 0.018), "head", iron)
    souls = m.groups["souls"]
    souls.add(ell(p["chest"] + V(0, 0.0, -0.04), V(0.055, 0.075, 0.045)), "chest", SOUL)
    scythe(m, "hand_r", p["hand_r"] + V(0, -0.07, -0.03), V(0.02, 0.95, -0.25), 2.3, 1.15)
    m.lighten(0.75)
    return m


def bones_body_top(m):
    """Скелет только до пояса: ноги у всадника конские."""
    whole = m.pos
    m.pos = {**whole, **{n + e: whole["hips"] for n in ("thigh", "shin", "foot") for _, e in SIDES}}
    bones_body(m, PALE, 1.05)
    m.pos = whole


def reaper_3():
    """Ангел смерти: костяные крылья, четыре руки и две косы."""
    j = wing_bones(skeleton(sh=0.29, arm=1.3, spread=1.2), 1.35, 1.25)
    c0 = j["chest"][1]
    for x, e in SIDES:
        a = c0 + V(x * 0.2, 0.02, 0.0)
        j["arm2" + e] = ("chest", a)
        j["fore2" + e] = ("arm2" + e, a + V(x * 0.34, 0.02, -0.08))
        j["hand2" + e] = ("fore2" + e, a + V(x * 0.42, 0.3, -0.32))
    m = Model("reaper_3", j, 1.8)
    p = m.pos
    bones_body(m, PALE, 1.32)
    b = m.groups["bone"]
    for x, e in SIDES:
        for a, f, r in (("arm", "fore", 0.031), ("fore", "hand", 0.026), ("arm2", "fore2", 0.027), ("fore2", "hand2", 0.022)):
            b.add(cone(p[a + e], p[f + e], r, r * 0.8), a + e, PALE)
            b.add(ell(p[a + e], r * 1.6), a + e, PALE)
        w = p["hand2" + e]
        for i in range(5):
            tip = w + V(x * 0.04 * (i - 2), 0.11 - 0.02 * abs(i - 2), -0.05)
            b.add(cone(w, tip, 0.014, 0.011), "hand2" + e, PALE)
            b.add(cone(tip, tip + V(x * 0.012 * (i - 2), 0.09, -0.07), 0.011, 0.002), "hand2" + e, PALE)
    claws(m, 0.11, 0.01, PALE)
    naked_skull(m, SOUL, 1.4, col=PALE)
    horns(m, [(0.05, 0.15, 0.0), (0.2, 0.2, 0.08), (0.27, 0.38, 0.02), (0.16, 0.54, -0.1)], 0.042, (0.4, 0.38, 0.38), 1.4)
    feather_wings(m, (0.62, 0.62, 0.68), (0.2, 0.26, 0.42), 1.5, 3)
    for x, e in SIDES:
        root, wrist = p["wing" + e], p["wing2" + e]
        b.add(cone(root, wrist, 0.062, 0.046), "wing" + e, PALE)
        b.add(ell(wrist, 0.075), "wing2" + e, PALE)
        tip = wrist + V(x * 0.45, 0.18, 0.09)
        b.add(cone(wrist, tip, 0.046, 0.02), "wing2" + e, PALE)
        for i in range(6):
            at = root + (wrist - root) * (0.15 + 0.15 * i)
            b.add(cone(at, at + V(x * 0.03, 0.15, 0.03), 0.026, 0.002), "wing" + e, PALE)
        trophy(m, wrist + V(0, 0.0, -0.07), 1.2, "wing2" + e, x * 0.3)
        for i in range(4):
            trophy(m, p["arm" + e] + V(x * (-0.04 + 0.065 * i), 0.12 - 0.022 * i, 0.03 - 0.06 * (i % 2)), 1.05, "arm" + e, x * 0.3 * i)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, -0.1, 0.18), 0.17, 0.36, 12, 0.035, 1.2, 0.36), "skirt", SHROUD)
    g = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    g.add(belt(p["hips"] + V(0, 0.09, 0), 0.2, 0.175, 0.03), "hips", (0.4, 0.42, 0.5))
    for i in range(5):
        trophy(m, p["hips"] + V(-0.17 + 0.085 * i, 0.07, -0.15 - 0.03 * (2 - abs(i - 2))), 0.75, "hips", (i - 2) * 0.35)
    chain(m, [p["neck"] + V(-0.24, 0, -0.04), p["chest"] + V(0, -0.1, -0.25), p["neck"] + V(0.24, 0, -0.04)], "chest", 0.034)
    halo = m.group("halo", k=0.004, res=0.0115, keep=0.5, glow=(*SOUL, 4.0))
    c = p["head"] + V(0, 0.2, 0.18)
    ring = [c + V(np.cos(a), np.sin(a), 0) * 0.38 for a in np.linspace(0, 2 * np.pi, 41)]
    for a, q in zip(ring, ring[1:]):
        halo.add(cone(a, q, 0.013, 0.013), "head", SOUL)
    for i in range(16):
        d = V(np.cos(i * np.pi / 8), np.sin(i * np.pi / 8), 0)
        halo.add(cone(c + d * 0.38, c + d * (0.62 if i % 4 == 0 else 0.48), 0.022, 0.002), "head", SOUL)
    souls = m.group("souls", k=0.02, res=0.0115, keep=0.4, glow=(*SOUL, 3.5))
    core = p["chest"] + V(0, -0.02, -0.02)
    souls.add(ell(core, V(0.08, 0.105, 0.065)), "chest", SOUL)
    for i in range(8):
        a = i * 0.8
        q = core + V(np.cos(a) * 0.05, 0.03, np.sin(a) * 0.04)
        souls.add(cone(q, q + V(np.cos(a) * 0.05, 0.14 + 0.03 * (i % 3), np.sin(a) * 0.04), 0.034, 0.002), "chest", SOUL)
    for x, e in SIDES:
        scythe(m, "hand" + e, p["hand" + e] + V(0, -0.08, -0.03), V(x * 0.22, 0.85, -0.5), 1.7, 1.05)
        souls.add(ell(p["hand2" + e] + V(0, 0.22, -0.12), 0.055), "hand2" + e, SOUL)
    wisps(m, 7, p["hips"] + V(0, -0.5, 0.1), 0.5, 0.3, "hips", 3)
    m.lighten(0.65)
    return m


ALL = [reaper_3, reaper_2, reaper_1]
