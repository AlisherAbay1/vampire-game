"""Кирпичики звука: генераторы, огибающие, фильтры, эхо. Всё на numpy, без сэмплов."""
import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def noise(seconds, seed=0):
    return np.random.RandomState(seed).uniform(-1, 1, int(seconds * RATE))


def sweep(freqs, seconds, curve=1.0):
    """Мгновенная частота, идущая от freqs[0] к freqs[-1] через все точки."""
    x = (t(seconds) / seconds) ** curve
    return np.interp(x, np.linspace(0, 1, len(freqs)), freqs)


def phase(freq, seconds):
    f = freq if isinstance(freq, np.ndarray) else np.full(int(seconds * RATE), float(freq))
    return 2 * np.pi * np.cumsum(f) / RATE


def sine(freq, seconds):
    return np.sin(phase(freq, seconds))


def saw(freq, seconds, harmonics=24):
    """Пила без алиасинга: сумма гармоник ниже половины частоты записи."""
    ph = phase(freq, seconds)
    top = np.max(freq)
    n = int(min(harmonics, RATE / 2.2 / top))
    return sum(np.sin(ph * k) / k for k in range(1, n + 1)) * 0.6


def square(freq, seconds, harmonics=24):
    ph = phase(freq, seconds)
    n = int(min(harmonics, RATE / 2.2 / np.max(freq)))
    return sum(np.sin(ph * k) / k for k in range(1, n + 1, 2)) * 0.8


def env(seconds, attack=0.005, decay=None, power=1.0, hold=0.0):
    """Атака, полка и экспоненциальный спад к концу."""
    x = t(seconds)
    tail = decay if decay else seconds / 5
    e = np.minimum(x / max(attack, 1e-4), 1) * np.exp(-np.maximum(x - attack - hold, 0) / tail)
    return e ** power * np.minimum((seconds - x) / 0.01, 1).clip(0)


def band(x, low=None, high=None, order=2):
    if low and high:
        return sosfilt(butter(order, (low, high), "band", fs=RATE, output="sos"), x)
    if low:
        return sosfilt(butter(order, low, "high", fs=RATE, output="sos"), x)
    return sosfilt(butter(order, high, "low", fs=RATE, output="sos"), x)


def moving_band(x, centers, width=0.5, blocks=48):
    """Полосовой фильтр, частота которого едет по точкам centers."""
    out = np.zeros(len(x))
    size = len(x) // blocks + 1
    win = np.hanning(size * 2)
    path = np.interp(np.linspace(0, 1, blocks + 1), np.linspace(0, 1, len(centers)), centers)
    padded = np.concatenate([np.zeros(size), x, np.zeros(size * 2)])
    acc = np.zeros(len(padded))
    for i, c in enumerate(path):
        part = padded[i * size:(i + 2) * size]
        if len(part) < 2 * size:
            break
        acc[i * size:(i + 2) * size] += band(part, c * (1 - width / 2), min(c * (1 + width), RATE / 2.3)) * win
    out[:] = acc[size:size + len(x)]
    return out


def drive(x, amount):
    return np.tanh(x * amount) / np.tanh(amount)


def reverb(x, seconds=1.6, mix=0.3, seed=9, damp=5000):
    ir = noise(seconds, seed) * np.exp(-t(seconds) * 6.9 / seconds)
    ir = band(ir, 150, damp)
    ir /= np.sqrt((ir ** 2).sum())
    wet = fftconvolve(x, ir)
    dry = np.concatenate([x, np.zeros(len(wet) - len(x))])
    return dry * (1 - mix) + wet * mix


def mix(*parts):
    """Складывает (сигнал, начало в секундах, громкость)."""
    end = max(int(at * RATE) + len(x) for x, at, _ in parts)
    out = np.zeros(end)
    for x, at, gain in parts:
        i = int(at * RATE)
        out[i:i + len(x)] += x * gain
    return out


def growl(freqs, seconds, seed=1, rough=26, breath=0.5, formants=((500, 1.0), (1100, 0.6), (2400, 0.3))):
    """Звериный голос: связки дрожат неровно, пасть задаёт форманты."""
    rng = np.random.RandomState(seed)
    x = t(seconds)
    jitter = np.interp(x, np.linspace(0, seconds, int(seconds * 40) + 2), rng.uniform(-1, 1, int(seconds * 40) + 2))
    f = sweep(freqs, seconds) * (1 + jitter * 0.12)
    voice = saw(f, seconds, 40) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * rough * x + jitter * 3)))
    voice = voice + saw(f * 0.5, seconds, 30) * 0.7 + noise(seconds, seed + 5) * breath
    mouth = sum(band(voice, c * 0.75, c * 1.35) * g for c, g in formants)
    return drive(mouth, 2.5)
