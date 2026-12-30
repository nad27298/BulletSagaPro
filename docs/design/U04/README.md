# U04 · Hai ngón cái và HUD

**Bản 01 · Đã duyệt** — [Quyết định](../../GAME_DESIGN.md#hai-ngón-cái). Đề xuất chia điều khiển thành hai cụm dưới, để hở giữa màn hình. Ngón phải giữ **Bắn**, trượt **sang trái vào Nhảy** để bật lên mà vẫn bắn. Đổi hướng trượt so với hai nút xếp dọc ở F08 giúp giữ tay thấp. Đổi lại cần chừa chỗ dưới chân và kiểm tra tầm với ngang.

## Ba khung duyệt

### iPhone 17 Pro · 874 × 402 pt

![iPhone, bốn trên năm HP, chạy phải và bắn](iphone.png)

Dấu cộng và năm đoạn biểu thị HP, ví dụ còn bốn. Pause ở trên phải. Biểu tượng súng cạnh cặp hướng cho phép đổi súng. Màu ngọc đánh dấu hướng và nhảy, hổ phách cho hành động. Hình, chữ và viền giúp phân biệt nút khi mất màu. Đây là mẫu bố trí, trạng thái nút minh họa độc lập với tư thế đứng của A3.

### iPad Pro 13″ · cửa sổ khoảng 580 × 486 pt

![Cửa sổ hẹp, mô phỏng nút hệ thống và trạng thái có thể tương tác](ipad-hep.png)

Mũi tên vào cửa bên trái Nhảy minh họa **Tương tác** khi đứng trong vùng cổng. Ảnh A3 chỉ làm nền, chưa có cổng ở vị trí này. Khi ra khỏi vùng, ẩn nút và thu phần nền tương ứng, giữ nguyên tâm Bắn và Nhảy. Phải chạm mới để tương tác. Trượt quá Nhảy trong lúc bắn không được vào cổng.

### iPad Pro 13″ · toàn màn hình 1376 × 1032 pt

![iPad rộng với hai cụm giữ gần cạnh](ipad.png)

Dùng [A3 nhỏ đã duyệt](../U03/a3-nho.png) làm lớp cảnh, cắt theo tỉ lệ khung. HUD neo vào cửa sổ, không đi theo tua-bin hoặc nhân vật. Khi đổi kích thước, tính lại vùng chạm và tránh điều khiển hệ thống. [F08 xóa input khi layout đổi](../../../BulletSagaPro/Game/Core/GameInput.swift#L35-L42). Nếu mất khung ngang hợp lệ hoặc mất active, giữ quy tắc [chờ Tiếp tục](../../ARCHITECTURE.md#vòng-đời-và-hiển-thị).

## Kiểm tra trên ảnh F08

Dùng các khung từ [clip iPhone](../U01/phone.mp4) và [clip iPad](../U01/pad.mp4). **Nút xám phía trên là dấu vết của F08**, giữ lại để thấy vùng từng bị che. Hai cụm đậm phía dưới là bản mới. Nét đứt trắng chỉ vùng chạm, cam trong là vùng ngón ước lượng rộng 68 pt theo U01. Mũi tên trắng chỉ hướng trượt. Đạn vàng, cảnh báo đỏ và nét đánh dấu mặt đáp xanh là minh họa.

![Chạy phải và trượt từ Bắn sang Nhảy](nhay.png)

1. Ngón trái giữ ▶, hoặc trượt từ ◀ qua giữa sang ▶. Nhả về trung tính.
2. Ngón phải giữ Bắn, kéo sang trái 76 pt giữa hai tâm. Khi vào vùng Nhảy, nhảy một lần và duy trì bắn đến khi nhả. Muốn trượt nhảy lần nữa phải quay về Bắn. Chạm riêng Nhảy không bắn. Giữ [vai trò của từng ngón](../../../BulletSagaPro/Game/Core/GameInput.swift#L48-L89).
3. Ở giây 7,35, đường đạn mẫu ở y ≈ 169, cảnh báo kết thúc ở y ≈ 142 và mặt đáp ở y ≈ 211. Dải ngón bắt đầu ở y = 308, cách mặt đáp khoảng 97 pt. Chưa có đạn thật.

| Tình huống | Kết quả trên ảnh | Điều còn phải thử |
|---|---|---|
| [iPhone 4,75 giây, biên trái](bien-trai.png) | Chân ở y ≈ 278, cách vùng tay mới 30 pt. Nút ▶ cũ đè chân. | Giữ hướng và nhấc hai ngón lệch nhau. |
| [iPad hẹp 1,75 giây, biên phải](bien-phai.png) | Mắt từng trùng Nhảy. Chân ở y ≈ 362, cách vùng tay mới 30 pt. Khoảng đạn ngắn dừng trước vách. | Thử tay phải nghiêng lên khi trượt. Cảnh báo vẽ thử chưa đại diện mọi vị trí địch. |
| [iPhone rơi từ bục, 8,45 giây](roi.png) · [ảnh gốc](roi-f08.png) | Sàn thấp ở y ≈ 321 lọt vào cao độ hai cụm. Khoảng hở x = 300…646 vẫn cho thấy điểm đáp dưới nhân vật ở x ≈ 370. Một thanh liền sẽ che điểm này. | Điểm đáp sát hai góc vẫn có thể bị khuất nếu camera chưa hạ kịp. |
| [Cửa sổ hẹp](ipad-hep.png) → [toàn màn hình](ipad.png) | Cụm cửa sổ giả lập kết thúc ở x = 58, HP bắt đầu ở x = 82. Vùng Bắn cách cạnh phải 38 pt và đáy 26 pt. | So với [cửa sổ U01](../U01/pad.png), cần xác nhận tay nắm, cụm hệ thống mở rộng và các cỡ trung gian trên iPad thật. |

![Khe giữa hai cụm giữ đường nhìn xuống sàn thấp](roi.png)

## Kích thước và đánh đổi

Tọa độ tính bằng pt từ góc trên trái. Trên ảnh xuất, 1 px ứng với 1 pt bố cục. Nút chính 60 × 60, vùng chạm 68 × 68, cặp hướng có vùng trượt liền 144 × 68. Đổi súng, Tương tác và Pause 48 × 48. Hai vùng phải cách nhau 8 pt. HUD chỉ đổi bố cục khi khung hoặc vùng an toàn đổi.

| Khung | Tâm ◀ / ▶ / đổi súng | Tâm tương tác / Nhảy / Bắn | Tâm hàng dưới y | Mép trên vùng tay | Nâng cảnh thử |
|---|---|---|---:|---:|---:|
| iPhone | 110 / 186 / 258 | 616 / 688 / 764 | 342 | 308 | 57 |
| iPad hẹp | 72 / 148 / 220 | 360 / 432 / 508 | 426 | 392 | 43 |
| iPad rộng | 72 / 148 / 220 | 1156 / 1228 / 1304 | 972 | 938 | 0 |

- **Vùng an toàn.** Phác theo khoảng chừa giả định trái/phải, trên, dưới lần lượt 64/0/21 pt trên iPhone và 24/24/20 pt trên iPad. Các nút trong ba mẫu nằm trọn trong giới hạn này. Khi đổi cỡ phải theo inset thực tế, giữ tối thiểu 44 × 44 pt. Không xem đây là số đo thiết bị. Khoảng hở giữa hai đế nút ở cửa sổ hẹp còn 56 pt khi hiện Tương tác. Chỉ hiện lúc đứng trong vùng cổng.
- **Khung nhìn.** Ở sàn thấp, F08 dành 2/12 chiều cao cho phần dưới chân. Để chừa 124 pt từ chân đến đáy, các ảnh thử dịch cảnh lên phần còn thiếu. Nếu chỉ thay nút, sàn iPhone ở y ≈ 335 vẫn nằm trong vùng tay. Cách dịch thử cắt bớt phía trên khoảng 1,7 ô trên iPhone và 1,1 ô trên iPad hẹp. Cần kiểm tra đỉnh nhảy ở bậc cao nhất trước khi chốt camera. Chưa đề xuất áp dụng độ dịch cố định cho mọi trạng thái.
- **Giới hạn.** Đây là kiểm tra hình học trên ảnh tĩnh, chưa đo tay thật, độ lệch khi trượt hoặc vật cản quanh mép máy. Ngón có thể chạm lệch tâm. Nếu tâm lệch lên 30 pt, phần dư ở hai biên gần như hết. Tại T02 kiểm tra lại đạn và cảnh báo khi chiến đấu. Không coi kết quả trên các ảnh này là bảo đảm cho mọi khung hình.

**Đã duyệt** vị trí các cụm, hướng trượt ngang và nguyên tắc giữ khoảng trống giữa hai tay. Phương án căn camera còn cần đối chiếu khi chuyển động. Chưa thay đổi game.
