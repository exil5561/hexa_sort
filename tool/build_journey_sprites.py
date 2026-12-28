"""Rebuilds the runtime sprites used by the journey update.

* Re-slices the Seed Garden sheet along its real gutters. The old 2x2 split cut
  the top of the tree off and left it floating inside the cloud sprite.
* Restores teal pixels that the chroma key removed from butterflies and gems.
* Extracts single props (chest, crystals, birds...) for menus and the map.
* Grades dedicated Crystal Lake and Bloom Forest art from the painted islands.

Run from the repository root: python tool/build_journey_sprites.py
"""

from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
WORLDS = ROOT / "assets" / "images" / "worlds"
SOURCE = WORLDS / "source"
PROPS = ROOT / "assets" / "images" / "props"


def trimmed(image: Image.Image, padding: int = 12, limit: int = 768) -> Image.Image:
    bounds = image.getchannel("A").point(lambda a: 255 if a > 12 else 0).getbbox()
    cut = image.crop(bounds)
    out = Image.new("RGBA", (cut.width + padding * 2, cut.height + padding * 2))
    out.alpha_composite(cut, (padding, padding))
    out.thumbnail((limit, limit), Image.Resampling.LANCZOS)
    return out


def labelled(mask: np.ndarray):
    """Labels connected regions and returns their slices, one per label."""
    labels, _ = ndimage.label(mask)
    return labels, ndimage.find_objects(labels)


def isolated(image: Image.Image) -> Image.Image:
    """Drops neighbouring artwork that was cut off by the crop border."""
    pixels = np.array(image)
    labels, slices = labelled(pixels[..., 3] > 12)
    height, width = labels.shape
    for index, (ys, xs) in enumerate(slices, start=1):
        if ys.start == 0 or xs.start == 0 or ys.stop == height or xs.stop == width:
            pixels[labels == index, 3] = 0
    return Image.fromarray(pixels)


def heal(alpha_sheet: Image.Image, chroma_sheet: Image.Image, limit: int = 6000):
    """Fills small enclosed holes with the original painted colour."""
    pixels = np.array(alpha_sheet)
    original = np.array(chroma_sheet.convert("RGB"))
    labels, slices = labelled(pixels[..., 3] < 128)
    for index, area in enumerate(slices, start=1):
        hole = labels[area] == index
        if hole.sum() > limit:
            continue
        colour = original[area][hole]
        red, green, blue = colour.mean(axis=0)
        if green > 200 and red < 90 and blue < 90:
            continue  # The green screen itself, seen through an opening.
        pixels[area][..., :3][hole] = colour
        pixels[area][..., 3][hole] = 255
    return Image.fromarray(pixels)


def graded(image: Image.Image, hue: float, saturation: float, value: float, tint):
    rgba = image.convert("RGBA")
    alpha = rgba.getchannel("A")
    hsv = np.array(rgba.convert("RGB").convert("HSV")).astype(np.float32)
    hsv[..., 0] = (hsv[..., 0] + hue * 255) % 255
    hsv[..., 1] = np.clip(hsv[..., 1] * saturation, 0, 255)
    hsv[..., 2] = np.clip(hsv[..., 2] * value, 0, 255)
    rgb = np.array(Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB"))
    colour, amount = tint
    rgb = rgb * (1 - amount) + np.array(colour) * amount
    out = Image.fromarray(rgb.astype(np.uint8)).convert("RGBA")
    out.putalpha(alpha)
    return out


def save_webp(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, "WEBP", quality=88, method=6)


seed = Image.open(SOURCE / "seed_garden_sheet_alpha.png").convert("RGBA")
unit = seed.width / 900
seed_boxes = {
    "cloud": (0, 0, 450, 400),
    "small_island": (450, 0, 900, 400),
    "feature_island": (0, 400, 440, 900),
    "foreground": (440, 400, 900, 900),
}
for name, box in seed_boxes.items():
    sprite = trimmed(seed.crop(tuple(round(v * unit) for v in box)), padding=24)
    sprite.save(WORLDS / "seed_garden" / f"{name}.png", optimize=True)

common = heal(
    Image.open(SOURCE / "common_progression_sheet_alpha.png").convert("RGBA"),
    Image.open(SOURCE / "common_progression_sheet_chroma.png"),
)
prop_boxes = {
    "butterfly_coral": (50, 80, 290, 325),
    "butterfly_teal": (350, 85, 560, 310),
    "butterfly_violet": (180, 305, 415, 520),
    "bird_coral": (820, 35, 1070, 245),
    "bird_teal": (650, 210, 960, 525),
    "bird_violet": (980, 235, 1190, 540),
    "chest": (740, 640, 1065, 900),
    "crystals": (880, 915, 1052, 1145),
    "column": (1056, 870, 1225, 1125),
}
for name, box in prop_boxes.items():
    save_webp(trimmed(isolated(common.crop(box)), limit=420), PROPS / f"{name}.webp")
trimmed(common.crop((40, 60, 590, 560)), padding=24).save(
    WORLDS / "common" / "butterflies.png", optimize=True
)
trimmed(common.crop((640, 30, 1254, 560)), padding=24).save(
    WORLDS / "common" / "birds.png", optimize=True
)
trimmed(common.crop((40, 590, 575, 1160)), padding=24).save(
    WORLDS / "common" / "world_gate.png", optimize=True
)

grades = {
    "crystal_lake": ("seed_garden", .30, .82, 1.02, ((96, 150, 255), .13)),
    "bloom_forest": ("butterfly_meadow", .96, 1.0, .92, ((20, 110, 100), .16)),
}
for world, (base, hue, saturation, value, tint) in grades.items():
    for name in ("cloud", "small_island", "feature_island", "foreground"):
        art = Image.open(WORLDS / base / f"{name}.png")
        shift = 0 if name == "cloud" else hue
        save_webp(
            graded(art, shift, saturation, value, tint),
            WORLDS / world / f"{name}.webp",
        )
print("Journey sprites rebuilt.")
