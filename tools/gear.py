"""Снаряжение и украшения, которые делают существ живыми: цепи, черепа, шкуры, перья."""
import numpy as np

from anatomy import BONE, SIDES, STEEL, curve
from sculpt import V, basis, belt, box, cone, ell, unit


def chain(m, points, bone, size=0.02, color=(0.4, 0.38, 0.36)):
    """Цепь по ломаной. bone: имя кости или список имён по звеньям."""
    g = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
    points = [np.asarray(p, float) for p in points]
    links = []
    for a, b in zip(points, points[1:]):
        count = max(int(np.linalg.norm(b - a) / (size * 1.5)), 1)
        links += [(a + (b - a) * i / count, unit(b - a)) for i in range(count)]
    for i, (at, d) in enumerate(links):
        flat = basis(d)[0] if i % 2 else basis(d)[2]
        rot = basis(flat, d)
        name = bone if isinstance(bone, str) else bone[i * len(bone) // len(links)]
        g.add(ell(at, V(size, size * 0.42, size * 0.72), rot), name, color)


def skull(m, at, size, bone, turn=0.0):
    """Трофейный череп, лицом вперёд с поворотом turn."""
    g = m.group("bone", k=0.004, res=0.008, keep=0.5)
    c, s = np.cos(turn), np.sin(turn)
    q = lambda x, y, z: np.asarray(at, float) + V(x * c - z * s, y, x * s + z * c) * size
    g.add(ell(q(0, 0.06, 0), V(0.07, 0.075, 0.085) * size), bone, BONE, 0.02)
    g.add(box(q(0, -0.012, -0.045), V(0.036, 0.03, 0.035) * size, 0.01 * size), bone, BONE, 0.02)
    for x, _ in SIDES:
        g.cut(ell(q(x * 0.03, 0.045, -0.08), V(0.02, 0.021, 0.03) * size), 0.005)
        for i in range(2):
            g.cut(cone(q(x * (0.008 + 0.016 * i), -0.02, -0.09), q(x * (0.008 + 0.016 * i), -0.05, -0.08), 0.003 * size, 0.003 * size), 0.002)
    g.cut(ell(q(0, 0.012, -0.085), V(0.009, 0.014, 0.02) * size), 0.003)


def wraps(m, start, end, r0, r1, bone, color, turns=7, mat="cloth"):
    """Бинты или ремни, намотанные на руку или ногу."""
    g = m.group("wraps_" + mat, mat, k=0.003, res=0.009, keep=0.4)
    d = unit(end - start)
    x, _, z = basis(d)
    steps = turns * 8
    ring = lambda i: start + (end - start) * i / steps + (x * np.cos(i * np.pi / 4) + z * np.sin(i * np.pi / 4)) * (r0 + (r1 - r0) * i / steps)
    for i in range(steps):
        g.add(cone(ring(i), ring(i + 1), 0.0125, 0.0125), bone, np.array(color) * (0.8 + 0.4 * ((i // 8) % 2)))


def strap(m, points, bone, width=0.022, color=(0.2, 0.12, 0.07), studs=True):
    """Кожаный ремень с заклёпками."""
    g = m.group("leather", k=0.01, res=0.0095)
    line = curve(points, width, width, 12)
    for f in line:
        g.add(f, bone, color, 0.008)
    if studs:
        iron = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
        pts = [np.asarray(p, float) for p in points]
        for i in range(5):
            t = (i + 0.5) / 5
            at = pts[0] * (1 - t) ** 2 + pts[1] * 2 * t * (1 - t) + pts[-1] * t * t
            iron.add(ell(at + unit(at * V(1, 0, 1)) * width * 0.9, 0.011), bone, (0.6, 0.52, 0.36))


def tufts(m, name, roots, length, color, seed=1, width=0.03, mat="cloth"):
    """Пряди меха, волос или перьев. roots: список (точка, направление, кость)."""
    g = m.group(name, mat, k=0.01, res=0.0115, keep=0.3)
    rng = np.random.RandomState(seed)
    for at, d, bone in roots:
        d = unit(np.asarray(d, float) + rng.uniform(-0.22, 0.22, 3))
        ln = length * rng.uniform(0.65, 1.3)
        at = np.asarray(at, float)
        mid = at + d * ln * 0.55
        shade = np.array(color) * rng.uniform(0.6, 1.35)
        g.add(cone(at - d * 0.02, mid, width, width * 0.75), bone, shade)
        g.add(cone(mid, at + d * ln + V(0, -ln * 0.22, 0), width * 0.75, 0.002), bone, shade)


def mane(m, count, length, color, seed=2, wide=0.13):
    """Грива вокруг шеи и плеч."""
    n = m.pos["neck"]
    rng = np.random.RandomState(seed)
    roots = []
    for _ in range(count):
        a = rng.uniform(0, 2 * np.pi)
        out = V(np.cos(a), 0, np.sin(a))
        roots.append((n + out * wide * V(1.25, 0, 0.85) + V(0, rng.uniform(-0.05, 0.04), 0), out + V(0, -0.45, 0), "chest"))
    tufts(m, "fur", roots, length, color, seed)


def hair(m, count, length, color, seed=3, size=1.0, back=0.5):
    """Длинные волосы, спадающие назад."""
    o = m.pos["head"]
    rng = np.random.RandomState(seed)
    g = m.group("hair", "cloth", k=0.012, res=0.0095, keep=0.3)
    g.add(ell(o + V(0, 0.125, 0.025) * size, V(0.084, 0.078, 0.09) * size), "head", color)
    for _ in range(count):
        a = rng.uniform(-0.25, np.pi + 0.25)
        root = o + V(np.cos(a) * 0.075, rng.uniform(0.09, 0.17), 0.015 + np.sin(a) * 0.07) * size
        out = V(np.cos(a) * 0.35, 0, np.sin(a) * back)
        ln = length * rng.uniform(0.7, 1.15)
        pts = [root, root + (out * 0.25 + V(0, 0.02, 0)) * ln, root + (out * 0.5 + V(0, -0.5, 0)) * ln, root + (out * 0.55 + V(0, -1.0, 0)) * ln]
        shade = np.array(color) * rng.uniform(0.7, 1.4)
        for i, f in enumerate(curve(pts, 0.017 * size, 0.003, 7)):
            g.add(f, "head" if i < 4 else "chest", shade)


def feather_wings(m, color, tip_color, reach=1.0, rows=3):
    """Птичьи крылья из перьев на костях wing и wing2."""
    g = m.group("feathers", "cloth", k=0.004, res=0.0125, keep=0.18)
    for x, e in SIDES:
        root, wrist = m.pos["wing" + e], m.pos["wing2" + e]
        g.add(cone(root, wrist, 0.05, 0.038), "wing" + e, color)
        hand_tip = wrist + V(x * 0.3, 0.12, 0.06) * reach
        g.add(cone(wrist, hand_tip, 0.038, 0.02), "wing2" + e, color)
        for row in range(rows):
            count = 13 - row * 2
            for i in range(count):
                t = i / (count - 1)
                outer = t > 0.45
                at = root + (wrist - root) * t / 0.45 if not outer else wrist + (hand_tip - wrist) * (t - 0.45) / 0.55
                ang = -1.75 + 1.95 * t
                ln = (0.42 + 0.62 * t) * (1.0 - row * 0.27) * reach
                d = unit(V(x * np.cos(ang), np.sin(ang), 0.12))
                flat = np.stack([unit(np.cross(d, V(0, 0, 1))), d, V(0, 0, 1)])
                mix = np.array(color) * (1 - t) + np.array(tip_color) * t
                g.add(ell(at + d * ln * 0.5 + V(0, 0, -0.022 * row + 0.006 * (i % 2)), V(0.05, ln * 0.54, 0.0135), flat), ("wing2" if outer else "wing") + e, mix * (0.8 + 0.35 * (i % 2) + 0.12 * row))


def plate_trim(m, center, rx, rz, y, bone, color=STEEL, rivets=12):
    """Кант с заклёпками вокруг доспеха."""
    g = m.group("chain", "metal", k=0.003, res=0.0085, keep=0.35)
    g.add(belt(center + V(0, y, 0), rx, rz, 0.012), bone, color)
    for i in range(rivets):
        a = i / rivets * 2 * np.pi
        g.add(ell(center + V(np.cos(a) * rx, y, np.sin(a) * rz), 0.012), bone, np.array(color) * 1.5)
