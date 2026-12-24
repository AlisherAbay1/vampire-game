"""Музыка: пять петель. Хвосты нот переносятся в начало, поэтому стык не слышен."""
import numpy as np

from synth import RATE, band, drive, env, growl, moving_band, noise, reverb, saw, sine, square, sweep, t

A4 = 440.0


def hz(note):
    return A4 * 2 ** ((note - 69) / 12)


class Track:
    def __init__(self, bpm, bars, beats=4):
        self.beat = 60 / bpm
        self.length = int(bars * beats * self.beat * RATE)
        self.layers = {}

    def add(self, layer, sound, at_beat, gain=1.0):
        """Кладёт звук по кольцу: что не влезло, звучит в начале петли."""
        buffer = self.layers.setdefault(layer, np.zeros(self.length))
        start = int(at_beat * self.beat * RATE)
        for offset in range(0, len(sound), self.length):
            piece = sound[offset:offset + self.length]
            index = (start + offset + np.arange(len(piece))) % self.length
            buffer[index] += piece * gain

    def wet(self, layer, seconds, amount, damp=4500):
        """Эхо по кольцу."""
        dry = self.layers[layer]
        wet = reverb(np.tile(dry, 2), seconds, 1.0, damp=damp)
        self.layers[layer] = dry * (1 - amount) + wet[self.length:2 * self.length] * amount

    def mixdown(self, **gains):
        out = sum(self.layers[name] / (np.abs(self.layers[name]).max() + 1e-9) * gain for name, gain in gains.items())
        return drive(out * 0.8, 1.3)


# --- Инструменты ---

def kick(hard=1.0):
    return drive(sine(sweep([170, 48], 0.4, 0.25), 0.4) * env(0.4, 0.001, 0.09) + band(noise(0.4, 1), 2500) * env(0.4, 0.001, 0.006) * 0.5, 1 + hard)


def snare(seed=2):
    return drive(band(noise(0.3, seed), 900, 8000) * env(0.3, 0.001, 0.07) + sine(sweep([260, 170], 0.3), 0.3) * env(0.3, 0.001, 0.05) * 0.8, 1.6)


def hat(length=0.05, seed=3):
    return band(noise(0.2, seed), 7000) * env(0.2, 0.001, length / 3)


def taiko(low=1.0):
    s = 1.0
    return drive(sine(sweep([130 * low, 56 * low], s, 0.3), s) * env(s, 0.002, 0.2) + band(noise(s, 4), 80, 700) * env(s, 0.001, 0.04), 1.8)


def bass(note, seconds, drive_amount=2.0, cut=700):
    f = hz(note)
    x = saw(f, seconds, 30) + square(f * 0.5, seconds, 12) * 0.6
    return band(drive(x, drive_amount), None, cut) * env(seconds, 0.004, seconds * 0.6)


def pad(notes, seconds, cut=1400, wobble=0.2):
    x = np.zeros(int(seconds * RATE))
    for n in notes:
        for cents in (-9, 0, 8):
            x += saw(hz(n) * 2 ** (cents / 1200), seconds, 14)
    x *= 1 + wobble * np.sin(2 * np.pi * 0.3 * t(seconds))
    return band(x, 120, cut) * env(seconds, min(1.2, seconds / 3), 9.0) * np.minimum((seconds - t(seconds)) / 1.0, 1)


def choir(notes, seconds, vowel=((600, 1.0), (1040, 0.6), (2250, 0.25))):
    x = np.zeros(int(seconds * RATE))
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5.1 * t(seconds))
    for i, n in enumerate(notes):
        for c in (-6, 7):
            x += saw(hz(n) * 2 ** (c / 1200) * vib, seconds, 26)
    x = sum(band(x, f * 0.8, f * 1.25) * g for f, g in vowel)
    return x * env(seconds, 0.35, 9.0) * np.minimum((seconds - t(seconds)) / 0.6, 1)


def pluck(note, seconds=1.4, bright=0.6):
    """Струна кото: гармоники гаснут тем быстрее, чем они выше."""
    f = hz(note)
    bend = f * (1 + 0.012 * np.exp(-t(seconds) * 30))
    x = sum(sine(bend * k * (1 + 0.0004 * k * k), seconds) * np.exp(-t(seconds) * (1.6 + k * 1.5)) * bright ** (k - 1) for k in range(1, 9))
    return x * env(seconds, 0.002, seconds)


def flute(note, seconds):
    vib = 1 + 0.008 * np.sin(2 * np.pi * 5 * t(seconds)) * np.minimum(t(seconds) / 0.5, 1)
    f = hz(note) * vib
    air = band(noise(seconds, int(note)), hz(note) * 0.9, hz(note) * 2.2) * 0.35
    return (sine(f, seconds) + 0.25 * sine(f * 2, seconds) + air) * env(seconds, 0.09, 6.0) * np.minimum((seconds - t(seconds)) / 0.15, 1)


def organ(notes, seconds):
    x = sum(sine(hz(n) * k, seconds) * g for n in notes for k, g in ((0.5, 0.5), (1, 1), (2, 0.6), (3, 0.3), (4, 0.25), (6, 0.12)))
    return x * env(seconds, 0.03, 8.0) * np.minimum((seconds - t(seconds)) / 0.1, 1)


def guitar(note, seconds, palm=False):
    f = hz(note)
    x = sum(saw(f * r, seconds, 30) for r in (1, 1.498, 2.003))
    x = band(drive(band(x, 90), 9), 110, 3800)
    return x * env(seconds, 0.003, 0.09 if palm else seconds * 0.8)


def lead(note, seconds, cut=3000):
    vib = 1 + 0.007 * np.sin(2 * np.pi * 5.5 * t(seconds)) * np.minimum(t(seconds) / 0.3, 1)
    x = saw(hz(note) * vib, seconds, 24) + saw(hz(note) * 1.006 * vib, seconds, 24)
    return band(x, None, cut) * env(seconds, 0.01, seconds * 0.8) * np.minimum((seconds - t(seconds)) / 0.04, 1)


# --- Темы ---

def city():
    """Тёмный синтвейв: ночной неоновый город, ре минор."""
    m = Track(112, 24)
    roots = [38, 38, 34, 34, 31, 31, 33, 33]
    chords = {38: (50, 57, 62, 65), 34: (46, 53, 58, 62), 31: (43, 50, 55, 58), 33: (45, 52, 57, 61)}
    tune = [(0, 74, 1.5), (1.5, 72, .5), (2, 69, 2), (4, 70, 1.5), (5.5, 69, .5), (6, 65, 2), (8, 74, 1), (9, 77, 1), (10, 76, 1.5), (11.5, 74, .5), (12, 73, 3)]
    for bar in range(24):
        root = roots[bar % 8]
        at = bar * 4
        full = bar >= 4
        for i in range(8):
            jump = 12 if i in (3, 6) else 0
            m.add("bass", bass(root + jump, m.beat * 0.48), at + i * 0.5)
        if bar % 2 == 0:
            m.add("pad", pad(chords[root], m.beat * 8 + 1), at)
        if full:
            for b in range(4):
                m.add("drums", kick(), at + b)
                m.add("drums", hat(0.04, b), at + b + 0.5, 0.35)
                m.add("drums", hat(0.02, b + 9), at + b + 0.25, 0.15)
            m.add("drums", snare(), at + 1, 0.8)
            m.add("drums", snare(5), at + 3, 0.8)
        for i in range(16):
            note = chords[root][(i * 3) % 4] + 12 * (1 + (i % 8 > 4))
            m.add("arp", lead(note, 0.16, 2200), at + i * 0.25, 0.6 if i % 4 else 1)
        if 8 <= bar < 24 and bar % 4 == 0:
            for at_beat, note, length in tune:
                m.add("lead", lead(note, length * m.beat), at + at_beat)
    m.wet("arp", 1.8, 0.35)
    m.wet("lead", 2.2, 0.4)
    m.wet("drums", 0.7, 0.12)
    return m.mixdown(bass=0.5, pad=0.3, drums=0.75, arp=0.16, lead=0.26)


def snow():
    """Кото, флейта и редкие барабаны. Лад миякобуси от ре."""
    m = Track(84, 16)
    scale = [62, 63, 67, 69, 70, 74, 75, 79, 81, 82]
    rng = np.random.RandomState(12)
    phrases = [[0, 2, 3, 5, 4, 3], [5, 4, 3, 2, 0], [7, 5, 6, 5, 3, 4], [3, 2, 1, 0]]
    for bar in range(16):
        at = bar * 4
        phrase = phrases[bar % 4]
        spots = sorted(rng.choice(8, len(phrase), replace=False))
        for spot, degree in zip(spots, phrase):
            m.add("koto", pluck(scale[degree], 1.8), at + spot * 0.5, rng.uniform(0.7, 1))
            if rng.uniform() < 0.3:
                m.add("koto", pluck(scale[degree] - 12, 1.8), at + spot * 0.5 + 0.25, 0.5)
        if bar % 2 == 0:
            m.add("pad", pad((38, 50, 57, 62) if bar % 4 == 0 else (43, 50, 55, 63), m.beat * 8 + 1.5, 900), at)
        m.add("taiko", taiko(), at)
        m.add("taiko", taiko(1.25), at + 2.5, 0.55)
        if bar % 4 == 3:
            for i in range(6):
                m.add("taiko", taiko(1.4), at + 2.5 + i * 0.25, 0.25 + i * 0.08)
        if bar % 8 >= 4:
            for spot, degree, length in (((0, 5, 2.5), (2.5, 6, .5), (3, 5, 1)), ((0, 3, 1.5), (1.5, 4, .5), (2, 2, 2)), ((0, 7, 2), (2, 5, 1), (3, 6, 1)), ((0, 5, 3.6),))[bar % 4]:
                m.add("flute", flute(scale[degree] + 12 * (degree < 4), length * m.beat), at + spot)
        m.add("wind", moving_band(noise(m.beat * 4 + 0.5, 50 + bar), [300, 700, 400], 0.4) * np.hanning(int((m.beat * 4 + 0.5) * RATE)), at)
    m.wet("koto", 2.4, 0.3)
    m.wet("flute", 2.8, 0.45)
    m.wet("taiko", 2.0, 0.25)
    return m.mixdown(koto=0.5, pad=0.26, taiko=0.62, flute=0.24, wind=0.07)


def hell():
    """Тяжёлый рифф, хор и орган. Фригийский ми."""
    m = Track(126, 24)
    riff = [(0, 28, 1), (.5, 28, 1), (.75, 28, 1), (1, 29, 0), (1.75, 28, 1), (2, 28, 1), (2.5, 34, 0), (3, 33, 0), (3.5, 29, 0)]
    chords = [(52, 59, 64), (53, 60, 65), (50, 57, 62), (52, 58, 64)]
    for bar in range(24):
        at = bar * 4
        shift = (0, 0, 1, 0, 0, 0, 3, 1)[bar % 8]
        if bar >= 4:
            for beat, note, palm in riff:
                m.add("guitar", guitar(note + 12 + shift, 0.22 if palm else 0.42, palm), at + beat)
                m.add("bass", bass(note + shift, 0.24, 3.5, 500), at + beat)
            for i in range(8):
                m.add("drums", kick(2), at + i * 0.5, 0.9 if i % 2 == 0 else 0.6)
            m.add("drums", snare(), at + 1)
            m.add("drums", snare(6), at + 3)
            for i in range(4):
                m.add("drums", hat(0.09, i + 20), at + i, 0.4)
        else:
            m.add("drums", taiko(0.8), at)
            m.add("drums", taiko(0.8), at + 1.5, 0.6)
        if bar % 2 == 0:
            m.add("choir", choir(chords[bar // 2 % 4], m.beat * 8 + 0.6), at)
        if bar >= 12:
            for i in range(8):
                m.add("organ", organ((chords[bar // 2 % 4][i % 3] + 12 * (i % 4 > 1),), m.beat * 0.5), at + i * 0.5)
    m.add("growl", growl([50, 70, 45], 4.0, 77, 14) * env(4.0, 0.8, 1.5), 8)
    m.add("growl", growl([60, 45], 4.0, 78, 11) * env(4.0, 0.8, 1.5), 56)
    m.wet("choir", 3.0, 0.5)
    m.wet("organ", 2.2, 0.35)
    m.wet("growl", 3.0, 0.6)
    return m.mixdown(guitar=0.36, bass=0.36, drums=0.62, choir=0.32, organ=0.13, growl=0.16)


def boss():
    """Бой с боссом: хор, тайко и рваные струнные, до минор."""
    m = Track(148, 24)
    roots = [36, 36, 32, 34, 36, 36, 39, 35]
    shapes = {36: (60, 63, 67), 32: (56, 60, 63), 34: (58, 62, 65), 39: (63, 67, 70), 35: (59, 62, 67)}
    for bar in range(24):
        at = bar * 4
        root = roots[bar % 8]
        for i in range(16):
            accent = i % 16 in (0, 3, 6, 10, 12)
            m.add("strings", band(saw(hz(root + (12 if accent else 24)), 0.12, 30) + saw(hz(root + 12) * 1.007, 0.12, 30), 150, 4200) * env(0.12, 0.004, 0.05), at + i * 0.25, 1 if accent else 0.5)
        for beat in (0, 1.5, 3):
            m.add("drums", kick(2), at + beat)
            m.add("bass", bass(root, 0.36, 3, 600), at + beat)
        m.add("drums", snare(), at + 1, 0.9)
        m.add("drums", snare(8), at + 3, 0.9)
        for i in range(8):
            m.add("taiko", taiko(1.0 if i % 3 else 0.8), at + i * 0.5, 0.9 if i % 3 == 0 else 0.35)
        if bar >= 4:
            for i, beat in enumerate((0, 1.5, 3)):
                m.add("choir", choir(tuple(n + (12 if i == 2 else 0) for n in shapes[root]), m.beat * (1.3 if i < 2 else 0.9) + 0.2, ((760, 1.0), (1180, 0.7), (2600, 0.3))), at + beat)
        if bar >= 8 and bar % 4 == 0:
            for beat, note, length in ((0, 72, 3), (3, 75, 1), (4, 74, 2), (6, 70, 2), (8, 68, 3), (11, 70, 1), (12, 71, 4)):
                m.add("lead", guitar(note - 12, length * m.beat), at + beat)
    m.wet("choir", 2.4, 0.4)
    m.wet("strings", 1.2, 0.2)
    m.wet("taiko", 1.6, 0.2)
    m.wet("lead", 1.8, 0.3)
    return m.mixdown(strings=0.24, drums=0.55, bass=0.38, taiko=0.36, choir=0.34, lead=0.18)


def menu():
    """Меню: орган, хор и одинокая шкатулка."""
    m = Track(66, 8)
    chords = [(50, 57, 62, 65), (46, 53, 58, 65), (43, 50, 58, 62), (45, 52, 57, 61)]
    tune = [74, 77, 81, 77, 74, 70, 77, 74, 70, 74, 79, 74, 73, 76, 81, 76]
    for bar in range(8):
        chord = chords[bar // 2]
        if bar % 2 == 0:
            m.add("organ", organ(chord[:3], m.beat * 8), bar * 4)
            m.add("choir", choir(chord[1:], m.beat * 8 + 1), bar * 4)
        for i in range(4):
            m.add("bell", pluck(tune[(bar // 2) * 4 + i] + 12, 2.6, 0.35), bar * 4 + i, 0.8 if i else 1)
        m.add("heart", taiko(0.6), bar * 4, 1)
        m.add("heart", taiko(0.6), bar * 4 + 0.4, 0.6)
    for name in ("organ", "choir", "bell"):
        m.wet(name, 3.2, 0.45)
    return m.mixdown(organ=0.22, choir=0.24, bell=0.3, heart=0.4)


THEMES = {"city": city, "snow": snow, "hell": hell, "boss": boss, "menu": menu}
