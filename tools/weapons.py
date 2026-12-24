"""Призванное оружие для вида от первого лица. Рукоять в начале координат, клинок вверх."""
import numpy as np

from anatomy import *  # noqa: F403
from sculpt import V, Model, cone, crystal, ell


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


ALL = (golden_staff, fire_sword, black_blade, eclipse_blade, spirit_blade, scythe, oni_club)
