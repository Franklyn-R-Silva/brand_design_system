#!/usr/bin/env python3
"""Builds screenshots/generate.gif, the terminal run in the README.

From the repository root: python3 tool/build_media.py

Runs the real commands in a throwaway app, with the README's fictional brand,
and draws what they print. Requires Flutter, Pillow and the DejaVu fonts.
"""

import json
import re
import subprocess
import tempfile
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "screenshots" / "generate.gif"
GENERATE = (
    "dart run brand_design_system:generate --brand brands/lumen --out lib/app_brand.dart"
)
FONT = ImageFont.truetype("DejaVuSansMono.ttf", 18)
LINE, PAD, SIZE = 27, 24, (1000, 1644)
BACKGROUND, TEXT, PROMPT, ERROR = "#0A0F1E", "#CBD5E1", "#2DD4BF", "#F87171"


def record(app: Path) -> list[tuple[str, str, bool]]:
    """Each command with what it printed and whether it failed."""

    def run(command: str) -> tuple[str, str, bool]:
        done = subprocess.run(
            command, shell=True, cwd=app, text=True,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        )  # fmt: skip
        return command, done.stdout, done.returncode != 0

    brand = json.loads(re.search(r"```json\n(.*?)```", (ROOT / "README.md").read_text(), re.S)[1])
    folder = app / "brands" / "lumen"
    names = [brand[k] for k in ("logoLight", "logoDark", "appIcon", "webLoadingLogo")]
    names += [font["file"] for family in brand["fonts"].values() for font in family]
    for name in names:
        (folder / name).parent.mkdir(parents=True, exist_ok=True)
        (folder / name).touch()
    (app / "pubspec.yaml").write_text(
        "name: app\nenvironment:\n  sdk: ^3.8.0\n"
        f"dependencies:\n  brand_design_system:\n    path: {json.dumps(str(ROOT))}\n"
    )
    subprocess.run(["flutter", "pub", "get"], cwd=app, check=True, stdout=subprocess.DEVNULL)

    file = folder / "brand.json"
    file.write_text(json.dumps(brand | {"accent": "teal"}))
    run(GENERATE)  # The first run also prints that it builds the command.
    invalid = run(GENERATE)
    fix = run(f"sed -i 's/teal/{brand['accent']}/' brands/lumen/brand.json")
    runs = [invalid, fix, run(GENERATE), run("cat lib/app_brand.dart")]
    if [failed for *_, failed in runs] != [True, False, False, False]:
        raise SystemExit(f"Unexpected result: {runs}")
    return runs


def wrap(text: str, color: str) -> list[tuple[str, str]]:
    width = int((SIZE[0] - 2 * PAD) / FONT.getlength("m"))
    return [
        (part, color)
        for line in text.splitlines()
        for part in textwrap.wrap(line, width) or [""]
    ]


def draw(lines: list[tuple[str, str]]) -> Image.Image:
    image = Image.new("RGB", SIZE, BACKGROUND)
    pen = ImageDraw.Draw(image)
    for i, (line, color) in enumerate(lines[-((SIZE[1] - 2 * PAD) // LINE) :]):
        pen.text((PAD, PAD + i * LINE), line, font=FONT, fill=color)
    return image


def main() -> None:
    with tempfile.TemporaryDirectory() as app:
        runs = record(Path(app))
    frames, times, screen = [], [], []
    for command, output, failed in runs:
        for end in range(0, len(command) + 1, 3):
            frames.append(draw(screen + wrap(f"$ {command[:end]}\u2588", PROMPT)))
            times.append(60)
        screen += wrap(f"$ {command}", PROMPT) + wrap(output, ERROR if failed else TEXT)
        frames.append(draw(screen))
        times.append(2500 if output else 600)
    times[-1] = 6000  # rest on the result before looping

    # One palette, from the last two results, so colors do not shift.
    palette = Image.new("RGB", (SIZE[0], SIZE[1] * 2))
    for i, frame in enumerate((frames[-1], draw(wrap("error " * 40, ERROR) + screen[:9]))):
        palette.paste(frame, (0, i * SIZE[1]))
    palette = palette.quantize(colors=32)
    frames = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    frames[0].save(OUT, save_all=True, append_images=frames[1:], duration=times, loop=0)
    print(f"{OUT.name}: {len(frames)} frames, {OUT.stat().st_size / 1e3:.0f} kB")


if __name__ == "__main__":
    main()
