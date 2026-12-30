# U08 · Duyệt bộ mockup

**Bản 01 · Đã duyệt, phần nhìn được [U09](../U09/README.md) thay** — [Quyết định](../../GAME_DESIGN.md#bộ-mockup-u08--bản-01-đã-duyệt). [Tổng quan 12 màn](tong-quan.png) · [So sánh che khuất](che-khuat.png) · [Tọa độ vùng chạm theo pt](vung-cham.csv)

## Xem ở kích thước gốc

Đã thêm video duyệt vào Ảnh của từng Simulator iOS 26.4 đang mở. Xem ngang toàn màn hình, ẩn thanh phát, giữ vừa khung. Mỗi màn tĩnh giữ khoảng 2 giây. Đoạn 0:08–0:11 là chuyển động U07. Video kết thúc với lớp đo. Muốn xem lâu hơn, mở PDF đúng khung, đặt vừa một trang, ẩn thanh công cụ và lề. Ảnh tổng quan đã thu nhỏ.

| Khung | Bản duyệt | PDF 18 trang | HUD gốc | Vùng chạm | Chạy → nhảy → đáp |
|---|---|---|---|---|---|
| iPhone 17 Pro · 874 × 402 pt @3× | [2622 × 1206](iphone-duyet.mp4) | [iPhone](iphone.pdf) | [PNG](iphone-hud.png) | [Đo](iphone-vung.png) | [60 fps](iphone.mp4) |
| iPad Pro 13″ M5 · 1376 × 1032 pt @2× | [2752 × 2064](ipad-duyet.mp4) | [iPad](ipad.pdf) | [PNG](ipad-hud.png) | [Đo](ipad-vung.png) | [60 fps](ipad.mp4) |
| iPad hẹp · 580 × 486 pt @2× | 1160 × 972 mô phỏng | [Cửa sổ](hep.pdf) | [PNG](hep-hud.png) | [Đo](hep-vung.png) | [60 fps](hep.mp4) |

Hai độ phân giải toàn màn hình được đối chiếu từ ảnh chụp Simulator. Cửa sổ hẹp theo U04. Trang PDF tính bằng pt, ảnh bên trong xuất theo hệ số tương ứng. Ảnh tĩnh dùng [A3 nhỏ](../U03/a3-nho.png), bố trí [U04](../U04/README.md) và thành phần [U06](../U06/README.md). Chữ Arial minh họa thay cho chữ hệ thống. Clip dùng sprite và cảnh pixel riêng của [U07](../U07/README.md), với camera cuộn để so độ ổn định HUD. Mức chi tiết nhân vật trong hai mẫu còn khác nhau.

## Đối chiếu [luồng U05](../U05/README.md)

| Trang PDF | Tình huống cần xem |
|---|---|
| 01–03 | Lần đầu mở, chọn 1-3, xem điều kiện mở 1-4. Ải khóa vẫn chọn xem được, Vào ải bị khóa. |
| 04–06 | Trong ải, tạm dừng, chỉnh âm. Xong trở về nơi mở, không tự chạy lại. Mức âm minh họa khi có âm nền. |
| 07–08 | Hết HP khi có mốc, xác nhận mất mốc. Ở lại quay về đúng màn đã mở xác nhận. |
| 09–10 | Nhận xung trong trận, hiện Tương tác khi đến cổng. Nhảy và Bắn giữ nguyên tâm. |
| 11–12 | Nhận lõi tăng HP tối đa từ 5 lên 6, về bản đồ rồi chọn chơi lại 1-2. |
| 13–15 | Hết HP trước mốc, thắng lại không cộng lõi, tắt tất cả giữ giá trị cũ. |
| 16–18 | Lớp đo khi có cổng, trang chính có lượt dở và khi hết nội dung. Video để lớp đo cuối cùng. |

Đây là các tình huống riêng. Video không mô phỏng thao tác chuyển màn hoặc lưu tiến trình.

## Kết quả kiểm tra hình học

Gốc trên trái. Khung trắng là safe area giả định theo U04, vùng đỏ là phần nhận chạm. Đường ngọc là mặt sàn, đường vàng trên trang 16 là mép trên vùng chạm hàng dưới. Tọa độ CSV loại trừ nút bị khóa, bảng thông báo và HP.

| Khung | Inset trái/phải · trên · dưới | Sàn y | Mép vùng chạm y | Hở đến vùng chạm | Hở đến ngón giả định |
|---|---|---:|---:|---:|---:|
| iPhone | 64 · 0 · 21 | 278 | 308 | 30 pt | 26 pt |
| iPad rộng | 24 · 24 · 20 | 848 | 938 | 90 pt | 86 pt |
| iPad hẹp | 24 · 24 · 20 | 362 | 392 | 30 pt | 26 pt |

- **216 vùng trên 54 trang**, tính cả các mẫu lặp. Kiểm tra từng hình chữ nhật trong inset, hai chiều ít nhất 44 pt và giao nhau giữa các vùng cùng trang. Không phát hiện vi phạm. Thanh âm cao 44 pt, nút phụ 48 × 48, ô ải 66 × 60, nút menu cao 48. Cặp hướng chia liền 72 + 72 pt, cao 68 pt. Nhảy và Bắn 68 × 68 pt, cách mép 8 pt. Khi có cổng, hai cụm trên iPad hẹp cách nhau 92 pt tính theo vùng chạm.
- **Che khuất.** [Chín khung đối chiếu](che-khuat.png) dùng ngón giả định bán kính 38 pt ở hướng phải và dọc đường trượt 76 pt từ Bắn sang Nhảy. Đường vàng ở đây là mép ngón. Mắt, nòng, dấu ! và mặt đáp nằm ngoài vệt tay ở các khung minh họa. N110 còn thấy chớp và cảnh báo cùng lúc. Tọa độ các vùng HUD không đổi trong 180 khung của từng clip.
- **Điểm đã sửa trong bản 01.** Ở iPad hẹp, thử ghép thông báo nhận xung khi bật cao cho thấy mép bảng y = 168 có thể chạm mũ. Nâng bảng 12 pt đến y = 112–156, dưới HP 8 pt và cách mũ khoảng 9 pt tại [N084](hep-dinh.png). Cần kiểm tra lại nếu điểm bật cao hơn hoặc camera thay đổi.
- **Đổi cỡ iPad.** So bố cục hai đầu rộng và hẹp. [Khung vuông](vuong.png) minh họa bước chặn chơi và yêu cầu xoay hoặc mở rộng. Khi trở về khung ngang hợp lệ, hiển thị trang 05 chờ Tiếp tục. Chưa kiểm chứng chuyển kích thước liên tục, hủy chạm, điều khiển hệ thống hoặc inset thực trong ứng dụng.

## Nhật ký duyệt

| Bản | Phản hồi chủ dự án | Điều chỉnh | Quyết định |
|---|---|---|---|
| 01 | Không yêu cầu sửa thêm | Ghép U03–U07, chỉnh thông báo ở khung hẹp sau khi đo | Đã duyệt |

Khả năng với tay, độ trượt chân và cảnh báo khi địch áp sát cần kiểm tra khi chơi. Chưa thử máy thật.
