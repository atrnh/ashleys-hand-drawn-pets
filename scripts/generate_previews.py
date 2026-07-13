#!/usr/bin/env python3
"""Generate README GIF previews from Codex v2 pet spritesheets."""

from __future__ import annotations

import argparse
import json
from dataclasses import dataclass
from pathlib import Path

from PIL import Image


CELL_WIDTH = 192
CELL_HEIGHT = 208
ATLAS_SIZE = (1536, 2288)


@dataclass(frozen=True)
class Animation:
    name: str
    row: int
    durations: tuple[int, ...]


ANIMATIONS = (
    Animation("idle", 0, (280, 110, 110, 140, 140, 320)),
    Animation("running-right", 1, (120, 120, 120, 120, 120, 120, 120, 220)),
    Animation("running-left", 2, (120, 120, 120, 120, 120, 120, 120, 220)),
    Animation("waving", 3, (140, 140, 140, 280)),
    Animation("jumping", 4, (140, 140, 140, 140, 280)),
    Animation("failed", 5, (140, 140, 140, 140, 140, 140, 140, 240)),
    Animation("waiting", 6, (150, 150, 150, 150, 150, 260)),
    Animation("running", 7, (120, 120, 120, 120, 120, 220)),
    Animation("review", 8, (150, 150, 150, 150, 150, 280)),
)


def flattened_pixels(image: Image.Image):
    if hasattr(image, "get_flattened_data"):
        return image.get_flattened_data()
    return image.getdata()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--pet",
        action="append",
        dest="pets",
        help="Pet id to render; repeat for multiple pets. Defaults to every pet.",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        help="Preview root. Defaults to <repo>/previews.",
    )
    return parser.parse_args()


def load_pet(pet_dir: Path) -> tuple[str, Path]:
    manifest_path = pet_dir / "pet.json"
    if not manifest_path.is_file():
        raise SystemExit(f"Missing manifest: {manifest_path}")

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    pet_id = manifest.get("id")
    if pet_id != pet_dir.name:
        raise SystemExit(
            f"Manifest id {pet_id!r} does not match directory {pet_dir.name!r}"
        )
    if manifest.get("spriteVersionNumber") != 2:
        raise SystemExit(f"{pet_id} is not a v2 pet")

    spritesheet_name = manifest.get("spritesheetPath")
    if not isinstance(spritesheet_name, str) or Path(spritesheet_name).name != spritesheet_name:
        raise SystemExit(f"{pet_id} has an unsafe spritesheetPath")
    spritesheet = pet_dir / spritesheet_name
    if not spritesheet.is_file():
        raise SystemExit(f"Missing spritesheet: {spritesheet}")
    return pet_id, spritesheet


def prepare_gif_frame(frame: Image.Image, transparent_marker: int) -> Image.Image:
    """Reserve palette index 0 for transparency in a GIF-safe frame."""
    rgba = frame.convert("RGBA")
    quantized = rgba.convert("RGB").quantize(colors=255)
    palette = quantized.getpalette()[: 255 * 3]

    prepared = Image.new("P", rgba.size, color=0)
    prepared.putpalette([transparent_marker, 0, 0, *palette])
    alpha = rgba.getchannel("A")
    prepared.putdata(
        [
            source_index + 1 if alpha_value else 0
            for source_index, alpha_value in zip(
                flattened_pixels(quantized), flattened_pixels(alpha)
            )
        ]
    )
    prepared.info["transparency"] = 0
    return prepared


def save_animation(atlas: Image.Image, animation: Animation, output: Path) -> None:
    frames = []
    for column in range(len(animation.durations)):
        left = column * CELL_WIDTH
        top = animation.row * CELL_HEIGHT
        frames.append(
            prepare_gif_frame(
                atlas.crop((left, top, left + CELL_WIDTH, top + CELL_HEIGHT)),
                transparent_marker=column,
            )
        )

    output.parent.mkdir(parents=True, exist_ok=True)
    frames[0].save(
        output,
        format="GIF",
        save_all=True,
        append_images=frames[1:],
        duration=animation.durations,
        loop=0,
        disposal=2,
        optimize=False,
        transparency=0,
    )


def render_pet(pet_dir: Path, output_root: Path) -> dict[str, object]:
    pet_id, spritesheet = load_pet(pet_dir)
    outputs = []
    with Image.open(spritesheet) as opened:
        if opened.size != ATLAS_SIZE:
            raise SystemExit(
                f"{pet_id} atlas must be {ATLAS_SIZE[0]}x{ATLAS_SIZE[1]}, "
                f"found {opened.width}x{opened.height}"
            )
        atlas = opened.convert("RGBA")
        for animation in ANIMATIONS:
            output = output_root / pet_id / f"{animation.name}.gif"
            save_animation(atlas, animation, output)
            outputs.append(
                {
                    "state": animation.name,
                    "frames": len(animation.durations),
                    "path": str(output),
                }
            )
    return {"pet": pet_id, "previews": outputs}


def main() -> None:
    args = parse_args()
    repo_root = Path(__file__).resolve().parent.parent
    pets_root = repo_root / "pets"
    output_root = (args.output_dir or repo_root / "previews").resolve()

    pet_ids = args.pets or sorted(
        path.name for path in pets_root.iterdir() if path.is_dir() and not path.name.startswith(".")
    )
    if not pet_ids:
        raise SystemExit("No pets found")

    rendered = []
    for pet_id in pet_ids:
        pet_dir = pets_root / pet_id
        if not pet_dir.is_dir():
            raise SystemExit(f"Unknown pet: {pet_id}")
        rendered.append(render_pet(pet_dir, output_root))

    print(json.dumps({"ok": True, "pets": rendered}, indent=2))


if __name__ == "__main__":
    main()
