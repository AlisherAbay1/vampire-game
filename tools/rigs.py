"""Нечеловеческие тела: четвероногие, змеиные хвосты, кентавры и дополнительные шеи."""
import numpy as np

from anatomy import BONE, SIDES, curve, head, skeleton
from sculpt import V, basis, cone, ell, unit

SEGMENTS = 8


def quadruped(y=0.82, front=-0.42, back=0.42, width=0.15, neck=(0.18, -0.12), face=(0.26, -0.3)):
    """Кости зверя. Передние лапы заданы костями рук, как ждёт походка HOUND."""
    j = {"hips": (None, V(0, y, back)), "spine": ("hips", V(0, y + 0.03, (front + back) / 2 + 0.05)),
         "chest": ("spine", V(0, y + 0.05, front + 0.12)), "neck": ("chest", V(0, y + neck[0], front + neck[1])),
         "head": ("neck", V(0, y + face[0], front + face[1])),
         "tail": ("hips", V(0, y + 0.06, back + 0.16)), "tail2": ("tail", V(0, y + 0.1, back + 0.42))}
    for x, e in SIDES:
        j["thigh" + e] = ("hips", V(x * width, y - 0.03, back))
        j["shin" + e] = ("thigh" + e, V(x * (width + 0.02), y * 0.56, back + 0.13))
        j["foot" + e] = ("shin" + e, V(x * (width + 0.02), 0.12, back + 0.03))
        j["arm" + e] = ("chest", V(x * width, y - 0.03, front + 0.1))
        j["fore" + e] = ("arm" + e, V(x * (width + 0.02), y * 0.52, front + 0.2))
        j["hand" + e] = ("fore" + e, V(x * (width + 0.02), 0.12, front + 0.06))
    return j


def beast_legs(m, g, hide, dark, bulk=1.0, claw=0.06, claw_color=(0.3, 0.24, 0.2), hooves=False):
    p = m.pos
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for _, e in SIDES:
        for up, mid, low, r in (("thigh", "shin", "foot", 1.15), ("arm", "fore", "hand", 1.0)):
            a, k, f = p[up + e], p[mid + e], p[low + e]
            r *= bulk
            g.add(ell(a * 0.65 + k * 0.35, V(0.07, 0.16, 0.1) * r, basis(k - a)), up + e, hide)
            g.add(cone(a, k, 0.075 * r, 0.05 * r), up + e, hide)
            g.add(cone(k, f, 0.048 * r, 0.036 * r), mid + e, dark)
            g.add(ell(k, 0.053 * r), mid + e, dark)
            if hooves:
                b.add(cone(f + V(0, -0.02, 0), f + V(0, -0.1, -0.02), 0.045 * r, 0.062 * r), low + e, claw_color)
                continue
            g.add(ell(f + V(0, -0.055, -0.045), V(0.057, 0.042, 0.088) * r), low + e, dark)
            for i in range(4):
                toe = f + V((i - 1.5) * 0.027 * r, -0.08, -0.115 * r)
                b.add(cone(toe, toe + V(0, -0.03, -claw), 0.013 * r, 0.001), low + e, claw_color)


def beast_trunk(m, g, hide, bulk=1.0, ribs=6):
    p = m.pos
    g.add(ell(p["chest"] + V(0, -0.02, 0), V(0.18, 0.22, 0.27) * bulk), "chest", hide)
    g.add(ell(p["spine"], V(0.14, 0.155, 0.27) * bulk), "spine", hide)
    g.add(ell(p["hips"], V(0.155, 0.17, 0.2) * bulk), "hips", hide)
    g.add(cone(p["chest"] + V(0, 0.08, -0.05), p["head"], 0.13 * bulk, 0.085 * bulk), "neck", hide)
    for i in range(ribs):
        for x, _ in SIDES:
            at = p["spine"] + V(x * 0.135 * bulk, 0.05, -0.2 + 0.075 * i)
            g.add(cone(at, at + V(-x * 0.035, -0.15 * bulk, 0.02), 0.016 * bulk, 0.012 * bulk), "chest" if i < ribs / 2 else "spine", hide, 0.012)


def serpent(sh=0.2, arm=1.1, reach=2.4, extra=None):
    """Торс человека и змеиный хвост: сначала вниз к земле, потом волной назад."""
    j = {k: v for k, v in skeleton(sh=sh, arm=arm).items() if k[:4] not in ("thig", "shin", "foot")}
    line = [V(0, 0.82, 0.04), V(0, 0.42, 0.14)]
    for i in range(SEGMENTS - 2):
        t = i / (SEGMENTS - 3)
        line.append(V(0.34 * np.sin(t * 5.2) * (0.3 + t), 0.16 - 0.1 * t, 0.42 + reach * t * 0.86))
    for i, at in enumerate(line):
        j[f"seg{i}"] = ("hips" if i == 0 else f"seg{i - 1}", at)
    for name, joint in (extra or {}).items():
        j[name] = joint
    return j


def serpent_tail(m, g, back, belly, r=0.17, spikes=None):
    """Чешуйчатый хвост со светлым брюхом и кольцами щитков."""
    p = m.pos
    pts = [p["hips"]] + [p[f"seg{i}"] for i in range(SEGMENTS)]
    end = pts[-1] + V(-0.12, 0.0, 0.42)
    pts.append(end)
    n = len(pts) - 1
    for i in range(n):
        a, b = pts[i], pts[i + 1]
        r0, r1 = r * (1 - (i / n) ** 1.7 * 0.92), r * (1 - ((i + 1) / n) ** 1.7 * 0.92)
        bone = "hips" if i == 0 else f"seg{i - 1}"
        g.add(cone(a, b, r0, max(r1, 0.012)), bone, back, 0.05)
        steps = 5
        along = unit(b - a)
        under = unit(np.cross(np.cross(along, V(0, 0, -1) if abs(along[1]) > 0.7 else V(0, -1, 0)), along))
        for k in range(steps):
            t = (k + 0.5) / steps
            rad = r0 + (r1 - r0) * t
            at = a + (b - a) * t
            g.add(ell(at + under * rad * 0.42, V(rad * 0.82, 0.03, rad * 0.72), basis(along, under)), bone, np.array(belly) * (0.85 + 0.3 * (k % 2)), 0.006)
            if spikes is not None and k % 2 == 0 and rad > 0.05:
                m.group("bone", k=0.004, res=0.008, keep=0.5).add(cone(at - under * rad * 0.85, at - under * (rad * 1.7) + along * 0.06, rad * 0.25, 0.002), bone, spikes)


def scales(m, name, points, size, color, seed=1, mat="bone"):
    """Чешуя. points: (точка, наружу, кость)."""
    g = m.group(name, mat, k=0.004, res=0.0105, keep=0.3)
    rng = np.random.RandomState(seed)
    for at, out, bone in points:
        q = basis(unit(np.asarray(out, float)))
        g.add(ell(at, V(size, size * 0.35, size * 1.15), q), bone, np.array(color) * rng.uniform(0.7, 1.3))


def centaur(sh=0.22, arm=1.15):
    """Торс на лошадином теле, ноги ждёт походка CENTAUR."""
    up = skeleton(sh=sh, arm=arm)
    shift = V(0, 0.28, -0.36)
    j = {"hips": (None, V(0, 0.98, 0.1)), "spine": ("hips", V(*up["spine"][1]) + shift)}
    for name in ("chest", "neck", "head", "arm_l", "fore_l", "hand_l", "arm_r", "fore_r", "hand_r"):
        j[name] = (up[name][0], up[name][1] + shift)
    j["tail"] = ("hips", V(0, 1.08, 0.72))
    for x, e in SIDES:
        j["fleg" + e] = ("hips", V(x * 0.14, 0.9, -0.3))
        j["fshin" + e] = ("fleg" + e, V(x * 0.15, 0.5, -0.27))
        j["fhoof" + e] = ("fshin" + e, V(x * 0.15, 0.12, -0.3))
        j["thigh" + e] = ("hips", V(x * 0.15, 0.94, 0.52))
        j["shin" + e] = ("thigh" + e, V(x * 0.17, 0.52, 0.66))
        j["foot" + e] = ("shin" + e, V(x * 0.16, 0.12, 0.6))
    return j


def horse(m, g, hide, dark, bulk=1.0, hoof=(0.12, 0.1, 0.1)):
    p = m.pos
    g.add(ell(V(0, 0.98, 0.08), V(0.2, 0.21, 0.44) * bulk), "hips", hide, 0.06)
    g.add(ell(V(0, 1.0, -0.27), V(0.19, 0.25, 0.2) * bulk), "hips", hide, 0.06)
    g.add(ell(V(0, 1.02, 0.5), V(0.21, 0.22, 0.24) * bulk), "hips", hide, 0.06)
    g.add(cone(V(0, 1.08, -0.3), p["spine"], 0.17 * bulk, 0.125 * bulk), "spine", hide, 0.06)
    b = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for x, e in SIDES:
        for i in range(5):
            at = V(x * 0.19 * bulk, 1.08, -0.12 + 0.09 * i)
            g.add(cone(at, at + V(-x * 0.03, -0.2, 0.02), 0.014, 0.01), "hips", hide, 0.012)
        for up, mid, low, r in (("thigh", "shin", "foot", 1.25), ("fleg", "fshin", "fhoof", 1.0)):
            a, k, f = p[up + e], p[mid + e], p[low + e]
            g.add(ell(a * 0.7 + k * 0.3, V(0.085, 0.19, 0.115) * r * bulk, basis(k - a)), up + e, hide)
            g.add(cone(a, k, 0.085 * r * bulk, 0.052 * bulk), up + e, hide)
            g.add(ell(k, 0.055 * bulk), mid + e, dark)
            g.add(cone(k, f, 0.044 * bulk, 0.036 * bulk), mid + e, dark)
            g.add(ell(f + V(0, 0.02, 0), 0.047 * bulk), low + e, dark)
            b.add(cone(f + V(0, -0.02, 0), f + V(0, -0.1, -0.025), 0.046 * bulk, 0.066 * bulk), low + e, hoof)


def long_neck(m, g, name, points, r0, r1, color, face, n=12):
    """Дополнительная шея на костях name и nameb. face(at, forward, bone) лепит голову."""
    for i, f in enumerate(curve(points, r0, r1, n)):
        g.add(f, name if i < n * 0.55 else name + "b", color, 0.03)
    face(np.asarray(points[-1], float), unit(np.asarray(points[-1], float) - np.asarray(points[-2], float)), name + "b")


def snake_head(m, g, col, eye, size=1.0, fangs=True, crest=None):
    """Возвращает лепщика змеиной головы для long_neck."""
    def face(at, d, bone):
        flat = unit(d * V(1, 0.25, 1))
        side = unit(np.cross(flat, V(0, 1, 0)))
        up = np.cross(side, flat)
        q = lambda x, y, z: at + (side * x + up * y + flat * z) * size
        rot = np.stack([side, up, flat])
        g.add(ell(q(0, 0.02, 0.05), V(0.085, 0.062, 0.12) * size, rot), bone, col, 0.02)
        g.add(cone(q(0, 0.025, 0.1), q(0, 0.005, 0.26), 0.058 * size, 0.034 * size), bone, col, 0.02)
        g.add(cone(q(0, -0.045, 0.03), q(0, -0.075, 0.21), 0.038 * size, 0.024 * size), bone, np.array(col) * 0.75, 0.01)
        eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*eye, 3.5))
        teeth = m.group("bone", k=0.004, res=0.008, keep=0.5)
        for x in (-1, 1):
            g.add(cone(q(x * 0.055, 0.07, 0.02), q(x * 0.045, 0.062, 0.15), 0.018 * size, 0.012 * size), bone, col, 0.01)
            eyes.add(ell(q(x * 0.062, 0.043, 0.105), V(0.014, 0.012, 0.022) * size, rot), bone, eye)
            if fangs:
                teeth.add(cone(q(x * 0.026, -0.012, 0.235), q(x * 0.026, -0.075, 0.245), 0.0085 * size, 0.001), bone, BONE)
                for i in range(3):
                    teeth.add(cone(q(x * 0.036, -0.018, 0.11 + 0.035 * i), q(x * 0.036, -0.048, 0.112 + 0.035 * i), 0.006 * size, 0.001), bone, BONE)
            if crest is not None:
                for i in range(3):
                    teeth.add(cone(q(x * (0.05 + 0.015 * i), 0.05 - 0.02 * i, -0.01), q(x * (0.08 + 0.05 * i), 0.13 - 0.05 * i, -0.17), 0.018 * size, 0.002), bone, crest)
    return face


def extra_head(m, g, col, eye, size, name="head", neck="neck", **more):
    """Второе лицо: head() лепит по костям neck и head, поэтому подставляем чужие."""
    class Alias:
        """Та же модель, но с другой головой."""
        def __getattr__(self, key):
            return getattr(m, key)
    other = Alias()
    other.pos = {**m.pos, "head": m.pos[name], "neck": m.pos[neck]}

    class Renamed:
        def __init__(self, group):
            self._group = group

        def __getattr__(self, key):
            return getattr(self._group, key)

        def add(self, f, bone, color, k=None):
            self._group.add(f, {"head": name, "neck": neck}.get(bone, bone), color, k)
            return self
    other.group = lambda title, *a, **k: Renamed(m.group(title, *a, **k))
    head(other, Renamed(g), col, eye, size, **more)
