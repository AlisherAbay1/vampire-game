"""Синтезирует все звуки и музыку в assets/audio. Запуск: python tools/audio/make.py [имя ...]

Нужны: pip install numpy scipy, а ещё ffmpeg для музыки.
"""
import os
import subprocess
import sys
import wave
from multiprocessing import Pool

import numpy as np

from effects import EFFECTS
from music import THEMES
from synth import RATE

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "audio")


def write(path, x, peak):
    x = x / (np.abs(x).max() + 1e-9) * peak
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((x * 32000).astype("<i2").tobytes())


def trimmed(x):
    """Без тишины в хвосте."""
    loud = np.nonzero(np.abs(x) > np.abs(x).max() * 0.004)[0]
    x = x[:loud[-1] + 1].copy()
    fade = min(400, len(x))
    x[-fade:] *= np.linspace(1, 0, fade)
    return x


def make(name):
    if name in THEMES:
        raw = f"/tmp/{name}_theme.wav"
        write(raw, THEMES[name](), 0.85)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-c:a", "libvorbis", "-q:a", "4", f"{OUT}/music/{name}.ogg"], check=True)
    else:
        build, variants, peak = EFFECTS[name]
        for v in range(variants):
            write(f"{OUT}/effects/{name}_{v + 1}.wav", trimmed(build(v)), peak)
    print(name, flush=True)


if __name__ == "__main__":
    os.makedirs(f"{OUT}/music", exist_ok=True)
    os.makedirs(f"{OUT}/effects", exist_ok=True)
    with Pool() as pool:
        pool.map(make, sys.argv[1:] or [*THEMES, *EFFECTS], chunksize=1)
