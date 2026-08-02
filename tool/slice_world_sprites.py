"""Slice generated 2x2 world sheets into trimmed transparent runtime sprites."""

from pathlib import Path
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "images" / "worlds" / "source"
WORLDS = {
    "seed_garden": (
        SOURCE / "seed_garden_sheet_alpha.png",
        ("cloud", "small_island", "feature_island", "foreground"),
    ),
    "butterfly_meadow": (
        SOURCE / "butterfly_meadow_sheet_alpha.png",
        ("cloud", "small_island", "feature_island", "foreground"),
    ),
    "common": (
        SOURCE / "common_progression_sheet_alpha.png",
        ("butterflies", "birds", "world_gate", "reward_props"),
    ),
}


def trim_with_padding(image: Image.Image, padding: int = 24) -> Image.Image:
    alpha = image.getchannel("A")
    bounds = alpha.getbbox()
    if bounds is None:
        raise ValueError("Generated quadrant contains no visible pixels")
    trimmed = image.crop(bounds)
    result = Image.new(
        "RGBA",
        (trimmed.width + padding * 2, trimmed.height + padding * 2),
        (0, 0, 0, 0),
    )
    result.alpha_composite(trimmed, (padding, padding))
    result.thumbnail((768, 768), Image.Resampling.LANCZOS)
    return result


for world_id, (sheet_path, names) in WORLDS.items():
    sheet = Image.open(sheet_path).convert("RGBA")
    width, height = sheet.size
    half_width, half_height = width // 2, height // 2
    boxes = (
        (0, 0, half_width, half_height),
        (half_width, 0, width, half_height),
        (0, half_height, half_width, height),
        (half_width, half_height, width, height),
    )
    destination = ROOT / "assets" / "images" / "worlds" / world_id
    destination.mkdir(parents=True, exist_ok=True)
    for name, box in zip(names, boxes, strict=True):
        sprite = trim_with_padding(sheet.crop(box))
        sprite.save(destination / f"{name}.png", optimize=True)
