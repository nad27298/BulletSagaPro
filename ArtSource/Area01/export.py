"""Xuất hình mẫu khu 01 vào Assets.xcassets. Cần Pillow và NumPy.

Chạy: python3 ArtSource/Area01/export.py
Lưới 32 px/ô. Thân và súng cắt từ bộ mẫu U09, chớp và tile vẽ bằng script theo `scene.py` của U09.
"""
import csv
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path(__file__).resolve().parent / "source"
ASSETS = ROOT / "BulletSagaPro" / "Assets.xcassets"
INFO = {"author": "xcode", "version": 1}
TILE = 32
FRAME = 64
# idle_01 và idle_03 trùng hình idle_00 và idle_02, hurt_00 chưa dùng.
SKIPPED_POSES = {"idle_01", "idle_03", "hurt_00"}


def rgb(value):
    return tuple(int(value[i:i + 2], 16) for i in (1, 3, 5))


def write_json(path, content):
    path.write_text(json.dumps(content, indent=2) + "\n")


def save_atlas(name, images):
    folder = ASSETS / f"{name}.spriteatlas"
    folder.mkdir(exist_ok=True)
    write_json(folder / "Contents.json", {"info": INFO, "properties": {"compression-type": "lossless"}})
    for image_name, image in images.items():
        image_folder = folder / f"{image_name}.imageset"
        image_folder.mkdir(exist_ok=True)
        image.save(image_folder / f"{image_name}.png")
        write_json(image_folder / "Contents.json", {
            "images": [{"filename": f"{image_name}.png", "idiom": "universal"}],
            "info": INFO,
        })


def white_silhouette(image):
    pixels = np.array(image)
    pixels[pixels[..., 3] > 0] = 255
    return Image.fromarray(pixels)


def runner_images(gun):
    """Thân và bóng trắng của từng dáng. Bóng gồm cả súng đã dịch theo bảng neo."""
    sheet = Image.open(SOURCE / "runner-body.png").convert("RGBA")
    images = {}
    with open(SOURCE / "sockets.csv", newline="") as file:
        for row in csv.DictReader(file):
            if row["pose"] in SKIPPED_POSES:
                continue
            x, y = int(row["x"]), int(row["y"])
            body = sheet.crop((x, y, x + FRAME, y + FRAME))
            moved_gun = Image.new("RGBA", (FRAME, FRAME))
            moved_gun.paste(gun, (int(row["weaponDX"]), int(row["weaponDY"])))
            name = f"runner_{row['pose']}"
            images[name] = body
            images[f"{name}_flash"] = white_silhouette(Image.alpha_composite(body, moved_gun))
    return images


def muzzle(index):
    """Khung 40 × 24, nòng ở (0, 11)."""
    image = Image.new("RGBA", (40, 24))
    draw = ImageDraw.Draw(image)
    rust, amber, pale = (196, 100, 24, 255), (255, 182, 66, 255), (255, 243, 207, 255)
    if index == 0:
        draw.polygon([(0, 11), (7, 3), (12, 8), (24, 5), (20, 10), (38, 12), (20, 14), (25, 19), (12, 16), (7, 21)], fill=rust)
        draw.polygon([(0, 11), (8, 6), (13, 9), (20, 8), (17, 11), (30, 12), (17, 13), (20, 16), (8, 17)], fill=amber)
        draw.polygon([(0, 11), (9, 9), (20, 12), (9, 14)], fill=pale)
    elif index == 1:
        draw.polygon([(0, 11), (6, 6), (18, 11), (6, 17)], fill=amber)
        draw.polygon([(0, 11), (6, 9), (11, 12), (6, 14)], fill=pale)
        for x, y in ((21, 6), (24, 17), (29, 11)):
            draw.rectangle((x, y, x + 1, y + 1), fill=amber)
    else:
        for x, y in ((12, 5), (20, 18), (27, 8), (33, 14)):
            draw.rectangle((x, y, x + 1, y + 1), fill=rust)
    return image


def panel(kind, columns, seed):
    """Tấm thân cao 2 ô. Không có sọc hổ phách vì màu đó dành cho mạch điện."""
    width, height = columns * TILE, 2 * TILE
    noise = (np.random.default_rng(seed).random((height, width)) - 0.5) * 3.2
    pixels = np.zeros((height, width, 3)) + rgb("#15242E") + noise[..., None]
    pixels[1:3, 2:-2] = rgb("#2A3F4B")
    pixels[2:-3, 2] = rgb("#22343F")
    pixels[-3:] = rgb("#0A141B")
    pixels[:, -2:] = rgb("#0A141B")
    pixels[:, 0] = rgb("#0A141B")
    image = Image.fromarray(np.clip(pixels, 0, 255).astype("uint8"))
    draw = ImageDraw.Draw(image)
    for x in (6, width - 9):
        # Đinh trên nằm dưới mặt đáp 9 px.
        for y in (14, height - 11):
            draw.rectangle((x - 1, y - 1, x + 3, y + 3), fill=rgb("#0A141B"))
            draw.rectangle((x, y, x + 2, y + 2), fill=rgb("#6F828B"))
            draw.point((x, y), fill=rgb("#C9D2CF"))
    middle_x, middle_y = width // 2, height // 2
    if kind == "vent":
        for y in range(middle_y - 9, middle_y + 10, 6):
            draw.rectangle((middle_x - 14, y, middle_x + 14, y + 2), fill=rgb("#050B10"))
            draw.line((middle_x - 14, y + 3, middle_x + 14, y + 3), fill=rgb("#2C424E"))
    elif kind == "seam":
        draw.line([(12, height - 14), (middle_x - 6, height - 14), (middle_x + 8, middle_y), (width - 4, middle_y)],
                  fill=rgb("#0A141B"), width=2)
        draw.line([(12, height - 12), (middle_x - 5, height - 12), (middle_x + 9, middle_y + 2), (width - 4, middle_y + 2)],
                  fill=rgb("#2A3F4B"))
    return image.convert("RGBA")


def floor_cap(seed):
    """Mặt đáp 64 × 9, thép trung tính, hàng đầu là mép va chạm."""
    random = np.random.default_rng(seed)
    pixels = np.zeros((9, 2 * TILE, 3))
    pixels[0] = rgb("#EEF1E8")
    pixels[1] = rgb("#C3CFCE")
    pixels[2:5] = rgb("#71858C")
    pixels[2:5] += (random.random((3, 2 * TILE)) > 0.86)[..., None] * 28.0
    pixels[2:5] -= (random.random((3, 2 * TILE)) > 0.88)[..., None] * 30.0
    pixels[5] = rgb("#34474F")
    pixels[6:9] = rgb("#070E14")
    return Image.fromarray(np.clip(pixels, 0, 255).astype("uint8")).convert("RGBA")


def main():
    gun = Image.open(SOURCE / "weapon-gun.png").convert("RGBA")
    save_atlas("Runner", runner_images(gun))
    save_atlas("Weapons", {"weapon_gun": gun})
    save_atlas("Effects", {f"muzzle_0{index}": muzzle(index) for index in range(3)})
    save_atlas("Area01", {
        "floor_cap": floor_cap(1),
        "panel_plain": panel("plain", 2, 2),
        "panel_seam": panel("seam", 2, 3),
        "panel_vent": panel("vent", 2, 4),
        "panel_narrow": panel("plain", 1, 5),
    })


if __name__ == "__main__":
    main()
