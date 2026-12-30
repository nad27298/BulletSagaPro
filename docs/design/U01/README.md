# U01 · Đọc tình huống trong phòng F08

**Ưu tiên giữ rõ mặt và chân khi camera dừng ở tường.** Ở hai đầu phòng, nhân vật đi vào vùng nút cố định. Ngay cả khi chưa có ngón tay trên màn hình, nút đã phủ một phần nhân vật.

Bản đã cài trên iPhone 17 Pro và iPad Pro 13″ M5 Simulator 26.4, khung ngang. [Ảnh gốc iPhone](phone.png) · [Ảnh gốc iPad](pad.png). Ba clip giữ tốc độ thực, cắt thời gian chờ, xuất 30 hình/s. Bật phụ đề tiếng Việt nếu trình phát chưa hiện.

| Clip | Mốc theo giây | Điều cần nhìn |
|---|---|---|
| [iPhone · giữa phòng → biên trái](phone.mp4) | 0–2,9 · 3–4,3 · 4,75 · 5,6–8,5 · 8,7 | Chạy trái, nhảy đáp lên bậc rồi xuống sàn. Khi tường đứng yên, chân đi sau nút ▶. Đảo phải, nhảy lên lại, tạm dừng. |
| [iPad · biên phải, cắt sát cửa sổ](pad.mp4) | 1,75 · 2,75 · 3–4,5 · 5,25 | Đổi hướng trong khe giữa bậc cao và tường. Mặt trùng nút Nhảy, bật lên rồi đáp lại sàn. Nút Tiếp tục hiện giữa khung. |
| [iPad · đầu phòng và mở rộng cửa sổ](wide.mp4) | 0–2 · 2,35 · 3–5 · 6–8,8 | Chạy phải, đáp trên bục đầu. Camera nâng sau khi đáp. Quay trái về biên, chạy phải rồi dừng. Mở rộng cửa sổ vẫn chờ Tiếp tục. |

## Cách đọc ảnh

Cam là vùng ngón cái **ước lượng** theo đường nối tâm hai nút mỗi bên, rộng 68 pt theo vùng chạm trong [GameScene](../../../BulletSagaPro/Game/Core/GameScene.swift#L215). Hai nút hiện rộng 60 pt, lớn hơn mức tối thiểu 44 pt. Dải cam gồm cả khoảng trượt, không mô tả chính xác vùng nhận chạm. Vàng đánh dấu mặt bục, xanh là khoảng ngang từ tâm nhân vật theo hướng nhìn. Đo xấp xỉ theo chiều cao khung chơi bằng 12 ô.

### P1 · Giữ rõ chân và hướng nhìn ở biên

![iPhone giây 4,75, chân dưới nút hướng](edge.svg)

Trên iPhone, còn khoảng 4 ô đến tường trái nhưng khó thấy chân chạm sàn. Nút ▶ đang mờ vẫn phủ chân dù người chơi giữ ◀.

![iPad giây 1,75, mắt dưới nút Nhảy](wall.svg)

Trong cửa sổ iPad khoảng 580 × 486 pt, khe cuối rộng 3 ô. Khi quay trái sát tường phải, chỉ còn khoảng 1,4 ô đến bậc cao. Nút Nhảy che một phần đầu, khiến khó đọc hướng qua vị trí mắt. Khi so sánh bố cục, cần nhìn được mắt và điểm chạm sàn ở cả hai biên trong lúc giữ hướng hoặc trượt Bắn → Nhảy.

### P2 · Phân biệt mặt đáp với cạnh bên

![iPhone giữa phòng, đường mặt bục đi dưới nút Nhảy](phone.svg)

Khe 3 ô vẫn rõ nhờ nền tối. Mặt trên, cạnh đứng và đáy bục cùng nét viền, riêng mặt bục bên phải đi dưới chữ Nhảy. Cần phân biệt được đầu và cuối mặt đáp trong lúc cuộn, kể cả khi ngón phải nằm trên nút.

Theo [CameraFollow](../../../BulletSagaPro/Game/Core/CameraFollow.swift), khi đã bám ổn định và chưa chạm biên, khoảng nhìn trước bằng nửa chiều rộng tính theo ô cộng 2 ô. iPhone có khoảng 15 ô, cửa sổ iPad nhỏ khoảng 9,2 ô và toàn màn hình iPad khoảng 10 ô. Đây là khoảng hình học đến mép khung, chưa trừ tường, nút hay phần khuyết màn hình. Khi đảo chiều, camera đợi lùi quá 1,5 ô mới đổi hướng bám. HUD giữ nguyên vị trí trong lúc cảnh cuộn.

### P3 · Chừa chỗ cho điều khiển cửa sổ

Xem góc trái trên ảnh iPad. Cụm ba nút hệ thống đè chữ đầu dòng trạng thái tạm. Tránh đặt thông tin thiết yếu ở vị trí này. Lớp tối và nút Tiếp tục vẫn dễ nhận ra ở cả hai kích thước.

## Giới hạn

Thao tác lần lượt bằng con trỏ. Chưa đo độ che trên tay thật, thao tác đồng thời hai ngón hoặc cảm giác camera trên thiết bị. F08 chưa có đường đạn hay cảnh báo chiến đấu để xác nhận chúng có bị che. Các ưu tiên là đề xuất đánh giá, chưa chốt thiết kế.
