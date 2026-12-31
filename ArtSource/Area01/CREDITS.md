# Nguồn hình mẫu khu 01

`run_cycle.py` dựng 16 hình chạy vào `source/`, `export.py` xuất hình 32 px/ô vào `Assets.xcassets`. Cần Python với Pillow và NumPy.

| Hình | Nguồn |
|---|---|
| 21 dáng `runner_*`, bóng trắng, `weapon_gun` | `source/` lấy từ [source.zip của U09](../../docs/design/U09/source.zip), dựng từ mảnh cắt của [A3](../../docs/design/U03/README.md) do OpenAI ImageGen tạo. 16 hình chạy nội suy từ 8 mốc của U09, bước ngắn còn 80% |
| Chớp nòng, mặt đáp, tấm thép | Vẽ bằng script, theo `scene.py` của U09 |

Quyền dùng A3 ghi ở [Hình và tiếng](../../docs/GAME_DESIGN.md#hình-và-tiếng). Không dùng tài nguyên game ngoài. `source/sockets.csv` giữ bảng neo 24 dáng. Bỏ `idle_01`, `idle_03` vì trùng hình và `hurt_00` vì chưa dùng.
