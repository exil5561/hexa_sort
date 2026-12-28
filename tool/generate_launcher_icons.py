"""Resize the checked-in Hexa Bloom master icon into native launcher sets."""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
MASTER = ROOT / "assets" / "images" / "ui" / "app_icon_1024.png"
RES = ROOT / "android" / "app" / "src" / "main" / "res"


def save_icon(image: Image.Image, path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.Resampling.LANCZOS).convert("RGB").save(
        path, format="PNG", optimize=True
    )


def save_adaptive_icon(source: Image.Image) -> None:
    # The launcher shows the middle 72dp of a 108dp layer. Extend the
    # outermost pixels through the motion margin so no white frame appears.
    side, margin = 72 * 4, 18 * 4
    art = source.resize((side, side), Image.Resampling.LANCZOS)
    layer = Image.new("RGB", (side + 2 * margin,) * 2)
    layer.paste(art, (margin, margin))
    for x, dest in [(0, 0), (side - 1, margin + side)]:
        edge = art.crop((x, 0, x + 1, side))
        layer.paste(edge.resize((margin, side)), (dest, margin))
    for y, dest in [(margin, 0), (margin + side - 1, margin + side)]:
        edge = layer.crop((0, y, layer.width, y + 1))
        layer.paste(edge.resize((layer.width, margin)), (0, dest))
    path = RES / "drawable-xxxhdpi" / "ic_launcher_art.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    layer.save(path, optimize=True)


def main() -> None:
    source = Image.open(MASTER).convert("RGB")
    save_adaptive_icon(source)
    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android_sizes.items():
        save_icon(source, RES / folder / "ic_launcher.png", size)

    ios_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    manifest = json.loads((ios_dir / "Contents.json").read_text(encoding="utf-8"))
    for item in manifest["images"]:
        filename = item.get("filename")
        if not filename:
            continue
        points = float(item["size"].split("x")[0])
        scale = int(item["scale"].removesuffix("x"))
        save_icon(source, ios_dir / filename, round(points * scale))


if __name__ == "__main__":
    main()
