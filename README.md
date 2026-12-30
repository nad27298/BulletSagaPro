# BulletSagaPro

Dự án cá nhân mã nguồn mở để học phát triển game iOS cùng Codex và Claude Code. Mục tiêu là một game nhập vai hành động 2D màn hình ngang, chơi đơn hoàn toàn offline. Người chơi dùng súng để chiến đấu và vượt ải, mở khóa khu vực và quay lại các ải đã mở từ bản đồ.

**Hiện trạng** — Đang làm prototype. Mở app là vào ngay một phòng thử dựng bằng hình khối, chơi được từ đầu tới đích.

- **Đã có** — Chạy, nhảy, bắn bằng hai ngón cái, camera bám. Quái bò, máu người chơi, công tắc mở cửa. Tạm dừng, màn kết quả có thời gian và nút Thử lại. Chạy trên iPhone màn hình ngang và iPad, kể cả cửa sổ thu nhỏ.
- **Chưa có** — Hình nhân vật và bối cảnh chính thức, âm thanh, menu, bản đồ, nhiều ải và bản lưu game.
- **Kế tiếp** — Dữ liệu ải, tiến trình, menu và lưu game (từ mã D03 trong [lộ trình](docs/ROADMAP.md)), rồi thử trên máy thật trước khi dựng 5 ải.

## Mở dự án

1. Clone [nad27298/BulletSagaPro](https://github.com/nad27298/BulletSagaPro) trên macOS. Mở `BulletSagaPro.xcodeproj` bằng Xcode tương thích (project ghi nhận được tạo bằng 27.1).
2. Chọn scheme `BulletSagaPro` và iPhone hoặc iPad Simulator chạy iOS 18.0 trở lên. Không cần backend, khóa API hay package ngoài.
3. Chọn Product → Run. Khi chạy trên máy thật, chọn nhóm ký của bạn trong Signing & Capabilities và dùng bundle ID riêng nếu cần. Giữ cấu hình cá nhân ngoài commit.

## Đọc theo mục đích

- [Thiết kế game](docs/GAME_DESIGN.md) mô tả một lượt chơi, điều khiển, cân bằng và quy trình làm hình, tiếng.
- [Kiến trúc](docs/ARCHITECTURE.md) giải thích lựa chọn engine, vòng lặp, map và lưu tiến trình.
- [Lộ trình](docs/ROADMAP.md) phân biệt việc đã làm, đề xuất cần duyệt và tiêu chí qua từng mốc.
- [Quy tắc làm việc](AGENTS.md) dành cho người đóng góp và AI. Bàn giao mỗi máy nằm trong `HANDOFF.md` cục bộ.

## Giấy phép

[MIT](LICENSE). Khi đóng góp tài nguyên ngoài, ghi rõ tác giả, nguồn và điều kiện phân phối trong thư mục tài nguyên tương ứng. Xem [văn bản MIT tại OSI](https://opensource.org/license/mit).
