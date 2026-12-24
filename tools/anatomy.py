"""Части тела, одежда и оружие, из которых собираются модели."""
import numpy as np

from sculpt import V, basis, belt, box, cone, crystal, ell, skirt, unit

SIDES = ((-1, "_l"), (1, "_r"))
BONE = (0.78, 0.72, 0.58)
STEEL = (0.32, 0.33, 0.38)


def skeleton(sh=0.2, hunch=0.0, arm=1.0, spread=1.0, crouch=0.0, extra=None):
    """Точки костей для фигуры ростом 1.8. hunch: наклон вперёд, crouch: согнутые колени."""
    h = lambda y, z=0.0: V(0, y - crouch * 0.12 - hunch * max(y - 1.0, 0) * 0.35, z - hunch * max(y - 0.95, 0) * 0.9)
    j = {"hips": (None, h(0.95)), "spine": ("hips", h(1.1)), "chest": ("spine", h(1.28)),
         "neck": ("chest", h(1.5)), "head": ("neck", h(1.59, -0.02 - hunch * 0.06))}
    for s, e in SIDES:
        a = h(1.44) + V(s * sh, 0, 0)
        elbow = a + V(s * 0.075, -0.28, 0.03 + hunch * 0.03) * arm
        wrist = elbow + V(s * 0.02, -0.25, -0.09 - hunch * 0.08) * arm
        j["arm" + e] = ("chest", a)
        j["fore" + e] = ("arm" + e, elbow)
        j["hand" + e] = ("fore" + e, wrist)
        hip = h(0.93) + V(s * 0.095 * spread, 0, 0)
        ankle = V(s * 0.12 * spread, 0.1, 0.04)
        j["thigh" + e] = ("hips", hip)
        j["shin" + e] = ("thigh" + e, V(s * 0.12 * spread, 0.51 - crouch * 0.06, -0.03 - crouch * 0.16))
        j["foot" + e] = ("shin" + e, ankle)
    for name, (parent, at) in (extra or {}).items():
        j[name] = (parent, V(*at))
    return j


def body(m, g, col, bulk=1.0, limb=1.0, dark=None, hands=1.0, feet=True, torso=True, legs=True):
    """Мускулистое тело. torso=False, если грудь целиком закрыта одеждой."""
    p, d = m.pos, dark if dark is not None else np.array(col) * 0.7
    c = p["chest"]
    fwd = unit(p["neck"] - p["spine"])
    front = unit(V(0, fwd[2], -fwd[1]))
    g.add(ell(c + fwd * 0.05, V(0.165, 0.2, 0.115) * bulk, basis(fwd)), "chest", col)
    g.add(cone(p["spine"], p["hips"], 0.115 * bulk, 0.12 * bulk), "spine", col)
    g.add(ell(p["hips"], V(0.145, 0.11, 0.11) * bulk), "hips", d)
    g.add(cone(p["neck"] - fwd * 0.03, p["head"] + V(0, 0.03, 0), 0.062 * limb, 0.052 * limb), "neck", col)
    g.add(ell(p["hips"] - front * 0.05 * bulk + V(0, -0.03, 0), V(0.13, 0.08, 0.075) * bulk), "hips", d, 0.03)
    if torso:
        _torso_details(p, g, col, bulk, fwd, front)
    for i in range(3 if torso else 0):
        for s in (-1, 1):
            at = p["spine"] + fwd * (0.12 - i * 0.075) + front * 0.1 * bulk + V(s * 0.042 * bulk, 0, 0)
            g.add(ell(at, V(0.037, 0.034, 0.022) * bulk), "spine", col, 0.012)
    for s, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        if torso:
            g.add(ell(c + fwd * 0.1 + front * 0.085 * bulk + V(s * 0.078 * bulk, 0, 0), V(0.085, 0.062, 0.04) * bulk), "chest", col, 0.015)
        g.add(cone(p["neck"], a, 0.055 * bulk, 0.06 * bulk), "chest", col)
        if torso:
            g.add(ell(c - front * 0.07 * bulk + V(s * 0.09 * bulk, 0.02, 0), V(0.08, 0.15, 0.05) * bulk), "chest", col)
        g.add(ell(a + V(s * 0.012, -0.02, 0), V(0.068, 0.085, 0.068) * limb), "arm" + e, col, 0.02)
        g.add(cone(a, f, 0.05 * limb, 0.04 * limb), "arm" + e, col)
        g.add(ell(a * 0.5 + f * 0.5 + front * 0.014, V(0.047, 0.09, 0.05) * limb, basis(f - a)), "arm" + e, col, 0.015)
        # Плечо из трёх пучков, трицепс и локоть.
        for lean in (-1, 0, 1):
            g.add(ell(a + V(s * 0.03, -0.045, 0) + front * lean * 0.034 * limb, V(0.03, 0.07, 0.024) * limb, basis(f - a)), "arm" + e, col, 0.008)
        g.add(ell(a * 0.45 + f * 0.55 - front * 0.03 * limb, V(0.036, 0.08, 0.028) * limb, basis(f - a)), "arm" + e, col, 0.01)
        g.add(ell(f - front * 0.03 * limb, 0.024 * limb), "fore" + e, col, 0.012)
        g.add(ell(f * 0.78 + w * 0.22 + V(s * 0.02, 0, -0.012) * limb, V(0.022, 0.085, 0.026) * limb, basis(w - f)), "fore" + e, col, 0.008)
        g.add(ell(f * 0.7 + w * 0.3, V(0.048, 0.1, 0.045) * limb, basis(w - f)), "fore" + e, col, 0.02)
        g.add(cone(f, w, 0.04 * limb, 0.028 * limb), "fore" + e, col)
        if hands:
            hand(m, g, s, e, d, hands * limb)
        if not legs:
            continue
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        g.add(cone(t, k, 0.088 * limb, 0.056 * limb), "thigh" + e, d)
        g.add(ell(t * 0.55 + k * 0.45 + V(0, 0, -0.025), V(0.065, 0.14, 0.06) * limb, basis(k - t)), "thigh" + e, d, 0.02)
        g.add(cone(k, an, 0.052 * limb, 0.034 * limb), "shin" + e, d)
        g.add(ell(k * 0.68 + an * 0.32 + V(0, 0, 0.03), V(0.046, 0.11, 0.048) * limb, basis(an - k)), "shin" + e, d, 0.02)
        # Квадрицепс по обе стороны бедра, коленная чашечка, кость голени.
        for side in (-1, 1):
            g.add(ell(t * 0.35 + k * 0.65 + V(side * 0.032, 0, -0.035) * limb, V(0.03, 0.085, 0.03) * limb, basis(k - t)), "thigh" + e, d, 0.01)
        g.add(ell(k + V(0, 0.005, -0.045) * limb, V(0.03, 0.036, 0.022) * limb), "shin" + e, d, 0.01)
        g.add(cone(k + V(0, -0.04, -0.04) * limb, an + V(0, 0.05, -0.018) * limb, 0.014 * limb, 0.01 * limb), "shin" + e, d, 0.02)
        if feet:
            for i in range(4):
                toe = an + V(s * 0.02 + (i - 1.5) * 0.019 * limb, -0.075, -0.15)
                g.add(cone(toe + V(0, 0.012, 0.05), toe + V(0, 0, -0.045 + abs(i - 1.2) * 0.008), 0.013 * limb, 0.01 * limb), "foot" + e, d, 0.008)
            g.add(cone(an + V(0, -0.05, 0.02), an + V(s * 0.02, -0.065, -0.15), 0.046 * limb, 0.034 * limb), "foot" + e, d)


def _torso_details(p, g, col, bulk, fwd, front):
    """Ключицы, жилы шеи, зубчатые мышцы, рёбра и желоб позвоночника."""
    c, top = p["chest"], p["neck"]
    for s, e in SIDES:
        a = p["arm" + e]
        notch = top - fwd * 0.04 + front * 0.055 * bulk + V(s * 0.012, 0, 0)
        g.add(cone(notch, a * 0.8 + top * 0.2 + front * 0.045 * bulk, 0.011 * bulk, 0.013 * bulk), "chest", col, 0.012)
        g.add(cone(notch, p["head"] + V(s * 0.05, 0.03, 0.01), 0.011 * bulk, 0.013 * bulk), "neck", col, 0.01)
        for i in range(4):
            rib = c + fwd * (0.0 - i * 0.042) + front * (0.075 - i * 0.006) * bulk + V(s * (0.125 - i * 0.008) * bulk, 0, 0)
            g.add(cone(rib, rib - front * 0.07 * bulk + V(s * 0.012, 0.022, 0) * bulk, 0.013 * bulk, 0.01 * bulk), "chest", col, 0.009)
        g.add(ell(c - front * 0.105 * bulk + fwd * 0.07 + V(s * 0.075 * bulk, 0, 0), V(0.045, 0.075, 0.02) * bulk), "chest", col, 0.012)
    g.cut(cone(c + fwd * 0.12 - front * 0.135 * bulk, p["spine"] - front * 0.125 * bulk, 0.012 * bulk, 0.01 * bulk), 0.02)
    g.cut(cone(c + fwd * 0.12 + front * 0.135 * bulk, c - fwd * 0.03 + front * 0.13 * bulk, 0.007 * bulk, 0.006 * bulk), 0.015)


def hand(m, g, s, e, col, size, spread=1.0):
    w, f = m.pos["hand" + e], m.pos["fore" + e]
    d = unit(w - f + V(0, -0.05, -0.03))
    side = unit(np.cross(d, V(s, 0, 0)))  # вдоль ладони, от большого пальца
    palm = w + d * 0.045 * size
    g.add(ell(palm, V(0.02, 0.048, 0.04) * size, np.stack([unit(np.cross(d, side)), d, side])), "hand" + e, col, 0.012)
    tips = []
    inward = V(-s, 0, 0)
    for i in range(4):
        root = palm + d * 0.035 * size + side * (i - 1.5) * 0.021 * size
        mid = root + (d + side * (i - 1.5) * 0.14 * spread) * 0.045 * size
        tip = mid + (d * 0.75 + inward * 0.6 + side * (i - 1.5) * 0.1 * spread) * 0.045 * size
        g.add(cone(root, mid, 0.0125 * size, 0.011 * size), "hand" + e, col, 0.006)
        g.add(cone(mid, tip, 0.011 * size, 0.008 * size), "hand" + e, col, 0.004)
        tips.append((tip, unit(tip - mid)))
    sign = 1 if side[2] > 0 else -1
    root = palm - side * sign * 0.03 * size
    tip = root + (-side * sign * 0.7 + d * 0.8 + inward * 0.3) * 0.06 * size
    g.add(cone(root, tip, 0.014 * size, 0.009 * size), "hand" + e, col, 0.008)
    tips.append((tip, unit(tip - root)))
    m.tips = getattr(m, "tips", {})
    m.tips[e] = tips


def claws(m, length, width=0.009, color=BONE):
    g = m.group("bone", k=0.004, res=0.008, keep=0.5)
    for _, e in SIDES:
        for tip, d in m.tips[e]:
            bend = tip + d * length * 0.55 + V(0, -0.1, 0) * length
            g.add(cone(tip - d * 0.01, bend, width, width * 0.75), "hand" + e, color)
            g.add(cone(bend, tip + d * length * 0.8 + V(0, -0.5, 0) * length, width * 0.75, 0.0015), "hand" + e, color)


def head(m, g, col, eye, size=1.0, jaw=1.0, snout=0.0, ears=0.0, mouth=0.008, teeth=False, eye_size=1.0):
    """Лицо со злым взглядом и светящимися глазами. Лепится мельче, чем тело."""
    g = m.group("face", g.mat, k=g.k, res=0.0062, bump=g.bump * 0.5, bump_freq=g.bump_freq * 2, keep=0.4)
    g.add(cone(m.pos["neck"], m.pos["head"] + V(0, 0.03, 0) * size, 0.05 * size, 0.05 * size), "neck", col)
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    a = lambda f, k=0.02, c=col: g.add(f, "head", c, k * size)
    a(ell(q(0, 0.1, 0.005), V(0.074, 0.092, 0.094) * size), 0.03)
    a(cone(q(0, 0.075, -0.04), q(0, 0.005, -0.05 - snout * 0.5), 0.056 * size, 0.036 * size))
    a(ell(q(0, -0.012, -0.056 - snout * 0.6), V(0.043 * jaw, 0.026 * jaw, 0.042 + snout * 0.4) * size))
    if snout:
        a(cone(q(0, 0.055, -0.07), q(0, 0.035, -0.09 - snout), 0.045 * size, 0.026 * size))
    else:
        a(cone(q(0, 0.088, -0.094), q(0, 0.05, -0.112), 0.008 * size, 0.013 * size), 0.012)
    for s, e in SIDES:
        a(ell(q(s * 0.047, 0.048, -0.066), V(0.02, 0.016, 0.022) * size), 0.018)
        a(cone(q(s * 0.012, 0.098, -0.098), q(s * 0.062, 0.122, -0.066), 0.013 * size, 0.011 * size), 0.012)
        g.cut(ell(q(s * 0.034, 0.08, -0.1), V(0.021, 0.013, 0.02) * size), 0.008 * size)
        # Впалые виски и щёки, складка от носа, веки и ноздри.
        g.cut(ell(q(s * 0.082, 0.1, -0.045), V(0.014, 0.026, 0.03) * size), 0.02 * size)
        g.cut(ell(q(s * 0.062, 0.015, -0.06), V(0.014, 0.024, 0.026) * size), 0.022 * size)
        a(cone(q(s * 0.018, 0.052, -0.1), q(s * 0.036, 0.006, -0.088 - snout * 0.5), 0.006 * size, 0.005 * size), 0.008)
        a(cone(q(s * 0.016, 0.071, -0.099), q(s * 0.055, 0.076, -0.082), 0.0055 * size, 0.005 * size), 0.006)
        for i in range(2):
            a(cone(q(s * 0.008, 0.112 + 0.016 * i, -0.1 + 0.006 * i), q(s * 0.05, 0.136 + 0.014 * i, -0.082 + 0.01 * i), 0.0045 * size, 0.004 * size), 0.007)
        if not snout:
            g.cut(ell(q(s * 0.007, 0.043, -0.117), V(0.0035, 0.004, 0.008) * size), 0.003)
        if ears:
            a(cone(q(s * 0.07, 0.07, 0.01), q(s * (0.08 + 0.05 * ears), 0.1 + 0.09 * ears, 0.035), 0.02 * size, 0.004 * size), 0.012)
        glow = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*eye, 3.0))
        glow.add(ell(q(s * 0.034, 0.081, -0.081), V(0.016, 0.009, 0.012) * size * eye_size), "head", eye)
        pupil = m.group("pupil", "leather", res=0.004, keep=0.6, k=0)
        pupil.add(ell(q(s * 0.034, 0.081, -0.0905), V(0.0028, 0.0085, 0.0042) * size * eye_size), "head", (0.02, 0.0, 0.01))
    z = -0.1 - snout
    g.cut(ell(q(0, 0.014, z), V(0.036 * jaw, mouth, 0.04 + snout * 0.6) * size), 0.006 * size)
    if teeth:
        b = m.group("bone", k=0.004, res=0.008, keep=0.5)
        for i in range(-3, 4):
            big = 1.7 if abs(i) == 2 else 1.0
            x, zz = i * 0.0095 * jaw, z + 0.012 + abs(i) * 0.005 + snout * 0.2
            b.add(cone(q(x, 0.014 + mouth, zz), q(x, 0.014 + mouth - 0.014 * big, zz - 0.003), 0.0055 * size, 0.0012 * size), "head", BONE)
            b.add(cone(q(x + 0.004, 0.014 - mouth, zz), q(x + 0.004, 0.014 - mouth + 0.011 * big, zz - 0.003), 0.005 * size, 0.0012 * size), "head", BONE)


def curve(points, r0, r1, n=10):
    """Гладкая сужающаяся дуга через опорные точки (Безье)."""
    pts = [np.asarray(x, float) for x in points]

    def at(t):
        q = pts
        while len(q) > 1:
            q = [a + (b - a) * t for a, b in zip(q, q[1:])]
        return q[0]
    line = [at(i / n) for i in range(n + 1)]
    rad = [r0 + (r1 - r0) * i / n for i in range(n + 1)]
    return [cone(line[i], line[i + 1], rad[i], rad[i + 1]) for i in range(n)]


def horns(m, points, r=0.022, color=(0.16, 0.13, 0.12), size=1.0, rings=True):
    g = m.group("horn", "bone", k=0.006, res=0.009, keep=0.35)
    for s, _ in SIDES:
        pts = [m.pos["head"] + V(x * s, y, z) * size for x, y, z in points]
        for i, f in enumerate(curve(pts, r, 0.002, 14)):
            g.add(f, "head", np.array(color) * (1.0 + 0.7 * i / 14 + (0.35 if rings and i % 2 else 0)))


def hood(m, col, size=1.0):
    g = m.group("cloth", k=0.03, bump=0.004, bump_freq=7)
    o = m.pos["head"]
    g.add(ell(o + V(0, 0.1, 0.02) * size, V(0.112, 0.135, 0.128) * size), "head", col)
    g.add(cone(o + V(0, 0.18, 0.05) * size, o + V(0, 0.17, 0.16) * size, 0.07 * size, 0.02 * size), "head", col)
    g.add(ell(m.pos["neck"] + V(0, 0.02, 0.01), V(0.17, 0.075, 0.13)), "chest", col)
    g.cut(ell(o + V(0, 0.062, -0.125) * size, V(0.074, 0.115, 0.13) * size), 0.012)


def robe(m, col, trim, bottom=0.08, wide=0.3, bulk=1.0, sleeves=True, folds=9, rag=0.04, drift=0.03):
    g = m.group("cloth", k=0.03, bump=0.004, bump_freq=7)
    p = m.pos
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.185, 0.215, 0.135) * bulk), "chest", col)
    g.add(cone(p["chest"], p["hips"], 0.14 * bulk, 0.135 * bulk), "spine", col)
    g.add(skirt(p["hips"] + V(0, 0.12, 0), V(0, bottom, drift), 0.14 * bulk, wide, folds, 0.03, 1.25, rag), "skirt", col)
    if sleeves:
        for s, e in SIDES:
            a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
            g.add(cone(a, f, 0.075 * bulk, 0.062), "arm" + e, col)
            g.add(cone(f, w, 0.06, 0.088), "fore" + e, col)
            g.cut(ell(w + unit(w - f) * 0.06, V(0.07, 0.07, 0.07)), 0.01)
    b = m.group("leather", k=0.01, res=0.011)
    y = p["hips"] + V(0, 0.09, 0)
    b.add(belt(y, 0.165 * bulk, 0.15 * bulk, 0.026), "hips", trim)
    b.add(box(y + V(0, 0, -0.145) * bulk, V(0.035, 0.036, 0.018), 0.008), "hips", BONE)


def cape(m, col, width=0.5, length=1.25, top=None, back=0.13, rag=0.12):
    """Рваный плащ на двух костях."""
    nu, nv = 25, 18
    top = m.pos["neck"] + V(0, 0.0, back) if top is None else top
    pts, t_all = [], []
    rng = np.random.RandomState(5)
    ragged = rng.rand(nu) * rag
    for j in range(nv):
        for i in range(nu):
            u, t = i / (nu - 1) * 2 - 1, j / (nv - 1)
            w = width * (0.62 + 0.5 * t)
            y = -t * (length - ragged[i])
            wrap = (1 - t) * 0.12 * u * u
            pts.append(top + V(u * w, y, 0.05 + t * 0.2 - wrap + 0.045 * t * np.sin(u * 11) + 0.02 * np.sin(u * 5)))
            t_all.append(t)
    tris = [q for j in range(nv - 1) for i in range(nu - 1)
            for q in ((j * nu + i, j * nu + i + 1, (j + 1) * nu + i), (j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i))]
    t = np.array(t_all)
    low = np.clip((t - 0.35) / 0.4, 0, 1)
    up = np.clip(t / 0.25, 0, 1)
    m.surface(pts, tris, {"chest": 1 - up, "cape": up * (1 - low), "cape2": up * low}, col)


def cape_bones(j, length=1.25):
    n = j["neck"][1]
    j["cape"] = ("chest", n + V(0, 0, 0.13))
    j["cape2"] = ("cape", n + V(0, -length * 0.5, 0.2))
    return j


def pauldron(m, col, size=1.0, spikes=0, mat="metal", spike_color=BONE):
    g = m.group(mat, k=0.008, res=0.01)
    for s, e in SIDES:
        a = m.pos["arm" + e]
        for i in range(3):
            at = a + V(s * (0.03 + 0.022 * i), 0.035 - 0.045 * i, 0) * size
            r = V(0.095 - 0.006 * i, 0.062, 0.1 - 0.006 * i) * size
            g.add(ell(at, r, basis(V(s * -0.35, 1, 0))), "arm" + e, np.array(col) * (1.1 - 0.12 * i), 0.004)
        for i in range(spikes):
            z = (i - (spikes - 1) / 2) * 0.06 * size
            b = m.group("bone", k=0.004, res=0.008, keep=0.5)
            root = a + V(s * 0.06 * size, 0.07 * size, z)
            b.add(cone(root, root + V(s * 0.1, 0.13, z * 0.8) * size, 0.022 * size, 0.002), "arm" + e, spike_color)


def wing_bones(j, reach=1.0, up=1.0):
    n = j["chest"][1]
    for s, e in SIDES:
        root = n + V(s * 0.07, 0.12, 0.11)
        j["wing" + e] = ("chest", root)
        j["wing2" + e] = ("wing" + e, root + V(s * 0.42 * reach, 0.42 * up, 0.16))
    return j


def wings(m, skin, membrane, reach=1.0, up=1.0, thick=1.0):
    g = m.group("wing", "skin", k=0.012, res=0.014, keep=0.3)
    for s, e in SIDES:
        root, wrist = m.pos["wing" + e], m.pos["wing2" + e]
        g.add(cone(root, wrist, 0.045 * thick, 0.03 * thick), "wing" + e, skin)
        ends = [(1.25, 0.55, 0.22), (1.35, -0.1, 0.3), (1.0, -0.62, 0.34), (0.5, -0.85, 0.3)]
        fingers = []
        for x, y, z in ends:
            tip = root + V(s * x * reach, y * up, z)
            mid = wrist * 0.5 + tip * 0.5 + V(s * 0.09, 0.14 * up, 0.04)
            line = [((1 - t) ** 2)[..., None] * wrist + (2 * t * (1 - t))[..., None] * mid + (t ** 2)[..., None] * tip
                    for t in [np.linspace(0, 1, 13)]][0]
            for i in range(12):
                r = lambda q: (0.022 * (1 - q / 12) + 0.005) * thick
                g.add(cone(line[i], line[i + 1], r(i), r(i + 1)), "wing2" + e, skin)
            fingers.append(line)
        g.add(cone(wrist, wrist + V(s * 0.02, 0.16, -0.05), 0.02 * thick, 0.002), "wing2" + e, BONE)
        base = np.linspace(root, root + V(s * 0.06, -0.55 * up, 0.12), 13)
        strips = [(fingers[i], fingers[i + 1], False) for i in range(3)] + [(fingers[3], base, True)]
        for a, b, inner in strips:
            n = 11
            pts, w = [], []
            for i in range(13):
                for k in range(n):
                    u = k / (n - 1)
                    t = i / 12 * (1 - 0.3 * np.sin(np.pi * u)) * 12
                    lo = min(int(t), 11)
                    fr = t - lo
                    pa = a[lo] * (1 - fr) + a[lo + 1] * fr
                    pb = b[lo] * (1 - fr) + b[lo + 1] * fr
                    pts.append(pa * (1 - u) + pb * u + V(0, 0, 0.05 * np.sin(np.pi * u)))
                    w.append(1 - u if inner else 1.0)
            tris = [q for i in range(12) for k in range(n - 1)
                    for q in ((i * n + k, i * n + k + 1, (i + 1) * n + k), (i * n + k + 1, (i + 1) * n + k + 1, (i + 1) * n + k))]
            w = np.array(w)
            m.surface(pts, tris, {"wing2" + e: w, "wing" + e: 1 - w}, membrane, "leather")


def veins(m, color, strength, lines, r=0.007):
    """Светящиеся трещины: ломаные линии по телу."""
    g = m.group("veins", k=0.004, res=0.009, keep=0.5, glow=(*color, strength))
    for bone, pts in lines:
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            g.add(cone(a, b, r * (1 - 0.12 * i), r * (0.88 - 0.12 * i)), bone, color)


def chest_cracks(m, bulk, depth):
    """Точки трещин на груди перед телом."""
    c = m.pos["chest"]
    z = -depth * bulk
    out = []
    for s in (-1, 1):
        out.append(("chest", [c + V(0, 0.05, z - 0.012), c + V(s * 0.05, 0.09, z), c + V(s * 0.075, 0.15, z + 0.02), c + V(s * 0.13, 0.17, z + 0.06)]))
        out.append(("chest", [c + V(0, 0.03, z - 0.01), c + V(s * 0.045, -0.02, z), c + V(s * 0.04, -0.09, z + 0.01), c + V(s * 0.09, -0.13, z + 0.04)]))
    return out


def sword(m, bone, grip, d, length, width, glow, col=STEEL):
    """Пылающий меч: тёмная рукоять и светящееся лезвие."""
    d = unit(d)
    rot = basis(d, (1, 0, 0))
    g = m.group("metal", k=0.008, res=0.01)
    g.add(cone(grip - d * 0.12, grip + d * 0.12, 0.018, 0.018), bone, (0.12, 0.07, 0.06))
    g.add(ell(grip - d * 0.14, V(0.03, 0.03, 0.03)), bone, col)
    side = rot[2]
    for s in (-1, 1):
        g.add(cone(grip + d * 0.13, grip + d * 0.18 + side * s * 0.13, 0.026, 0.01), bone, col)
    b = m.group("blade", k=0.0, res=0.012, keep=0.5, glow=glow)
    b.add(crystal_flat(grip + d * 0.13, grip + d * (0.13 + length), width, rot), bone, glow[:3])


def crystal_flat(a, b, w, rot):
    length = np.linalg.norm(b - a)

    def f(p):
        q = (p - a) @ rot.T
        t = q[:, 1] / length
        wave = 0.12 * w * np.sin(t * 26)
        width = w * np.where(t < 0.8, 1 - 0.25 * t, (1 - t) / 0.2 * 0.8)
        return np.maximum((np.abs(q[:, 0]) * 2.6 + np.abs(q[:, 2] + wave) - width) * 0.36, -q[:, 1])
    return f


def rib(m, points, r0, r1, bone, color, n=8, group="bone"):
    """Дуга из кости, шипа или жгута."""
    for f in curve(points, r0, r1, n):
        m.groups[group].add(f, bone, color)


def bones_body(m, col=BONE, bulk=1.0):
    """Голый скелет: рёбра, позвоночник и тонкие кости."""
    p = m.pos
    dark = np.array(col) * 0.7
    g = m.group("bone", k=0.008, res=0.0095, bump=0.002, bump_freq=20, keep=0.4)
    line = [p["hips"], p["spine"], p["chest"], p["neck"], p["head"]]
    for a, b, bone in zip(line, line[1:], ("hips", "spine", "chest", "neck")):
        for i in range(4):
            g.add(ell(a + (b - a) * (i + 0.5) / 4 + V(0, 0, 0.02), V(0.028, 0.02, 0.032) * bulk), bone, dark)
    c = p["chest"]
    for x, e in SIDES:
        for i in range(6):
            y, w = 0.14 - i * 0.05, (0.1, 0.13, 0.145, 0.145, 0.13, 0.1)[i] * bulk
            rib(m, [c + V(0, y + 0.03, 0.05), c + V(x * w * 1.5, y + 0.02, 0.03), c + V(x * w * 1.1, y - 0.03, -0.14), c + V(x * 0.02, y - 0.02, -0.11)], 0.011, 0.009, "chest", col, 9)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(p["neck"] + V(0, -0.03, -0.02), a, 0.013, 0.015), "chest", col)
        g.add(ell(a, 0.034 * bulk), "arm" + e, col)
        g.add(cone(a, f, 0.019, 0.016), "arm" + e, col)
        g.add(ell(f, 0.026), "fore" + e, dark)
        for z in (-0.012, 0.012):
            g.add(cone(f + V(0, 0, z), w + V(0, 0, z), 0.012, 0.01), "fore" + e, col)
        hand(m, g, x, e, col, 0.95)
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        g.add(ell(t * 0.7 + p["hips"] * 0.3, V(0.06, 0.055, 0.04)), "hips", col)
        g.add(cone(t, k, 0.025, 0.02), "thigh" + e, col)
        g.add(ell(k, V(0.032, 0.032, 0.036)), "shin" + e, dark)
        g.add(cone(k, an, 0.02, 0.016), "shin" + e, col)
        g.add(cone(an + V(0, -0.05, 0.03), an + V(x * 0.02, -0.07, -0.15), 0.028, 0.018), "foot" + e, col)


def skull(m, eye, size=1.0, jaw=1.0, col=BONE):
    g = m.group("skull", "bone", k=0.014, res=0.0085, bump=0.002, bump_freq=20)
    head(m, g, col, eye, size, jaw, mouth=0.02, teeth=True, eye_size=1.3)


def lamellar(m, at, bone, wide, rows, col, trim, depth=0.014, tall=0.045, out=(0, 0, -1), group="metal"):
    """Ряды пластин самурайского доспеха, каждый следующий чуть шире."""
    g = m.group(group, k=0.004, res=0.01, keep=0.35)
    front = unit(V(*out))
    rot = np.stack([unit(np.cross(V(0, 1, 0), front)), V(0, 1, 0), front])
    for i in range(rows):
        center = np.asarray(at, float) + V(0, -tall * 1.5 * i, 0) + front * 0.012 * i
        size = V(wide * (1 + 0.07 * i), tall, depth)
        g.add(box(center, size, 0.008, rot), bone, col if i % 2 else np.array(col) * 1.3)
        g.add(box(center + V(0, -tall, 0) + front * 0.006, V(size[0], 0.007, depth * 1.2), 0.004, rot), bone, trim)


def samurai(m, col, trim, bulk=1.0, helmet=True):
    """Доспех: кираса, наплечники, набедренники, рукава и шлем с рогами."""
    p = m.pos
    g = m.group("metal", k=0.004, res=0.01, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.03, 0), V(0.205, 0.215, 0.15) * bulk), "chest", col, 0.02)
    g.add(cone(p["chest"], p["hips"], 0.15 * bulk, 0.145 * bulk), "spine", col, 0.02)
    for i in range(4):
        lamellar(m, p["chest"] + V(0, 0.09 - i * 0.075, -0.142 * bulk), "chest" if i < 2 else "spine", 0.125 * bulk, 1, col, trim)
    g.add(belt(p["hips"] + V(0, 0.09, 0), 0.175 * bulk, 0.155 * bulk, 0.03), "hips", trim)
    for i in range(7):
        a = i / 7 * 2 * np.pi - np.pi / 2
        d = V(np.cos(a), 0, np.sin(a))
        bone = "thigh_l" if d[0] < -0.3 else "thigh_r" if d[0] > 0.3 else "hips"
        lamellar(m, p["hips"] + V(d[0] * 0.17, 0.03, d[2] * 0.15) * bulk, bone, 0.066 * bulk, 4, col, trim, out=d)
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        lamellar(m, a + V(x * 0.075, 0.05, 0) * bulk, "arm" + e, 0.1 * bulk, 4, col, trim, 0.016, 0.04, (x, 0.25, 0))
        g.add(cone(f * 0.8 + w * 0.2, w, 0.055 * bulk, 0.05 * bulk), "fore" + e, col)
        g.add(cone(f * 0.5 + w * 0.5, w, 0.03 * bulk, 0.02 * bulk), "fore" + e, trim)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(k + V(0, -0.03, -0.01), an, 0.062 * bulk, 0.05 * bulk), "shin" + e, col)
        g.add(ell(k + V(0, 0, -0.03), V(0.06, 0.07, 0.05) * bulk), "shin" + e, trim)
    if helmet:
        kabuto(m, col, trim)


def kabuto(m, col, trim, size=1.0, crest=1.0):
    g = m.group("metal", k=0.004, res=0.01, keep=0.35)
    o = m.pos["head"]
    q = lambda x, y, z: o + V(x, y, z) * size
    g.add(ell(q(0, 0.14, 0.01), V(0.108, 0.105, 0.12) * size), "head", col)
    g.cut(ell(q(0, 0.05, -0.12), V(0.075, 0.09, 0.09) * size), 0.006)
    for i in range(3):
        g.add(skirt(q(0, 0.13 - 0.045 * i, 0.03), q(0, 0.05 - 0.045 * i, 0.045), (0.105 + 0.018 * i) * size, (0.15 + 0.022 * i) * size, 0, 0, 1.0, 0.0), "head", np.array(col) * (1.3 - 0.2 * i))
    g.cut(ell(q(0, 0.0, -0.17), V(0.1, 0.16, 0.13) * size), 0.006)
    g.add(cone(q(-0.09, 0.155, -0.085), q(0.09, 0.155, -0.085), 0.013 * size, 0.013 * size), "head", trim)
    gold = m.group("crest", "metal", k=0.004, res=0.008, keep=0.4)
    for x, _ in SIDES:
        for f in curve([q(x * 0.015, 0.17, -0.12), q(x * 0.13 * crest, 0.2, -0.14), q(x * 0.17 * crest, 0.33 * crest, -0.12), q(x * 0.12 * crest, 0.45 * crest, -0.09)], 0.016 * size, 0.003, 10):
            gold.add(f, "head", (0.85, 0.62, 0.2))


def blade_long(m, bone, grip, d, length, width, glow, guard=(0.6, 0.45, 0.18)):
    """Катана: длинная обмотанная рукоять, круглая гарда, узкий клинок."""
    d = unit(d)
    g = m.group("metal", k=0.004, res=0.01, keep=0.35)
    for i in range(6):
        g.add(cone(grip - d * (0.13 - i * 0.04), grip - d * (0.1 - i * 0.04), 0.016, 0.018), bone, (0.12, 0.06, 0.08) if i % 2 else (0.3, 0.12, 0.14))
    g.add(ell(grip + d * 0.12, V(0.05, 0.01, 0.05), basis(d)), bone, guard)
    b = m.group("blade", k=0.0, res=0.0105, keep=0.5, glow=glow)
    b.add(crystal_flat(grip + d * 0.12, grip + d * (0.12 + length), width, basis(d, (1, 0, 0))), bone, glow[:3])


def ice_crown(m, color, tall=0.3, count=9, size=1.0):
    g = m.group("ice", k=0.0, res=0.009, keep=0.4)
    o = m.pos["head"]
    for i in range(count):
        a = np.pi * (0.0 + i / (count - 1))
        d = V(np.cos(a), 0, np.sin(a) * 0.6 - 0.35)
        up = tall * (0.45 + 0.55 * np.sin(a))
        root = o + (V(0, 0.15, 0.0) + d * 0.075) * size
        g.add(crystal(root, root + (V(0, up, 0.03) + d * 0.09) * size, 0.021 * size), "head", color)


def ice_wings(m, color, count=8, reach=1.0):
    """Крылья из длинных кристаллов вместо перьев."""
    g = m.group("ice", k=0.0, res=0.011, keep=0.4)
    for x, e in SIDES:
        root, wrist = m.pos["wing" + e], m.pos["wing2" + e]
        for i in range(6):
            a, b = root + (wrist - root) * i / 6, root + (wrist - root) * (i + 1.6) / 6
            g.add(crystal(a, b, 0.05), "wing" + e, color)
        for i in range(count):
            t = i / (count - 1)
            ang = 1.15 - 2.3 * t
            tip = V(x * np.cos(ang * 0.8), np.sin(ang), 0.22 + 0.1 * t) * (0.95 - 0.25 * t) * reach
            g.add(crystal(wrist + V(0, 0, 0.012 * i), wrist + tip, 0.062), "wing2" + e, np.array(color) * (0.85 + 0.3 * (i % 2)))
        for i in range(4):
            a = root + (wrist - root) * (0.15 + 0.22 * i)
            g.add(crystal(a, a + V(x * 0.12, -0.6 + 0.05 * i, 0.12) * reach, 0.05), "wing" + e, np.array(color) * 0.9)
