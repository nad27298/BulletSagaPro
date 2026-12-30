# U09 · Rà soát độc lập và thiết kế cải tiến

**Cập nhật 30/12/2026** — Đã chốt dùng A3 làm nguồn hình cho game. Các giới hạn về quyền sử dụng ghi bên dưới không còn áp dụng, xem [Hình và tiếng](../../GAME_DESIGN.md#hình-và-tiếng).

**Bản 01 · Đã duyệt cả năm quyết định, 30/12/2026** — [UI](../../GAME_DESIGN.md#hệ-thống-ui-dùng-chung) · [Hình](../../GAME_DESIGN.md#hình-và-tiếng) · [Kỹ thuật](../../ARCHITECTURE.md#lớp-hình--u09-đã-duyệt) · [Roadmap](../../ROADMAP.md#prototype--một-phòng). Phần đánh giá giữ nội dung lúc trình duyệt. Chữ “chờ duyệt” in trong ảnh là nhãn cũ. Chưa sửa mã ứng dụng.

Hướng A3, luồng U05 và hình học vùng chạm U04 nên giữ. Phần cần làm lại là vẻ ngoài của menu, độ phân giải sprite và cách ráp cảnh khi chạy game. Bản cải tiến dùng một ý xuyên suốt: **đường điện hổ phách** của ải 1-1 cũng chạy qua logo, nút chính và các ải trên bản đồ.

[Trước và sau trên iPhone](truoc-sau.png) · [Trước và sau trên iPad](truoc-sau-ipad.png) · [Clip iPhone](iphone.mp4), [iPad](ipad.mp4), [iPad hẹp](hep.mp4)

![Sáu màn hình iPhone trước và sau](truoc-sau.png)

## Đánh giá kết quả U01–U08

| Hạng mục | Phiên trước | Đánh giá này | Lý do chính |
|---|---:|---:|---|
| Nghiên cứu | 9,5 | 9 | Dẫn nguồn tới từng dòng mã. Chưa chơi trực tiếp game tham khảo |
| Hướng mỹ thuật | 9 | 9 | Có bản sắc, tín hiệu điện gắn với luật chơi |
| Tranh A3 | 9 | 8,5 | Đẹp nhưng trộn hai cỡ pixel, nhân vật lớn hơn hộp va chạm |
| HUD | 8,5 | 7,5 | Hình học rất tốt. Vẻ ngoài giống ứng dụng, thiếu báo hồi xung |
| Menu | 7 | 5,5 | Mười một màn dùng chung một hộp tối bo góc, che mất tranh |
| Hệ thống UI | 9 | 7 | Đủ trạng thái và tương phản. Ngọc và hổ phách mang quá nhiều nghĩa |
| Sprite và chuyển động | 7,5 | 5,5 | Quy trình đúng, hình chưa giữ được A3, súng xuất dính vào thân |
| Khả năng triển khai | 8,5 | 7 | Thiếu mã việc cho HUD và menu, camera còn bỏ ngỏ |
| Tài liệu | 9,5 | 9 | Rõ giới hạn. Nhãn trạng thái bị lệch |

### Vấn đề các lần xem trước bỏ sót

1. **A3 trộn hai cỡ pixel.** Đo gần đúng trên [A3 nhỏ](../U03/a3-nho.png), nhân vật có khoảng 29 px/ô còn nền khoảng 14 px/ô. U07 đưa mọi thứ về 16 px/ô nên nhân vật mất một nửa chi tiết mỗi chiều.
2. **Nhân vật trong A3 cao khoảng 2,04 ô.** Hộp va chạm trong mã cao 1,625 ô. Dùng nguyên tỉ lệ tranh thì đầu sẽ xuyên trần.
3. **Hộp va chạm có hai số liệu.** `GAME_DESIGN.md` ghi 0,8 × 1,7 ô, [PlayerBody](../../../BulletSagaPro/Game/Player/PlayerBody.swift#L5) dùng 1,0 × 1,625 ô.
4. **Nòng súng nhô khỏi hộp va chạm.** Ở U07 nòng cách tâm 1 ô, nửa thân chỉ 0,5 ô. Nếu tính đường đạn từ nòng, người chơi áp sát tường sẽ bắn từ trong tường. Độ cao nòng U07 còn đổi 3 px giữa các dáng.
5. **Cảnh báo trong clip U07 không giống U06.** Mẫu U06 viền san hô. Clip vẽ tam giác gần như đen với một vạch đỏ nhỏ, khó thấy trên nền tối.
6. **Phản hồi nhấn nằm dưới ngón tay.** Vạch trong mặt nút bị chính ngón cái che.
7. **Nhịp hồi xung 0,8 giây không có chỗ hiển thị.**
8. **Roadmap không có mã nào dựng HUD U04 hoặc menu.** T02 sẽ thử hai ngón với nút Nhảy/Bắn xếp dọc của F08, không phải bố trí đã duyệt.
9. **Camera chưa đáp ứng khoảng chừa của U04.** F08 luôn đặt chân ở 2/12 chiều cao. iPhone cần khoảng 3,7 ô, iPad hẹp khoảng 3,1 ô.
10. **Chưa có con quái nào trong bộ hình.** Vì vậy chưa kiểm tra được độ tách giữa địch, đồ vật và nền.

## Thiết kế cải tiến

### HUD

- Giữ nguyên tâm nút, vùng chạm, hướng trượt và vị trí Tạm dừng của U04/U08.
- Khi không chạm, nút là nền tối trong suốt với viền mảnh. Diện tích sáng ở vùng nút giảm từ 2.814 xuống 928 pt² trên iPhone, đo tại màn đến cổng của U08 và U09. Khi nhấn, quầng lan 8 pt ra ngoài mặt nút nên diện tích sáng tăng từ 8.318 lên 9.089 pt².
- Cặp hướng là một tấm liền, đúng với vùng trượt liền 144 × 68 pt. Nhảy và Bắn là hai nút tròn. Bắn có hình viên đạn. Đổi súng hiện đúng khẩu đang cầm và hai chấm vị trí.
- Vòng ngọc quanh nút Bắn báo thời gian hồi xung.
- HP là vạch pin giống ba lô. Còn 1 HP thì vạch chuyển màu ngà, có viền kép và nhấp nháy. Đỏ san hô vẫn dành cho địch.
- Bỏ chữ dưới nút để hình lớn hơn. Hiện chữ ở 1-1 tới lần dùng đầu tiên, giữ nhãn VoiceOver.

### Menu và bản đồ

- **Trang chính** — Tranh A3 lật ngang chiếm toàn màn. Logo có viên đạn bay theo dây điện giữa hai hàng chữ. Dây điện thứ hai chạy vào nút chính.
- **Bản đồ** — Mặt cắt của đập thủy điện. Ải đã qua thắp sáng đường dây, ải khóa dùng nét đứt, nhân vật đứng ở ải xa nhất hoặc ải đang xem. Mini boss nằm ở tua-bin. iPhone và iPad rộng thấy đủ năm ải, iPad hẹp cuộn ngang và tự đưa ải đang xem vào giữa.
- **Tạm dừng, Âm thanh, Hết HP, Rời lượt** — Dùng chung một cột trái, để hở cảnh chơi bên phải. Hết HP làm cảnh mất màu như bị cắt điện.
- **Nhận lõi** — Hiện vật phẩm lớn và vạch HP thứ sáu vừa được gắn. Không thêm màn kết quả cho 1-1 đến 1-4 vì U05 đã chốt đi thẳng qua cổng.
- Trên iPad rộng, menu phóng 1,3 lần, HP và thông báo phóng 1,35 lần.

Tên **Công tắc** cho 1-1 và **Mini boss** cho 1-5 là chữ tạm.

### Hệ thống UI bản 02

![Màu, chữ, nút, HP và trạng thái ải](he-thong-ui.png)

| Thay đổi | U06 | Bản 02 |
|---|---|---|
| Nút chính | Nền ngọc | Men ngà, cùng màu mũ nhân vật |
| Ngọc | HP và mọi hành động chính | Chỉ người chơi: HP, mức âm, hồi xung |
| Hổ phách | Bắn, tương tác, chọn, cảnh báo rời | Điện: tương tác, đường đã nối, Bắn, xác nhận mất mốc |
| Hình khối | Bo góc | Vát hai góc như tấm thép trong A3 |
| Chữ | SF thường | SF nén cho tiêu đề, SF hẹp cho nút |
| Âm lượng | Thanh kéo | Mười vạch, kéo hoặc chạm, vùng chạm cao 44 pt |

Chữ dùng [độ rộng có sẵn của SF](https://developer.apple.com/documentation/swiftui/view/fontwidth(_:)), không thêm phông. Tương phản chữ mực trên men ngà 13,35, ngà trên thép 11,35, chữ nút khóa 7,71 trên 1. Chưa đo trên nền động.

**Chuyển động, số thử ban đầu** — Dây chạy tới nút trong 180 ms khi mở menu. Đường dây bản đồ sáng dần trong 600 ms khi vừa qua ải. Nút nhận nhấn ngay, nhả trong 100 ms. Khi bật Giảm chuyển động, chỉ đổi trạng thái.

### Sprite, cảnh và hiệu ứng

![So sánh lưới pixel, atlas và bước chân](sprite.png)

- **Nhân vật, quái và tile dùng 32 px/ô, nền xa dùng 16 px/ô.** Tỉ lệ đúng 2:1 nên hai lưới khớp nhau. Khung nhân vật 64 × 64 px vẫn chiếm 2 × 2 ô. Neo và kích thước trong thế giới không đổi.
- 48 × 48 giữ được dáng nhưng làm nhòe vạch pin và mép súng. Trên 64 × 64 không thấy lợi ích ở cỡ nhân vật khoảng 57 pt trên iPhone.
- **Thân và súng là hai lớp khi chạy.** Thêm một khẩu cần một hình mới, không phải vẽ lại 16 dáng. Đây là chỗ tiết kiệm lớn nhất khi có trang bị.
- **Đổi hình chạy theo quãng đường, mỗi 0,31 ô.** Bước chân khớp sàn ở mọi tốc độ. Độ trôi trong một hình giảm từ 0,58 xuống 0,31 ô.
- **Cảnh ghép lớp**: tranh nền → thác nước → tia nắng và bụi → tile → nhân vật → chớp → cảnh báo → HUD. Tranh nền trôi bằng 0,28 tốc độ camera.
- Quái bò là mẫu thử độ tách hình. Thiết kế chính thức vẫn thuộc A01.

Cỡ pixel không đều được chấp nhận ở lớp nền xa nhưng [dễ lộ khi nằm trên vật thể chơi](https://yari-pixels.github.io/Articles/mixels.html). Vì vậy chỉ nền xa dùng lưới thô.

### Quy trình cho một người làm

1. Dùng AI tạo tranh nền và tranh gốc nhân vật. Không dùng AI tạo từng frame vì dáng dễ lệch nhau.
2. Cắt đầu, thân, súng, giày và gối từ một tranh. Dựng dáng bằng script, thu về lưới và ép chung bảng màu.
3. Sửa tay trong Aseprite ở mắt, tay, giày và viền. Script không thay bước này.
4. Tile chỉ cần mặt đáp, bốn tấm thân, hai đầu mép và ba cụm rêu cho khu đầu.
5. Soát ở kích thước thật, ảnh xám và khi cuộn trước khi nhân bản.

### Mở sang khu khác

Giữ bốn thứ ở mọi khu: mép đáp sáng, hổ phách là điện, ngọc là người chơi, san hô là địch. Mỗi khu đổi vật liệu, nguồn điện cũ và màu nền. Hướng B và C của [U03](../U03/README.md) có thể thành khu gió bằng gốm và khu thủy triều. Mỗi khu cần khoảng hai tranh nền, một bộ tile và một tranh bản đồ cho mỗi năm ải.

![Trang bị và bản đồ 20 ải, chỉ là hướng mở rộng](mo-rong.png)

## Kiểm tra trên ba khung

[iPhone](iphone.pdf) · [iPad](ipad.pdf) · [iPad hẹp](hep.pdf), mỗi tệp 18 trang · [Tọa độ vùng chạm](vung-cham.csv)

- Đo 214 vùng từ bố cục HTML thật. Mọi vùng rộng và cao ít nhất 44 pt, nằm trong vùng an toàn giả định của U08 và không giao nhau.
- Trên iPad hẹp có năm ô ải nằm ngoài hoặc sát mép ở ba trang bản đồ. Phải cuộn tới mới chạm được, chưa tính vào 214 vùng.
- Khung vuông vẫn dùng [mẫu U08](../U08/vuong.png), sẽ đổi kiểu theo cột trái khi dựng UI.
- Chưa thử máy thật, SpriteKit, tầm với ngón tay, mù màu hoặc đổi cỡ liên tục. Clip là cảnh dựng bằng script, không phải bản ghi game.

## Ảnh hưởng

| Mặt | Tác động |
|---|---|
| Luật chơi | Không đổi. Cần chốt điểm bắt đầu đường đạn |
| Mã hiện có | World 16 đơn vị/ô, va chạm và mô phỏng giữ nguyên |
| Hiệu năng | Texture nhỏ. Rủi ro nằm ở các lớp trong suốt phủ toàn màn. Đề xuất tối đa ba lớp, đo trên máy yếu nhất ở ART01 |
| Công sức | Mỗi hình có gấp bốn số pixel so với U07. Bù lại, súng không nhân số dáng và phần lớn dáng dựng từ mảnh cắt |

## Khi nào làm

| Thời điểm | Việc |
|---|---|
| Trước C01 | Đã chốt điểm bắt đầu đường đạn và hộp va chạm, quyết định 1 bên dưới |
| HUD01, trước T01 | HUD và nâng camera |
| ART01, ART02 | Lưới 32 px/ô trên máy thật, sửa tay sprite, tile, tia nắng và thác |
| UI01, W04 | Menu, bản đồ, phần thưởng, chuyển động |
| Sau MVP | Trang bị, chặng 5 ải, thanh boss, XP và ô trạng thái |

## Năm quyết định đã duyệt

1. **Đường đạn và hộp va chạm.** Tính đạn từ tâm thân, cao cố định 13 đơn vị (0,81 ô) trên chân. Tia sáng vẽ từ nòng. Giữ hộp 16 × 26 đơn vị của F06 và sửa số cũ trong tài liệu.
2. **Hệ thống UI bản 02**, gồm HUD, menu và bản đồ, thay phần nhìn của U06 và U08. Giữ U04 và U05.
3. **Lưới 32 px/ô cho lớp chơi, 16 px/ô cho nền xa**, thân và súng tách lớp, thay khung 32 × 32 của U07.
4. **Camera chừa chỗ cho tay** theo [quy tắc camera](../../ARCHITECTURE.md#vòng-đời-và-hiển-thị).
5. **Thêm mã HUD01 và UI01** vào [roadmap](../../ROADMAP.md#prototype--một-phòng), làm ART01 ngay sau T02.

**C01 đủ điều kiện lập kế hoạch.** Quái mẫu và phần mở rộng sau MVP chỉ là tham khảo, không thuộc năm quyết định này.

## Nguồn và giới hạn sử dụng

Trang chính, nền, rêu và nhân vật mẫu được cắt hoặc xử lý từ [A3](../U03/README.md), do OpenAI ImageGen tạo. Quyền phân phối vẫn chưa xác minh như U03 đã ghi, nên chưa đưa vào app. Đập, tile, quái, cổng, lõi, xung và biểu tượng do script của phiên này vẽ. Không dùng tài nguyên game ngoài.

Tham khảo thêm [Dead Cells Mobile](https://toucharcade.com/2019/05/07/dead-cells-mobile-blog-post/), cho đổi vị trí và kích thước nút. BulletSagaPro có thể cân nhắc sau T02 nếu tầm với là vấn đề.

[source.zip](source.zip) chứa script, sprite tách lớp, bảng neo và tranh bản đồ. Cần Python với Pillow và NumPy. Tạo thư mục `out` cạnh `art`, đặt biến `DOCS` trỏ tới thư mục `docs`, rồi chạy `sprite.py`, `mapart.py`, `assets.py`, `ui.py`.
