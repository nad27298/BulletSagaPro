"""Phối tiếng thao tác của game từ bản thu trong `source/`. Chạy: python3 ArtSource/Audio/make_sfx.py

Chỉ dùng thư viện chuẩn. Nguồn và giấy phép ghi trong `CREDITS.md`.
Độ to giữa các tiếng chỉnh bằng `peak` ở cuối file, game chỉ nhân thêm mức âm chung.
"""

import array
import math
import wave
from pathlib import Path

RATE = 44_100
SOURCE = Path(__file__).resolve().parent / "source"
OUTPUT = Path(__file__).resolve().parents[2] / "BulletSagaPro" / "Resources" / "Audio"


def load(name):
    """Đọc bản thu mono 16-bit, bỏ khoảng lặng đầu và đưa đỉnh về 1."""
    with wave.open(str(SOURCE / f"{name}.wav")) as file:
        assert (file.getnchannels(), file.getsampwidth(), file.getframerate()) == (1, 2, RATE)
        data = array.array("h", file.readframes(file.getnframes()))
    peak = max(abs(value) for value in data)
    start = next(i for i, value in enumerate(data) if abs(value) > 0.25 * peak)
    return [value / peak for value in data[max(0, start - 40):]]


def low_pass(samples, cutoff):
    blend = 1 - math.exp(-2 * math.pi * cutoff / RATE)
    state = 0.0
    result = []
    for value in samples:
        state += blend * (value - state)
        result.append(state)
    return result


def high_pass(samples, cutoff):
    return [value - low for value, low in zip(samples, low_pass(samples, cutoff))]


def pitched(samples, speed):
    """Đổi cao độ cùng tốc độ, nhỏ hơn 1 thì trầm và nặng hơn."""
    count = int((len(samples) - 1) / speed)
    result = []
    for i in range(count):
        position = i * speed
        index = int(position)
        fraction = position - index
        result.append(samples[index] * (1 - fraction) + samples[index + 1] * fraction)
    return result


def mix(duration, layers, drive=1.6):
    """Mỗi lớp gồm mẫu, độ to, tốc độ tắt mỗi giây, thời điểm vào và thời gian vào êm.
    `drive` ép nhẹ để tiếng dày và rõ trên loa nhỏ."""
    total = [0.0] * int(duration * RATE)
    for samples, gain, decay, start, attack in layers:
        offset = int(start * RATE)
        for i in range(min(len(samples), len(total) - offset)):
            t = i / RATE
            rise = min(1, t / attack) if attack else 1
            total[offset + i] += samples[i] * gain * rise * math.exp(-t * decay)
    # Loa điện thoại không phát được phần rất trầm, bỏ đi để chừa chỗ cho phần nghe được.
    return [math.tanh(drive * value) for value in high_pass(total, 80)]


def shoot():
    return mix(0.18, [
        (load("sevedge_cz52"), 1.0, 24, 0, 0),
        (low_pass(load("kenney_explosionCrunch_000"), 1400), 1.0, 20, 0, 0),
        # Lớp điện tử nhỏ và trầm, chỉ thêm màu chứ không thành tiếng bíp.
        (low_pass(pitched(load("kenney_laserLarge_002"), 0.7), 2500), 0.35, 18, 0.004, 0.002),
    ], drive=2.2)


def enemy_hit():
    return mix(0.17, [
        (load("qubodup_DoorOpen08"), 1.0, 22, 0, 0),
        (load("kenney_impactMetal_004"), 0.7, 18, 0, 0),
        (load("kenney_explosionCrunch_003"), 0.35, 45, 0, 0),
    ])


def player_hit():
    return mix(0.30, [
        (low_pass(pitched(load("kenney_explosionCrunch_003"), 0.6), 1500), 1.4, 15, 0, 0),
        (pitched(load("qubodup_DoorClose08"), 0.7), 0.9, 14, 0, 0),
        (load("kenney_impactMetal_000"), 0.6, 9, 0, 0),
    ], drive=2.0)


def switch_on():
    return mix(0.45, [
        (load("qubodup_DoorOpen07"), 1.0, 22, 0, 0),
        (load("qubodup_DoorClose06"), 0.8, 26, 0.05, 0),
        # Tiếng ù trầm có lẫn tia lửa, để không thành một nốt đều.
        (pitched(load("kenney_forceField_000"), 0.6), 0.38, 5, 0.07, 0.08),
        (high_pass(load("kenney_explosionCrunch_003"), 1200), 0.8, 11, 0.09, 0.02),
    ])


def door_open():
    return mix(0.60, [
        (load("qubodup_DoorClose06"), 0.8, 16, 0, 0),
        (load("kenney_thrusterFire_002"), 0.45, 1.5, 0.04, 0.05),
        (pitched(load("qubodup_DoorClose08"), 0.65), 1.2, 9, 0.33, 0),
        (load("kenney_impactMetal_000"), 0.6, 8, 0.33, 0),
    ], drive=1.8)


def write(name, samples, peak):
    # Vào và ra êm để không lách tách ở hai đầu.
    fade_in = int(0.0005 * RATE)
    fade_out = int(0.03 * RATE)
    count = len(samples)
    shaped = [
        value * min(1, i / fade_in, (count - 1 - i) / fade_out)
        for i, value in enumerate(samples)
    ]
    scale = peak / max(abs(value) for value in shaped)
    frames = array.array("h", (round(value * scale * 32_767) for value in shaped))

    OUTPUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUTPUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(frames.tobytes())
    loudness = math.sqrt(sum(value * value for value in frames) / count) / 32_768
    print(f"{name}: {count / RATE:.2f} giây, đỉnh {peak:.2f}, trung bình {loudness:.3f}")


if __name__ == "__main__":
    write("sfx_shoot", shoot(), peak=0.40)
    write("sfx_enemy_hit", enemy_hit(), peak=0.80)
    write("sfx_player_hit", player_hit(), peak=0.80)
    write("sfx_switch_on", switch_on(), peak=0.55)
    write("sfx_door_open", door_open(), peak=0.70)
