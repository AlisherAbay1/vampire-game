"""Звуковые эффекты: удары, голоса, колдовство, шаги."""
import numpy as np

from synth import RATE, band, drive, env, growl, mix, moving_band, noise, reverb, saw, sine, sweep, t


def whoosh(seconds, path, seed, body=0.0):
    x = moving_band(noise(seconds, seed), path, 0.7) * np.sin(np.pi * (t(seconds) / seconds) ** 0.7) ** 2
    return x * 2.2 + sine(sweep([150, 60], seconds), seconds) * env(seconds, seconds * 0.3) * body


def claw_swing(v):
    parts = [(whoosh(0.2, [1800, 5200 + 300 * i, 2400], v * 9 + i), i * 0.018, 0.5) for i in range(4)]
    return mix(*parts)


def sword_swing(v):
    ring = sum(sine(f * (1 + v * 0.03), 0.5) * env(0.5, 0.05, 0.12) for f in (2310, 3470, 5120)) * 0.05
    return mix((whoosh(0.34, [500, 2600, 900], 30 + v, 0.15), 0, 1), (ring, 0.05, 1))


def heavy_swing(v):
    return whoosh(0.5, [160, 900, 220], 40 + v, 0.6)


def hit_flesh(v):
    s = 0.32
    thud = sine(sweep([190 - v * 15, 48], s, 0.4), s) * env(s, 0.002, 0.06)
    wet = band(noise(s, 50 + v), 400, 2600) * env(s, 0.002, 0.03)
    squish = moving_band(noise(s, 60 + v), [900, 2600, 700], 0.5) * env(s, 0.03, 0.06)
    return drive(thud * 1.4 + wet * 0.9 + squish * 1.4, 1.8)


def hit_blade(v):
    s = 0.55
    ring = sum(sine(f * (1 + v * 0.05), s) * env(s, 0.001, 0.05 + 0.03 * i) for i, f in enumerate((5230, 3920, 2780))) * 0.12
    return mix((hit_flesh(v), 0, 0.9), (ring, 0, 1), (band(noise(0.1, 70 + v), 3000) * env(0.1, 0.001, 0.02), 0, 0.5))


def hit_heavy(v):
    s = 0.8
    boom = sine(sweep([120, 32], s, 0.35), s) * env(s, 0.002, 0.18)
    return mix((drive(boom * 1.6, 2), 0, 1), (hit_flesh(v), 0, 0.9), (band(noise(s, 80 + v), None, 500) * env(s, 0.004, 0.1), 0, 0.9))


def enemy_hurt(v):
    base = (150, 190, 120, 230)[v]
    return growl([base, base * 1.5, base * 0.8], 0.3, 100 + v, 34) * env(0.3, 0.01, 0.12)


def big_hurt(v):
    return growl([80 + v * 10, 110, 60], 0.55, 110 + v, 24) * env(0.55, 0.02, 0.25)


def enemy_death(v):
    base = (160, 210, 130)[v]
    voice = growl([base * 1.3, base, base * 0.5], 0.8, 120 + v, 28) * env(0.8, 0.02, 0.32)
    ash = moving_band(noise(1.3, 130 + v), [900, 3500, 6500], 0.8) * env(1.3, 0.4, 0.35)
    return reverb(mix((voice, 0, 1), (ash, 0.35, 1.0)), 0.9, 0.2)


def monster_growl(v):
    base = (70, 95, 58)[v]
    return growl([base, base * 1.35, base * 0.9], 0.75, 140 + v, 20) * env(0.75, 0.08, 0.4)


def boss_roar(v):
    s = 2.6
    low = growl([46, 78, 70, 40], s, 150 + v, 17, 0.7, ((260, 1.2), (620, 1.0), (1500, 0.45)))
    high = growl([130, 260, 230, 110], s, 160 + v, 31, 0.9, ((800, 0.8), (1900, 0.7), (3300, 0.4)))
    sub = sine(sweep([40, 62, 34], s), s)
    body = (low * 1.1 + high * 0.55 + sub * 0.7) * env(s, 0.12, 0.9, hold=0.7)
    return reverb(drive(body, 2.2), 2.2, 0.35)


def boss_change(_v):
    s = 2.2
    rise = saw(sweep([55, 220], s, 2), s, 20) * (t(s) / s) ** 2
    hiss = moving_band(noise(s, 171), [400, 6000], 0.6) * (t(s) / s) ** 2
    return reverb(mix((rise * 0.5 + hiss, 0, 0.8), (boom(1.4, 172), s, 1.2)), 2, 0.3)


def boom(seconds, seed, low=30):
    x = sine(sweep([130, low], seconds, 0.3), seconds) * env(seconds, 0.003, seconds * 0.2) * 1.5
    dust = band(noise(seconds, seed), None, 900) * env(seconds, 0.004, seconds * 0.16) * 1.4
    crack = band(noise(0.12, seed + 1), 1200, 7000) * env(0.12, 0.001, 0.02)
    return drive(mix((x + dust, 0, 1), (crack, 0, 0.7)), 2.2)


def explosion(v):
    return reverb(boom(1.1, 180 + v), 1.3, 0.25)


def player_hurt(v):
    grunt = growl([165 - v * 12, 130, 95], 0.26, 190 + v, 60, 0.25, ((650, 1), (1150, 0.7), (2600, 0.25))) * env(0.26, 0.01, 0.1)
    return mix((hit_flesh(v), 0, 0.9), (grunt, 0.02, 0.8))


def player_death(_v):
    s = 2.4
    drop = sine(sweep([220, 40], s, 0.5), s) * env(s, 0.02, 0.7)
    choir = sum(saw(f, s, 10) * env(s, 0.3, 0.8) for f in (110, 130.8, 164.8, 155.6)) * 0.12
    return reverb(mix((drop, 0, 0.8), (band(choir, None, 1800), 0, 1), (boom(1.2, 200), 0, 0.7)), 2.4, 0.4)


def absorb(_v):
    s = 1.1
    suck = moving_band(noise(s, 210), [300, 900, 3800], 0.6) * (t(s) / s) ** 1.5
    beat = sum(np.roll(sine(sweep([90, 45], s, 0.3), s) * env(s, 0.01, 0.07), int(k * RATE)) for k in (0.05, 0.3, 0.6)) * 0.8
    whisper = sine(sweep([220, 660], s, 2), s) * (t(s) / s) ** 2 * 0.25
    return reverb((suck * 1.6 + beat + whisper) * np.minimum((s - t(s)) / 0.08, 1), 1.0, 0.25)


def new_power(_v):
    notes = [(220, 0), (261.6, 0.09), (329.6, 0.18), (440, 0.27), (659.3, 0.36)]
    parts = [((sine(f, 1.3) + 0.4 * sine(f * 2.01, 1.3) + 0.2 * sine(f * 3.02, 1.3)) * env(1.3, 0.005, 0.3), at, 0.3) for f, at in notes]
    return reverb(mix(*parts, (whoosh(0.7, [400, 5000], 220), 0, 0.35)), 1.8, 0.4)


def level_up(_v):
    parts = [((sine(f, 0.8) + 0.3 * sine(f * 2, 0.8)) * env(0.8, 0.004, 0.18), at, 0.35) for f, at in ((392, 0), (587.3, 0.08), (784, 0.16))]
    return reverb(mix(*parts), 1.1, 0.3)


def cast_magic(v):
    s = 0.6
    shimmer = sum(sine(sweep([f, f * 1.6], s), s) for f in (440 + v * 50, 663, 991)) * env(s, 0.06, 0.16) * 0.18
    return reverb(mix((whoosh(0.5, [300, 2400, 5000], 230 + v, 0.4), 0, 0.9), (shimmer, 0, 1)), 0.9, 0.3)


def cast_blade(v):
    return reverb(mix((sword_swing(v), 0, 1), (hit_blade(v) * 0.4, 0.08, 1)), 0.6, 0.2)


def cast_body(v):
    s = 0.45
    pulse = sine(sweep([70, 160], s, 2), s) * env(s, 0.05, 0.14)
    return drive(mix((pulse, 0, 1.2), (whoosh(0.4, [200, 1300, 600], 240 + v, 0.3), 0, 1)), 1.5)


def fire(v):
    s = 1.0
    crackle = noise(s, 250 + v) * (np.random.RandomState(251 + v).uniform(0, 1, int(s * RATE)) > 0.9985)
    crackle = band(np.convolve(crackle, np.exp(-np.arange(300) / 40.0))[:int(s * RATE)], 900)
    flame = moving_band(noise(s, 252 + v), [250, 1100, 450], 0.9) * env(s, 0.05, 0.28)
    return flame * 2.2 + crackle * env(s, 0.02, 0.4) * 2


def ice(v):
    rng = np.random.RandomState(260 + v)
    parts = [(sine(rng.uniform(1800, 6500), 0.35) * env(0.35, 0.001, rng.uniform(0.02, 0.08)), rng.uniform(0, 0.35) ** 1.4, 0.16) for _ in range(26)]
    crack = band(noise(0.25, 262 + v), 1500) * env(0.25, 0.001, 0.04)
    return reverb(mix(*parts, (crack, 0, 0.8)), 1.0, 0.3)


def corn(v):
    """Лопающаяся кукуруза: россыпь глухих щелчков."""
    rng = np.random.RandomState(300 + v)
    pops = []
    for _ in range(16):
        s = rng.uniform(0.05, 0.09)
        pop = sine(sweep([rng.uniform(500, 900), 160], s, 0.4), s) * env(s, 0.001, 0.02)
        snap = band(noise(s, rng.randint(1 << 30)), 1200, 6000) * env(s, 0.001, 0.008)
        pops.append((pop + snap * 0.7, rng.uniform(0, 0.6) ** 1.3, rng.uniform(0.25, 0.7)))
    return reverb(mix(*pops), 0.7, 0.15)


def splash(v):
    """Плеск: глухой шлепок и россыпь пузырей."""
    s = 0.7
    wet = moving_band(noise(s, 410 + v), [2600, 900, 400], 0.8) * env(s, 0.004, 0.16)
    rng = np.random.RandomState(420 + v)
    drops = [(sine(sweep([f, f * 2.2], 0.07), 0.07) * env(0.07, 0.004, 0.02), rng.uniform(0.05, 0.5), 0.3) for f in rng.uniform(300, 900, 12)]
    return reverb(mix((wet, 0, 1.4), *drops), 0.6, 0.15)


def beer(v):
    """Открытая бочка и глотки: шипение пены и пять больших глотков."""
    s = 2.4
    fizz = band(noise(s, 430 + v), 3500, 9000) * env(s, 0.05, 0.9) * 0.25
    gulps = [(sine(sweep([170, 330, 120], 0.2), 0.2) * env(0.2, 0.02, 0.07) + band(noise(0.2, 440 + i), 200, 900) * env(0.2, 0.02, 0.04) * 0.6, 0.6 + 0.34 * i, 1.0) for i in range(5)]
    return mix((fizz, 0, 1), (splash(v), 0.3, 0.4), *gulps)


def lightning(v):
    s = 0.9
    rng = np.random.RandomState(270 + v)
    gate = np.repeat(rng.uniform(0, 1, 90) ** 3, int(s * RATE) // 90 + 1)[:int(s * RATE)]
    zap = band(noise(s, 271 + v), 1100) * gate * env(s, 0.001, 0.2) + saw(sweep([1400, 90], s, 0.3), s, 20) * gate * env(s, 0.001, 0.1) * 0.5
    return reverb(mix((zap, 0, 1.3), (boom(0.8, 273 + v), 0.02, 0.6)), 1.4, 0.25)


def earth(v):
    s = 1.2
    grind = band(noise(s, 280 + v), 50, 420) * (0.6 + 0.4 * np.sin(t(s) * 90)) * env(s, 0.05, 0.35)
    rng = np.random.RandomState(281 + v)
    stones = [(band(noise(0.09, 282 + i), 300, 2500) * env(0.09, 0.001, 0.02), rng.uniform(0, 0.8), rng.uniform(0.3, 0.8)) for i in range(16)]
    return drive(mix((grind, 0, 2.4), (boom(0.7, 290 + v), 0, 0.8), *stones), 1.5)


def wind(v):
    s = 1.6
    return moving_band(noise(s, 300 + v), [300, 900, 500, 1300, 350], 0.35) * np.sin(np.pi * t(s) / s) * 3


def blood_magic(v):
    s = 0.8
    wet = moving_band(noise(s, 310 + v), [500, 1800, 400], 0.35) * env(s, 0.04, 0.2) * 2
    return reverb(wet + growl([90, 60], s, 311 + v, 12) * env(s, 0.05, 0.2) * 0.5, 0.9, 0.3)


def dash(v):
    return whoosh(0.35, [500, 3800, 1200], 320 + v, 0.5)


def bat(_v):
    flaps = [(band(noise(0.08, 330 + i), 300, 2200) * env(0.08, 0.02, 0.025), i * 0.085, 0.9) for i in range(6)]
    squeak = sine(sweep([4200, 6400, 3800], 0.12), 0.12) * env(0.12, 0.01, 0.04) * 0.25
    return reverb(mix(*flaps, (squeak, 0.05, 1), (squeak, 0.22, 0.7), (whoosh(0.5, [300, 1500, 500], 340, 0.4), 0, 0.7)), 0.7, 0.25)


def step(v):
    s = 0.13
    return (band(noise(s, 350 + v), 120, 900 + v * 120) * env(s, 0.002, 0.022) * 1.5 + sine(sweep([110 - v * 6, 55], s), s) * env(s, 0.002, 0.03)) * 0.8


def jump(_v):
    return whoosh(0.24, [350, 1100, 600], 360, 0.4) * 0.8


def land(_v):
    return drive(sine(sweep([110, 38], 0.35, 0.4), 0.35) * env(0.35, 0.002, 0.07) + band(noise(0.35, 361), None, 800) * env(0.35, 0.002, 0.05), 1.6)


def heartbeat(_v):
    s = 0.9
    beat = sine(sweep([75, 42], 0.22, 0.5), 0.22) * env(0.22, 0.006, 0.05)
    return mix((beat, 0, 1), (beat, 0.24, 0.7), (np.zeros(int(s * RATE)), 0, 0))


def frenzy(_v):
    return reverb(growl([70, 150, 90], 1.3, 370, 22) * env(1.3, 0.1, 0.5) + sine(sweep([50, 90], 1.3), 1.3) * env(1.3, 0.1, 0.4), 1.4, 0.3)


def shot(v):
    return whoosh(0.26, [2600, 900], 380 + v, 0.25)


def chain(v):
    rng = np.random.RandomState(390 + v)
    links = [(sum(sine(f * rng.uniform(0.9, 1.1), 0.12) for f in (2900, 4300, 6100)) * env(0.12, 0.001, 0.018), i * 0.028 + rng.uniform(0, 0.01), 0.16) for i in range(16)]
    return mix(*links, (whoosh(0.45, [600, 2800], 391, 0.2), 0, 0.7))


def ui_click(_v):
    return sine(sweep([900, 500], 0.07), 0.07) * env(0.07, 0.001, 0.015)


def ui_buy(_v):
    return reverb(mix((sine(523, 0.5) * env(0.5, 0.002, 0.1), 0, 0.5), (sine(784, 0.6) * env(0.6, 0.002, 0.14), 0.09, 0.5), (hit_flesh(0), 0, 0.3)), 0.8, 0.3)


def fuse(_v):
    s = 1.5
    a = sine(sweep([180, 520], s, 2), s) + sine(sweep([900, 520], s, 2), s)
    return reverb(mix((a * (t(s) / s) ** 1.5, 0, 0.35), (whoosh(s, [200, 4500], 400), 0, 0.6), (explosion(1), s, 0.8), (new_power(0), s, 0.8)), 1.6, 0.3)


def bounce(_v):
    s = 0.5
    return sine(sweep([110, 420, 260], s), s) * env(s, 0.004, 0.13)


def tram(_v):
    """Два звонка и нарастающий стук колёс."""
    s = 3.0
    bell = sum(sine(f, 1.1) * env(1.1, 0.002, 0.3 / (i + 1)) / (i + 1) for i, f in enumerate((1180, 2390, 3610)))
    rumble = band(noise(s, 420), 40, 240) * (t(s) / s) ** 1.5 * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 7 * t(s))))
    return reverb(mix((bell, 0, 0.6), (bell, 0.55, 0.6), (rumble, 0, 1.6)), 1.6, 0.35)


def harvester(_v):
    """Рёв дизеля и лязг ножей."""
    s = 3.0
    engine = growl([38, 55, 74], s, 430, 26) * (0.35 + 0.65 * t(s) / s)
    blades = band(noise(s, 431), 1800, 6000) * np.maximum(np.sin(2 * np.pi * 13 * t(s)), 0) ** 4 * (t(s) / s)
    horn = (saw(196, 0.9, 18) + saw(247, 0.9, 18)) * env(0.9, 0.03, 0.6)
    return reverb(mix((engine, 0, 1.2), (blades, 0, 0.8), (band(horn, 150, 2400), 0, 0.7)), 1.0, 0.2)


def cart(_v):
    """Вагонетка: визг железа и стоны."""
    s = 2.8
    squeal = sine(sweep([2100, 2600, 1900], s) * (1 + 0.01 * np.sin(2 * np.pi * 9 * t(s))), s) * 0.16
    rattle = band(noise(s, 440), 60, 700) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 11 * t(s))))
    souls = growl([240, 330, 210], s, 441, 9) * env(s, 0.6, 1.4) * 0.7
    return reverb(mix((squeal, 0, 1), (rattle * t(s) / s, 0, 1.4), (souls, 0, 1)), 2.0, 0.45)


def locomotive(_v):
    """Два низких гудка тепловоза и стук колёс."""
    s = 3.0
    tone = band(sum(saw(f, 0.9, 20) for f in (155, 185, 233)), 90, 1800)
    horn = tone * env(0.9, 0.05, 1.2) * np.minimum((0.9 - t(0.9)) / 0.1, 1)
    wheels = band(noise(s, 445), 40, 300) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 6 * t(s)))) * (t(s) / s)
    return reverb(mix((horn, 0, 0.8), (horn, 1.15, 1.0), (wheels, 0, 1.6)), 2.4, 0.4)


def hunt(_v):
    """Далёкий рог охоты и дробь копыт: чем ближе, тем громче."""
    call = sweep([147, 220, 220, 294], 2.2)
    horn = band(saw(call, 2.2, 16) + saw(call * 1.005, 2.2, 16), 120, 1500) * env(2.2, 0.15, 2.0)
    hooves = []
    for i in range(24):
        hoof = band(noise(0.12, 446 + i), 60, 500) * env(0.12, 0.002, 0.03)
        hooves.append((hoof, 0.36 * (i // 3) + (0, 0.09, 0.2)[i % 3], 0.3 + i / 18))
    return reverb(mix((horn, 0, 0.7), *hooves), 3.0, 0.5)


def geyser(_v):
    s = 1.4
    hiss = moving_band(noise(s, 450), [400, 2600, 5200], 0.8) * env(s, 0.02, 0.4)
    return reverb(mix((hiss, 0, 1.6), (sine(sweep([90, 34], 0.6, 0.4), 0.6) * env(0.6, 0.003, 0.15), 0, 1.2)), 1.0, 0.25)


def rumble(_v):
    s = 1.3
    return band(noise(s, 460), 30, 190) * np.sin(np.pi * t(s) / s) * 2 + growl([42, 60], s, 461, 16) * (t(s) / s) * 0.6


def thunder(v):
    s = 3.4
    crack = band(noise(0.25, 470 + v), 900, 7000) * env(0.25, 0.001, 0.05)
    roll = band(noise(s, 480 + v), 28, 260) * (env(s, 0.03, 0.9) + 0.5 * np.maximum(np.sin(2 * np.pi * (1.1 + v * 0.3) * t(s)), 0) * env(s, 0.5, 0.9))
    return reverb(mix((crack, 0, 0.6), (drive(roll * 2.4, 1.6), 0.02, 1.5)), 2.4, 0.4)


# Имя -> (как сделать, сколько вариантов, громкость).
def chime(note, seconds, decay):
    """Большой колокол: обертоны не в лад, верхние гаснут первыми."""
    return sum(sine(note * k, seconds) * env(seconds, 0.002, decay / k) / k for k in (1, 2.0, 2.76, 4.1, 5.4))


def trial(_v):
    """Печать проснулась: удар колокола и свет, который разгорается."""
    shine = moving_band(noise(1.6, 60), [700, 2400, 6200], 0.35) * np.hanning(int(1.6 * RATE))
    x = mix((chime(293.7, 2.4, 0.8), 0, 1), (chime(440.0, 2.2, 0.6), 0.12, 0.6), (shine, 0, 0.5))
    return reverb(x, 1.8, 0.35)


def trial_lost(_v):
    """Свет погас: колокол падает вниз и глохнет."""
    fall = sine(sweep([330, 150], 1.1, 0.7), 1.1) * env(1.1, 0.005, 0.35)
    return reverb(mix((fall, 0, 1), (boom(0.9, 61, 40), 0.25, 0.5)), 1.2, 0.3)


def seal_broken(_v):
    """Печать лопнула: звон осколков, удар снизу и вздох толпы."""
    shards = mix(*((chime(f, 0.9, 0.18), 0.03 * i, 0.5) for i, f in enumerate((1240, 1660, 2090, 2490, 3320, 2790))))
    sigh = growl([180, 240, 120], 1.6, 62, 18) * np.hanning(int(1.6 * RATE))
    x = mix((boom(1.6, 63, 28), 0, 1), (shards, 0.02, 0.7), (band(noise(0.5, 64), 2500) * env(0.5, 0.001, 0.09), 0, 0.5), (sigh, 0.25, 0.35))
    return reverb(x, 2.0, 0.3)


def dawn(_v):
    """Солнце всходит: гул растёт и светлеет."""
    rise = moving_band(noise(2.6, 65), [180, 900, 3800], 0.5) * np.linspace(0.05, 1, int(2.6 * RATE)) ** 2
    tone = sum(saw(f * sweep([0.5, 1.0], 2.6, 1.4), 2.6, 12) for f in (220, 277.2, 330)) * np.linspace(0, 1, int(2.6 * RATE)) ** 1.5
    return reverb(mix((rise, 0, 1), (band(tone, 150, 2600), 0, 0.22)), 1.2, 0.25)


def victory(_v):
    """Земля взята: три колокола вверх и гром под ними."""
    bells = mix(*((chime(f, 3.2, 1.0), at, g) for f, at, g in ((293.7, 0, 0.8), (370, 0.22, 0.8), (440, 0.44, 0.9), (587.3, 0.72, 1.0), (880, 0.72, 0.4))))
    return reverb(mix((bells, 0, 1), (boom(2.0, 66, 26), 0.72, 0.9), (boom(1.2, 67, 34), 0, 0.5)), 2.6, 0.4)


EFFECTS = {
    "claw_swing": (claw_swing, 3, 0.45), "sword_swing": (sword_swing, 3, 0.5), "heavy_swing": (heavy_swing, 2, 0.6),
    "hit_flesh": (hit_flesh, 4, 0.8), "hit_blade": (hit_blade, 3, 0.8), "hit_heavy": (hit_heavy, 2, 0.95),
    "enemy_hurt": (enemy_hurt, 4, 0.5), "big_hurt": (big_hurt, 3, 0.65), "enemy_death": (enemy_death, 3, 0.7),
    "monster_growl": (monster_growl, 3, 0.55), "boss_roar": (boss_roar, 2, 1.0), "boss_change": (boss_change, 1, 0.95),
    "explosion": (explosion, 2, 0.9), "player_hurt": (player_hurt, 3, 0.75), "player_death": (player_death, 1, 0.9),
    "absorb": (absorb, 1, 0.75), "new_power": (new_power, 1, 0.55), "level_up": (level_up, 1, 0.45),
    "cast_magic": (cast_magic, 2, 0.5), "cast_blade": (cast_blade, 2, 0.55), "cast_body": (cast_body, 2, 0.6),
    "fire": (fire, 2, 0.6), "ice": (ice, 2, 0.6), "corn": (corn, 2, 0.6), "beer": (beer, 1, 0.8), "splash": (splash, 2, 0.55), "lightning": (lightning, 2, 0.7), "earth": (earth, 2, 0.8),
    "wind": (wind, 1, 0.6), "blood_magic": (blood_magic, 2, 0.6), "dash": (dash, 2, 0.55), "bat": (bat, 1, 0.6),
    "step": (step, 4, 0.3), "jump": (jump, 1, 0.35), "land": (land, 1, 0.55), "heartbeat": (heartbeat, 1, 0.7),
    "frenzy": (frenzy, 1, 0.8), "shot": (shot, 2, 0.4), "chain": (chain, 1, 0.55),
    "bounce": (bounce, 1, 0.6), "tram": (tram, 1, 0.9), "harvester": (harvester, 1, 0.9), "cart": (cart, 1, 0.85),
    "locomotive": (locomotive, 1, 0.9), "hunt": (hunt, 1, 0.9),
    "geyser": (geyser, 1, 0.7), "rumble": (rumble, 1, 0.6), "thunder": (thunder, 2, 0.8),
    "trial": (trial, 1, 0.7), "trial_lost": (trial_lost, 1, 0.65), "seal_broken": (seal_broken, 1, 0.95), "dawn": (dawn, 1, 0.75), "victory": (victory, 1, 0.9),
    "ui_click": (ui_click, 1, 0.3), "ui_buy": (ui_buy, 1, 0.5), "fuse": (fuse, 1, 0.75),
}
