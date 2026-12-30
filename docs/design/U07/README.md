# U07 · Từ bản vẽ đến chuyển động

**Cập nhật 30/12/2026** — Đã chốt dùng A3 làm nguồn hình cho game. Các giới hạn về quyền sử dụng ghi bên dưới không còn áp dụng, xem [Hình và tiếng](../../GAME_DESIGN.md#hình-và-tiếng).

**Bản 01 · Đã duyệt, khung hình và nhịp chạy được [U09](../U09/README.md) thay** — [Quyết định](../../GAME_DESIGN.md#hình-và-tiếng). Đề xuất sáu dáng chạy ở 12 hình/giây, một dáng lên, một dáng rơi và 100 ms khuỵu khi đáp. Chớp nòng có đồng hồ riêng. Dáng đứng cuối chỉ để so chân sau khi đáp.

[Clip 3 giây, 60 fps](demo.mp4) · [Bản gốc, PNG rời, atlas và hai bảng CSV](source.zip) · [Bảng phóng to](quy-trinh.png)

![Chạy sang phải, trượt từ Bắn sang Nhảy và đáp trên bục](preview.gif)

GIF lấy mỗi ba khung nên bỏ qua một số tia lửa. Dùng MP4 và `timeline.csv` để so từng nhịp. Đây là cảnh dựng riêng, không phải bản ghi F08. Cảnh 416 × 192 px phóng 3× trong clip, giữ mũ ngà, kính xanh, ba lô hai vạch và gờ thép sáng của [A3 nhỏ](../U03/a3-nho.png). HUD giản lược theo [U04](../U04/README.md) và [U06](../U06/README.md) để xem khoảng trống. Chưa chốt kích thước hiển thị hay camera.

![Tách lớp, đóng atlas, nối chớp và đối chiếu bốn thời điểm](quy-trinh.png)

## Từ nguồn đến PNG

1. Mở `ArtSource/runner.ora` trong gói ZIP bằng trình hỗ trợ OpenRaster. Dải 320 × 32 px có ba lớp từ dưới lên gồm chân, giáp và mũ, súng và tay. Mỗi ô nhân vật 32 × 32 px tương ứng 2 × 2 ô thế giới. Vẽ hướng phải. Giữ tay súng riêng ở nguồn để có thể chỉnh giật sau này.
2. Bật ba lớp, xuất PNG RGBA nền trong ở 1×. Cắt đều từ trái sang phải mỗi 32 px, không cắt sát viền, xoay hoặc làm mượt. Đặt tên trong `runner.atlas/` theo bảng dưới. Xếp theo hàng từ trái qua phải, 5 cột × 2 hàng thành [runner.png](runner.png) 160 × 64 px. Tọa độ cắt nằm trong `sockets.csv`.
3. Xuất riêng `ArtSource/muzzle.ora` thành [muzzle.png](muzzle.png) 48 × 16 px. Tách ba ô 16 × 16 px vào `effects.atlas/muzzle_00.png` đến `muzzle_02.png`. Giữ trong suốt cả phần trống sau tia. Hai atlas là bảng đối chiếu, không có viền đệm. Khi xem phóng lớn dùng nearest-neighbor.
4. Ghép nền → nhân vật → chớp → cảnh báo → HUD. Lấy vị trí nòng theo **dáng hiện tại** mỗi nhịp, kể cả giữa một phát. Không ghép sẵn chớp vào mười PNG nhân vật. Chưa mô phỏng giật súng hay va chạm.

## Neo và nhịp hình

Gốc trên trái, x sang phải, y xuống dưới, đo theo mép ô ảnh. Chân **(16, 32)** là giữa cạnh đáy, kể cả khi chân co lên. Nòng **(32, y)** nằm sát cạnh phải. Với chân tại (X, Y), vẽ thân từ (X − 16, Y − 32). Đặt gốc chớp **(0, 7)** trùng (X + 16, Y − 32 + y). Khi quay trái, lật cả hai quanh trục qua chân, nòng ở X − 16 và tia hướng sang trái. Hộp va chạm 0,8 × 1,7 ô trong thiết kế độc lập với súng.

Mỗi nhịp N dài 1/60 giây, đánh số từ 0. Hai đầu khoảng dưới đây đều được tính. Tên tệp thêm tiền tố `runner_` và đuôi `.png`.

| N | Hình | y nòng (px) | Điều kiện và thời lượng mẫu |
|---|---|---|---|
| 0–59 | run_00…05 | 17, 18, 16, 17, 18, 16 | Chạy phải 7 ô/s. Mỗi hình 5 nhịp, lặp hai vòng |
| 60–84 | rise_00 | 16 | Trượt từ Bắn sang Nhảy, giữ dáng đến đỉnh |
| 85–109 | fall_00 | 17 | Từ đỉnh đến trước khi chạm sàn |
| 110–115 | land_00 | 19 | Nhả hướng khi đáp, khuỵu 6 nhịp. Chỉ là nhịp hình, không khóa điều khiển |
| 116–179 | ready_00 | 17 | Trở lại dáng đứng, nhả Bắn ở N120, kết thúc trước N180 |

Quỹ đạo minh họa dùng vận tốc lên 15 ô/s, trọng lực 36 ô/s², làm tròn vị trí tới pixel. Chân từ (152, 132) ở N60 qua (199, 82) ở N85 đến (245, 132) ở N110. Khi chơi, chuyển dáng theo vận tốc và tiếp đất thực tế.

- **Bắn.** Bắt đầu ở N0, lặp mỗi 12 nhịp đến N108. Từ mỗi lần khai hỏa, hiện 00 ở nhịp +0, 01 ở +1 và +2, 02 ở +3, tắt từ +4. Chớp cuối tắt ở N112. Không khởi động lại vòng chân.
- **Báo đòn.** Mẫu quái bò dài 0,45 giây. Tam giác có dấu ! hiện từ N84, tia mở ở N93, thu ở N102, tắt ở N111. Chỉ minh họa tín hiệu, chưa dựng địch lao. Trong `timeline.csv`, tọa độ là pixel cảnh trước khi phóng, flash và warning dùng 0–2 cho ba hình hoặc pha, −1 khi tắt.

## Đối chiếu trước khi duyệt

| Điểm xem | Kết quả trong mẫu |
|---|---|
| Chân | N0 và N5 cùng đặt chân trụ tại x = 45. Giữa hai dáng, thân tiến từng nhịp trong khi hình chân giữ nguyên nên có thể trượt khoảng 7 px. N110 và N116 giữ nguyên cả hai đế ở mặt sàn y = 132. |
| Nòng | N108 ở (258, 109), N110 ở (261, 119). Chớp đi theo nòng khi đổi từ rơi sang khuỵu. |
| Cảnh báo | N110, ô chớp kết thúc trước x = 277, tia báo gần nhất ở x = 280. Dấu ! còn rõ trên nền tối, không che kính, nòng hay gờ đáp trong cảnh này. Cần thử thêm khi địch áp sát ở T02. |

Mẫu pixel nguyên bản do Codex dựng bằng Canvas và đóng gói bằng JSZip, video qua FFmpeg. Không dùng tài nguyên game ngoài. Chưa có Aseprite trên máy nên dùng OpenRaster cho nguồn minh họa. Chưa kiểm tra nhập vào Aseprite, SpriteKit hoặc chạy trên thiết bị. Trước khi đưa vào game cần soát quyền sử dụng đầu ra AI theo [Hình và tiếng](../../GAME_DESIGN.md#hình-và-tiếng).
