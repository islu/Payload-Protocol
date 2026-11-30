"""Make the cargo images in project/art/cargo from FreePixel images (SPEC Section 4.2).

It also makes the speaker portraits in project/art/speakers, and the cargo ship of the
title in project/art/ship.png (SHIP_SOURCE).

Run it from the repository root: task art.

tools/art/cargo_art.json has an entry for each cargo ID:
  {"source": "<path at the FreePixel CDN>", "crop": [x, y, w, h], "scale": 0.5 or "fit", "offset": [x, y]}
Only "source" is necessary. An isometric block can also have "longer" and "flatter"
(pixels to add on its long axis, and to remove from its height) and "tint" ("#rrggbb",
a new hue). tools/art/iso_block.py does these changes. "repeat" (a number) puts copies
of the image side by side: one image for a line of cells.

For each cargo, the tool:
1. Downloads the image to .local/art (not in git). The license does not let us
   redistribute the raw files (docs/assets.md).
2. Crops it to "crop", or to the pixels that are not transparent. Then it makes a
   block longer and flatter, and tints it.
3. Scales it to fit the cells of the shape at 100 pixels for each cell. The scale is
   1 or 0.5 when the image fits, so that the pixels stay clean.
4. Writes <id>.png (the image over the box of the shape), <id>_scrap.png (the same
   image in dark gray, for scrap), and <id>.json ({"shape": the cells of the shape}).

tools/art/speaker_art.json has an entry for each speaker ID (SPEC Section 20.8):
  {"source": "<path at the FreePixel CDN>", "head": <the height of the head in pixels>,
   "crop": [x, y, w, h]}
"source" and "head" are necessary. "head" is the height from the top of the figure to
the chin in the source image. The tool crops the image to the figure and scales it so
that each head is HEAD_SIZE pixels high: all speakers have the same proportions. It
writes <id>.png to project/art/speakers.
"""

import json
import sys
import urllib.request
from pathlib import Path

from PIL import Image, ImageOps

import iso_block

CDN = "https://pub-8b7609252a6742d7b029292aaede7f7f.r2.dev/"
CELL = 100
ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT / "tools/art/cargo_art.json"
CARGO = ROOT / "project/data/cargo"
RAW = ROOT / ".local/art"
OUT = ROOT / "project/art/cargo"
SPEAKER_TABLE = ROOT / "tools/art/speaker_art.json"
SPEAKERS = ROOT / "project/data/speakers"
SPEAKER_OUT = ROOT / "project/art/speakers"
# The cargo ship of the title and of the itch.io cover: its path at the FreePixel CDN.
SHIP_SOURCE = "sorted/space/spaceship-capital-cruiser-white-massive_20260217_043248.png"
SHIP_OUT = ROOT / "project/art/ship.png"
# The height of the head of each speaker portrait. The event screen uses the same value.
HEAD_SIZE = 120


def download(source: str) -> Path:
    path = RAW / Path(source).name
    if not path.exists():
        RAW.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(CDN + source, headers={"User-Agent": "payload-protocol-art"})
        with urllib.request.urlopen(req, timeout=60) as r:
            path.write_bytes(r.read())
    return path


def load(entry: dict) -> Image.Image:
    """Opens the image of an entry: its "crop" box, or else the box of its pixels."""
    img = Image.open(download(entry["source"])).convert("RGBA")
    if "crop" in entry:
        x, y, w, h = entry["crop"]
        img = img.crop((x, y, x + w, y + h))
    else:
        img = img.crop(img.getbbox())
    if entry.get("longer"):
        img = iso_block.longer(img, entry["longer"])
    if entry.get("flatter"):
        img = iso_block.flatter(img, entry["flatter"])
    if "tint" in entry:
        img = iso_block.tint(img, entry["tint"])
    return img.crop(img.getbbox())


def repeat(img: Image.Image, n: int) -> Image.Image:
    """Puts n copies of an image side by side."""
    if n <= 1:
        return img
    row = Image.new("RGBA", (img.width * n, img.height), (0, 0, 0, 0))
    for i in range(n):
        row.alpha_composite(img, (img.width * i, 0))
    return row


def prune(folder: Path, known: set, suffixes: tuple) -> None:
    """Removes the files of a folder that are not in known: their entry left the table."""
    for f in folder.iterdir():
        if f.suffix in suffixes and f.name not in known:
            f.unlink()


def report_missing(defs: Path, table: dict, what: str) -> None:
    """Prints each definition of the data that has no entry in the table."""
    missing = sorted(p.stem for p in defs.glob("*.json") if p.stem not in table)
    if missing:
        print(f"art: no {what} for " + ", ".join(missing))


def make(cargo_id: str, entry: dict) -> None:
    shape = json.loads((CARGO / f"{cargo_id}.json").read_text())["shape"]
    cols = max(c[0] for c in shape) + 1
    rows = max(c[1] for c in shape) + 1
    box_w, box_h = cols * CELL, rows * CELL
    img = repeat(load(entry), entry.get("repeat", 1))
    fit = min(box_w / img.width, box_h / img.height)
    scale = entry.get("scale", 1.0 if fit >= 1.0 else 0.5 if fit >= 0.5 else fit)
    if scale == "fit":
        # Fill the box: a scale that is not 1 or 0.5 makes the pixels a little soft.
        scale = fit
    size = (max(1, round(img.width * scale)), max(1, round(img.height * scale)))
    if scale >= 1.0:
        resample = Image.Resampling.NEAREST
    elif scale == 0.5:
        resample = Image.Resampling.BOX
    else:
        resample = Image.Resampling.LANCZOS
    img = img.resize(size, resample)
    ox, oy = entry.get("offset", [0, 0])
    canvas = Image.new("RGBA", (box_w, box_h), (0, 0, 0, 0))
    canvas.alpha_composite(img, ((box_w - img.width) // 2 + ox, (box_h - img.height) // 2 + oy))
    canvas.save(OUT / f"{cargo_id}.png")
    # Scrap: the same image, gray and dark (SPEC Section 4.2).
    gray = ImageOps.grayscale(canvas).point(lambda v: int(v * 0.6)).convert("RGBA")
    gray.putalpha(canvas.getchannel("A"))
    gray.save(OUT / f"{cargo_id}_scrap.png")
    (OUT / f"{cargo_id}.json").write_text(json.dumps({"shape": shape}) + "\n")
    print(f"art: {cargo_id} {size[0]}x{size[1]} in {box_w}x{box_h}, scale {scale:g}")


def make_portrait(speaker_id: str, entry: dict) -> None:
    """The portrait of a speaker: the figure, scaled to a head of HEAD_SIZE pixels."""
    img = load(entry)
    # A crop box can have empty margins: the figure starts at its first pixel.
    img = img.crop(img.getbbox())
    scale = HEAD_SIZE / entry["head"]
    size = (round(img.width * scale), round(img.height * scale))
    # Nearest keeps the pixels sharp. The scale is 2 or more, so the uneven pixels are small.
    img = img.resize(size, Image.Resampling.NEAREST)
    img.save(SPEAKER_OUT / f"{speaker_id}.png")
    print(f"art: speaker {speaker_id} {img.width}x{img.height}, scale {scale:.2f}")


def make_ship() -> None:
    """The cargo ship of the title (SPEC Section 20.1) and of the itch.io cover.

    It stays at the scale of the source. The title scales it up with nearest filtering.
    """
    img = Image.open(download(SHIP_SOURCE)).convert("RGBA")
    img = img.crop(img.getbbox())
    img.save(SHIP_OUT)
    print(f"art: ship {img.width}x{img.height}")


def make_portraits() -> None:
    table = json.loads(SPEAKER_TABLE.read_text())
    SPEAKER_OUT.mkdir(parents=True, exist_ok=True)
    for speaker_id, entry in table.items():
        make_portrait(speaker_id, entry)
    prune(SPEAKER_OUT, {f"{s}.png" for s in table}, (".png",))
    report_missing(SPEAKERS, table, "portrait")


def main() -> int:
    table = json.loads(TABLE.read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    known = set()
    for cargo_id, entry in table.items():
        make(cargo_id, entry)
        known.update({f"{cargo_id}.png", f"{cargo_id}_scrap.png", f"{cargo_id}.json"})
    prune(OUT, known, (".png", ".json"))
    report_missing(CARGO, table, "image")
    make_portraits()
    make_ship()
    return 0


if __name__ == "__main__":
    sys.exit(main())
