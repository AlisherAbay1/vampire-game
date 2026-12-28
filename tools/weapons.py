"""Призванное оружие для вида от первого лица. Рукоять в начале координат, клинок вверх."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, bounded, box, cone, crystal, ell, plate


def _held(name):
    return Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})


def _runes(m, length, width, glow, steps=6):
    """Светящиеся насечки по долу клинка."""
    g = m.group("rune", k=0.0, res=0.004, keep=0.5, glow=glow)
    for i in range(steps):
        y = 0.16 + (length - 0.32) * i / steps
        for x in (-1, 1):
            a = V(x * width * 0.12, y, 0.012)
            b = V(-x * width * 0.2, y + 0.045, 0.012)
            g.add(cone(a, b, 0.004, 0.002), "hand", glow[:3])
            g.add(cone(a * V(1, 1, -1), b * V(1, 1, -1), 0.004, 0.002), "hand", glow[:3])


def _grip_wrap(g, bottom=-0.13, top=0.07, r=0.0165, color=(0.3, 0.05, 0.07)):
    turns = 9
    pts = [V(np.cos(a) * r, bottom + (top - bottom) * a / (2 * np.pi * turns), np.sin(a) * r) for a in np.linspace(0, 2 * np.pi * turns, turns * 8)]
    for a, b in zip(pts, pts[1:]):
        g.add(cone(a, b, 0.0055, 0.0055), "hand", color, 0.002)


def _guard(g, reach, color, droop=0.03):
    for x in (-1, 1):
        for f in curve([V(0, 0.085, 0), V(x * reach * 0.6, 0.085 - droop * 0.2, 0), V(x * reach, 0.085 + droop, 0)], 0.014, 0.004, 7):
            g.add(f, "hand", color, 0.003)
        g.add(ell((x * reach, 0.085 + droop, 0), 0.011), "hand", color, 0.003)


def _blade(name, glow, length, width, steel, trim, reach):
    m = _held(name)
    metal = m.group("metal", k=0.004, res=0.004, keep=0.35)
    m.group("blade", k=0.0, res=0.0055, keep=0.4, glow=glow)
    sword(m, "hand", V(0, 0, 0), V(0, 1, 0), length, width, glow, steel)
    _grip_wrap(metal)
    _guard(metal, reach, trim)
    skull_at = V(0, 0.085, -0.02)
    metal.add(ell(skull_at, (0.02, 0.024, 0.018)), "hand", trim)
    metal.add(ell((0, -0.155, 0), 0.022), "hand", trim)
    metal.add(crystal((0, -0.165, 0), (0, -0.215, 0), 0.014), "hand", trim)
    _runes(m, length, width, (*glow[:3], glow[3] * 1.8))
    return m


def fire_sword():
    return _blade("sword", (1.0, 0.4, 0.06, 4.0), 0.95, 0.056, (0.3, 0.24, 0.26), (0.62, 0.42, 0.14), 0.13)


def black_blade():
    return _blade("black_blade", (0.7, 0.04, 0.12, 1.2), 1.0, 0.085, (0.16, 0.12, 0.15), (0.35, 0.05, 0.08), 0.15)


def eclipse_blade():
    return _blade("eclipse_blade", (1.0, 0.13, 0.05, 5.0), 1.15, 0.09, (0.16, 0.12, 0.15), (0.75, 0.5, 0.2), 0.19)


def spirit_blade():
    """Меч духа-великана: фиолетовое пламя вместо стали."""
    return _blade("spirit_blade", (0.5, 0.16, 1.0, 4.5), 1.35, 0.1, (0.16, 0.11, 0.26), (0.62, 0.5, 0.85), 0.21)


def scythe():
    m = _held("scythe")
    pole = m.group("metal", k=0.004, res=0.0055, keep=0.3)
    for f in curve([V(0, -0.5, 0), V(0.02, 0.2, 0), V(0, 0.95, 0)], 0.017, 0.019, 12):
        pole.add(f, "hand", (0.14, 0.12, 0.13))
    _grip_wrap(pole, -0.12, 0.1, 0.021, (0.12, 0.28, 0.2))
    pole.add(ell((0, 0.95, 0), (0.05, 0.06, 0.045)), "hand", (0.6, 0.57, 0.5))
    for x in (-1, 1):
        pole.add(ell((x * 0.018, 0.955, -0.04), 0.013), "hand", (0.05, 0.05, 0.05))
        pole.add(crystal((x * 0.03, 0.98, 0), (x * 0.07, 1.1, 0), 0.014), "hand", (0.6, 0.57, 0.5))
    edge = m.group("blade", k=0.006, res=0.006, keep=0.4, glow=(0.45, 1.0, 0.7, 2.0))
    for f in curve([V(-0.03, 0.95, 0), V(-0.35, 1.12, 0), V(-0.8, 0.82, 0)], 0.055, 0.004, 14):
        edge.add(f, "hand", (0.45, 1, 0.7))
    return m


def oni_club():
    """Канабо: гранёная железная дубина с шипами."""
    m = _held("oni_club")
    iron = m.group("metal", k=0.005, res=0.0065, bump=0.0015, bump_freq=40, keep=0.35)
    dark, gold = (0.2, 0.2, 0.24), (0.62, 0.44, 0.16)
    iron.add(cone((0, -0.16, 0), (0, 0.16, 0), 0.02, 0.026), "hand", dark)
    iron.add(cone((0, 0.16, 0), (0, 0.98, 0), 0.042, 0.092), "hand", dark)
    iron.add(ell((0, 0.99, 0), (0.09, 0.045, 0.09)), "hand", dark)
    iron.add(ell((0, -0.17, 0), 0.032), "hand", gold)
    _grip_wrap(iron, -0.14, 0.13, 0.026, (0.45, 0.06, 0.05))
    for y in (0.17, 0.5, 0.94):
        r = 0.042 + 0.05 * (y - 0.16) / 0.82
        ring = [V(np.cos(a) * r, y, np.sin(a) * r) for a in np.linspace(0, 2 * np.pi, 21)]
        for a, b in zip(ring, ring[1:]):
            iron.add(cone(a, b, 0.011, 0.011), "hand", gold, 0.002)
    spikes = m.group("bone", k=0.002, res=0.0065, keep=0.5)
    for row in range(7):
        y = 0.27 + row * 0.1
        r = 0.045 + 0.05 * (y - 0.16) / 0.82
        for i in range(8):
            a = 2 * np.pi * (i + 0.5 * (row % 2)) / 8
            out = V(np.cos(a), 0, np.sin(a))
            at = V(0, y, 0) + out * (r - 0.004)
            spikes.add(cone(at, at + out * 0.045, 0.014, 0.002), "hand", (0.6, 0.6, 0.66))
    glow = m.group("rune", k=0.0, res=0.006, keep=0.5, glow=(0.5, 0.6, 1.0, 5.0))
    for i in range(4):
        a = np.pi * i / 2 + 0.4
        for f in curve([V(np.cos(a + t * 1.1) * (0.05 + 0.047 * t), 0.2 + 0.7 * t, np.sin(a + t * 1.1) * (0.05 + 0.047 * t)) for t in np.linspace(0, 1, 5)], 0.006, 0.004, 14):
            glow.add(f, "hand", (0.5, 0.6, 1.0))
    return m


def golden_staff():
    """Посох царя обезьян: красное древко, золотые концы, растёт по желанию хозяина."""
    m = _held("golden_staff")
    pole = m.group("metal", k=0.004, res=0.005, keep=0.3)
    pole.add(cone((0, -0.55, 0), (0, 1.15, 0), 0.02, 0.02), "hand", (0.42, 0.04, 0.05))
    _grip_wrap(pole, -0.12, 0.1, 0.022, (0.2, 0.06, 0.05))
    gold = (0.85, 0.6, 0.18)
    for a, b in ((-0.62, -0.42), (0.98, 1.24)):
        pole.add(cone((0, a, 0), (0, b, 0), 0.032, 0.032), "hand", gold)
        for y in (a, b):
            pole.add(ell((0, y, 0), (0.038, 0.014, 0.038)), "hand", gold)
    glow = m.group("rune", k=0.0, res=0.004, keep=0.5, glow=(1.0, 0.7, 0.2, 3.0))
    for i in range(7):
        y = 0.25 + i * 0.1
        a = i * 1.1
        glow.add(ell((np.cos(a) * 0.02, y, np.sin(a) * 0.02), (0.008, 0.02, 0.008)), "hand", (1, 0.7, 0.2))
    return m


# --- Выкованное из двух: у каждой половины своё свечение, цвет даёт стихия ---

FIRST = (1.0, 0.55, 0.2, 4.0)
SECOND = (0.4, 0.75, 1.0, 4.0)
IRON = (0.31, 0.3, 0.36)
BRASS = (0.62, 0.45, 0.18)
WRAP = (0.24, 0.06, 0.08)


def _forged(name, joints=None, keep=0.3):
    """Железо, украшения и два свечения: первой и второй силы."""
    m = Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0)), **(joints or {})})
    m.blend = 0.004
    iron = m.group("metal", k=0.004, res=0.005, keep=keep)
    first = m.group("first", k=0.0, res=0.0045, keep=0.4, glow=FIRST)
    second = m.group("second", "second", k=0.0, res=0.0045, keep=0.4, glow=SECOND)
    return m, iron, first, second


def _line(g, points, r, bone="hand", color=(1, 1, 1), n=14):
    """Раскалённая кромка или жила вдоль плавной линии."""
    for f in curve([V(*p) for p in points], r, r * 0.6, n):
        g.add(f, bone, color)


def _ring(g, y, r, wide=0.009, color=BRASS, bone="hand"):
    ring = [V(np.cos(a) * r, y, np.sin(a) * r) for a in np.linspace(0, 2 * np.pi, 17)]
    for a, b in zip(ring, ring[1:]):
        g.add(cone(a, b, wide, wide), bone, color, 0.002)


def _shaft(g, low, high, r=0.017):
    g.add(cone((0, low, 0), (0, high, 0), r, r), "hand", (0.13, 0.1, 0.11))
    _grip_wrap(g, -0.13, 0.13, r + 0.003, WRAP)
    for y in (-0.15, 0.15):
        _ring(g, y, r + 0.003)


def _arc(center, r, start, stop, n=16):
    return [(center[0] + np.cos(a) * r, center[1] + np.sin(a) * r) for a in np.radians(np.linspace(start, stop, n))]


def _crescent(center, r, start, stop, wide):
    """Контур полумесяца: толстый посередине, острый на концах."""
    outer = _arc(center, r, start, stop)
    ts = np.linspace(0, 1, 16)
    inner = [(center[0] + np.cos(a) * (r - wide * np.sin(np.pi * t)), center[1] + np.sin(a) * (r - wide * np.sin(np.pi * t)))
             for a, t in zip(np.radians(np.linspace(start, stop, 16)), ts)]
    return outer + inner[::-1][1:-1]


def _smooth(flat, steps=5):
    """Плавная линия через точки контура, края остаются на месте."""
    pts = np.asarray(flat, float)
    ends = np.vstack([2 * pts[0] - pts[1], pts, 2 * pts[-1] - pts[-2]])
    out = [tuple(pts[0])]
    for a, b, c, d in zip(ends, ends[1:], ends[2:], ends[3:]):
        for t in np.linspace(0, 1, steps + 1)[1:]:
            out.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out


def _edge(g, flat, r=0.007, bone="hand"):
    pts = [V(x, y, 0) for x, y in flat]
    for a, b in zip(pts, pts[1:]):
        g.add(cone(a, b, r, r), bone, (1, 1, 1))


def twinblade():
    """Двулезвие: клинок с обоих концов рукояти, у каждого своя стихия."""
    m, iron, first, second = _forged("twinblade")
    _shaft(iron, -0.2, 0.2, 0.019)
    for way, glow in ((1, first), (-1, second)):
        base, tip = 0.2 * way, (1.02 if way > 0 else -0.9)
        edge = _smooth([(0.03, base), (0.056, base + 0.12 * way), (0.04, base + 0.32 * way), (0.058, tip * 0.76), (0.03, tip)])
        back = _smooth([(-0.03, base), (-0.056, base + 0.16 * way), (-0.032, tip * 0.8), (0.03, tip)])
        iron.add(plate(edge + back[::-1][1:], 0.011), "hand", IRON)
        _edge(glow, edge, 0.008)
        _edge(glow, back, 0.005)
        for i in range(5):
            y = base + (tip - base) * (0.15 + 0.13 * i)
            for z in (-1, 1):
                glow.add(cone((-0.012, y, 0.011 * z), (0.014, y + 0.05 * way, 0.011 * z), 0.005, 0.003), "hand", (1, 1, 1))
        _ring(iron, base, 0.034, 0.012)
        for x in (-1, 1):
            iron.add(crystal((x * 0.03, base, 0), (x * 0.1, base + 0.07 * way, 0), 0.016), "hand", BRASS)
    return m


def glaive():
    """Глефа: широкий изогнутый клинок на древке, со спины крюк косы."""
    m, iron, first, second = _forged("glaive")
    _shaft(iron, -0.75, 0.62)
    edge = _smooth([(0.02, 0.6), (0.1, 0.7), (0.17, 0.86), (0.165, 1.04), (0.08, 1.24), (-0.05, 1.36)])
    back = _smooth([(-0.05, 1.36), (-0.015, 1.16), (0.0, 1.0), (-0.035, 0.86), (-0.035, 0.6)], 3)
    iron.add(plate(edge + back[1:], 0.014, 0.22), "hand", IRON)
    _edge(first, edge, 0.009)
    hook = _crescent((-0.03, 0.72), 0.2, 95, 190, 0.05)
    iron.add(plate(hook, 0.01), "hand", IRON)
    _edge(second, _arc((-0.03, 0.72), 0.2, 95, 190), 0.008)
    for i in range(4):
        y = 0.74 + i * 0.1
        for z in (-1, 1):
            second.add(ell((0.035 + 0.01 * i, y, 0.014 * z), (0.011, 0.02, 0.006)), "hand", (1, 1, 1))
    _ring(iron, 0.6, 0.03, 0.014)
    _ring(iron, 0.5, 0.022, 0.008)
    iron.add(crystal((0, -0.72, 0), (0, -0.95, 0), 0.028), "hand", BRASS)
    return m


def cleaver():
    """Колун: клинок, сросшийся с дубиной. Впереди лезвие, на обухе шипы."""
    m, iron, first, second = _forged("cleaver", keep=0.16)
    iron.add(cone((0, -0.24, 0), (0, 0.24, 0), 0.022, 0.026), "hand", (0.13, 0.1, 0.11))
    _grip_wrap(iron, -0.2, 0.18, 0.026, WRAP)
    iron.add(ell((0, -0.26, 0), 0.036), "hand", BRASS)
    edge = _smooth([(0.15, 1.16), (0.24, 1.0), (0.225, 0.66), (0.17, 0.42), (0.06, 0.25)])
    iron.add(plate([(-0.085, 0.25), (-0.1, 0.6), (-0.085, 1.06), (0.0, 1.13)] + edge, 0.03, 0.3), "hand", IRON)
    iron.cut(cone((0.1, 0.98, -0.1), (0.1, 0.98, 0.1), 0.035, 0.035))
    _edge(first, [(0.0, 1.13)] + edge, 0.011)
    for i in range(6):
        y = 0.34 + i * 0.13
        iron.add(cone((-0.08, y, 0), (-0.19, y + 0.03, 0), 0.028, 0.012), "hand", BRASS)
        second.add(cone((-0.16, y + 0.022, 0), (-0.215, y + 0.037, 0), 0.015, 0.002), "hand", (1, 1, 1))
    for z in (-1, 1):
        _line(second, [(-0.03, 0.32, 0.031 * z), (0.06, 0.5, 0.031 * z), (-0.05, 0.7, 0.031 * z), (0.03, 0.98, 0.031 * z)], 0.009)
    _ring(iron, 0.24, 0.04, 0.016)
    return m


def spear():
    """Копьё: листовидное остриё первой силы, крылья второй."""
    m, iron, first, second = _forged("spear")
    _shaft(iron, -0.85, 0.95, 0.016)
    leaf = _smooth([(-0.02, 0.95), (-0.075, 1.1), (-0.045, 1.3), (0.0, 1.55)])
    leaf += [(-x, y) for x, y in leaf[::-1][1:]]
    iron.add(plate(leaf, 0.016, 0.3), "hand", IRON)
    _edge(first, leaf, 0.008)
    for z in (-1, 1):
        _line(first, [(0, 1.0, 0.016 * z), (0, 1.2, 0.017 * z), (0, 1.45, 0.006 * z)], 0.006)
    for x in (-1, 1):
        wing = [(0.0, 0.88), (x * 0.09, 0.93), (x * 0.17, 1.12), (x * 0.115, 1.0), (x * 0.03, 0.97)]
        iron.add(plate(wing, 0.01), "hand", IRON)
        _edge(second, wing[1:4], 0.008)
        _edge(second, [wing[3], wing[4]], 0.005)
    for i in range(3):
        _ring(iron, 0.8 + i * 0.05, 0.022, 0.009)
    for t in np.linspace(0, 4 * np.pi, 34):
        second.add(ell((np.cos(t) * 0.018, 0.26 + t * 0.038, np.sin(t) * 0.018), 0.0065), "hand", (1, 1, 1))
    iron.add(crystal((0, -0.83, 0), (0, -1.0, 0), 0.022), "hand", BRASS)
    return m


def scissors():
    """Ножницы жнеца: две косы на одной оси, половины двигаются отдельно."""
    pivot = (0, 0.3, 0)
    m, iron, first, second = _forged("scissors", {"jaw_a": ("hand", pivot), "jaw_b": ("hand", pivot)})
    iron.add(ell(pivot, (0.045, 0.045, 0.035)), "hand", BRASS)
    for x, bone, glow, z in ((1, "jaw_a", first, 0.011), (-1, "jaw_b", second, -0.011)):
        iron.add(cone((x * -0.05, 0.02, z), (0, 0.3, z), 0.015, 0.02), bone, (0.13, 0.1, 0.11))
        loop = [V(x * -0.075 + np.cos(a) * 0.055, -0.07 + np.sin(a) * 0.09, z) for a in np.linspace(0, 2 * np.pi, 19)]
        for a, b in zip(loop, loop[1:]):
            iron.add(cone(a, b, 0.013, 0.013), bone, BRASS if x > 0 else (0.45, 0.42, 0.45))
        half = [(x * 0.0, 0.24), (x * 0.05, 0.36), (x * 0.09, 0.62), (x * 0.085, 0.9), (x * 0.01, 1.2),
                (x * -0.006, 0.95), (x * -0.006, 0.6), (x * -0.02, 0.36)]
        slab = plate(half, 0.009, 0.3)
        iron.add(_moved(slab, V(0, 0, z)), bone, IRON)
        for a, b in zip(half[4:7], half[5:8]):
            glow.add(cone((a[0], a[1], z), (b[0], b[1], z), 0.008, 0.008), bone, (1, 1, 1))
        for a, b in zip(half[1:4], half[2:5]):
            glow.add(cone((a[0], a[1], z), (b[0], b[1], z), 0.006, 0.006), bone, (1, 1, 1))
    return m


def _moved(f, by):
    def g(p):
        return f(p - by)
    return bounded(g, f.bound[0] + by, f.bound[1])


def _chain(m, iron, root, way, count, step, tag):
    """Звенья на своих костях: в игре цепь гнётся. Возвращает точку, где она кончается."""
    parent = "hand"
    at = np.asarray(root, float)
    for i in range(count):
        bone = f"{tag}{i}"
        m.bones.append(bone)
        m.parent[bone], m.pos[bone] = parent, at.copy()
        middle, side = at + V(0, way * step * 0.5, 0), V(1, 0, 0) if i % 2 == 0 else V(0, 0, 1)
        loop = [middle + side * np.cos(a) * 0.02 + V(0, 1, 0) * np.sin(a) * step * 0.68 for a in np.linspace(0, 2 * np.pi, 13)]
        for a, b in zip(loop, loop[1:]):
            iron.add(cone(a, b, 0.0075, 0.0075), bone, (0.42, 0.4, 0.42), 0.001)
        parent = bone
        at = at + V(0, way * step, 0)
    return at


def flail():
    """Кистень: на цепи шипастый шар дубины, из него растут серпы."""
    m, iron, first, second = _forged("flail")
    iron.add(cone((0, -0.22, 0), (0, 0.24, 0), 0.02, 0.024), "hand", (0.13, 0.1, 0.11))
    _grip_wrap(iron, -0.18, 0.18, 0.024, WRAP)
    iron.add(ell((0, -0.24, 0), 0.034), "hand", BRASS)
    _ring(iron, 0.24, 0.028, 0.012)
    end = _chain(m, iron, (0, 0.26, 0), 1, 9, 0.062, "chain")
    m.bones.append("head")
    m.parent["head"], m.pos["head"] = "chain8", end
    _spiked_ball(iron, first, second, end + V(0, 0.12, 0), "head")
    return m


def _spiked_ball(iron, first, second, center, bone):
    """Груз кистеня: шар с шипами дубины и тремя серпами косы."""
    iron.add(ell(center, 0.105), bone, IRON)
    rng = [(np.cos(a) * np.cos(b), np.sin(b), np.sin(a) * np.cos(b)) for b in (-0.8, 0.0, 0.8) for a in np.linspace(0, 2 * np.pi, 7)[:-1] + b]
    for d in rng:
        d = V(*d)
        iron.add(cone(center + d * 0.09, center + d * 0.15, 0.026, 0.01), bone, BRASS)
        second.add(cone(center + d * 0.135, center + d * 0.185, 0.013, 0.002), bone, (1, 1, 1))
    for i in range(3):
        a = 2 * np.pi * i / 3
        out, up = V(np.cos(a), 0, np.sin(a)), V(0, 1, 0)
        pts = [center + out * 0.08, center + out * 0.3 + up * 0.06, center + out * 0.27 + up * 0.32]
        for f in curve(pts, 0.024, 0.004, 9):
            iron.add(f, bone, IRON)
        for f in curve([p + out * 0.018 for p in pts], 0.011, 0.004, 9):
            first.add(f, bone, (1, 1, 1))


def flail_ball():
    """Тот же груз, когда он летит на цепи отдельно от рукояти."""
    m, iron, first, second = _forged("flail_ball")
    _spiked_ball(iron, first, second, V(0, 0, 0), "hand")
    return m


def moonscythe():
    """Двулуние: серпы на обоих концах древка смотрят в разные стороны."""
    m, iron, first, second = _forged("moonscythe")
    _shaft(iron, -0.72, 0.86, 0.018)
    for way, glow, at in ((1, first, 0.84), (-1, second, -0.7)):
        if way > 0:
            center, start, stop = (0.0, at - 0.3), 40, 165
        else:
            center, start, stop = (0.0, at + 0.3), 220, 345
        # Концы дуги разведены: сверху серп тянется вперёд, снизу назад.
        moon = _crescent((center[0] + 0.16 * way, center[1] + 0.06 * way), 0.36, start - 20 * way, stop, 0.1)
        iron.add(plate(moon, 0.012, 0.25), "hand", IRON)
        _edge(glow, moon[:16], 0.0095)
        iron.add(ell((0, at, 0), (0.04, 0.05, 0.036)), "hand", BRASS)
        glow.add(ell((0, at, 0.03), 0.016), "hand", (1, 1, 1))
        glow.add(ell((0, at, -0.03), 0.016), "hand", (1, 1, 1))
    return m


def maul():
    """Молот: огромная кованая голова, на каждом бойке своя руна."""
    m, iron, first, second = _forged("maul", keep=0.12)
    _shaft(iron, -0.32, 0.86, 0.022)
    iron.add(ell((0, -0.34, 0), 0.038), "hand", BRASS)
    iron.add(box((0, 0.95, 0), (0.19, 0.13, 0.125), 0.02), "hand", IRON)
    for x, glow in ((1, first), (-1, second)):
        iron.add(box((x * 0.235, 0.95, 0), (0.05, 0.16, 0.155), 0.02), "hand", (0.27, 0.25, 0.29))
        iron.add(box((x * 0.13, 0.95, 0), (0.014, 0.142, 0.137), 0.008), "hand", BRASS)
        face = x * 0.287
        for a in np.linspace(0, 2 * np.pi, 9)[:-1]:
            b = a + np.pi / 4
            glow.add(cone((face, 0.95 + np.sin(a) * 0.09, np.cos(a) * 0.09), (face, 0.95 + np.sin(b) * 0.09, np.cos(b) * 0.09), 0.009, 0.009), "hand", (1, 1, 1))
        glow.add(crystal((face - x * 0.02, 0.95, 0), (face + x * 0.07, 0.95, 0), 0.045), "hand", (1, 1, 1))
        for z in (-1, 1):
            _line(glow, [(x * 0.03, 0.86, 0.127 * z), (x * 0.1, 0.96, 0.128 * z), (x * 0.04, 1.05, 0.127 * z)], 0.01)
    iron.add(crystal((0, 1.06, 0), (0, 1.2, 0), 0.035), "hand", BRASS)
    return m


def pillar():
    """Столп: гранёная колонна, которая растёт с каждым ударом."""
    m, iron, first, second = _forged("pillar", keep=0.13)
    iron.add(cone((0, -0.5, 0), (0, 0.24, 0), 0.026, 0.03), "hand", (0.13, 0.1, 0.11))
    _grip_wrap(iron, -0.16, 0.16, 0.031, WRAP)
    for low, high, r in ((-0.72, -0.44, 0.05), (0.24, 1.36, 0.062)):
        for i in range(8):
            a = 2 * np.pi * i / 8
            iron.add(cone((np.cos(a) * r * 0.55, low, np.sin(a) * r * 0.55), (np.cos(a) * r * 0.55, high, np.sin(a) * r * 0.55), r * 0.5, r * 0.5), "hand", IRON)
    for y in (-0.72, -0.45, 0.25, 0.62, 0.99, 1.35):
        _ring(iron, y, 0.056, 0.02)
    for k, glow in ((0, first), (np.pi, second)):
        turns = [V(np.cos(k + t) * 0.064, 0.3 + 1.0 * t / (2.4 * np.pi), np.sin(k + t) * 0.064) for t in np.linspace(0, 2.4 * np.pi, 40)]
        for a, b in zip(turns, turns[1:]):
            glow.add(cone(a, b, 0.011, 0.011), "hand", (1, 1, 1))
    first.add(crystal((0, 1.36, 0), (0, 1.5, 0), 0.05), "hand", (1, 1, 1))
    second.add(crystal((0, -0.72, 0), (0, -0.84, 0), 0.042), "hand", (1, 1, 1))
    return m


def chainstaff():
    """Цеп: три колена посоха на коротких цепях."""
    m, iron, first, second = _forged("chainstaff")
    _shaft(iron, -0.24, 0.24, 0.021)
    for way, tag, glow in ((1, "chain", first), (-1, "tail", second)):
        _ring(iron, 0.24 * way, 0.026, 0.012)
        end = _chain(m, iron, (0, 0.25 * way, 0), way, 3, 0.05, tag)
        bone = "head" if way > 0 else "tail_head"
        m.bones.append(bone)
        m.parent[bone], m.pos[bone] = f"{tag}2", end
        low, high = end + V(0, 0.02 * way, 0), end + V(0, 0.52 * way, 0)
        iron.add(cone(low, high, 0.022, 0.026), bone, (0.13, 0.1, 0.11))
        for share in (0.0, 0.3, 1.0):
            _ring(iron, (low + (high - low) * share)[1], 0.03, 0.013, bone=bone)
        turns = [V(np.cos(t) * 0.027, low[1] + (high[1] - low[1]) * (0.34 + 0.6 * t / (4 * np.pi)), np.sin(t) * 0.027) for t in np.linspace(0, 4 * np.pi, 36)]
        for a, b in zip(turns, turns[1:]):
            glow.add(cone(a, b, 0.0085, 0.0085), bone, (1, 1, 1))
        glow.add(crystal(high, high + V(0, 0.09 * way, 0), 0.032), bone, (1, 1, 1))
    return m


ALL = (golden_staff, fire_sword, black_blade, eclipse_blade, spirit_blade, scythe, oni_club,
       twinblade, glaive, cleaver, spear, scissors, flail, flail_ball, moonscythe, maul, pillar, chainstaff)
