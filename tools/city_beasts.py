"""Сильные твари Алого города."""
import numpy as np

from anatomy import *  # noqa: F403
from gear import chain, hair, mane, plate_trim, strap, tufts, wraps
from gear import skull as trophy
from rigs import beast_legs, beast_trunk, centaur, horse, quadruped
from sculpt import V, Model, basis, belt, box, cone, ell, skirt, unit


def butcher():
    """Мясник: туша в фартуке, свиная маска, тесак и крюк."""
    m = Model("butcher", skeleton(sh=0.31, hunch=0.28, arm=1.15, spread=1.7, crouch=0.3), 1.75)
    p = m.pos
    fat, dark = (0.66, 0.46, 0.42), (0.45, 0.28, 0.27)
    s = m.group("skin", k=0.045, res=0.013, bump=0.004, bump_freq=11)
    body(m, s, fat, bulk=1.5, limb=1.5, dark=dark, hands=1.1)
    s.add(ell(p["spine"] + V(0, -0.03, -0.1), V(0.27, 0.24, 0.23)), "spine", fat, 0.06)
    s.add(ell(p["hips"] + V(0, 0.05, -0.09), V(0.25, 0.14, 0.2)), "hips", fat, 0.06)
    head(m, s, fat, (1.0, 0.25, 0.08), 1.25, jaw=1.4, mouth=0.01, eye_size=0.8)
    mask = m.group("mask", "leather", k=0.018, res=0.008, bump=0.002, bump_freq=22)
    o = p["head"]
    pig = (0.72, 0.42, 0.4)
    mask.add(ell(o + V(0, 0.12, -0.03), V(0.108, 0.125, 0.115)), "head", pig)
    mask.add(cone(o + V(0, 0.07, -0.11), o + V(0, 0.06, -0.2), 0.055, 0.05), "head", pig, 0.02)
    for x, _ in SIDES:
        mask.cut(ell(o + V(x * 0.042, 0.115, -0.135), V(0.026, 0.02, 0.05)), 0.008)
        mask.cut(ell(o + V(x * 0.018, 0.06, -0.255), V(0.01, 0.016, 0.02)), 0.004)
        for f in curve([o + V(x * 0.075, 0.2, -0.03), o + V(x * 0.15, 0.27, -0.05), o + V(x * 0.15, 0.19, -0.13)], 0.034, 0.012, 6):
            mask.add(f, "head", pig, 0.012)
    apron = m.group("apron", "leather", k=0.02, res=0.011, bump=0.004, bump_freq=14)
    for i in range(22):
        t = i / 21
        y = p["chest"] + (p["hips"] + V(0, -0.4, 0) - p["chest"]) * t
        z = -0.19 - 0.17 * np.sin(min(t * 1.35, 1) * np.pi) ** 0.8
        stain = 0.35 < t < 0.62 or t > 0.9
        bone = "chest" if t < 0.25 else "spine" if t < 0.55 else "hips"
        apron.add(ell(y + V(0, 0.05, z + 0.1), V(0.17 + 0.075 * np.sin(t * 2.6), 0.055, 0.115)), bone, (0.42, 0.1, 0.07) if stain else (0.5, 0.42, 0.33), 0.035)
    for x, e in SIDES:
        strap(m, [p["neck"] + V(x * 0.13, 0.03, 0.03), p["chest"] + V(x * 0.16, 0.16, -0.2), p["chest"] + V(x * 0.13, 0.02, -0.25)], "chest", 0.022, (0.24, 0.13, 0.08))
        wraps(m, p["fore" + e] * 0.45 + p["hand" + e] * 0.55, p["hand" + e], 0.08, 0.06, "fore" + e, (0.45, 0.36, 0.3), 5)
    belt_ring = [p["hips"] + V(np.cos(a) * 0.29, 0.1, np.sin(a) * 0.26 - 0.03) for a in np.linspace(0, 2 * np.pi, 18)]
    chain(m, belt_ring, "hips", 0.03)
    iron = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    grip = p["hand_r"] + V(0, -0.09, -0.04)
    d = unit(V(0.05, 0.3, -1))
    iron.add(cone(grip - d * 0.16, grip + d * 0.16, 0.022, 0.024), "hand_r", (0.25, 0.14, 0.09))
    rot = basis(d, (1, 0, 0))
    blade = grip + d * 0.42 + rot[2] * 0.06
    iron.add(box(blade, V(0.012, 0.27, 0.15), 0.008, rot), "hand_r", (0.55, 0.55, 0.58))
    iron.cut(cone(blade + d * 0.2 + rot[2] * -0.09 - rot[0] * 0.1, blade + d * 0.2 + rot[2] * -0.09 + rot[0] * 0.1, 0.022, 0.022), 0.003)
    iron.add(box(blade + rot[2] * 0.15, V(0.006, 0.26, 0.012), 0.004, rot), "hand_r", (0.8, 0.8, 0.82))
    left = p["hand_l"] + V(0, -0.1, -0.03)
    chain(m, [left, left + V(-0.02, -0.26, -0.05)], "hand_l", 0.028)
    hook = left + V(-0.02, -0.28, -0.05)
    for f in curve([hook, hook + V(0, -0.2, 0.02), hook + V(0, -0.24, -0.16), hook + V(0, -0.06, -0.17)], 0.024, 0.003, 10):
        iron.add(f, "hand_l", (0.6, 0.58, 0.56))
    for i in range(3):
        trophy(m, p["hips"] + V(-0.25 + 0.25 * i, 0.02, -0.29 - 0.1 * (i == 1)), 1.0, "hips", (i - 1) * 0.7)
    return m


def plague_doctor():
    """Чумной доктор: клюв, шляпа, кадило и склянки с заразой."""
    m = Model("plague_doctor", cape_bones(skeleton(sh=0.2, spread=1.1, arm=1.08)), 1.3)
    p = m.pos
    coat, brass, green = (0.1, 0.1, 0.11), (0.6, 0.44, 0.18), (0.55, 1.0, 0.2)
    s = m.group("skin", k=0.022)
    body(m, s, (0.16, 0.14, 0.13), torso=False, feet=False)
    robe(m, coat, (0.3, 0.18, 0.09), bottom=0.05, wide=0.31, folds=10, rag=0.05)
    cape(m, (0.07, 0.07, 0.08), 0.42, 1.3, rag=0.2)
    o = p["head"]
    mask = m.group("mask", "leather", k=0.012, res=0.0075, bump=0.0015, bump_freq=26)
    pale = (0.62, 0.55, 0.42)
    mask.add(ell(o + V(0, 0.09, -0.005), V(0.088, 0.108, 0.105)), "head", pale)
    for i, f in enumerate(curve([o + V(0, 0.08, -0.08), o + V(0, 0.075, -0.24), o + V(0, -0.02, -0.38)], 0.052, 0.007, 12)):
        mask.add(f, "head", np.array(pale) * (1 - 0.03 * i), 0.012)
    mask.add(cone(o + V(0, 0.115, -0.09), o + V(0, 0.105, -0.22), 0.013, 0.008), "head", (0.35, 0.22, 0.12), 0.006)
    rings = m.group("metal", k=0.003, res=0.0075, keep=0.4)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*green, 4.0))
    for x, _ in SIDES:
        c, d = o + V(x * 0.047, 0.115, -0.086), unit(V(x * 0.45, 0.05, -1))
        q = basis(d)
        for i in range(12):
            a, b = i / 6 * np.pi, (i + 1) / 6 * np.pi
            rings.add(cone(c + (q[0] * np.cos(a) + q[2] * np.sin(a)) * 0.034, c + (q[0] * np.cos(b) + q[2] * np.sin(b)) * 0.034, 0.0085, 0.0085), "head", brass)
        eyes.add(ell(c, V(0.03, 0.01, 0.03), q), "head", green)
        for i in range(4):
            rings.add(ell(o + V(x * 0.036, 0.055, -0.13 - 0.05 * i), 0.0065), "head", brass)
    hat = m.group("hat", "leather", k=0.012, res=0.009)
    hat.add(belt(o + V(0, 0.18, 0), 0.23, 0.23, 0.009), "head", (0.08, 0.07, 0.07))
    hat.add(cone(o + V(0, 0.19, 0), o + V(0, 0.33, 0.01), 0.1, 0.092), "head", (0.08, 0.07, 0.07), 0.015)
    hat.add(belt(o + V(0, 0.21, 0), 0.107, 0.107, 0.018), "head", (0.42, 0.06, 0.05))
    collar = m.group("cloth")
    collar.add(ell(p["neck"] + V(0, 0.02, 0), V(0.15, 0.07, 0.13)), "chest", coat)
    glass = m.group("glass", "ice", k=0, res=0.0085, keep=0.5)
    juice = m.group("juice", k=0, res=0.0085, keep=0.5, glow=(*green, 3.0))
    for x, _ in SIDES:
        strap(m, [p["neck"] + V(-x * 0.12, 0, -0.08), p["chest"] + V(0, 0, -0.18), p["hips"] + V(x * 0.15, 0.1, -0.12)], "chest", 0.022, (0.28, 0.16, 0.09))
        for i in range(3):
            at = p["hips"] + V(x * (0.05 + 0.055 * i), 0.03, -0.17 + 0.02 * i)
            juice.add(cone(at, at + V(0, 0.055, 0), 0.019, 0.019), "hips", green)
            glass.add(cone(at + V(0, 0.075, 0), at + V(0, 0.105, 0), 0.012, 0.009), "hips", (0.5, 0.35, 0.2))
    hand_l = p["hand_l"] + V(0, -0.08, -0.03)
    chain(m, [hand_l, hand_l + V(0, -0.32, -0.02)], "hand_l", 0.018, brass)
    pot = hand_l + V(0, -0.4, -0.02)
    rings.add(ell(pot, V(0.075, 0.07, 0.075)), "hand_l", brass)
    rings.add(cone(pot + V(0, 0.05, 0), pot + V(0, 0.12, 0), 0.05, 0.012), "hand_l", brass)
    for i in range(6):
        a = i * np.pi / 3
        out = V(np.cos(a), 0, np.sin(a))
        juice.add(ell(pot + out * 0.068, V(0.016, 0.026, 0.016)), "hand_l", green)
    cane = p["hand_r"] + V(0, -0.07, -0.03)
    wood = m.group("wood", "leather", k=0.006, res=0.009)
    wood.add(cone(cane + V(0, -0.7, -0.05), cane + V(0, 0.55, 0.02), 0.017, 0.02), "hand_r", (0.18, 0.1, 0.07))
    trophy(m, cane + V(0, 0.6, 0.0), 0.95, "hand_r")
    rings.add(cone(cane + V(0, 0.5, 0), cane + V(0, 0.55, 0), 0.032, 0.036), "hand_r", brass)
    return m


def fallen_vampire():
    """Падший князь: вампир-соперник в алом кафтане, с крыльями за спиной."""
    j = wing_bones(cape_bones(skeleton(sh=0.22, spread=1.15, arm=1.08)), 1.05, 1.0)
    m = Model("fallen_vampire", j, 1.4)
    p = m.pos
    skin, coat, gold = (0.68, 0.64, 0.7), (0.3, 0.02, 0.06), (0.65, 0.46, 0.18)
    s = m.group("skin", k=0.022, bump=0.002, bump_freq=16)
    body(m, s, skin, bulk=1.02, limb=0.95, dark=(0.08, 0.06, 0.09), hands=1.35, torso=False, feet=False)
    head(m, s, skin, (1.0, 0.1, 0.08), 1.05, jaw=1.05, ears=1.5, mouth=0.02, teeth=True, eye_size=1.2)
    claws(m, 0.14, 0.01, (0.2, 0.03, 0.05))
    robe(m, coat, gold, bottom=0.34, wide=0.29, folds=7, rag=0.06)
    wings(m, (0.13, 0.05, 0.08), (0.3, 0.03, 0.06), 1.05, 1.0, 1.1)
    hair(m, 44, 0.62, (0.82, 0.8, 0.85), size=1.05, back=0.8)
    c = m.group("collar", "cloth", k=0.012, res=0.009)
    for x, _ in SIDES:
        for i in range(6):
            a = 0.3 + i * 0.3
            root = p["neck"] + V(x * np.sin(a) * 0.14, -0.01, np.cos(a) * 0.13)
            c.add(cone(root, root + V(x * np.sin(a) * 0.13, 0.31 - i * 0.03, np.cos(a) * 0.08), 0.045, 0.01), "chest", (0.1, 0.04, 0.07))
    g = m.group("metal", k=0.004, res=0.0085, keep=0.4)
    for i in range(6):
        for x, _ in SIDES:
            at = p["chest"] + V(x * (0.045 + 0.006 * i), 0.13 - 0.06 * i, -0.155 + 0.004 * i)
            g.add(cone(at, at + V(x * 0.055, 0.012, 0.018), 0.0095, 0.006), "chest" if i < 3 else "spine", gold)
    g.add(belt(p["hips"] + V(0, 0.09, 0), 0.178, 0.16, 0.024), "hips", gold)
    crown = p["head"] + V(0, 0.175, -0.01)
    for i in range(9):
        a = i / 9 * 2 * np.pi - np.pi / 2
        root = crown + V(np.cos(a) * 0.088, 0, np.sin(a) * 0.098)
        g.add(cone(root + V(0, -0.012, 0), root + V(np.cos(a) * 0.02, 0.09 if i % 2 else 0.055, np.sin(a) * 0.02), 0.017, 0.002), "head", gold)
    gem = m.group("gem", res=0.0075, keep=0.5, glow=(1.0, 0.04, 0.1, 5.0))
    gem.add(ell(p["neck"] + V(0, -0.06, -0.13), V(0.024, 0.032, 0.016)), "chest", (1, 0, 0.1))
    gem.add(ell(crown + V(0, 0.012, -0.108), 0.014), "head", (1, 0, 0.1))
    boots = m.group("leather")
    for x, e in SIDES:
        k, a = p["shin" + e], p["foot" + e]
        boots.add(cone(k, a, 0.068, 0.05), "shin" + e, (0.07, 0.05, 0.07))
        boots.add(cone(a + V(0, -0.045, 0.03), a + V(0, -0.055, -0.18), 0.052, 0.036), "foot" + e, (0.07, 0.05, 0.07))
        plate_trim(m, k, 0.07, 0.072, 0, "shin" + e, gold, 8)
        plate_trim(m, p["fore" + e] * 0.25 + p["hand" + e] * 0.75, 0.082, 0.082, 0, "fore" + e, gold, 8)
        pal = p["arm" + e]
        for i in range(3):
            g.add(ell(pal + V(x * (0.02 + 0.02 * i), 0.06 - 0.035 * i, 0), V(0.085, 0.03, 0.09), basis(V(-x * 0.4, 1, 0))), "arm" + e, gold if i % 2 else (0.14, 0.05, 0.08))
    veins(m, (1.0, 0.05, 0.1), 3.5, [("fore" + e, [p["fore" + e] * 0.4 + p["hand" + e] * 0.6 + V(x * 0.03, 0, -0.04), p["hand" + e] + V(x * 0.02, -0.03, -0.045)]) for x, e in SIDES], 0.007)
    return m


def stitched():
    """Сшитый: великан из чужих тел с молниями в электродах."""
    m = Model("stitched", skeleton(sh=0.32, hunch=0.22, arm=1.25, spread=1.6, crouch=0.2), 1.85)
    p = m.pos
    hide, other, volt = (0.38, 0.46, 0.36), (0.5, 0.4, 0.44), (0.45, 0.8, 1.0)
    s = m.group("skin", k=0.03, res=0.0125, bump=0.004, bump_freq=13)
    body(m, s, hide, bulk=1.42, limb=1.42, dark=(0.3, 0.35, 0.3), hands=1.3)
    a, f, w = p["arm_r"], p["fore_r"], p["hand_r"]
    s.add(cone(a, f, 0.092, 0.075), "arm_r", other, 0.01)
    s.add(cone(f, w, 0.088, 0.062), "fore_r", other, 0.01)
    s.add(ell(p["chest"] + V(-0.12, 0.08, -0.13), V(0.13, 0.12, 0.06)), "chest", other, 0.012)
    head(m, s, hide, (0.55, 0.9, 1.0), 1.28, jaw=1.45, mouth=0.012, teeth=True, eye_size=0.95)
    o = p["head"]
    s.add(box(o + V(0, 0.215, 0.0), V(0.095, 0.045, 0.1), 0.03), "head", hide, 0.03)
    s.add(cone(o + V(-0.09, 0.165, -0.115), o + V(0.09, 0.165, -0.115), 0.028, 0.028), "head", hide, 0.02)
    cap = m.group("hair", "cloth", k=0.012, res=0.0095, keep=0.3)
    for i in range(26):
        x = -0.1 + 0.2 * (i % 9) / 8
        z = 0.08 - 0.075 * (i // 9)
        cap.add(cone(o + V(x, 0.25, z), o + V(x * 1.1, 0.2 + 0.02 * (i % 2), z - 0.07), 0.021, 0.006), "head", (0.08, 0.07, 0.07))
    iron = m.group("metal", k=0.004, res=0.0095, keep=0.4)
    arc = m.group("arc", k=0.004, res=0.0095, keep=0.5, glow=(*volt, 5.0))
    for x, e in SIDES:
        at = p["neck"] + V(x * 0.075, 0.045, 0)
        iron.add(cone(at, at + V(x * 0.09, 0.01, 0), 0.026, 0.026), "neck", (0.5, 0.48, 0.45))
        iron.add(cone(at + V(x * 0.085, 0.01, 0), at + V(x * 0.1, 0.01, 0), 0.042, 0.042), "neck", (0.5, 0.48, 0.45))
        for i in range(2):
            coil = p["arm" + e] + V(x * 0.02, 0.09, 0.05 - 0.1 * i)
            iron.add(cone(coil, coil + V(x * 0.05, 0.17, 0), 0.034, 0.024), "arm" + e, (0.42, 0.3, 0.2))
            for k in range(4):
                iron.add(ell(coil + V(x * 0.012 * k, 0.045 * k, 0), V(0.043, 0.01, 0.043)), "arm" + e, (0.62, 0.42, 0.2))
            arc.add(ell(coil + V(x * 0.056, 0.2, 0), 0.032), "arm" + e, volt)
        q = p["fore" + e] * 0.15 + p["hand" + e] * 0.85
        iron.add(belt(q, 0.082, 0.082, 0.045), "fore" + e, (0.3, 0.28, 0.27))
        chain(m, [q + V(x * 0.08, 0, 0), q + V(x * 0.1, -0.32, 0.04)], "fore" + e, 0.026)
        iron.add(belt(p["shin" + e] * 0.25 + p["foot" + e] * 0.75, 0.075, 0.078, 0.04), "shin" + e, (0.3, 0.28, 0.27))
    seam = m.group("leather", k=0.004, res=0.0085, keep=0.4)
    lines = [("chest", [p["chest"] + V(0.0, 0.19, -0.18), p["chest"] + V(-0.02, 0.0, -0.22), p["spine"] + V(0.02, -0.06, -0.19)]),
             ("chest", [p["chest"] + V(-0.24, 0.0, -0.13), p["chest"] + V(-0.1, -0.03, -0.21), p["chest"] + V(0.0, 0.06, -0.22)]),
             ("head", [o + V(-0.09, 0.19, -0.11), o + V(-0.045, 0.1, -0.135), o + V(-0.07, 0.03, -0.1)]),
             ("arm_r", [a + V(0.09, 0.02, -0.05), a + V(0.05, -0.07, -0.1), a + V(-0.04, -0.1, -0.08)])]
    for bone, pts in lines:
        for q0, q1 in zip(pts, pts[1:]):
            seam.add(cone(q0, q1, 0.007, 0.007), bone, (0.12, 0.05, 0.05))
            for k in range(6):
                at = q0 + (q1 - q0) * (k + 0.5) / 6
                cross = unit(np.cross(q1 - q0, V(0, 0, 1))) * 0.026
                seam.add(cone(at - cross, at + cross, 0.0055, 0.0055), bone, (0.12, 0.05, 0.05))
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(cone(p["hips"] + V(0, 0.1, 0), p["hips"] + V(0, -0.06, 0), 0.2, 0.215), "hips", (0.16, 0.14, 0.17))
    for _, e in SIDES:
        r.add(cone(p["thigh" + e], p["shin" + e] + V(0, 0.05, 0), 0.145, 0.11), "thigh" + e, (0.16, 0.14, 0.17))
    core = p["chest"] + V(0, 0.02, 0.2)
    iron.add(cone(core, core + V(0, 0, 0.1), 0.1, 0.085), "chest", (0.35, 0.3, 0.26))
    arc.add(ell(core + V(0, 0, 0.1), V(0.055, 0.055, 0.03)), "chest", volt)
    veins(m, volt, 4.0, chest_cracks(m, 1.42, 0.15), 0.009)
    return m


def banshee():
    """Банши: рваный саван, волосы вверх и бездонный рот."""
    m = Model("banshee", cape_bones(skeleton(sh=0.17, arm=1.3)), 1.35)
    p = m.pos
    skin, veil, teal = (0.55, 0.66, 0.66), (0.42, 0.52, 0.56), (0.3, 1.0, 0.85)
    s = m.group("skin", k=0.018, bump=0.003, bump_freq=17)
    body(m, s, skin, bulk=0.74, limb=0.66, hands=1.5, feet=False)
    head(m, s, skin, teal, 1.12, jaw=1.05, mouth=0.05, eye_size=1.7)
    claws(m, 0.15, 0.008, (0.3, 0.38, 0.4))
    robe(m, veil, (0.25, 0.33, 0.36), bottom=-0.12, wide=0.3, bulk=0.82, folds=14, rag=0.3, drift=0.2, sleeves=False)
    cape(m, (0.35, 0.46, 0.5), 0.4, 1.5, rag=0.6)
    maw = m.group("maw", k=0, res=0.0075, keep=0.5, glow=(*teal, 2.5))
    maw.add(ell(p["head"] + V(0, 0.0, -0.075), V(0.03, 0.036, 0.02)), "head", teal)
    hr = m.group("hair", "cloth", k=0.012, res=0.0095, keep=0.3)
    o = p["head"]
    hr.add(ell(o + V(0, 0.14, 0.03), V(0.09, 0.085, 0.095)), "head", (0.7, 0.8, 0.8))
    rng = np.random.RandomState(9)
    for i in range(44):
        a = rng.uniform(-0.35, np.pi + 0.35)
        root = o + V(np.cos(a) * 0.08, rng.uniform(0.1, 0.2), 0.02 + np.sin(a) * 0.075)
        d = V(np.cos(a) * 0.55, rng.uniform(0.5, 1.0), 0.35 + 0.4 * np.sin(a))
        ln = rng.uniform(0.35, 0.65)
        for f in curve([root, root + d * ln * 0.4, root + d * ln * 0.8 + V(0.1 * np.sin(i), 0, 0.12), root + d * ln + V(0.16 * np.sin(i), 0.05, 0.3)], 0.017, 0.002, 7):
            hr.add(f, "head", np.array((0.7, 0.8, 0.8)) * rng.uniform(0.7, 1.25))
    rags = m.group("cloth")
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        rags.add(cone(a, f, 0.06, 0.055), "arm" + e, veil)
        for i in range(7):
            at = f + (w - f) * i / 7
            rags.add(cone(at, at + V(x * 0.03, -0.24 - 0.05 * (i % 3), 0.09), 0.026, 0.003), "fore" + e, np.array(veil) * (0.8 + 0.1 * (i % 3)), 0.02)
    chain(m, [p["neck"] + V(-0.08, 0, -0.07), p["chest"] + V(0, 0.05, -0.14), p["neck"] + V(0.08, 0, -0.07)], "chest", 0.016, (0.45, 0.5, 0.5))
    veins(m, teal, 3.5, [("chest", [p["chest"] + V(x * 0.02, 0.14 - i * 0.055, -0.115), p["chest"] + V(x * 0.1, 0.16 - i * 0.055, -0.09)]) for x, _ in SIDES for i in range(4)], 0.007)
    veins(m, teal, 3.5, [("head", [o + V(x * 0.036, 0.075, -0.11), o + V(x * 0.042, 0.02, -0.095)]) for x, _ in SIDES], 0.005)
    return m


def iron_maiden():
    """Железная дева: шагающий саркофаг, полный шипов."""
    m = Model("iron_maiden", skeleton(sh=0.27, arm=1.2, spread=1.2), 1.7)
    p = m.pos
    iron, rust, blood = (0.27, 0.26, 0.29), (0.36, 0.2, 0.13), (1.0, 0.08, 0.05)
    g = m.group("metal", k=0.014, res=0.0115, bump=0.002, bump_freq=12, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.265, 0.27, 0.2)), "chest", iron)
    g.add(cone(p["chest"] + V(0, -0.05, 0), V(0, 0.5, 0), 0.22, 0.27), "hips", iron, 0.05)
    g.cut(box(p["spine"] + V(0, -0.06, -0.33), V(0.135, 0.4, 0.2), 0.08), 0.02)
    inner = m.group("flesh", "skin", k=0.02, res=0.012, bump=0.01, bump_freq=12)
    inner.add(ell(p["spine"] + V(0, -0.02, 0.0), V(0.15, 0.4, 0.13)), "hips", (0.3, 0.05, 0.05))
    spikes = m.group("spikes", "metal", k=0.003, res=0.0085, keep=0.4)
    for x, _ in SIDES:
        door = p["spine"] + V(x * 0.25, -0.06, -0.24)
        rot = basis(V(0, 1, 0), V(x * 0.55, 0, 0.85))
        g.add(box(door, V(0.13, 0.4, 0.024), 0.02, np.stack([unit(V(x * 0.62, 0, -0.78)), V(0, 1, 0), unit(V(0.78, 0, x * 0.62))])), "hips", iron, 0.006)
        for i in range(7):
            for k in range(2):
                at = door + V(x * (-0.03 + 0.09 * k), 0.33 - 0.11 * i, 0.03 - 0.1 * k)
                spikes.add(cone(at, at + V(-x * 0.13, 0, 0.05), 0.017, 0.001), "hips", (0.62, 0.55, 0.52))
        for i in range(4):
            spikes.add(cone(door + V(x * 0.0, 0.3 - 0.2 * i, -0.02), door + V(x * 0.0, 0.3 - 0.2 * i, -0.06), 0.028, 0.02), "hips", rust)
    for i in range(3):
        plate_trim(m, V(0, 0.62 + 0.27 * i, 0.03), 0.265 - 0.01 * i, 0.235 - 0.015 * i, 0, "hips", rust, 14)
    o = p["head"]
    face = m.group("mask", "metal", k=0.01, res=0.0075, keep=0.4)
    face.add(ell(o + V(0, 0.08, 0), V(0.098, 0.135, 0.108)), "head", (0.42, 0.4, 0.42))
    face.add(cone(o + V(0, 0.1, -0.1), o + V(0, 0.05, -0.122), 0.009, 0.014), "head", (0.42, 0.4, 0.42))
    face.add(ell(o + V(0, 0.012, -0.095), V(0.028, 0.011, 0.018)), "head", (0.45, 0.12, 0.12), 0.006)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*blood, 5.0))
    for x, e in SIDES:
        face.cut(ell(o + V(x * 0.038, 0.09, -0.11), V(0.024, 0.0085, 0.03)), 0.004)
        eyes.add(ell(o + V(x * 0.037, 0.09, -0.088), V(0.022, 0.008, 0.012)), "head", blood)
        for i in range(3):
            face.add(cone(o + V(x * 0.038, 0.075, -0.1), o + V(x * (0.03 + 0.012 * i), 0.02 - 0.01 * i, -0.1), 0.0035, 0.0025), "head", (0.35, 0.05, 0.05), 0.002)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(ell(a + V(x * 0.02, 0.02, 0), V(0.115, 0.1, 0.115)), "arm" + e, iron)
        for i in range(5):
            r = unit(V(x * 0.7, 0.9 - 0.4 * i * 0.5, (i - 2) * 0.35))
            spikes.add(cone(a + V(x * 0.02, 0.02, 0) + r * 0.09, a + V(x * 0.02, 0.02, 0) + r * 0.21, 0.022, 0.001), "arm" + e, (0.62, 0.55, 0.52))
        g.add(cone(a, f, 0.07, 0.056), "arm" + e, rust)
        g.add(ell(f, 0.072), "fore" + e, iron)
        g.add(cone(f, w, 0.06, 0.082), "fore" + e, iron)
        for i in range(4):
            tip = w + V((i - 1.5) * 0.035, -0.05, -0.03)
            for q in curve([tip, tip + V((i - 1.5) * 0.02, -0.12, -0.07), tip + V((i - 1.5) * 0.02, -0.27, -0.02)], 0.019, 0.002, 6):
                spikes.add(q, "hand" + e, (0.62, 0.55, 0.52))
        g.add(ell(w, V(0.075, 0.06, 0.07)), "hand" + e, iron)
        t, k, an = p["thigh" + e], p["shin" + e], p["foot" + e]
        g.add(cone(t, k, 0.1, 0.08), "thigh" + e, iron)
        g.add(ell(k, 0.088), "shin" + e, rust)
        g.add(cone(k, an, 0.08, 0.088), "shin" + e, iron)
        g.add(box(an + V(0, -0.05, -0.04), V(0.09, 0.05, 0.14), 0.03), "foot" + e, iron)
    for i in range(11):
        a = np.pi * i / 10
        root = o + V(np.cos(a) * 0.1, 0.1 + 0.08 * np.sin(a), 0.03)
        spikes.add(cone(root, root + V(np.cos(a) * 0.16, 0.08 + 0.14 * np.sin(a), 0.04), 0.014, 0.002), "head", rust)
    chain(m, [p["chest"] + V(-0.24, 0.12, -0.12), p["chest"] + V(0, -0.02, -0.26), p["chest"] + V(0.24, 0.12, -0.12)], "chest", 0.03)
    veins(m, blood, 4.0, [("hips", [p["spine"] + V(x * 0.05, 0.28 - 0.17 * i, -0.125), p["spine"] + V(-x * 0.03, 0.2 - 0.17 * i, -0.135), p["spine"] + V(x * 0.04, 0.13 - 0.17 * i, -0.125)]) for x, _ in SIDES for i in range(3)], 0.009)
    return m


def rat_king():
    """Крысиный король: исполинская облезлая крыса в ржавой короне."""
    j = quadruped(0.72, -0.4, 0.42, 0.17, (0.1, -0.16), (0.1, -0.42))
    j["tail"] = ("hips", V(0, 0.68, 0.62))
    j["tail2"] = ("tail", V(0, 0.42, 1.05))
    m = Model("rat_king", j, 1.6)
    p = m.pos
    hide, dark, pink = (0.26, 0.21, 0.19), (0.45, 0.3, 0.29), (0.6, 0.4, 0.39)
    s = m.group("skin", k=0.045, res=0.012, bump=0.008, bump_freq=13)
    beast_trunk(m, s, hide, 1.12, 5)
    s.add(ell(p["spine"] + V(0, 0.09, 0.05), V(0.21, 0.19, 0.32)), "spine", hide)
    beast_legs(m, s, hide, dark, 1.0, 0.09, (0.7, 0.62, 0.5))
    head(m, s, hide, (1.0, 0.15, 0.1), 1.5, jaw=0.85, snout=0.13, mouth=0.024, teeth=False, eye_size=1.0)
    o = p["head"]
    ear = m.group("ears", "skin", k=0.01, res=0.0085)
    b = m.group("bone")
    for x, _ in SIDES:
        c = o + V(x * 0.14, 0.22, 0.03)
        ear.add(ell(c, V(0.085, 0.1, 0.02), basis(V(x * 0.3, 1, 0), (x * 0.4, 0, 1))), "head", pink)
        ear.cut(ell(c + V(0, 0, -0.035), V(0.058, 0.07, 0.025)), 0.01)
        for f in curve([o + V(x * 0.014, 0.01, -0.33), o + V(x * 0.016, -0.05, -0.37), o + V(x * 0.012, -0.12, -0.33)], 0.016, 0.006, 5):
            b.add(f, "head", (0.8, 0.65, 0.35))
        for i in range(5):
            at = o + V(x * 0.05, 0.03 - 0.012 * i, -0.28)
            b.add(cone(at, at + V(x * 0.26, 0.06 - 0.035 * i, 0.02), 0.0045, 0.001), "head", (0.75, 0.7, 0.62))
    s.add(ell(o + V(0, 0.06, -0.355), V(0.026, 0.022, 0.022)), "head", pink, 0.01)
    fur = []
    rng = np.random.RandomState(11)
    for i in range(120):
        t = rng.rand()
        a = (p["neck"] + V(0, 0.04, 0)) * (1 - t) + p["hips"] * t
        ang = rng.uniform(-1.9, 1.9)
        out = V(np.sin(ang), np.cos(ang), 0)
        fur.append((a + out * V(0.2, 0.24, 0), out * 0.5 + V(0, -0.1, 1.0), "chest" if t < 0.35 else "spine" if t < 0.75 else "hips"))
    tufts(m, "fur", fur, 0.15, (0.22, 0.17, 0.15), 4, 0.03)
    for i, f in enumerate(curve([p["tail"] + V(0, 0, -0.15), p["tail"] + V(0, -0.05, 0.15), p["tail2"], p["tail2"] + V(0.1, -0.3, 0.3), p["tail2"] + V(-0.2, -0.28, 0.8)], 0.06, 0.008, 20)):
        s.add(f, "tail" if i < 9 else "tail2", np.array(pink) * (0.8 + 0.3 * (i % 2)), 0.008)
    gold = m.group("metal", k=0.004, res=0.0085, keep=0.4)
    top = o + V(0, 0.24, -0.04)
    gold.add(belt(top, 0.1, 0.1, 0.024), "head", (0.55, 0.36, 0.14))
    for i in range(8):
        a = i / 8 * 2 * np.pi
        root = top + V(np.cos(a) * 0.1, 0.01, np.sin(a) * 0.1)
        gold.add(cone(root, root + V(np.cos(a) * 0.03, 0.12 if i % 2 else 0.08, np.sin(a) * 0.03), 0.022, 0.003), "head", (0.55, 0.36, 0.14))
    chain(m, [p["neck"] + V(np.cos(a) * 0.17, np.sin(a) * 0.17, np.sin(a) * 0.05) for a in np.linspace(0, 2 * np.pi, 14)], "neck", 0.032)
    for i in range(3):
        trophy(m, p["chest"] + V(-0.17 + 0.17 * i, 0.27 - 0.03 * abs(i - 1), 0.03), 0.95, "chest", (i - 1) * 0.6)
    sore = m.group("sores", k=0.01, res=0.0095, keep=0.5, glow=(0.6, 0.9, 0.15, 2.2))
    for i in range(9):
        a = rng.uniform(-1.3, 1.3)
        sore.add(ell(p["spine"] + V(np.sin(a) * 0.2, 0.07 + np.cos(a) * 0.2, -0.2 + 0.055 * i), rng.uniform(0.022, 0.04)), "spine", (0.6, 0.9, 0.15))
    return m


def inquisitor():
    """Инквизитор: белые латы, ореол и молот правосудия."""
    m = Model("inquisitor", cape_bones(skeleton(sh=0.25, spread=1.3)), 1.55)
    p = m.pos
    plate, gold, light = (0.6, 0.58, 0.55), (0.68, 0.48, 0.17), (1.0, 0.85, 0.4)
    s = m.group("skin", k=0.022)
    body(m, s, (0.2, 0.17, 0.17), torso=False, feet=False)
    g = m.group("metal", k=0.01, res=0.0105, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.225, 0.22, 0.165)), "chest", plate)
    g.add(cone(p["chest"] + V(0, 0.16, -0.14), p["spine"] + V(0, 0, -0.17), 0.03, 0.018), "chest", gold, 0.03)
    g.add(cone(p["chest"] + V(-0.11, 0.09, -0.15), p["chest"] + V(0.11, 0.09, -0.15), 0.02, 0.02), "chest", gold, 0.012)
    for i in range(4):
        g.add(belt(p["spine"] + V(0, 0.07 - i * 0.055, 0), 0.175, 0.145, 0.036), "spine", np.array(plate) * (0.8 + 0.2 * (i % 2)), 0.003)
    o = p["head"]
    g.add(ell(o + V(0, 0.09, 0), V(0.1, 0.13, 0.115)), "head", plate)
    g.add(cone(o + V(0, 0.17, 0.01), o + V(0, 0.36, 0.03), 0.09, 0.015), "head", plate, 0.03)
    g.add(cone(o + V(0, 0.22, -0.09), o + V(0, -0.02, -0.12), 0.014, 0.014), "head", gold, 0.006)
    slit = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(*light, 6.0))
    for x, e in SIDES:
        g.cut(ell(o + V(x * 0.045, 0.1, -0.11), V(0.036, 0.009, 0.04)), 0.003)
        slit.add(ell(o + V(x * 0.043, 0.1, -0.085), V(0.03, 0.008, 0.012)), "head", light)
        for i in range(4):
            g.cut(ell(o + V(x * 0.035, 0.05 - 0.02 * i, -0.12), V(0.012, 0.004, 0.02)), 0.002)
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(a, f, 0.074, 0.06), "arm" + e, plate)
        g.add(ell(f, 0.072), "fore" + e, gold)
        g.add(cone(f * 0.8 + w * 0.2, w, 0.062, 0.078), "fore" + e, plate)
        g.add(ell(w + V(0, -0.05, -0.02), V(0.05, 0.068, 0.058)), "hand" + e, plate)
        k, an = p["shin" + e], p["foot" + e]
        g.add(cone(p["thigh" + e], k, 0.105, 0.074), "thigh" + e, plate)
        g.add(ell(k + V(0, 0, -0.03), V(0.07, 0.085, 0.065)), "shin" + e, gold)
        g.add(cone(k, an, 0.072, 0.06), "shin" + e, plate)
        g.add(cone(an + V(0, -0.04, 0.04), an + V(x * 0.02, -0.055, -0.18), 0.064, 0.035), "foot" + e, plate)
        plate_trim(m, f * 0.25 + w * 0.75, 0.08, 0.08, 0, "fore" + e, gold, 8)
    pauldron(m, plate, 1.4, 0)
    r = m.group("cloth", k=0.02, bump=0.004)
    r.add(skirt(p["hips"] + V(0, 0.08, 0), V(0, 0.22, 0), 0.17, 0.27, 9, 0.03, 1.2, 0.04), "skirt", (0.36, 0.05, 0.05))
    r.add(box(p["hips"] + V(0, -0.22, -0.215), V(0.085, 0.31, 0.014), 0.01, basis(V(0, 1, 0.12))), "skirt", (0.62, 0.56, 0.45), 0.004)
    g.add(cone(p["hips"] + V(0, -0.02, -0.23), p["hips"] + V(0, -0.36, -0.27), 0.013, 0.013), "skirt", gold)
    g.add(cone(p["hips"] + V(-0.06, -0.1, -0.24), p["hips"] + V(0.06, -0.1, -0.24), 0.013, 0.013), "skirt", gold)
    cape(m, (0.5, 0.46, 0.38), 0.46, 1.3, rag=0.08, back=0.17)
    halo = m.group("halo", k=0.004, res=0.0105, keep=0.5, glow=(*light, 4.5))
    c = o + V(0, 0.14, 0.15)
    ring = [c + V(np.cos(a), np.sin(a), 0) * 0.27 for a in np.linspace(0, 2 * np.pi, 33)]
    for a, b in zip(ring, ring[1:]):
        halo.add(cone(a, b, 0.012, 0.012), "head", light)
    for i in range(12):
        d = V(np.cos(i * np.pi / 6), np.sin(i * np.pi / 6), 0)
        halo.add(cone(c + d * 0.27, c + d * (0.42 if i % 3 == 0 else 0.35), 0.017, 0.002), "head", light)
    grip = p["hand_r"] + V(-0.01, -0.08, -0.03)
    d = unit(V(0.05, 0.85, -0.55))
    g.add(cone(grip - d * 0.42, grip + d * 0.72, 0.02, 0.022), "hand_r", (0.25, 0.14, 0.09))
    q = basis(d, (1, 0, 0))
    top = grip + d * 0.78
    g.add(box(top, V(0.075, 0.085, 0.2), 0.02, q), "hand_r", plate)
    for z in (-1, 1):
        g.add(box(top + q[2] * z * 0.2, V(0.095, 0.105, 0.03), 0.015, q), "hand_r", gold)
        halo.add(box(top + q[0] * z * 0.076, V(0.006, 0.05, 0.12), 0.004, q), "hand_r", light)
    g.add(cone(top + d * 0.08, top + d * 0.24, 0.03, 0.002), "hand_r", gold)
    for i in range(3):
        at = p["hips"] + V(-0.16 + 0.03 * i, 0.03, -0.12 + 0.05 * i)
        r.add(box(at + V(0, -0.1, 0), V(0.028, 0.07, 0.012), 0.006), "hips", (0.68, 0.6, 0.45), 0.003)
    return m


def marionette():
    """Марионетка: фарфоровая кукла с четырьмя руками-лезвиями."""
    j = skeleton(sh=0.18, arm=1.15)
    c = j["chest"][1]
    for x, e in SIDES:
        a = c + V(x * 0.17, 0.02, 0.03)
        j["arm2" + e] = ("chest", a)
        j["fore2" + e] = ("arm2" + e, a + V(x * 0.3, 0.12, 0.03))
        j["hand2" + e] = ("fore2" + e, a + V(x * 0.42, 0.38, -0.12))
    m = Model("marionette", j, 1.5)
    p = m.pos
    china, seam, dress = (0.8, 0.77, 0.74), (0.35, 0.22, 0.16), (0.22, 0.05, 0.12)
    s = m.group("ice", k=0.006, res=0.0095, keep=0.4)
    s.add(ell(p["chest"] + V(0, 0.05, 0), V(0.15, 0.17, 0.105)), "chest", china)
    s.add(ell(p["spine"] + V(0, -0.01, 0), V(0.095, 0.085, 0.08)), "spine", seam)
    s.add(ell(p["hips"], V(0.135, 0.1, 0.105)), "hips", china)
    s.add(cone(p["neck"] + V(0, -0.04, 0), p["head"] + V(0, 0.02, 0), 0.036, 0.032), "neck", seam)

    def limb(a, b, bone, r):
        d = unit(b - a)
        s.add(ell(a, r * 1.15), bone, seam)
        s.add(ell(a * 0.55 + b * 0.45, V(r * 1.05, np.linalg.norm(b - a) * 0.4, r * 1.05), basis(d)), bone, china)
    metal = m.group("metal", k=0.0, res=0.0085, keep=0.45)
    for x, e in SIDES:
        for n in ("", "2"):
            a, f, w = p[f"arm{n}{e}"], p[f"fore{n}{e}"], p[f"hand{n}{e}"]
            limb(a, f, f"arm{n}{e}", 0.044)
            limb(f, w, f"fore{n}{e}", 0.037)
            s.add(ell(w, 0.034), f"hand{n}{e}", seam)
            d = unit(w - f + V(0, 0.1, -0.35))
            metal.add(crystal_flat(w, w + d * 0.62, 0.052, basis(d, (1, 0, 0))), f"hand{n}{e}", (0.72, 0.72, 0.76))
        limb(p["thigh" + e], p["shin" + e], "thigh" + e, 0.06)
        limb(p["shin" + e], p["foot" + e], "shin" + e, 0.048)
        s.add(cone(p["foot" + e] + V(0, -0.02, 0.02), p["foot" + e] + V(0, -0.075, -0.13), 0.036, 0.022), "foot" + e, (0.1, 0.05, 0.07))
    o = p["head"]
    face = m.group("face", "ice", k=0.012, res=0.0062, keep=0.4)
    face.add(ell(o + V(0, 0.09, 0), V(0.098, 0.115, 0.1)), "head", china)
    face.add(ell(o + V(0, 0.0, -0.045), V(0.045, 0.034, 0.045)), "head", china, 0.03)
    face.add(cone(o + V(0, 0.075, -0.095), o + V(0, 0.058, -0.106), 0.006, 0.009), "head", china, 0.01)
    eyes = m.group("eyes", res=0.006, keep=0.6, k=0, glow=(1.0, 0.2, 0.5, 4.0))
    paint = m.group("leather", k=0.003, res=0.0065, keep=0.5)
    for x, _ in SIDES:
        face.cut(ell(o + V(x * 0.04, 0.092, -0.098), V(0.027, 0.025, 0.025)), 0.004)
        eyes.add(ell(o + V(x * 0.039, 0.092, -0.074), V(0.015, 0.016, 0.012)), "head", (1, 0.2, 0.5))
        paint.add(cone(o + V(x * 0.03, 0.004, -0.092), o + V(x * 0.03, -0.045, -0.068), 0.0035, 0.0035), "head", (0.15, 0.03, 0.05))
        paint.add(ell(o + V(x * 0.058, 0.042, -0.079), V(0.018, 0.013, 0.009)), "head", (0.75, 0.2, 0.25))
    paint.add(cone(o + V(-0.042, 0.022, -0.086), o + V(0.042, 0.022, -0.086), 0.007, 0.007), "head", (0.5, 0.03, 0.08))
    for f0, f1 in (((0.03, 0.19, -0.075), (0.05, 0.14, -0.088)), ((0.05, 0.14, -0.088), (0.03, 0.125, -0.098)), ((0.05, 0.14, -0.088), (0.075, 0.1, -0.07))):
        paint.add(cone(o + V(*f0), o + V(*f1), 0.003, 0.003), "head", (0.08, 0.03, 0.04))
    hair(m, 40, 0.5, (0.35, 0.06, 0.1), size=1.12, back=0.7)
    r = m.group("cloth", k=0.02, bump=0.003)
    r.add(ell(p["chest"] + V(0, 0.0, 0), V(0.158, 0.13, 0.115)), "chest", dress)
    for i in range(3):
        r.add(skirt(p["hips"] + V(0, 0.09 - 0.05 * i, 0), p["hips"] + V(0, -0.2 - 0.13 * i, 0), 0.13, 0.27 + 0.05 * i, 13, 0.03, 1.0, 0.03), "skirt", np.array(dress) * (1.5 - 0.35 * i), 0.004)
    lace = m.group("wraps", "cloth", k=0.004, res=0.0085, keep=0.4)
    for i in range(16):
        a = i / 16 * 2 * np.pi
        lace.add(ell(p["neck"] + V(np.cos(a) * 0.085, -0.03 + 0.012 * (i % 2), np.sin(a) * 0.08), V(0.024, 0.016, 0.024)), "chest", (0.7, 0.66, 0.6))
    thread = m.group("threads", k=0, res=0.0085, keep=0.6, glow=(1.0, 0.25, 0.5, 1.6))
    for e2 in ("hand_l", "hand_r", "hand2_l", "hand2_r"):
        thread.add(cone(p[e2], p[e2] + V(0, 0.75, 0.08), 0.0045, 0.0045), e2, (1, 0.3, 0.5))
    return m


def headless():
    """Всадник без головы: латы, тыква в руке и конь с огненной гривой."""
    m = Model("headless", centaur(sh=0.23, arm=1.12), 1.55)
    p = m.pos
    hide, dark, iron, fire = (0.1, 0.09, 0.11), (0.06, 0.05, 0.07), (0.25, 0.24, 0.28), (1.0, 0.42, 0.06)
    s = m.group("skin", k=0.03, res=0.0125, bump=0.004, bump_freq=14)
    horse(m, s, hide, dark, 1.05)
    throat = [V(0, 1.12, -0.36), V(0, 1.3, -0.62), V(0, 1.5, -0.78)]
    for f in curve(throat, 0.15, 0.085, 8):
        s.add(f, "hips", hide, 0.04)
    o = V(0, 1.5, -0.8)
    s.add(cone(o + V(0, 0.02, 0.02), o + V(0, -0.17, -0.24), 0.085, 0.05), "hips", hide, 0.03)
    s.add(ell(o + V(0, -0.02, -0.03), V(0.08, 0.09, 0.09)), "hips", hide)
    glow = m.group("eyes", res=0.0075, keep=0.6, k=0, glow=(*fire, 6.0))
    flame = m.group("fire", k=0.02, res=0.0115, keep=0.4, glow=(*fire, 5.0))
    for x, e in SIDES:
        glow.add(ell(o + V(x * 0.072, 0.0, -0.09), V(0.013, 0.013, 0.02)), "hips", fire)
        glow.add(ell(o + V(x * 0.028, -0.15, -0.27), V(0.01, 0.01, 0.012)), "hips", fire)
        s.add(cone(o + V(x * 0.05, 0.06, 0.02), o + V(x * 0.07, 0.17, 0.02), 0.025, 0.003), "hips", hide)
        for low in ("foot", "fhoof"):
            for i in range(5):
                a = i * 1.26
                at = p[low + e] + V(np.cos(a) * 0.05, 0, np.sin(a) * 0.05)
                flame.add(cone(at, at + V(np.cos(a) * 0.05, 0.13 + 0.03 * (i % 2), 0.07 + np.sin(a) * 0.05), 0.024, 0.002), low + e, fire)
    rng = np.random.RandomState(5)
    for i in range(22):
        t = i / 21
        at = throat[2] * t + V(0, 1.2, -0.38) * (1 - t) + V(rng.uniform(-0.03, 0.03), 0.07, 0.08)
        flame.add(cone(at, at + V(rng.uniform(-0.05, 0.05), 0.16, 0.24) * rng.uniform(0.7, 1.2), 0.038, 0.002), "hips", fire)
    for i in range(14):
        at = p["tail"] + V(rng.uniform(-0.04, 0.04), 0, -0.02)
        flame.add(cone(at, at + V(rng.uniform(-0.12, 0.12), rng.uniform(-0.5, -0.15), rng.uniform(0.25, 0.5)), 0.036, 0.002), "tail", fire)
    # Всадник сидит в седле, его ноги прижаты к бокам коня.
    body(m, s, (0.15, 0.13, 0.15), torso=False, legs=False)
    g = m.group("metal", k=0.01, res=0.0105, keep=0.35)
    g.add(ell(p["chest"] + V(0, 0.04, 0), V(0.215, 0.21, 0.16)), "chest", iron)
    for i in range(4):
        g.add(belt(p["spine"] + V(0, 0.07 - i * 0.055, 0), 0.17, 0.14, 0.036), "spine", np.array(iron) * (0.8 + 0.25 * (i % 2)), 0.003)
    g.add(cone(p["neck"] + V(0, -0.03, 0), p["neck"] + V(0, 0.05, 0), 0.1, 0.085), "chest", iron)
    g.cut(ell(p["neck"] + V(0, 0.08, 0), V(0.062, 0.05, 0.062)), 0.004)
    for i in range(9):
        a = i * 0.7
        flame.add(cone(p["neck"] + V(np.cos(a) * 0.035, 0.03, np.sin(a) * 0.035), p["neck"] + V(np.cos(a) * 0.05, 0.2 + 0.06 * (i % 3), np.sin(a) * 0.05 + 0.05), 0.033, 0.002), "neck", fire)
    pauldron(m, iron, 1.35, 2)
    leather = m.group("leather")
    leather.add(ell(V(0, 1.2, 0.0), V(0.19, 0.06, 0.22)), "hips", (0.2, 0.1, 0.06))
    for x, e in SIDES:
        a, f, w = p["arm" + e], p["fore" + e], p["hand" + e]
        g.add(cone(a, f, 0.07, 0.056), "arm" + e, iron)
        g.add(cone(f, w, 0.056, 0.074), "fore" + e, iron)
        knee = V(x * 0.27, 0.95, -0.22)
        g.add(cone(V(x * 0.14, 1.2, -0.12), knee, 0.09, 0.075), "hips", iron)
        g.add(cone(knee, V(x * 0.27, 0.55, -0.08), 0.07, 0.055), "hips", iron)
        g.add(cone(V(x * 0.27, 0.52, -0.05), V(x * 0.28, 0.5, -0.24), 0.05, 0.034), "hips", iron)
        chain(m, [o + V(x * 0.06, -0.12, -0.12), V(x * 0.14, 1.25, -0.5), w + V(0, -0.05, 0)] if x < 0 else [o + V(x * 0.06, -0.12, -0.12), V(x * 0.16, 1.2, -0.42)], "hips", 0.016)
    lamp = p["hand_l"] + V(-0.02, -0.19, -0.06)
    pumpkin = m.group("pumpkin", "leather", k=0.012, res=0.0085)
    for i in range(9):
        a = i / 9 * 2 * np.pi
        pumpkin.add(ell(lamp + V(np.cos(a) * 0.05, 0, np.sin(a) * 0.05), V(0.075, 0.1, 0.075)), "hand_l", (0.75, 0.3, 0.05), 0.012)
    pumpkin.add(cone(lamp + V(0, 0.09, 0), lamp + V(0.02, 0.15, 0), 0.016, 0.012), "hand_l", (0.25, 0.3, 0.1))
    for x in (-1, 1):
        pumpkin.cut(ell(lamp + V(x * 0.045, 0.03, -0.12), V(0.025, 0.022, 0.035)), 0.004)
        glow.add(ell(lamp + V(x * 0.043, 0.03, -0.093), V(0.024, 0.02, 0.012)), "hand_l", fire)
    pumpkin.cut(ell(lamp + V(0, -0.035, -0.125), V(0.065, 0.018, 0.04)), 0.004)
    glow.add(ell(lamp + V(0, -0.035, -0.1), V(0.06, 0.016, 0.012)), "hand_l", fire)
    sword(m, "hand_r", p["hand_r"] + V(-0.02, -0.08, -0.02), V(0.1, 0.5, -1), 0.95, 0.062, (*fire, 4.5))
    return m


ALL = [headless, butcher, plague_doctor, fallen_vampire, stitched, banshee, iron_maiden, rat_king, inquisitor, marionette]
