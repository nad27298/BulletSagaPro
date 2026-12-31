# U10 · Vật phẩm và màn Nâng cấp

**Bản 02 · Đã duyệt, 31/12/2026** — [iPhone 874 × 402](iphone.pdf) · [iPad 1376 × 1032](ipad.pdf) · [Cửa sổ 580 × 486](hep.pdf) · [13 hình gốc SVG](icons/) · [Nguồn dựng](source.zip)

Mỗi PDF có 30 trang cùng thứ tự, là các tình huống độc lập theo [D04](../../GAME_DESIGN.md#d04--linh-kiện-và-nâng-cấp). Bản này áp dụng [11 mục đã duyệt sau review](../../ROADMAP.md#thay-đổi-sau-review-d04-và-u10), thay bản 01.

![Mua súng hoặc giáp trên iPhone](nang-cap.png)

## Đối chiếu ba khung

| Nhóm | Trang | Nội dung | Đổi so với bản 01 |
|---|---:|---|---|
| U10-01 | 1–2 | Gói thường và gói của mini boss, nằm trên mặt đứng | Không đổi |
| U10-02 | 3–4 | Nguồn chưa nhặt +5. Nguồn đã nhặt +1, HUD 8 HP | Mức thưởng theo từng nguồn |
| U10-03 | 5–6 | Cầu chì trên bục cao, trước khi có giày và khi nhảy lần hai | Không đổi |
| U10-04 | 7–10 | Giày, xung, cầu chì, tụ điện. Trang 9–10 thử với 8 HP, trang 10 có số hai chữ số | Thông báo neo cạnh nút Tạm dừng, hết chồng bộ đếm |
| U10-05 | 11–13 | Chạm cổng, gói sót tự bay về. Đã cộng kho. Nhặt sau cổng cộng kho ngay | Trang 11 và 13 mới, trang 12 chỉ rõ chỗ nâng cấp |
| U10-06 | 14–15 | Bản đồ khi 1-1 còn cầu chì và 1-2 đã có giày | Thêm chấm báo |
| U10-07 | 16–18 | Tạm dừng giữa ải, Tạm dừng sau cổng, Hết HP | Trang 16 và 18 mới, đều có Nâng cấp và chấm báo |
| U10-08 | 19–21 | Đủ linh kiện, thiếu 15, tối đa cả hai nhánh | Giá 5 và 25, thẻ Súng có thêm hồi xung |
| U10-09 | 22–24 | Vừa mua và đang khóa nút, thành công, ghi lỗi. Kho 30 → 25 | Khóa cả hai nút ít nhất 0,3 giây |
| U10-10 | 25–27 | Nhận lõi, HP lên 6, 7 hoặc 8, +20 vào kho | Dựng lại theo U09, thêm thời gian, Nâng cấp, Thử lại |
| U10-11 | 28 | Thắng lại, +4 vào kho, HP giữ nguyên | Dựng lại theo U09 |
| U10-12 | 29–30 | Cùng một cảnh, súng cấp 1 và cấp 3 | Mới |

![Bộ 13 hình và kích thước thu nhỏ](vat-pham.png)

## Quy ước đã duyệt

- **Hình** — I01–I07 là hai gói và năm món riêng theo thứ tự ải. I08–I10 là súng, I11–I13 là giáp. Lưới thiết kế 32 × 32. Đây là biểu tượng menu và vật phẩm, không đổi thân hay súng trên sprite nhân vật. Bản 02 giữ nguyên 13 hình, chỉ sửa chữ trong bảng tổng hợp.
- **Trong trận** — Bánh răng cạnh pin HP đếm phần tạm. Trên iPhone và iPad, mép phải thông báo cách nút Tạm dừng 12 pt. Cửa sổ hẹp đặt thông báo ở hàng dưới HP. Nếu số cộng trùng đòn báo trước, ưu tiên dấu ! và chỉ đổi bộ đếm. Với Giảm chuyển động, thay số tại chỗ và gói sót biến mất thay vì bay.
- **Chấm báo** — Chấm hổ phách viền mực ở góc trên phải nút Nâng cấp, hiện khi kho đủ mua ít nhất một cấp. VoiceOver đọc thêm “mua được”.
- **Bản đồ** — Hình món cạnh nút ải kèm + nếu còn lấy được, ✓ nếu đã nhận. Dòng mô tả dưới cùng xác nhận bằng chữ. Tên ải và vị trí bục minh họa chờ A01.
- **Nâng cấp** — Hai cột cùng hàng để so sánh giá. Chỉ số trên thẻ là hiện tại → cấp kế. Dòng hồi xung chỉ hiện khi đã có xung. Dòng trạng thái ghi giao dịch vừa thực hiện. Quay lại đúng nơi mở.
- **Súng cấp 3** — Vệt đạn lõi trắng viền hổ phách, chớp nòng to hơn khoảng 1,6 lần. Không đổi đường đạn hay tầm bắn. Cấp 2 dùng hiệu ứng cấp 1.
- **Màu** — Men ngà cho nút chính, hổ phách cho điện và linh kiện, ngọc cho năng lực người chơi, san hô dành cho đòn địch.

## Nguồn và giới hạn

Cảnh lấy từ bản 01. HUD, menu, bản đồ và màn nhận lõi dựng lại bằng thành phần của [nguồn U09](../U09/source.zip). Để dựng lại, giải nén [source.zip](source.zip), chép 13 SVG vào `out/`, chạy `art/u10.py` rồi in các file HTML trong `out/` ra PDF bằng Chrome.

Đã đo bằng script trên ba khung: thông báo không chồng bộ đếm hoặc nút nào, chữ không tràn nút, vùng chạm từ 44 × 44 pt. Trên iPhone với 8 HP và số hai chữ số, khoảng hở giữa bộ đếm và thông báo là 123 pt. Đã xem bảng thu nhỏ đủ 30 trang mỗi khung và phóng to các trang thay đổi.

Đây là mockup tĩnh. Chưa thử thao tác, thời gian thông báo, đổi cỡ liên tục, VoiceOver hay hiệu năng trên máy. Các điểm P2 và P3 của phiên review chưa áp dụng. Hình dùng trong game hoàn thiện ở ART04.
