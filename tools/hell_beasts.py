"""Сильные твари преисподней."""
import numpy as np

from anatomy import *  # noqa: F403
from anatomy import skull as naked_skull
from gear import chain, feather_wings, mane, plate_trim, strap, tufts, wraps
from gear import skull as trophy
from rigs import beast_legs, beast_trunk, centaur, extra_head, horse, quadruped, scales, serpent, serpent_tail, snake_head
from sculpt import V, Model, basis, belt, box, cone, ell, skirt, unit

LAVA = (1.0, 0.34, 0.04)


def flames(m, roots, length, color=LAVA, strength=5.0, seed=1, width=0.034):
    """Языки пламени. roots: (точка, направление, кость)."""
    g = m.group("fire", k=0.02, res=0.0115, keep=0.4, glow=(*color, strength))
    rng = np.random.RandomState(seed)
    for at, d, bone in roots:
        ln = length * rng.uniform(0.6, 1.3)
        side = rng.uniform(-0.25, 0.25, 3) * ln
        mid = at + np.asarray(d) * ln * 0.5 + side * 0.5
        g.add(cone(at, mid, width, width * 0.7), bone, color)
        g.add(cone(mid, at + np.asarray(d) * ln + side, width * 0.7, 0.002), bone, color)


def minotaur():
    """Минотавр: бык в цепях с двойной секирой."""
    m = Model("minotaur", skeleton(sh=0.34, hunch=0.42, arm=1.2, spread=1.5, crouch=0.45), 1.95)
    p = m.pos
    hide, dark, iron = (0.33, 0.17, 0.12), (0.17, 0.09, 0.08), (0.3, 0.28, 0.3)
    s = m.group("skin", k=0.032, res=0.0125, bump=0.004, bump_freq=13)
    body(m, s, hide, bulk=1.55, limb=1.45, dark=dark, hands=1.2, feet=False)
    s.add(ell(p["neck"] + V(0, 0.0, 0.06), V(0.24, 0.17, 0.18)), "chest", hide, 0.06)
    o = p["head"]
    head(m, s, hide, (1.0, 0.3, 0.05), 1.45, jaw=1.15, snout=0.09, ears=0, mouth=0.014, eye_size=0.95)
    face = m.groups["face"]
    face.add(ell(o + V(0, 0.03, -0.27), V(0.078, 0.056, 0.05)), "head", dark, 0.03)
    for x, e in SIDES:
        face.cut(ell(o + V(x * 0.036, 0.04, -0.32), V(0.018, 0.016, 0.03)), 0.008)
        face.add(cone(o + V(x * 0.11, 0.15, 0.0), o + V(x * 0.25, 0.12, 0.05), 0.035, 0.008), "head", hide, 0.02)
        hoof = m.group("bone", k=0.004, res=0.008, keep=0.5)
        an = p["foot" + e]
        for i in (-1, 1):
            hoof.add(cone(an + V(i * 0.032, 0.02, 0), an + V(i * 0.04, -0.09, -0.06), 0.046, 0.055), "foot" + e, (0.14, 0.1, 0.09))
        wraps(m, p["fore" + e] * 0.6 + p["hand" + e] * 0.4, p["hand" + e], 0.08, 0.062, "fore" + e, (0.3, 0.2, 0.14), 5, "leather")
    horns(m, [(0.085, 0.2, -0.01), (0.3, 0.2, 0.05), (0.42, 0.24, -0.12), (0.37, 0.44, -0.3)], 0.055, (0.42, 0.34, 0.26))
    ring = m.group("metal", k=0.004, res=0.009, keep=0.4)
    pts = [o + V(np.cos(a) * 0.045, -0.02 + np.sin(a) * 0.045, -0.33) for a in np.linspace(0, 2 * np.pi, 14)]
    for a, b in zip(pts, pts[1:]):
        ring.add(cone(a, b, 0.009, 0.009), "head", (0.65, 0.5, 0.2))
    mane(m, 90, 0.27, (0.1, 0.06, 0.05), 6, 0.2)
    rng = np.random.RandomState(4)
    roots = [(o + V(rng.uniform(-0.07, 0.07), 0.22, rng.uniform(-0.08, 0.08)), V(0, 0.3, -0.5), "head") for _ in range(18)]
    for _, e in SIDES:
        for _ in range(34):
            t, a = rng.rand(), rng.uniform(0, 2 * np.pi)
            out = V(np.cos(a), 0, np.sin(a))
            roots.append((p["shin" + e] * (1 - t) + p["foot" + e] * t + out * 0.055, out * 0.4 + V(0, -1, 0), "shin" + e))
    tufts(m, "fur", roots, 0.13, (0.1, 0.06, 0.05), 5, 0.028)
    ring.add(belt(p["hips"] + V(0, 0.1, -0.02), 0.235, 0.19, 0.05), "hips", iron)
    trophy(m, p["hips"] + V(0, 0.08, -0.22), 1.1, "hips")
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.07, -0.02), V(0, 0.48, -0.04), 0.21, 0.29, 8, 0.03, 1.2, 0.18), "skirt", (0.34, 0.08, 0.05))
    a, f = p["arm_l"], p["fore_l"]
    for i in range(4):
        ring.add(ell(a + V(-0.05 - 0.025 * i, 0.06 - 0.065 * i, 0), V(0.14, 0.055, 0.14), basis(V(0.5, 1, 0))), "arm_l", np.array(iron) * (1 + 0.2 * (i % 2)), 0.004)
    for i in range(3):
        q = a + V(-0.1, 0.1, (i - 1) * 0.08)
        ring.add(cone(q, q + V(-0.12, 0.2, (i - 1) * 0.06), 0.03, 0.002), "arm_l", iron)
    chain(m, [p["arm_r"] + V(0.02, 0.1, -0.03), p["chest"] + V(0, 0, -0.28), p["hips"] + V(-0.2, 0.1, -0.13)], "chest", 0.038)
    grip = p["hand_r"] + V(-0.01, -0.09, -0.03)
    d = unit(V(0.08, 0.9, -0.5))
    ring.add(cone(grip - d * 0.45, grip + d * 0.75, 0.024, 0.026), "hand_r", (0.22, 0.12, 0.08))
    q = basis(d, (1, 0, 0))
    top = grip + d * 0.62
    for z in (-1, 1):
        for i in range(9):
            u = (i - 4) / 4
            at = top + q[2] * z * (0.17 + 0.05 * (1 - u * u)) + d * u * 0.17
            ring.add(ell(at, V(0.014, 0.036, 0.12 + 0.05 * abs(u)), q), "hand_r", (0.45, 0.42, 0.42), 0.012)
    ring.add(cone(top + d * 0.05, top + d * 0.32, 0.035, 0.002), "hand_r", iron)
    veins(m, LAVA, 4.0, chest_cracks(m, 1.5, 0.155), 0.01)
    return m


def cerberus():
    """Цербер: трёхглавый пёс с лавой в пасти."""
    j = quadruped(0.95, -0.44, 0.44, 0.21, (0.17, -0.14), (0.24, -0.38))
    c = j["chest"][1]
    for x, n in ((-1, 0), (1, 1)):
        j[f"tent{n}"] = ("chest", c + V(x * 0.17, 0.12, -0.1))
        j[f"tent{n}b"] = (f"tent{n}", c + V(x * 0.36, 0.2, -0.42))
    m = Model("cerberus", j, 1.9)
    p = m.pos
    hide, dark = (0.27, 0.19, 0.19), (0.2, 0.13, 0.13)
    s = m.group("skin", k=0.045, res=0.013, bump=0.005, bump_freq=13)
    beast_trunk(m, s, hide, 1.3, 6)
    beast_legs(m, s, hide, dark, 1.35, 0.1, (0.5, 0.42, 0.34))
    s.add(ell(p["chest"] + V(0, 0.08, -0.06), V(0.29, 0.22, 0.24)), "chest", hide)
    opts = dict(jaw=1.15, snout=0.13, ears=0.8, mouth=0.03, teeth=True, eye_size=1.1)
    head(m, s, hide, LAVA, 1.5, **opts)
    heads = [("head", "neck")]
    for x, n in ((-1, 0), (1, 1)):
        base, far = p[f"tent{n}"], p[f"tent{n}b"]
        s.add(cone(base, far, 0.13, 0.1), f"tent{n}", hide)
        extra_head(m, s, hide, LAVA, 1.35, f"tent{n}b", f"tent{n}", **opts)
        heads.append((f"tent{n}b", f"tent{n}"))
    maw = m.group("maw", k=0, res=0.0085, keep=0.5, glow=(*LAVA, 5.0))
    roots = []
    rng = np.random.RandomState(9)
    for bone, neck in heads:
        o = p[bone]
        maw.add(ell(o + V(0, 0.015, -0.2), V(0.04, 0.02, 0.11)), bone, LAVA)
        ring = [p[neck] * 0.55 + o * 0.45 + V(np.cos(a) * 0.15, np.sin(a) * 0.15, np.sin(a) * 0.05) for a in np.linspace(0, 2 * np.pi, 17)]
        chain(m, ring, neck, 0.036)
        for i in range(9):
            a = i / 9 * 2 * np.pi
            at = p[neck] * 0.55 + o * 0.45 + V(np.cos(a) * 0.16, np.sin(a) * 0.16, 0.02)
            m.group("bone", k=0.004, res=0.008, keep=0.5).add(cone(at, at + V(np.cos(a) * 0.1, np.sin(a) * 0.1, -0.02), 0.018, 0.001), neck, (0.55, 0.5, 0.46))
        for _ in range(12):
            a = rng.uniform(-1.0, 1.0)
            t = rng.rand()
            at = p[neck] * (1 - t) + o * t + V(np.sin(a) * 0.1, 0.12, 0.02)
            roots.append((at, unit(V(np.sin(a) * 0.4, 0.7, 0.8)), neck))
    for i in range(18):
        t = i / 17
        at = (p["chest"] + V(0, 0.27, 0)) * (1 - t) + (p["hips"] + V(0, 0.2, 0.08)) * t
        roots.append((at + V(rng.uniform(-0.04, 0.04), 0, 0), unit(V(0, 0.7, 0.7)), "chest" if t < 0.35 else "spine" if t < 0.75 else "hips"))
    flames(m, roots, 0.24)
    t0 = p["tail"]
    path = [t0 + V(0, 0, -0.12), t0 + V(0, 0.0, 0.3), t0 + V(0, 0.4, 0.5), t0 + V(0, 0.72, 0.25), t0 + V(0, 0.72, -0.05)]
    for i, f in enumerate(curve(path, 0.07, 0.04, 14)):
        s.add(f, "tail" if i < 7 else "tail2", hide, 0.03)
    snake_head(m, s, hide, LAVA, 0.85)(path[-1] * 0.8 + path[-2] * 0.2, V(0, -0.15, -1), "tail2")
    cracks = []
    for x, _ in SIDES:
        for i in range(4):
            at = p["spine"] + V(x * 0.185, 0.08, -0.22 + 0.15 * i)
            cracks.append(("spine", [at, at + V(x * 0.02, -0.08, 0.03), at + V(-x * 0.01, -0.15, 0.0), at + V(-x * 0.03, -0.22, 0.04)]))
    veins(m, LAVA, 5.0, cracks, 0.012)
    return m


def scorpion():
    """Скорпион преисподней: клешни, жало и лавовые стыки панциря."""
    j = {"hips": (None, V(0, 0.42, 0.25)), "spine": ("hips", V(0, 0.45, 0.05)), "chest": ("spine", V(0, 0.46, -0.2)),
         "neck": ("chest", V(0, 0.47, -0.4)), "head": ("neck", V(0, 0.46, -0.5)),
         "tail": ("hips", V(0, 0.5, 0.55)), "tail2": ("tail", V(0, 1.15, 0.85))}
    for x, e in SIDES:
        j["arm" + e] = ("chest", V(x * 0.2, 0.42, -0.38))
        j["fore" + e] = ("arm" + e, V(x * 0.52, 0.5, -0.55))
        j["hand" + e] = ("fore" + e, V(x * 0.45, 0.4, -0.85))
    n = 0
    for i in range(4):
        for x, _ in SIDES:
            z = -0.24 + 0.16 * i
            j[f"leg{n}"] = ("spine", V(x * 0.18, 0.4, z))
            j[f"knee{n}"] = (f"leg{n}", V(x * 0.56, 0.68, z + (i - 1.5) * 0.16))
            n += 1
    m = Model("scorpion", j, 1.9)
    p = m.pos
    shell, dark = (0.17, 0.08, 0.08), (0.09, 0.05, 0.06)
    s = m.group("shell", "bone", k=0.014, res=0.0125, bump=0.003, bump_freq=13, keep=0.35)
    hot = m.group("joints", k=0.01, res=0.0125, keep=0.4, glow=(*LAVA, 3.0))
    hot.add(cone(V(0, 0.42, -0.4), V(0, 0.42, 0.5), 0.17, 0.12), "spine", LAVA)
    for i in range(7):
        t = i / 6
        at = V(0, 0.45 + 0.03 * np.sin(t * 3), -0.4 + 0.95 * t)
        bone = "chest" if t < 0.35 else "spine" if t < 0.7 else "hips"
        s.add(ell(at, V(0.26 - 0.1 * t * t, 0.15 - 0.03 * t, 0.095)), bone, np.array(shell) * (1 + 0.25 * (i % 2)))
        for x, _ in SIDES:
            q = at + V(x * (0.22 - 0.09 * t * t), 0.08, 0)
            s.add(cone(q, q + V(x * 0.09, 0.09, 0.05), 0.026, 0.002), bone, (0.4, 0.3, 0.25))
    s.add(ell(V(0, 0.47, -0.5), V(0.21, 0.11, 0.13)), "head", shell)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(1.0, 0.75, 0.15, 6.0))
    for x, _ in SIDES:
        for i in range(4):
            eyes.add(ell(V(x * (0.035 + 0.04 * i), 0.55 - 0.018 * i, -0.575 + 0.014 * i), 0.018 - 0.002 * i), "head", (1, 0.75, 0.15))
        for f in curve([V(x * 0.05, 0.43, -0.6), V(x * 0.1, 0.4, -0.72), V(x * 0.02, 0.36, -0.75)], 0.036, 0.006, 6):
            s.add(f, "head", dark)
    for k in range(8):
        a, b = p[f"leg{k}"], p[f"knee{k}"]
        x = np.sign(a[0])
        foot = V(b[0] + x * 0.26, 0.0, b[2] + (b[2] - a[2]) * 0.5)
        hot.add(ell(b, 0.036), f"knee{k}", LAVA)
        s.add(cone(a, b, 0.052, 0.036), f"leg{k}", shell)
        s.add(ell((a + b) / 2 + V(0, 0.02, 0), V(0.05, 0.15, 0.05), basis(b - a)), f"leg{k}", shell)
        s.add(cone(b, foot, 0.036, 0.004), f"knee{k}", dark)
        for t in (0.3, 0.55):
            q = b * (1 - t) + foot * t
            s.add(cone(q, q + V(x * 0.08, 0.05, 0), 0.014, 0.001), f"knee{k}", (0.4, 0.3, 0.25))
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        s.add(cone(a, f, 0.065, 0.075), "arm" + e, shell)
        hot.add(ell(f, 0.07), "fore" + e, LAVA)
        s.add(cone(f, w, 0.07, 0.08), "fore" + e, shell)
        s.add(ell(w + V(0, 0.01, -0.06), V(0.13, 0.11, 0.17)), "hand" + e, np.array(shell) * 1.25)
        hot.add(ell(w + V(0, 0, 0.1), 0.065), "hand" + e, LAVA)
        for side, r in ((-1, 0.062), (1, 0.05)):
            path = [w + V(side * 0.07, 0.0, -0.15), w + V(side * 0.17, 0.02, -0.33), w + V(side * 0.09, 0.0, -0.52), w + V(-side * 0.0, 0.0, -0.56)]
            for i, q in enumerate(curve(path, r, 0.005, 12)):
                s.add(q, "hand" + e, np.array(shell) * 1.1)
            for i in range(5):
                t = 0.2 + 0.14 * i
                at = (1 - t) ** 3 * path[0] + 3 * t * (1 - t) ** 2 * path[1] + 3 * t * t * (1 - t) * path[2] + t ** 3 * path[3]
                s.add(cone(at, at + V(-side * 0.065, 0, -0.01), 0.019, 0.001), "hand" + e, (0.6, 0.5, 0.4))
        for i in range(4):
            q = w + V(x * 0.03, 0.09, 0.05 - 0.07 * i)
            s.add(cone(q, q + V(x * 0.03, 0.09, 0.03), 0.022, 0.001), "hand" + e, (0.4, 0.3, 0.25))
    path = [V(0, 0.47, 0.5), V(0, 0.55, 0.95), V(0, 1.15, 1.15), V(0, 1.75, 0.75), V(0, 1.6, 0.15)]
    n = 9
    pts = [p0 for p0 in (sum(c * q for c, q in zip(((1 - t) ** 4, 4 * t * (1 - t) ** 3, 6 * t * t * (1 - t) ** 2, 4 * t ** 3 * (1 - t), t ** 4), path)) for t in np.linspace(0, 1, n + 1))]
    for i in range(n):
        a, b = pts[i], pts[i + 1]
        r = 0.12 - 0.006 * i
        bone = "tail" if i < 4 else "tail2"
        s.add(ell((a + b) / 2, V(r, np.linalg.norm(b - a) * 0.5, r), basis(b - a)), bone, np.array(shell) * (1 + 0.25 * (i % 2)), 0.004)
        hot.add(ell(b, r * 0.72), bone, LAVA)
        up = unit(np.cross(b - a, V(1, 0, 0)))
        s.add(cone((a + b) / 2 + up * r * 0.8, (a + b) / 2 + up * (r + 0.09), 0.026, 0.002), bone, (0.4, 0.3, 0.25))
    end = pts[-1]
    s.add(ell(end + V(0, -0.02, -0.08), V(0.12, 0.11, 0.15)), "tail2", np.array(shell) * 1.3)
    venom = m.group("sting", "bone", k=0.004, res=0.0095, keep=0.4, glow=(*LAVA, 4.0))
    for q in curve([end + V(0, 0.0, -0.18), end + V(0, 0.05, -0.38), end + V(0, -0.2, -0.48), end + V(0, -0.33, -0.4)], 0.055, 0.003, 10):
        venom.add(q, "tail2", LAVA)
    return m


def magma():
    """Магмовый колосс: корка базальта поверх расплава."""
    m = Model("magma", skeleton(sh=0.36, hunch=0.2, arm=1.3, spread=1.9, crouch=0.3), 2.0)
    p = m.pos
    rock, crust = (0.11, 0.09, 0.1), (0.2, 0.13, 0.12)
    core = m.group("core", k=0.05, res=0.0135, bump=0.012, bump_freq=9, keep=0.35, glow=(*LAVA, 2.6))
    core.add(ell(p["chest"], V(0.28, 0.25, 0.2)), "chest", LAVA)
    core.add(ell(p["spine"], V(0.22, 0.17, 0.16)), "spine", LAVA)
    core.add(ell(p["hips"], V(0.21, 0.14, 0.16)), "hips", LAVA)
    core.add(ell(p["head"] + V(0, 0.08, 0), V(0.12, 0.13, 0.12)), "head", LAVA)
    g = m.group("stone", k=0.006, res=0.0135, bump=0.014, bump_freq=8, keep=0.35)
    rng = np.random.RandomState(13)

    def slabs(a, b, r, bone, count, size):
        d = unit(b - a)
        q = basis(d)
        for i in range(count):
            t = (i + 0.5) / count
            ang = i * 2.4 + rng.uniform(-0.3, 0.3)
            out = q[0] * np.cos(ang) + q[2] * np.sin(ang)
            rot = np.stack([unit(np.cross(d, out)), unit(d + rng.uniform(-0.25, 0.25, 3)), out])
            rot[0] = unit(np.cross(rot[1], rot[2]))
            rot[2] = np.cross(rot[0], rot[1])
            g.add(box(a + (b - a) * t + out * r, V(size, size * 1.1, size * 0.45) * rng.uniform(0.75, 1.2), size * 0.25, rot), bone, rock if i % 3 else crust)
    for x, e in SIDES:
        a, f, w, t, k, an = (p[n + e] for n in ("arm", "fore", "hand", "thigh", "shin", "foot"))
        for q0, q1, r0, r1, bone in ((p["neck"], a, 0.12, 0.13, "chest"), (a, f, 0.12, 0.1, "arm" + e), (f, w, 0.12, 0.15, "fore" + e), (t, k, 0.14, 0.12, "thigh" + e), (k, an, 0.12, 0.13, "shin" + e)):
            core.add(cone(q0, q1, r0, r1), bone, LAVA)
        slabs(a + V(x * 0.03, 0.08, 0), f, 0.11, "arm" + e, 9, 0.085)
        slabs(f, w + V(0, -0.02, 0), 0.13, "fore" + e, 12, 0.095)
        slabs(t, k, 0.13, "thigh" + e, 9, 0.095)
        slabs(k, an, 0.12, "shin" + e, 9, 0.095)
        g.add(ell(w + V(0, -0.1, -0.03), V(0.16, 0.15, 0.16)), "hand" + e, rock)
        for i in range(4):
            q = w + V((i - 1.5) * 0.075, -0.17, -0.09)
            g.add(box(q, V(0.034, 0.075, 0.055), 0.02), "hand" + e, crust)
            core.add(ell(q + V(0.037, 0.03, -0.03), V(0.02, 0.05, 0.03)), "hand" + e, LAVA)
        g.add(box(an + V(0, -0.04, -0.05), V(0.14, 0.065, 0.2), 0.04), "foot" + e, rock)
        for i in range(5):
            at = a + V(x * (0.02 + 0.03 * i), 0.1, (i - 2) * 0.07)
            g.add(cone(at, at + V(x * 0.09, 0.2 + 0.07 * (i % 2), (i - 2) * 0.05), 0.055, 0.008), "arm" + e, crust)
    for bone, c, r, count, size in (("chest", p["chest"], V(0.28, 0.24, 0.2), 26, 0.1), ("spine", p["spine"], V(0.22, 0.15, 0.17), 12, 0.09), ("hips", p["hips"], V(0.21, 0.12, 0.16), 12, 0.09)):
        for i in range(count):
            y = 1 - 2 * (i + 0.5) / count
            ang = i * 2.4
            out = V(np.cos(ang) * np.sqrt(1 - y * y), y, np.sin(ang) * np.sqrt(1 - y * y))
            g.add(box(c + out * r, V(size, size, size * 0.5) * rng.uniform(0.7, 1.15), size * 0.25, np.stack([unit(np.cross(V(0.1, 1, 0.1), out)), np.cross(out, unit(np.cross(V(0.1, 1, 0.1), out))), out])), bone, rock if i % 3 else crust)
    o = p["head"]
    g.add(box(o + V(0, 0.19, 0.01), V(0.12, 0.06, 0.13), 0.04), "head", rock)
    g.add(box(o + V(0, 0.155, -0.11), V(0.115, 0.024, 0.035), 0.015), "head", crust)
    g.add(box(o + V(0, -0.03, -0.09), V(0.1, 0.045, 0.06), 0.025), "head", rock)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(1.0, 0.85, 0.35, 7.0))
    for x, _ in SIDES:
        g.add(box(o + V(x * 0.1, 0.07, -0.03), V(0.035, 0.08, 0.09), 0.02), "head", rock)
        eyes.add(ell(o + V(x * 0.045, 0.1, -0.12), V(0.026, 0.014, 0.014)), "head", (1, 0.85, 0.35))
        for i in range(2):
            g.add(cone(o + V(x * 0.08, 0.2, 0.02 + 0.06 * i), o + V(x * (0.2 + 0.05 * i), 0.36 - 0.08 * i, 0.08), 0.042, 0.004), "head", crust)
    roots = [(p["chest"] + V(rng.uniform(-0.2, 0.2), 0.24, 0.1), unit(V(rng.uniform(-0.3, 0.3), 1, 0.4)), "chest") for _ in range(16)]
    roots += [(o + V(rng.uniform(-0.07, 0.07), 0.23, 0.03), unit(V(0, 1, 0.3)), "head") for _ in range(8)]
    flames(m, roots, 0.26, strength=4.5)
    return m


def lich():
    """Лич: король-чародей в истлевшей мантии, с книгой и посохом."""
    m = Model("lich", cape_bones(skeleton(sh=0.22, arm=1.15)), 1.65)
    p = m.pos
    bone, cloth, gold, soul = (0.66, 0.62, 0.5), (0.11, 0.07, 0.15), (0.6, 0.43, 0.17), (0.35, 1.0, 0.45)
    bones_body(m, bone, 1.02)
    naked_skull(m, soul, 1.12, col=bone)
    claws(m, 0.07, 0.007, bone)
    robe(m, cloth, gold, bottom=0.0, wide=0.33, folds=12, rag=0.2, drift=0.08)
    m.groups["cloth"].cut(ell(p["chest"] + V(0, 0.0, -0.19), V(0.085, 0.2, 0.13)), 0.02)
    cape(m, (0.2, 0.07, 0.26), 0.48, 1.5, rag=0.4)
    g = m.group("metal", k=0.004, res=0.0085, keep=0.4)
    o = p["head"]
    crown = o + V(0, 0.185, 0)
    g.add(belt(crown, 0.093, 0.105, 0.02), "head", gold)
    glow = m.group("gem", res=0.0075, keep=0.5, glow=(*soul, 4.5))
    for i in range(9):
        a = i / 9 * 2 * np.pi - np.pi / 2
        root = crown + V(np.cos(a) * 0.095, 0, np.sin(a) * 0.107)
        big = 0.24 if i in (0, 3, 6) else 0.14
        for f in curve([root, root + V(np.cos(a) * 0.06, big * 0.5, np.sin(a) * 0.06), root + V(np.cos(a) * 0.03, big, np.sin(a) * 0.03)], 0.02, 0.002, 6):
            g.add(f, "head", gold)
        glow.add(ell(root + V(np.cos(a) * 0.012, 0.0, np.sin(a) * 0.012), 0.011), "head", soul)
    pauldron(m, (0.16, 0.12, 0.2), 1.35, 0)
    for x, e in SIDES:
        trophy(m, p["arm" + e] + V(x * 0.09, 0.09, -0.02), 1.1, "arm" + e, x * 0.6)
        for i in range(4):
            at = p["arm" + e] + V(x * (0.03 + 0.04 * i), 0.1, 0.05)
            m.groups["bone"].add(cone(at, at + V(x * 0.05, 0.22 - 0.03 * i, 0.06), 0.02, 0.002), "arm" + e, bone)
        g.add(belt(p["fore" + e] * 0.2 + p["hand" + e] * 0.8, 0.088, 0.088, 0.014), "fore" + e, gold)
    strip = m.group("trim", "cloth", k=0.006, res=0.0095)
    strip.add(box(V(0, 0.62, -0.215), V(0.06, 0.32, 0.012), 0.01, basis(V(0, 1, 0.24))), "skirt", (0.3, 0.1, 0.36))
    for i in range(5):
        g.add(ell(V(0, 0.88 - 0.12 * i, -0.17 - 0.03 * i), V(0.022, 0.03, 0.012)), "skirt", gold)
    heart = m.group("heart", k=0.01, res=0.0095, keep=0.5, glow=(*soul, 4.0))
    heart.add(ell(p["chest"] + V(0, 0.0, -0.04), V(0.045, 0.055, 0.04)), "chest", soul)
    book = p["hand_l"] + V(-0.02, -0.03, -0.17)
    tome = m.group("leather")
    pages = m.group("pages", "cloth", k=0.002, res=0.0085, keep=0.4)
    for x in (-1, 1):
        rot = basis(V(x * 0.28, 1, 0.3), (1, 0, 0))
        tome.add(box(book + V(x * 0.085, 0.02, 0), V(0.09, 0.012, 0.12), 0.006, rot), "hand_l", (0.3, 0.08, 0.1), 0.003)
        pages.add(box(book + V(x * 0.08, 0.042, 0.004), V(0.078, 0.018, 0.108), 0.006, rot), "hand_l", (0.75, 0.68, 0.5))
        for i in range(4):
            glow.add(box(book + V(x * 0.08, 0.066, -0.06 + 0.035 * i), V(0.05, 0.003, 0.006), 0.002, rot), "hand_l", soul)
    grip = p["hand_r"] + V(0.0, -0.07, -0.03)
    staff = m.group("staff", "bone", k=0.006, res=0.0095, keep=0.4)
    d = unit(V(0.03, 1, -0.05))
    for i in range(12):
        at = grip + d * (-0.72 + 0.12 * i)
        staff.add(cone(at, at + d * 0.12, 0.017, 0.021), "hand_r", np.array(bone) * (0.6 + 0.15 * (i % 2)))
    top = grip + d * 0.78
    trophy(m, top + V(0, -0.02, 0), 1.2, "hand_r")
    for x in (-1, 1):
        for f in curve([top + V(x * 0.05, 0.05, 0), top + V(x * 0.26, 0.1, 0.02), top + V(x * 0.2, 0.34, 0), top + V(x * 0.05, 0.36, 0)], 0.028, 0.003, 9):
            staff.add(f, "hand_r", bone)
    flames(m, [(top + V(np.cos(a) * 0.03, 0.12, np.sin(a) * 0.03), V(0, 1, 0), "hand_r") for a in np.linspace(0, 6, 7)], 0.2, soul, 4.5)
    return m


def doom_centaur():
    """Кентавр погибели: закованный в шипы, с алебардой и рогами."""
    m = Model("doom_centaur", centaur(sh=0.27, arm=1.15), 1.75)
    p = m.pos
    hide, dark, iron = (0.36, 0.13, 0.1), (0.15, 0.06, 0.06), (0.22, 0.2, 0.23)
    s = m.group("skin", k=0.032, res=0.0125, bump=0.004, bump_freq=13)
    horse(m, s, hide, dark, 1.18)
    body(m, s, hide, bulk=1.25, limb=1.2, dark=dark, hands=1.25, legs=False)
    head(m, s, hide, (1.0, 0.75, 0.15), 1.2, jaw=1.3, ears=0.8, mouth=0.018, teeth=True, eye_size=1.05)
    horns(m, [(0.06, 0.16, -0.02), (0.2, 0.24, 0.06), (0.26, 0.4, -0.02), (0.14, 0.56, -0.12)], 0.04, (0.2, 0.15, 0.14))
    g = m.group("metal", k=0.008, res=0.0115, keep=0.35)
    for i in range(6):
        z = -0.42 + 0.17 * i
        at = V(0, 1.08, z)
        g.add(ell(at + V(0, 0.06, 0), V(0.25, 0.19, 0.1)), "hips", np.array(iron) * (1 + 0.25 * (i % 2)), 0.005)
        for x, _ in SIDES:
            q = at + V(x * 0.19, 0.15, 0)
            g.add(cone(q, q + V(x * 0.13, 0.17, 0.03), 0.032, 0.002), "hips", (0.4, 0.37, 0.38))
    g.cut(box(V(0, 0.78, 0.05), V(0.4, 0.12, 0.8), 0.02), 0.01)
    for i in range(3):
        g.add(ell(p["chest"] + V(0, 0.1 - 0.09 * i, -0.09), V(0.2 - 0.02 * i, 0.06, 0.1)), "chest", np.array(iron) * (1 + 0.25 * (i % 2)), 0.004)
    pauldron(m, iron, 1.55, 3)
    for x, e in SIDES:
        f, w = p["fore" + e], p["hand" + e]
        g.add(cone(f, w, 0.068, 0.075), "fore" + e, iron)
        for i in range(3):
            q = f * (0.8 - 0.25 * i) + w * (0.2 + 0.25 * i) + V(x * 0.06, 0, 0.02)
            g.add(cone(q, q + V(x * 0.09, 0.05, 0.05), 0.02, 0.001), "fore" + e, (0.4, 0.37, 0.38))
        for low, mid in (("fhoof", "fshin"), ("foot", "shin")):
            g.add(cone(p[mid + e] * 0.7 + p[low + e] * 0.3, p[mid + e] * 0.1 + p[low + e] * 0.9, 0.064, 0.058), mid + e, iron)
            g.add(cone(p[mid + e] + V(0, 0.02, -0.04), p[mid + e] + V(0, 0.08, -0.17), 0.034, 0.002), mid + e, (0.4, 0.37, 0.38))
    grip = p["hand_r"] + V(-0.01, -0.08, -0.03)
    d = unit(V(0.06, 0.7, -0.75))
    g.add(cone(grip - d * 0.75, grip + d * 1.05, 0.021, 0.024), "hand_r", (0.2, 0.1, 0.08))
    q = basis(d, (1, 0, 0))
    edge = m.group("edge", k=0, res=0.0105, keep=0.5, glow=(*LAVA, 4.0))
    top = grip + d * 0.98
    for i in range(9):
        u = (i - 4) / 4
        at = top + q[2] * (0.13 + 0.05 * (1 - u * u)) + d * u * 0.2
        g.add(ell(at, V(0.013, 0.036, 0.11), q), "hand_r", (0.35, 0.32, 0.34), 0.012)
        edge.add(ell(at + q[2] * 0.105, V(0.007, 0.034, 0.014), q), "hand_r", LAVA)
    g.add(cone(top - q[2] * 0.02, top - q[2] * 0.2 - d * 0.05, 0.034, 0.002), "hand_r", iron)
    g.add(cone(top + d * 0.05, top + d * 0.45, 0.038, 0.002), "hand_r", (0.4, 0.37, 0.38))
    rng = np.random.RandomState(6)
    roots = [(p["tail"] + V(rng.uniform(-0.04, 0.04), 0, -0.05), unit(V(rng.uniform(-0.2, 0.2), -0.7, 0.7)), "tail") for _ in range(22)]
    tufts(m, "fur", roots, 0.6, (0.08, 0.04, 0.04), 3, 0.036)
    roots = [(p["head"] * (1 - t) + p["chest"] * t + V(rng.uniform(-0.05, 0.05), 0.16, 0.1), V(0, 0.1, 1), "head" if t < 0.4 else "chest") for t in rng.rand(34)]
    tufts(m, "fur", roots, 0.26, (0.08, 0.04, 0.04), 4, 0.03)
    for i in range(4):
        trophy(m, V(-0.24 if i % 2 else 0.24, 1.02, -0.18 + 0.32 * (i // 2)), 1.0, "hips", (-1 if i % 2 else 1) * 1.4)
    chain(m, [V(np.cos(a) * 0.25, 1.05 + np.sin(a) * 0.24, -0.33) for a in np.linspace(0, 2 * np.pi, 16)], "hips", 0.034)
    veins(m, LAVA, 4.0, chest_cracks(m, 1.25, 0.128), 0.009)
    return m


def gorgon():
    """Горгона: змеиный хвост и живые змеи вместо волос."""
    j = serpent(sh=0.2, arm=1.15, reach=2.6)
    o = j["head"][1]
    hairs = []
    for i in range(9):
        a = -0.35 + i * (np.pi + 0.7) / 8
        out = V(np.cos(a), 0, np.sin(a))
        root = o + V(np.cos(a) * 0.075, 0.155, 0.01 + np.sin(a) * 0.075)
        mid = root + out * 0.17 + V(0, 0.13 + 0.05 * (i % 2), 0)
        end = mid + out * 0.13 + V(0, 0.07 - 0.1 * (i % 3), -0.13)
        j[f"tent{i}"], j[f"tent{i}b"] = ("head", root), (f"tent{i}", mid)
        hairs.append((root, mid, end, out))
    m = Model("gorgon", j, 1.75)
    p = m.pos
    skin, back, belly, gold = (0.48, 0.5, 0.3), (0.25, 0.3, 0.1), (0.66, 0.56, 0.32), (0.65, 0.45, 0.17)
    s = m.group("skin", k=0.02, bump=0.002, bump_freq=18)
    body(m, s, skin, bulk=0.98, limb=0.96, dark=back, hands=1.3, legs=False)
    head(m, s, skin, (0.9, 1.0, 0.15), 1.08, mouth=0.018, teeth=True, eye_size=1.6)
    claws(m, 0.11, 0.009, (0.5, 0.38, 0.14))
    tail = m.group("tail", "leather", k=0.03, res=0.0125, bump=0.004, bump_freq=18, keep=0.3)
    serpent_tail(m, tail, back, belly, 0.18, (0.5, 0.36, 0.14))
    vip = m.group("snakes", "leather", k=0.012, res=0.0085, bump=0.002, bump_freq=26, keep=0.3)
    for i, (root, mid, end, out) in enumerate(hairs):
        color = np.array(back) * (0.8 + 0.25 * (i % 3))
        for k, f in enumerate(curve([root, root + out * 0.05 + V(0, 0.13, 0), mid + V(0, 0.09, 0), mid + out * 0.1, end], 0.03, 0.019, 11)):
            vip.add(f, f"tent{i}" if k < 5 else f"tent{i}b", color)
        snake_head(m, vip, color, (1.0, 0.8, 0.1), 0.4)(end, out * 0.45 + V(0, -0.1, -1), f"tent{i}b")
    plates = []
    for i in range(24):
        for x, _ in SIDES:
            t = i / 23
            at = p["chest"] * (1 - t) + p["hips"] * t
            a = 0.1 + 0.4 * (i % 4)
            plates.append((at + V(x * np.cos(a) * 0.145, 0, np.sin(a) * 0.11), V(x * np.cos(a), 0.4, np.sin(a)), "chest" if t < 0.4 else "spine" if t < 0.8 else "hips"))
    scales(m, "scales", plates, 0.038, back, 3)
    g = m.group("metal", k=0.006, res=0.009, keep=0.4)
    for x, e in SIDES:
        g.add(ell(p["chest"] + V(x * 0.05, 0.03, -0.045), V(0.125, 0.115, 0.095)), "chest", np.array(gold) * 0.6, 0.03)
        for i in range(3):
            g.add(cone(p["chest"] + V(0, 0.02, -0.145), p["chest"] + V(x * (0.1 + 0.02 * i), 0.13 - 0.08 * i, -0.115), 0.008, 0.004), "chest", (0.8, 0.6, 0.25))
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        for i in range(12):
            t = i / 11
            c = a * (0.7 - 0.6 * t) + f * (0.3 + 0.6 * t)
            ang = t * 4 * np.pi
            g.add(ell(c + V(np.cos(ang), 0, np.sin(ang)) * 0.05, 0.013), "arm" + e, gold, 0.01)
        for t in (0.5, 0.7, 0.9):
            g.add(belt(f * (1 - t) + w * t, 0.054 - 0.012 * t, 0.054 - 0.012 * t, 0.012), "fore" + e, gold)
    g.add(belt(p["hips"] + V(0, 0.03, 0), 0.17, 0.15, 0.03), "hips", gold)
    gem = m.group("gem", res=0.0075, keep=0.5, glow=(0.6, 1.0, 0.1, 4.0))
    gem.add(ell(p["hips"] + V(0, 0.03, -0.155), V(0.03, 0.036, 0.018)), "hips", (0.6, 1, 0.1))
    r = m.group("cloth", k=0.015)
    for i in range(9):
        a = -np.pi / 2 + (i - 4) * 0.28
        at = p["hips"] + V(np.cos(a) * 0.17, 0, np.sin(a) * 0.15)
        r.add(cone(at, at + V(np.cos(a) * 0.05, -0.3 + 0.04 * abs(i - 4), np.sin(a) * 0.09), 0.036, 0.012), "hips", (0.36, 0.07, 0.1), 0.012)
    grip = p["hand_l"] + V(0, -0.07, -0.03)
    m.group("bow", "bone", k=0.006, res=0.0095, keep=0.4)
    for end in (-1, 1):
        rib(m, [grip, grip + V(0, end * 0.25, -0.2), grip + V(0, end * 0.55, -0.05), grip + V(0, end * 0.68, -0.18)], 0.026, 0.008, "hand_l", (0.5, 0.38, 0.2), 10, "bow")
    gem.add(cone(grip + V(0, 0.66, -0.16), grip + V(0, -0.66, -0.16), 0.004, 0.004), "hand_l", (0.6, 1, 0.1))
    return m


def devourer():
    """Пожиратель: пасть во весь живот и щупальца-языки."""
    j = skeleton(sh=0.34, hunch=0.3, arm=1.35, spread=2.0, crouch=0.5)
    c = j["spine"][1]
    for i in range(5):
        a = (i - 2) * 0.55
        root = c + V(np.sin(a) * 0.12, 0.0, -0.16)
        j[f"tent{i}"], j[f"tent{i}b"] = ("spine", root), (f"tent{i}", root + V(np.sin(a) * 0.2, -0.12, -0.28))
    m = Model("devourer", j, 1.95)
    p = m.pos
    hide, dark, flesh = (0.36, 0.2, 0.24), (0.2, 0.1, 0.14), (0.7, 0.12, 0.14)
    s = m.group("skin", k=0.05, res=0.0135, bump=0.007, bump_freq=11)
    body(m, s, hide, bulk=1.45, limb=1.45, dark=dark, hands=1.5)
    claws(m, 0.12, 0.014, (0.6, 0.5, 0.4))
    s.add(ell(p["spine"] + V(0, 0.02, -0.06), V(0.34, 0.37, 0.3)), "spine", hide, 0.07)
    mouth = p["spine"] + V(0, 0.0, -0.3)
    s.cut(ell(mouth, V(0.19, 0.27, 0.24)), 0.03)
    for i in range(20):
        a = i / 20 * 2 * np.pi
        s.add(ell(mouth + V(np.cos(a) * 0.2, np.sin(a) * 0.275, 0.05 - 0.02 * abs(np.cos(a))), 0.036), "spine", flesh, 0.02)
    throat = m.group("maw", k=0.01, res=0.0125, keep=0.4, glow=(1.0, 0.18, 0.08, 2.6))
    throat.add(ell(p["spine"] + V(0, 0.0, -0.06), V(0.13, 0.19, 0.05)), "spine", (1, 0.18, 0.08))
    b = m.group("bone", k=0.004, res=0.0085, keep=0.5)
    for ring, n, ln in ((1.0, 20, 0.15), (0.8, 15, 0.11)):
        for i in range(n):
            a = i / n * 2 * np.pi
            root = mouth + V(np.cos(a) * 0.2 * ring, np.sin(a) * 0.27 * ring, 0.03 + (1 - ring) * 0.45)
            inward = V(-np.cos(a) * 0.75, -np.sin(a) * 0.75, -0.4)
            big = 1.5 if i % 5 == 0 else 1.0
            for f in curve([root, root + V(np.cos(a) * 0.02, np.sin(a) * 0.02, -0.07) * big, root + unit(inward) * ln * big], 0.021, 0.0015, 5):
                b.add(f, "spine", (0.78, 0.7, 0.52))
    wet = m.group("tongue", "jelly", k=0.015, res=0.0115, keep=0.35)
    for i in range(5):
        a = (i - 2) * 0.55
        r0, r1 = p[f"tent{i}"], p[f"tent{i}b"]
        path = [r0 + V(0, 0, 0.12), r0 + V(0, 0.05, -0.12), r1, r1 + V(np.sin(a) * 0.2, 0.02, -0.18), r1 + V(np.sin(a) * 0.35, 0.22, -0.2)]
        for k, f in enumerate(curve(path, 0.042, 0.009, 14)):
            wet.add(f, f"tent{i}" if k < 6 else f"tent{i}b", flesh)
        for k in range(5):
            t = 0.45 + 0.1 * k
            at = r1 + V(np.sin(a) * 0.35 * (t - 0.45), 0.02 + 0.2 * (t - 0.45), -0.36 * (t - 0.45))
            wet.add(ell(at + V(0, -0.03, 0), 0.013), f"tent{i}b", (0.9, 0.5, 0.45))
    head(m, s, hide, (1.0, 0.6, 0.1), 1.0, jaw=1.3, mouth=0.024, teeth=True, eye_size=0.8)
    o = p["head"]
    eyes = m.groups["eyes"]
    for x, _ in SIDES:
        for i in range(2):
            eyes.add(ell(o + V(x * (0.045 + 0.018 * i), 0.125 + 0.028 * i, -0.078 + 0.018 * i), 0.0085), "head", (1, 0.6, 0.1))
    horns(m, [(0.05, 0.16, 0.0), (0.13, 0.2, 0.09), (0.13, 0.13, 0.22)], 0.028, (0.3, 0.22, 0.2))
    rng = np.random.RandomState(3)
    for i in range(16):
        a = rng.uniform(-1.2, 1.2)
        at = p["chest"] + V(np.sin(a) * 0.24, 0.12 + 0.1 * rng.rand(), 0.13 + 0.06 * np.cos(a))
        b.add(cone(at, at + V(np.sin(a) * 0.13, 0.1, 0.18), 0.03, 0.002), "chest", (0.35, 0.26, 0.24))
    sore = m.group("sores", k=0.01, res=0.0105, keep=0.5, glow=(1.0, 0.45, 0.1, 2.4))
    for x, e in SIDES:
        for i in range(5):
            sore.add(ell(p["arm" + e] + V(x * 0.075, -0.05 * i, 0.03 * ((i % 3) - 1)), 0.024 - 0.002 * i), "arm" + e, (1, 0.45, 0.1))
    return m


def seraph():
    """Падший серафим: шесть обгоревших крыльев и чёрный нимб."""
    j = wing_bones(skeleton(sh=0.21, arm=1.2), 1.15, 1.1)
    c = j["chest"][1]
    n = 0
    for x, _ in SIDES:
        for up in (0, 1):
            root = c + V(x * 0.06, 0.05 - 0.14 * up, 0.12)
            j[f"tent{n}"] = ("chest", root)
            j[f"tent{n}b"] = (f"tent{n}", root + V(x * 0.42, (0.12, -0.32)[up], 0.12))
            n += 1
    m = Model("seraph", j, 1.7)
    p = m.pos
    skin, plate, gold, fire = (0.55, 0.5, 0.5), (0.13, 0.11, 0.13), (0.62, 0.42, 0.16), (1.0, 0.5, 0.1)
    s = m.group("skin", k=0.02, bump=0.002, bump_freq=16)
    body(m, s, skin, bulk=1.02, limb=0.95, dark=plate, hands=1.15)
    head(m, s, skin, fire, 1.03, mouth=0.007, eye_size=1.3)
    char, ember = (0.12, 0.1, 0.11), (0.5, 0.17, 0.06)
    feather_wings(m, char, ember, 1.2, 3)
    plume = m.groups["feathers"]
    n = 0
    for x, _ in SIDES:
        for up in (0, 1):
            root, mid = p[f"tent{n}"], p[f"tent{n}b"]
            tip = mid + V(x * 0.4, (0.05, -0.35)[up], 0.05)
            plume.add(cone(root, mid, 0.034, 0.026), f"tent{n}", char)
            plume.add(cone(mid, tip, 0.026, 0.01), f"tent{n}b", char)
            for i in range(11):
                t = i / 10
                at = root * (1 - t * 2) + mid * t * 2 if t < 0.5 else mid * (2 - t * 2) + tip * (t * 2 - 1)
                ang = (-1.6 + 1.35 * t) if up == 0 else (-2.0 + 0.95 * t)
                d = unit(V(x * np.cos(ang), np.sin(ang), 0.15))
                ln = 0.3 + 0.36 * t
                flat = np.stack([unit(np.cross(d, V(0, 0, 1))), d, V(0, 0, 1)])
                plume.add(ell(at + d * ln * 0.5 + V(0, 0, 0.007 * (i % 2)), V(0.045, ln * 0.54, 0.012), flat), f"tent{n}" if t < 0.5 else f"tent{n}b", np.array(char) * (1 - t) + np.array(ember) * t)
            n += 1
    g = m.group("metal", k=0.008, res=0.0095, keep=0.4)
    g.add(ell(p["chest"] + V(0, 0.03, -0.015), V(0.185, 0.19, 0.13)), "chest", plate)
    for x, e in SIDES:
        g.add(cone(p["chest"] + V(0, -0.1, -0.14), p["chest"] + V(x * 0.14, 0.13, -0.1), 0.012, 0.016), "chest", gold)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(f, w, 0.05, 0.06), "fore" + e, plate)
        g.add(belt(f, 0.055, 0.055, 0.016), "fore" + e, gold)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(k, an, 0.062, 0.05), "shin" + e, plate)
        g.add(ell(k + V(0, 0, -0.03), V(0.055, 0.07, 0.05)), "shin" + e, gold)
        g.add(cone(an + V(0, -0.04, 0.03), an + V(0, -0.06, -0.17), 0.05, 0.028), "foot" + e, plate)
    pauldron(m, plate, 1.2, 2, "metal", gold)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*fire, 4.5))
    dark = m.group("pupil", "leather", res=0.004, keep=0.6, k=0)
    spots = [("wing" + e, p["wing" + e] * 0.35 + p["wing2" + e] * 0.65 + V(0, -0.1, -0.02), 0.045) for _, e in SIDES]
    spots += [("wing2" + e, p["wing2" + e] + V(x * 0.22, -0.08, 0.02), 0.04) for x, e in SIDES]
    spots += [(f"tent{i}b", p[f"tent{i}b"] + V(0, -0.1, -0.02), 0.036) for i in range(4)] + [("chest", p["chest"] + V(0, 0.07, -0.145), 0.038)]
    for bone, at, r in spots:
        g.add(ell(at + V(0, 0, 0.004), V(r * 1.5, r * 1.05, r * 0.45)), bone, plate)
        eyes.add(ell(at + V(0, 0, -r * 0.25), V(r * 1.1, r * 0.66, r * 0.4)), bone, fire)
        dark.add(ell(at + V(0, 0, -r * 0.62), V(r * 0.15, r * 0.5, r * 0.12)), bone, (0.02, 0, 0))
    halo = m.group("halo", "metal", k=0.004, res=0.0105, keep=0.4)
    hot = m.group("halo_fire", k=0.0, res=0.0105, keep=0.5, glow=(*fire, 5.0))
    c = p["head"] + V(0, 0.2, 0.12)
    ring = [c + V(np.cos(a), np.sin(a), 0) * 0.27 for a in np.linspace(0, 2 * np.pi, 33)]
    for i, (a, b) in enumerate(zip(ring, ring[1:])):
        halo.add(cone(a, b, 0.019, 0.019), "head", (0.1, 0.08, 0.09))
        if i % 4 == 0:
            out = unit(a - c)
            halo.add(cone(a, a + out * (0.2 if i % 8 == 0 else 0.12), 0.024, 0.002), "head", (0.1, 0.08, 0.09))
            hot.add(ell(a + V(0, 0, -0.018), 0.015), "head", fire)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.09, 0), V(0, 0.2, 0.06), 0.15, 0.26, 10, 0.03, 1.2, 0.28), "skirt", (0.3, 0.06, 0.06))
    g.add(belt(p["hips"] + V(0, 0.09, 0), 0.165, 0.145, 0.026), "hips", gold)
    tufts(m, "hair", [(p["head"] + V(np.cos(a) * 0.07, 0.15, 0.02 + np.sin(a) * 0.07), V(np.cos(a) * 0.5, -0.4, 0.4 + np.sin(a)), "head") for a in np.linspace(-0.2, 3.34, 30)], 0.24, (0.75, 0.7, 0.68), 4, 0.02)
    sword(m, "hand_r", p["hand_r"] + V(-0.01, -0.08, -0.03), V(0.08, 0.35, -1), 1.05, 0.065, (*fire, 5.0), gold)
    veins(m, fire, 3.0, [("head", [p["head"] + V(x * 0.035, 0.07, -0.1), p["head"] + V(x * 0.04, 0.0, -0.085)]) for x, _ in SIDES], 0.005)
    return m


def bone_dragon():
    """Костяной дракон: крылья в лохмотьях и пламя душ в рёбрах."""
    j = quadruped(0.95, -0.4, 0.42, 0.19, (0.32, -0.28), (0.55, -0.58))
    c = j["chest"][1]
    for x, e in SIDES:
        root = c + V(x * 0.09, 0.16, 0.05)
        j["wing" + e] = ("chest", root)
        j["wing2" + e] = ("wing" + e, root + V(x * 0.6, 0.55, 0.12))
    j["tail2"] = ("tail", V(0, 0.95, 1.2))
    m = Model("bone_dragon", j, 2.0)
    p = m.pos
    bone, dark, soul = (0.6, 0.55, 0.46), (0.3, 0.26, 0.24), (0.3, 0.85, 1.0)
    b = m.group("bone", k=0.008, res=0.0115, bump=0.003, bump_freq=16, keep=0.35)
    spine = [p["head"] + V(0, 0.0, 0.05), p["neck"] + V(0, 0.08, 0), p["chest"] + V(0, 0.18, 0), p["spine"] + V(0, 0.13, 0), p["hips"] + V(0, 0.1, 0), p["tail"], p["tail2"], p["tail2"] + V(0.1, 0.1, 0.75)]
    names = ["neck", "neck", "chest", "spine", "hips", "tail", "tail2"]
    for a, q, name in zip(spine, spine[1:], names):
        n = max(int(np.linalg.norm(q - a) / 0.075), 3)
        for i in range(n):
            at = a + (q - a) * (i + 0.5) / n
            r = 0.062 if name not in ("tail", "tail2") else 0.055 - 0.018 * (name == "tail2") * (1 + i / n)
            b.add(ell(at, V(r, r * 0.8, r * 0.75), basis(V(0, 1, 0))), name, bone if i % 2 else dark)
            b.add(cone(at + V(0, r * 0.5, 0), at + V(0, r * 2.6, r * 1.2), r * 0.4, 0.003), name, bone)
            for x, _ in SIDES:
                b.add(cone(at, at + V(x * r * 1.9, -r * 0.4, r * 0.4), r * 0.32, 0.004), name, bone)
    end = spine[-1]
    for x in (-1, 1):
        b.add(cone(end - V(0, 0, 0.05), end + V(x * 0.2, 0.05, 0.22), 0.04, 0.003), "tail2", bone)
    for i in range(7):
        t = i / 6
        at = (p["chest"] + V(0, 0.17, -0.12)) * (1 - t) + (p["spine"] + V(0, 0.12, 0.2)) * t
        w, d = 0.27 - 0.09 * t, 0.42 - 0.16 * t
        for x, _ in SIDES:
            rib(m, [at, at + V(x * w * 1.35, 0.02, 0.03), at + V(x * w * 1.1, -d, 0.0), at + V(x * 0.04, -d * 1.1, -0.03)], 0.026, 0.012, "chest" if t < 0.5 else "spine", bone, 9)
    b.add(cone(p["chest"] + V(0, -0.27, -0.18), p["spine"] + V(0, -0.2, 0), 0.03, 0.018), "chest", bone)
    for x, e in SIDES:
        b.add(ell(p["thigh" + e] + V(0, 0.05, 0), V(0.07, 0.12, 0.12)), "hips", bone)
        b.add(ell(p["arm" + e] + V(0, 0.08, 0), V(0.05, 0.14, 0.09)), "chest", bone)
        for up, mid, low, r in (("thigh", "shin", "foot", 1.2), ("arm", "fore", "hand", 1.0)):
            a, k, f = p[up + e], p[mid + e], p[low + e]
            b.add(cone(a, k, 0.036 * r, 0.03 * r), up + e, bone)
            b.add(ell(k, 0.055 * r), mid + e, dark)
            for z in (-0.02, 0.02):
                b.add(cone(k + V(0, 0, z), f + V(0, 0, z), 0.022 * r, 0.018 * r), mid + e, bone)
            b.add(ell(f, 0.045 * r), low + e, dark)
            for i in range(4):
                toe = f + V((i - 1.5) * 0.045, -0.06, -0.12)
                b.add(cone(f, toe, 0.022, 0.018), low + e, bone)
                b.add(cone(toe, toe + V((i - 1.5) * 0.015, -0.055, -0.1), 0.018, 0.001), low + e, dark)
    o = p["head"]
    h = m.group("skull", "bone", k=0.016, res=0.0085, bump=0.003, bump_freq=22, keep=0.35)
    h.add(ell(o + V(0, 0.06, -0.02), V(0.11, 0.09, 0.14)), "head", bone)
    h.add(cone(o + V(0, 0.05, -0.1), o + V(0, 0.0, -0.44), 0.085, 0.042), "head", bone, 0.03)
    eyes = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*soul, 7.0))
    for x, _ in SIDES:
        h.add(cone(o + V(x * 0.05, 0.11, -0.08), o + V(x * 0.09, 0.07, -0.19), 0.026, 0.02), "head", bone)
        h.cut(ell(o + V(x * 0.085, 0.055, -0.15), V(0.035, 0.028, 0.045)), 0.008)
        eyes.add(ell(o + V(x * 0.07, 0.055, -0.145), 0.018), "head", soul)
        h.cut(ell(o + V(x * 0.022, 0.025, -0.45), V(0.013, 0.018, 0.045)), 0.005)
        h.add(cone(o + V(x * 0.075, -0.03, -0.02), o + V(x * 0.03, -0.13, -0.4), 0.026, 0.016), "head", bone, 0.008)
        for i in range(8):
            z = -0.15 - 0.036 * i
            big = 1.7 if i == 6 else 1.0
            h.add(cone(o + V(x * (0.066 - 0.004 * i), -0.005 - 0.004 * i, z), o + V(x * (0.066 - 0.004 * i), -0.05 * big - 0.004 * i, z), 0.011, 0.001), "head", (0.75, 0.7, 0.58), 0.002)
            h.add(cone(o + V(x * (0.062 - 0.004 * i), -0.055 - 0.009 * i, z), o + V(x * (0.062 - 0.004 * i), -0.02 - 0.009 * i, z), 0.009, 0.001), "head", (0.75, 0.7, 0.58), 0.002)
        for pts, r in (([(0.07, 0.11, 0.05), (0.15, 0.2, 0.2), (0.14, 0.32, 0.4), (0.2, 0.26, 0.56)], 0.042), ([(0.1, 0.05, 0.05), (0.22, 0.06, 0.16), (0.26, 0.02, 0.3)], 0.028)):
            for i, f in enumerate(curve([o + V(x * a, q, z) for a, q, z in pts], r, 0.002, 12)):
                h.add(f, "head", np.array(dark) * (1 + 0.5 * (i % 2)))
    wings(m, bone, (0.2, 0.2, 0.26), 1.45, 1.25, 1.15)
    fire = m.group("fire", k=0.03, res=0.0135, keep=0.4, glow=(*soul, 4.0))
    core = p["chest"] + V(0, -0.02, 0.06)
    fire.add(ell(core, V(0.095, 0.11, 0.17)), "chest", soul)
    for i in range(12):
        a = i * 0.85
        q = core + V(np.cos(a) * 0.06, 0.03, np.sin(a) * 0.13)
        fire.add(cone(q, q + V(np.cos(a) * 0.08, 0.17 + 0.04 * (i % 3), np.sin(a) * 0.06 + 0.06), 0.045, 0.002), "chest", soul)
    maw = m.group("maw", k=0.01, res=0.0085, keep=0.5, glow=(*soul, 4.0))
    maw.add(cone(o + V(0, -0.03, -0.08), o + V(0, -0.055, -0.3), 0.034, 0.012), "head", soul)
    return m


ALL = [bone_dragon, seraph, minotaur, cerberus, scorpion, magma, lich, doom_centaur, gorgon, devourer]
