"""Рисует текстуры эффектов в assets/fx. Запуск: python3 tools/fx_textures.py

Огонь и дым это листы 4x4 с шестнадцатью кадрами одной вспышки. Красный канал хранит
жар или свет, зелёный плотность: цвет подбирает шейдер fx/shaders/flipbook.gdshader.
"""
import pathlib

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, zoom

OUT = pathlib.Path(__file__).resolve().parent.parent / "assets" / "fx"
FRAME = 128
GRID = 4
FRAMES = GRID * GRID
rng = np.random.default_rng(7)


def smooth(low, high, x):
    t = np.clip((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def volume(octaves=4, base=5, tall=1.0):
    """Плавный шум [время, y, x] от 0 до 1. Чем меньше tall, тем сильнее он вытянут вверх."""
    total = np.zeros((FRAMES * 2, FRAME * 2, FRAME))
    weight = 1.0
    for octave in range(octaves):
        cells = base * 2 ** octave
        steps = 5 + octave * 4
        seed = rng.random((steps, max(int(cells * 2 * tall), 2), cells))
        scale = [total.shape[i] / seed.shape[i] for i in range(3)]
        total += zoom(seed, scale, order=3, mode="grid-wrap", grid_mode=True) * weight
        weight *= 0.55
    low, high = np.percentile(total, [1, 99])
    return np.clip((total - low) / (high - low), 0, 1)


def sheet(frames):
    rows = [np.concatenate(frames[i * GRID:(i + 1) * GRID], axis=1) for i in range(GRID)]
    return np.concatenate(rows, axis=0)


def save(name, light, density):
    image = np.stack([light, density, np.zeros_like(light)], axis=-1)
    Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8)).save(OUT / name)


def coordinates():
    y, x = np.mgrid[0:FRAME, 0:FRAME] / (FRAME - 1) * 2 - 1
    return x, y


def flame():
    noise = volume(4, 5, 0.45)
    x, y = coordinates()
    heat, density = [], []
    for i in range(FRAMES):
        t = i / (FRAMES - 1)
        # Языки бегут вверх, пламя сужается к макушке и рвётся с возрастом.
        rows = np.arange(FRAME)[:, None] + t * FRAME * 0.9
        cols = np.arange(FRAME)[None, :] + 0.0
        field = map_coordinates(
            noise[i], np.broadcast_arrays(rows, cols), order=1, mode="wrap"
        )
        waist = 0.78 - 0.32 * np.clip(-y, -1, 1)
        away = np.sqrt((x / waist) ** 2 + ((y - 0.08) / 0.92) ** 2)
        body = 1.0 - away + (field - 0.5) * (0.95 + t * 0.5) - t * 0.42
        frame = np.sqrt(x * x + y * y)
        body -= smooth(0.72, 1.0, frame) * 1.5
        density.append(smooth(0.0, 0.16, body))
        heat.append(smooth(0.05, 0.75, body * (1.25 - t * 0.6)))
    save("flame.png", sheet(heat), sheet(density))


def smoke():
    noise = volume(4, 3)
    x, y = coordinates()
    light, density = [], []
    for i in range(FRAMES):
        t = i / (FRAMES - 1)
        field = noise[i][:FRAME]
        billow = 1.0 - np.abs(field * 2 - 1)
        away = np.sqrt(x * x + y * y)
        body = 1.0 - away * (1.28 - t * 0.12) + (billow - 0.5) * 0.6 - t * 0.2
        body -= smooth(0.8, 1.0, away) * 1.5
        solid = smooth(0.0, 0.7, body)
        high = gaussian_filter(np.clip(body, 0, 1), 3.5)
        slope_y, slope_x = np.gradient(high)
        lit = 0.6 + (slope_y * 0.8 + slope_x * 0.5) * 16.0
        light.append(np.clip(lit, 0.05, 1.0))
        density.append(solid * (1.0 - t * 0.35))
    save("smoke.png", sheet(light), sheet(density))


def capsule(x, y, a, b, radius):
    ax, ay, bx, by = *a, *b
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    share = np.clip((px * dx + py * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(px - dx * share, py - dy * share) - radius


def palm():
    """Отпечаток ладони: пальцы вверх, светится кромка."""
    x, y = coordinates()
    parts = [capsule(x, y, (-0.1, 0.42), (0.12, 0.42), 0.34)]
    tips = [(-0.42, -0.42), (-0.16, -0.68), (0.12, -0.72), (0.38, -0.5)]
    for i, tip in enumerate(tips):
        parts.append(capsule(x, y, (-0.3 + i * 0.2, 0.25), tip, 0.095))
    parts.append(capsule(x, y, (0.3, 0.5), (0.74, 0.02), 0.1))
    shape = np.min(parts, axis=0)
    inside = smooth(0.02, -0.03, shape)
    edge = np.exp(-(shape / 0.045) ** 2)
    glow = np.exp(-np.clip(shape, 0, 1) * 9) * 0.35
    light = np.clip(edge + inside * 0.25, 0, 1)
    density = np.clip(inside * 0.45 + edge + glow * 0.6, 0, 1)
    # У ладони обычный материал, поэтому плотность лежит в прозрачности.
    image = np.stack([light, light, light, density], axis=-1)
    Image.fromarray((image * 255).astype(np.uint8)).save(OUT / "palm.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    flame()
    smoke()
    palm()
