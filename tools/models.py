"""Все модели игры. Запуск: python tools/models.py [имя ...]

Нужны: pip install numpy scipy scikit-image fast-simplification
"""
import os
import sys
from multiprocessing import Pool

import numpy as np

import boss_queen
import boss_shogun
import bosses
import enemies
import night_enemies
from anatomy import *  # noqa: F403
from sculpt import V, Model, basis, belt, box, cone, crystal, ell, skirt, unit

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "models")


# --- Руки вампира для вида от первого лица ---

def arms():
    out = []
    for s, e in ((-1, "l"), (1, "r")):
        for fist in ((False, True) if s > 0 else (False,)):
            name = f"arm_{e}" + ("_grip" if fist else "")
            # Рука вытянута вперёд, запястье в начале координат.
            m = Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
            g = m.group("skin", k=0.014, res=0.0032, bump=0.0006, bump_freq=60, keep=0.2)
            skin, joint = (0.74, 0.68, 0.7), (0.62, 0.53, 0.57)
            nail = m.group("bone", k=0.002, res=0.0024, keep=0.4)
            g.add(cone((0, -0.005, 0.12), (0, 0, 0), 0.036, 0.027), "hand", skin)
            g.add(ell((0, 0, -0.05), (0.042, 0.017, 0.05)), "hand", skin)
            for i in range(4):
                x = (i - 1.5) * 0.021 * s * -1
                ln = (0.9, 1.05, 1.0, 0.8)[i]
                pts = [V(x, 0.004, -0.085)]
                bend = (0.0, 1.2, 2.5) if fist else (0.1, 0.55, 1.0)
                for seg, ang in zip((0.043, 0.03, 0.023), bend):
                    pts.append(pts[-1] + V(x * (0 if fist else 0.25), -np.sin(ang) * seg * ln, -np.cos(ang) * seg * ln))
                g.add(cone(V(x * 0.6, 0.007, -0.02), pts[0], 0.007, 0.0095), "hand", skin, 0.008)
                for q, (a, b) in enumerate(zip(pts, pts[1:])):
                    g.add(cone(a, b, 0.0098 - 0.0012 * q, 0.0088 - 0.0014 * q), "hand", skin, 0.004)
                    g.add(ell(b, 0.0092 - 0.0014 * q), "hand", joint, 0.004)
                d = unit(pts[-1] - pts[-2])
                tip = pts[-1] - d * 0.006
                nail.add(cone(tip, tip + d * 0.02, 0.0062, 0.0042), "hand", (0.16, 0.05, 0.07))
                nail.add(cone(tip + d * 0.02, tip + d * 0.036 + V(0, -0.008, 0), 0.0042, 0.0006), "hand", (0.16, 0.05, 0.07))
            t0 = V(-0.032 * s, -0.004, -0.03)
            t1 = t0 + (V(-0.012 * s, -0.034, -0.028) if fist else V(-0.03 * s, -0.012, -0.03))
            t2 = t1 + (V(0.03 * s, -0.018, -0.012) if fist else V(-0.008 * s, -0.012, -0.034))
            g.add(cone(t0, t1, 0.014, 0.011), "hand", skin)
            g.add(cone(t1, t2, 0.011, 0.0085), "hand", skin, 0.004)
            d = unit(t2 - t1)
            nail.add(cone(t2, t2 + d * 0.028, 0.0064, 0.0008), "hand", (0.16, 0.05, 0.07))
            c = m.group("cloth", k=0.012, res=0.0045, bump=0.0018, bump_freq=26, keep=0.3)
            c.add(cone((0, -0.05, 1.1), (0, -0.004, 0.09), 0.1, 0.052), "hand", (0.09, 0.07, 0.11))
            c.cut(cone((0, 0, 0.1), (0, 0.002, 0.0), 0.042, 0.05), 0.004)
            tr = m.group("metal", k=0.003, res=0.0035, keep=0.3)
            ring = [V(np.cos(a) * 0.054, np.sin(a) * 0.054 - 0.004, 0.088) for a in np.linspace(0, 2 * np.pi, 25)]
            for a, b in zip(ring, ring[1:]):
                tr.add(cone(a, b, 0.006, 0.006), "hand", (0.6, 0.42, 0.16))
            out.append(m)
    m = Model("sword", {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
    m.group("metal", k=0.004, res=0.004, keep=0.3)
    m.group("blade", k=0.0, res=0.0055, keep=0.4, glow=(1.0, 0.4, 0.06, 4.0))
    sword(m, "hand", V(0, 0, 0), V(0, 1, 0), 0.85, 0.052, (1.0, 0.4, 0.06, 4.0), (0.3, 0.24, 0.26))
    out.append(m)
    for name, blade, length, width in (("black_blade", (0.7, 0.04, 0.12, 1.2), 0.95, 0.085), ("eclipse_blade", (1.0, 0.13, 0.05, 5.0), 1.1, 0.085)):
        m = Model(name, {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
        m.group("metal", k=0.004, res=0.004, keep=0.3)
        m.group("blade", k=0.0, res=0.0055, keep=0.4, glow=blade)
        sword(m, "hand", V(0, 0, 0), V(0, 1, 0), length, width, blade, (0.16, 0.12, 0.15))
        out.append(m)
    m = Model("scythe", {"hips": (None, (0, 0, 0)), "hand": ("hips", (0, 0, 0))})
    pole = m.group("metal", k=0.004, res=0.0055, keep=0.3)
    pole.add(cone((0, -0.5, 0), (0, 0.95, 0), 0.016, 0.019), "hand", (0.14, 0.12, 0.13))
    pole.add(ell((0, 0.95, 0), (0.04, 0.05, 0.04)), "hand", (0.45, 0.42, 0.4))
    edge = m.group("blade", k=0.006, res=0.006, keep=0.4, glow=(0.45, 1.0, 0.7, 2.0))
    for f in curve([V(0, 0.95, 0), V(-0.35, 1.12, 0), V(-0.75, 0.85, 0)], 0.055, 0.004, 14):
        edge.add(f, "hand", (0.45, 1, 0.7))
    out.append(m)
    return out


MAKERS = {
    maker.__name__: maker
    for maker in (*boss_shogun.ALL, *boss_queen.ALL, *bosses.ALL, *night_enemies.ALL, *enemies.ALL, arms)
}


def make(name):
    made = MAKERS[name]()
    for m in made if isinstance(made, list) else [made]:
        m.save(OUT)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or list(MAKERS)
    with Pool(4) as pool:
        pool.map(make, names, chunksize=1)
