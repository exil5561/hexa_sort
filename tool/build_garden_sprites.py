"""Cuts the garden decorations that are not in the props folder yet.

Everything comes from artwork the game already ships. Plants that grow out of
a painted island get a soft round foot, so they sit on any other island.

Run from the repository root: python tool/build_garden_sprites.py
"""

from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
WORLDS = ROOT / "assets" / "images" / "worlds"
PROPS = ROOT / "assets" / "images" / "props"


def largest(image: Image.Image) -> Image.Image:
    """Keeps the biggest connected piece and drops cut-off neighbours."""
    pixels = np.array(image)
    labels, count = ndimage.label(pixels[..., 3] > 12)
    sizes = ndimage.sum_labels(np.ones_like(labels), labels, range(1, count + 1))
    pixels[labels != 1 + int(np.argmax(sizes)), 3] = 0
    return Image.fromarray(pixels)


def round_foot(image: Image.Image, start: float) -> Image.Image:
    """Rounds everything below [start], a share of the height, into a mound."""
    pixels = np.array(image).astype(np.float32)
    height, width = pixels.shape[:2]
    ys, xs = np.mgrid[0:height, 0:width]
    down = np.clip((ys / height - start) / (1 - start), 0, 1)
    across = np.abs(xs / width - 0.5) * 2
    edge = np.sqrt(np.clip(1 - down**2, 0, 1))
    pixels[..., 3] *= np.where(down > 0, np.clip((edge - across) * 14, 0, 1), 1)
    return Image.fromarray(pixels.astype(np.uint8))


def save(image: Image.Image, name: str, limit: int = 420) -> None:
    bounds = image.getchannel("A").point(lambda a: 255 if a > 12 else 0).getbbox()
    out = image.crop(bounds)
    out.thumbnail((limit, limit), Image.Resampling.LANCZOS)
    out.save(PROPS / f"{name}.webp", "WEBP", quality=88, method=6)
    print(name, out.size)


def art(path: str) -> Image.Image:
    return Image.open(WORLDS / path).convert("RGBA")


front = art("seed_garden/foreground.png")
save(round_foot(largest(front.crop((70, 30, 345, 228))), 0.72), "daisies")
save(round_foot(largest(front.crop((372, 45, 562, 226))), 0.74), "mushrooms")
save(largest(art("butterfly_meadow/foreground.png")), "pond")
save(largest(art("common/reward_props.png").crop((0, 235, 335, 534))), "bridge")
save(largest(art("common/world_gate.png")), "gate", limit=480)
