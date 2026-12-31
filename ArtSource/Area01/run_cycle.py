"""Dựng vòng chạy 16 hình bằng script U09, ghi lại `source/runner-body.png` và `source/sockets.csv`.

Chạy: python3 ArtSource/Area01/run_cycle.py, sau đó chạy export.py. Cần Pillow và NumPy.
Bảng gốc luôn lấy từ source.zip của U09 nên chạy lại cho cùng kết quả.
"""
import csv
import os
import sys
import tempfile
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path(__file__).resolve().parent / "source"
DESIGN = ROOT / "docs" / "design"
FRAME = 64
KEYS = 8
COUNT = 16
# Bước ngắn còn 80% nên chân guồng nhanh hơn. Chân trụ lùi 4 px, tức 2 đơn vị, mỗi hình.
STRIDE = 0.8
BOB = (0, -1, 0, 1) * 2
OUTLINE = (7, 13, 20)


def foot(keys, time, channel):
    """Nội suy vòng kín qua 8 mốc. Hai đoạn chân trụ đi thẳng đều để bám sàn."""
    index = int(time) % KEYS
    part = time - int(time)
    before, start, end, after = (keys[(index + step) % KEYS][channel] for step in (-1, 0, 1, 2))
    if index in (0, 1):
        return start + (end - start) * part
    return 0.5 * (
        2 * start + (end - before) * part
        + (2 * before - 5 * start + 4 * end - after) * part ** 2
        + (3 * start - before - 3 * end + after) * part ** 3
    )


def main():
    with tempfile.TemporaryDirectory() as folder:
        with zipfile.ZipFile(DESIGN / "U09" / "source.zip") as archive:
            archive.extractall(folder)
        script = next(Path(folder).rglob("sprite.py"))
        os.environ["DOCS"] = str(DESIGN)
        sys.path.insert(0, str(script.parent))
        import sprite

        runner = script.parent.parent / "runner"
        sheet = Image.open(runner / "runner-body.png").convert("RGBA")
        with open(runner / "sockets.csv", newline="") as file:
            rows = list(csv.DictReader(file))

    # Dùng đúng bảng màu của hình gốc.
    pixels = np.array(sheet)
    colors = np.unique(pixels[pixels[..., 3] > 0][:, :3], axis=0)
    sprite.PAL = np.array([color for color in colors if tuple(color) != OUTLINE], dtype=float)

    def body(**pose):
        return sprite.shrink(sprite.frame(with_gun=False, **pose), FRAME, 32)

    # Script phải dựng lại đúng hình đã duyệt thì hình chen giữa mới cùng nét.
    for row in rows:
        x, y = int(row["x"]), int(row["y"])
        original = sheet.crop((x, y, x + FRAME, y + FRAME))
        assert np.array_equal(np.array(body(**sprite.P[row["pose"]])), np.array(original)), row["pose"]

    keys = [sprite.P[f"run_0{index}"]["A"] for index in range(KEYS)]

    def leg(time):
        return foot(keys, time, 0) * STRIDE, max(0, foot(keys, time, 1)), foot(keys, time, 2)

    result = Image.new("RGBA", (KEYS * FRAME, 3 * FRAME))
    result.paste(sheet.crop((0, FRAME, KEYS * FRAME, 2 * FRAME)), (0, 2 * FRAME))
    new_rows = []
    for index in range(COUNT):
        time = index * KEYS / COUNT
        x, y = index % KEYS * FRAME, index // KEYS * FRAME
        image = body(A=leg(time), B=leg((time + KEYS / 2) % KEYS), bob=BOB[int(time)], tilt=-5, lean=0.6)
        result.paste(image, (x, y))
        new_rows.append({**rows[int(time)], "pose": f"run_{index:02d}", "x": x, "y": y})
    for row in rows[KEYS:]:
        new_rows.append({**row, "y": int(row["y"]) + FRAME})

    result.save(SOURCE / "runner-body.png")
    with open(SOURCE / "sockets.csv", "w", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=rows[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(new_rows)


if __name__ == "__main__":
    main()
