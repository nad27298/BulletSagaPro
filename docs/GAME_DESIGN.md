# BulletSagaPro · Action RPG vượt ải

## Tiến trình đã chốt

Thế giới → khu vực → ải. Mỗi khu vực dự kiến 20–40 ải, có chủ đề, địa hình, quái và boss riêng. Mở đầu tại 1-1. Qua từng ải theo thứ tự. Chỉ hoàn thành ải boss cuối khu mới mở khu tiếp theo.

- **Đi tiếp** — Hoàn thành mục tiêu để kích hoạt cổng. Tương tác tại cổng để sang thẳng ải kế tiếp. Cuối phần nội dung hiện có, hiển thị kết quả và cho về bản đồ.
- **Bản đồ** — Chọn bất kỳ ải đã mở để chơi hoặc chơi lại. Hiển thị khu vực đã phát hành nhưng chưa mở với biểu tượng khóa và điều kiện mở. Ẩn nội dung chưa phát hành. Chơi lại không khóa ngược các ải đã mở.
- **Hết HP** — Ải ngắn chơi lại từ đầu. Ải dài hoặc boss nhiều giai đoạn hồi sinh tại checkpoint gần nhất đã kích hoạt trong lượt hiện tại. Chưa có checkpoint thì về đầu ải. Giữ tiến trình nhân vật và phần thưởng vĩnh viễn đã nhận.
- **Phát triển nhân vật** — Mang vũ khí và nâng cấp qua các ải. Cho người chơi lý do quay lại như một hốc thưởng chỉ tiếp cận được sau khi có mô-đun mới. Phần thưởng một lần không được cấp lại khi chơi lại.

### Luồng màn hình chính · U05 đã duyệt

Bốn quyết định trong [bản 01](design/U05/README.md) áp dụng cho [sơ đồ và 12 bản phác](design/U05/luong-man-hinh.pdf).

1. **Mở game** — Trang chính có một nút chính theo tiến trình. Lần đầu hiện **Bắt đầu 1-1**. Có lượt dở thì hiện **Tiếp tục** kèm mã ải. Khi đã hết nội dung và không còn lượt dở, hiện **Bản đồ**.
2. **Rời lượt** — Từ Tạm dừng hoặc Hết HP, chọn **Về bản đồ** để mở xác nhận. **Rời lượt** bỏ mốc hồi sinh của lượt đó, giữ các ải đã mở và phần thưởng vĩnh viễn. **Ở lại** quay về màn vừa mở xác nhận.
3. **Hồi sinh và thưởng** — Khi hết HP, chờ người chơi chọn **Hồi sinh tại mốc** hoặc **Thử lại từ đầu ải** theo quy tắc trên. Nhặt mô-đun xung ở 1-3 chỉ hiện thông báo trong trận. Kết quả 1-5 hiển thị mức tăng HP tối đa từ 5 lên 6 khi nhận lõi lần đầu, không cộng lại khi chơi lại. Chờ người chơi bấm **Về bản đồ**.
4. **Âm thanh** — Trang chính và Tạm dừng dùng chung bảng chỉnh **Hiệu ứng**, **Âm nền** và nút **Tắt tất cả**. Chỉ hiện mục Âm nền khi có âm nền. Bấm **Xong** để quay về nơi mở bảng. Nếu đang tạm dừng, game chờ bấm **Tiếp tục**.

## Phạm vi nội dung

Prototype dùng một phòng thử. MVP có 5 ải đầu của khu 01. Bản 1.0 hướng tới 20 ải trong khu này. Các khu sau mở rộng từng đợt. Ý tưởng 8 khu, 220 ải là ví dụ dài hạn. Chưa chốt tên, tổng số khu hoặc lịch phát hành.

| Ải MVP | Trải nghiệm chính | Dấu hiệu hoàn thành đề xuất |
|---|---|---|
| 1-1 | Học chạy, nhảy, bắn | Đứng đúng bục để bắn công tắc mở cổng |
| 1-2 | Chiến đấu | Hạ nhóm quái canh lối ra |
| 1-3 | Khám phá | Tìm mô-đun xung ở đường nhánh, dùng nó phá giáp rơ-le |
| 1-4 | Phối hợp | Vượt chướng ngại và kích rơ-le khi bị tấn công. Thử checkpoint giữa ải |
| 1-5 | Mini boss | Né đòn báo trước, thắng và nhận thưởng. Kết thúc bản MVP, chưa mở khu 02 |

Mỗi ải thường nhắm tới 2–5 phút. Sau MVP, xen kẽ nhiệm vụ, địa hình và thử thách, tăng dần độ khó đến boss 1-20. Chỉ thêm căn cứ, XP, trang bị và chế tạo khi có nhu cầu thực từ vòng chơi. Bối cảnh thợ tiếp tuyến và khẩu súng truyền điện là gợi ý mỹ thuật cho khu đầu.

## Hướng phát triển nhân vật

Đích dài hạn là Action RPG 2D dùng súng. Người chơi khám phá để có thêm cách chiến đấu, chọn cách phát triển nhân vật và dùng năng lực mới để tìm đường hoặc phần thưởng từng bỏ lỡ. Kỹ năng di chuyển, chọn vị trí và đọc đòn vẫn quyết định khả năng vượt ải.

### Phát triển nhân vật trong năm ải MVP · đã duyệt

Giữ phòng thử tập trung vào điều khiển. Trong MVP, kiểm chứng bốn thay đổi mà người chơi có thể nhận ra ngay trong trận. Mục 3 và 4 chủ dự án duyệt ngày 31/12/2026 sau [kết quả T02](ROADMAP.md#kết-quả-t02), số liệu chốt ở D04.

1. **Có thêm cách đánh.** Sau khi lấy xung ở 1-3, người chơi có thể áp sát hạ quái bò 3 HP trong một phát hoặc giữ khoảng cách bắn liên thanh. Ở 1-4, bố trí một cuộc chạm trán có cả hai cách giải. Quan sát lựa chọn khi không có rơ-le bắt buộc dùng xung.
2. **Nhân vật mạnh lên.** Lần đầu thắng mini boss 1-5, người chơi nhận lõi tăng 1 HP tối đa. Hiện rõ mức tăng từ 5 lên 6 HP ở kết quả. Khi chơi lại 1-2, người chơi có thể thử xung với nhóm quái quen và chịu thêm một lần trúng đòn. Không tăng sức quái theo HP người chơi.
3. **Nhảy cao hơn.** Qua 1-2 lần đầu thì nhận giày nhảy hai lần, dùng từ 1-3. Cú thứ hai lên 12 ô/s, tổng cao khoảng 5,1 ô. Đường chính ở 1-1 và 1-2 chỉ cần một lần nhảy. Có giày thì quay lại lấy được đồ ở chỗ cao.
4. **Nhặt linh kiện để nâng cấp.** Quái rơi linh kiện, chạm là nhặt. Mỗi ải có một vật phẩm riêng nhận một lần, boss cho nhiều hơn. Chơi lại ải đã qua chỉ rơi khoảng 20% linh kiện. Qua ải mới cộng vào kho, bỏ giữa chừng thì mất phần nhặt trong lượt. Dùng linh kiện để súng bắn nhanh hơn và giáp thêm máu, mỗi thứ vài cấp.

Quái thường tạo áp lực và mở đường khi hoàn thành mục tiêu. Chưa có XP. Cân cả năm ải ở 5 HP và súng chưa nâng cấp, không yêu cầu lặp ải để tăng sức mạnh. Chơi lại là để mạnh và vui hơn, không bắt buộc. Thử lại 1-5 với 6 HP vẫn cần né đòn. Nếu một súng luôn tốt hơn, chỉnh khoảng cách giao tranh và nhịp địch trước khi thêm chỉ số.

MVP chỉ thử cảm giác mạnh lên và đổi chiến thuật. Lõi nằm cuối bản nên chưa đo được tác động lên hành trình dài. Ghi nhận người chơi tự quay lại đâu và vì sao trước khi đề nghị họ thử lại 1-2.

### Sau MVP, mở rộng theo kết quả chơi

- **Khám phá** — Nếu người chơi muốn quay lại nhưng thiếu mục tiêu, thử một hốc thưởng nhìn thấy từ lần đầu ở ải cũ, mở bằng xung. Dùng một phần thưởng cố định, nhận một lần. Giữ đường chính đi được khi bỏ qua hốc.
- **Lối xây dựng nhân vật** — Khi hai súng đã có vai trò riêng, thử một vị trí gắn nâng cấp có thể đổi, chẳng hạn chọn tăng tầm xung hoặc giảm thời gian chờ. Giữ khả năng phá giáp khi đổi. Chỉ mở rộng sang nhiều ô trang bị khi lựa chọn đầu tiên thực sự làm thay đổi cách đánh.
- **Vật phẩm từ quái** — Nếu các trận phụ thường bị bỏ qua, thử một vật phẩm hồi máu dùng ngay từ nhóm quái cụ thể. Đánh giá ảnh hưởng tới độ khó và việc lặp checkpoint trước khi cân nhắc trang phục, túi đồ hoặc đồ rơi ngẫu nhiên.
- **XP và cấp độ** — Nếu các mốc nâng cấp quá thưa trên hành trình dài, thử XP từ lần đầu hoàn thành mục tiêu và cấp tăng nhẹ một chỉ số như HP tối đa. So sánh với trao nâng cấp trực tiếp. Chỉ giữ cấp độ nếu người chơi cảm nhận được tiến bộ mà không cần cày, không khóa ải theo cấp. Hoãn cây kỹ năng và chế tạo.

## Phòng thử đầu tiên

Dựng phòng bằng hình chữ nhật, rộng khoảng 64 ô, cao 14 ô. Gốc dưới trái. Mặt đất ở y=2, liên tục để người nhảy hụt có đường quay lại.

1. Spawn tại x=3. Từ x=6 nhìn thấy đèn báo ở x=12, y=8, lặp lại đèn cửa vì cửa nằm ngoài khung, và dây dẫn chạy tới cửa. Bục x=10…15 cao hơn đất 2 ô cho phép tập nhảy, không phạt khi hụt.
2. Quái bò tuần tra x=19…25. Có thể bắn trên đất hoặc nhảy qua. Bục x=28…33 và x=36…42 cùng cao độ tạo khoảng trống 3 ô.
3. Đặt công tắc trên cột x=46 ngang [đường đạn](#hai-ngón-cái) khi đứng trên bục cuối. Đứng dưới đất bắn không tới. Dây dẫn sáng dần về cửa x=51 khi trúng. Bắn lại không đóng cửa.
4. Đi xuyên cửa tới đèn cuối x=59,5 trên khối x=55…60. Vùng đích x=59…63 gồm cả hố bên phải, tính khi chạm đất. Hiện thời gian của lượt hiện tại và nút thử lại. Reset toàn bộ phòng khi thử lại. Chưa cần map thứ hai hay ghi file.

Quan sát lần đầu không hướng dẫn. Nếu người chơi cứ bắn từ dưới đất, chỉnh đường ngắm, chiều cao bục và ánh sáng trước khi thêm chữ. Nếu có thể đứng yên bắn hết mọi thứ, đổi địa hình và nhịp tấn công trước khi tăng HP.

## Hai ngón cái

**U04 đã duyệt — [Bố trí HUD và điều khiển hai ngón](design/U04/README.md).** Thanh HP ở trên trái, Tạm dừng ở trên phải. Hai cụm nút nằm ngang ở hai góc dưới, để hở giữa hai tay cho người chơi nhìn điểm đáp. HUD đứng yên khi camera cuộn, bố trí lại theo kích thước cửa sổ và vùng an toàn. Tránh cụm điều khiển và tay nắm đổi cỡ cửa sổ iPad.

- **Cụm trái** — Từ trái sang phải là ◀, ▶ và Đổi súng. Ngón trái giữ hướng, trượt qua giữa hai nút để đổi chiều. Nhả về trung tính, giữ hướng nhìn cuối khi dừng.
- **Cụm phải** — Từ trái sang phải là Tương tác, Nhảy và Bắn. Giữ Bắn để bắn liên thanh, trượt sang trái vào Nhảy để nhảy một lần và tiếp tục bắn đến khi nhả. Muốn trượt nhảy lần nữa, đưa ngón về Bắn rồi trượt lại. Chạm riêng Nhảy không tự bắn.
- Mỗi ngón giữ vai trò từ khi chạm tới khi rời hoặc bị hủy. Nút chính 60 × 60 pt, vùng chạm tối thiểu 44 × 44 pt theo [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/buttons), nằm trong safe area. Không che đường đạn bằng ngón phải.
- Bắn ngang theo hướng nhìn. Tính đường đạn và tầm bắn từ tâm thân, cao cố định 13 đơn vị (0,81 ô) trên chân. Tia sáng và chớp vẽ từ nòng, không ảnh hưởng kết quả bắn. Cho phép lệch dọc khoảng 0,35 ô với mục tiêu gần đường đạn, ưu tiên giao điểm gần nhất còn nhìn thấy. Không tự quay lưng, không bắn qua tường. Thử bỏ hỗ trợ nếu người chơi không đoán được mục tiêu.
- Chạm biểu tượng vũ khí để đổi súng. Tương tác chỉ hiện trong vùng cổng, giữ nguyên vị trí Nhảy và Bắn. Cần chạm mới để qua cổng, trượt từ Bắn qua Nhảy không kích hoạt cổng. Vào lại vùng sau khi rời mới cho quay ngược. Có pause, thử lại theo quy tắc hồi sinh và chỉnh âm thanh.

**Camera chừa chỗ cho tay · U09 đã duyệt** — Từ chân tới đáy khung giữ ít nhất 2 ô và ít nhất 124 pt, theo [quy tắc camera](ARCHITECTURE.md#vòng-đời-và-hiển-thị). Áp dụng ở HUD01. Kiểm chứng đỉnh nhảy, điểm đáp sát biên và thao tác hai ngón trên máy thật.

## Hệ thống UI dùng chung

**U09 đã duyệt — [Hệ thống bản 02](design/U09/he-thong-ui.png) · [Mô tả HUD, menu và chuyển động](design/U09/README.md#thiết-kế-cải-tiến).** Thay phần nhìn của U06 và U08. Giữ bố trí U04, luồng U05 và các hành vi trong [U06](design/U06/README.md) không nêu khác dưới đây.

- **Màu** — Nền mực và thép. Men ngà cho nút chính, chữ và trạng thái nhấn. Ngọc chỉ dành cho người chơi: HP, mức âm, hồi xung. Hổ phách là điện: tương tác, đường đã nối, Bắn và xác nhận mất mốc. San hô chỉ dành cho địch.
- **Chữ và hình khối** — Chữ hệ thống iOS, dạng nén cho tiêu đề và dạng hẹp cho nút, không thêm phông. Nút menu và bảng vát hai góc. Khoảng cách 4, 8, 12, 16, 24 pt.
- **HUD** — Khi không chạm, nút là nền tối trong suốt với viền mảnh. Cặp hướng là một tấm liền, Nhảy và Bắn hình tròn, Đổi súng hiện khẩu đang cầm. HP là vạch pin, còn 1 HP thì đổi sang ngà, viền kép và nhấp nháy. Vòng ngọc quanh Bắn báo hồi xung. Chữ dưới nút chỉ hiện ở 1-1 tới lần dùng đầu tiên, luôn giữ nhãn VoiceOver.
- **Menu và bản đồ** — Trang chính, Tạm dừng, Âm thanh, Hết HP và Rời lượt dùng chung một cột trái. Bản đồ là mặt cắt đập, đường điện sáng qua các ải đã xong. iPad hẹp cuộn ngang và đưa ải đang xem vào giữa. Tên “Công tắc” cho 1-1 và “Mini boss” cho 1-5 là chữ tạm.
- **Vùng chạm** — Cặp hướng dùng vùng liền 144 × 68 pt. Nhảy và Bắn có mặt nút 60 × 60 pt, vùng chạm 68 × 68 pt, tâm cách 76 pt. Nút phụ 48 × 48 pt. Nút menu cao ít nhất 48 pt. Giữ mọi vùng chạm tối thiểu 44 × 44 pt trong safe area.
- **Trạng thái** — Khi nhấn, mặt nút sáng và quầng lan 8 pt ra ngoài đầu ngón. Ải đang xem có khung ngắm, ải đã qua có nền hổ phách và dấu ✓, ải khóa có ổ khóa và đường nối nét đứt. Ải khóa vẫn cho xem điều kiện, chỉ vô hiệu hóa nút vào ải. Âm lượng gồm mười vạch, vùng chạm cao 44 pt. Khi tắt tất cả âm thanh, khóa dãy vạch và giữ mức cũ để bật lại.
- **Cảnh báo** — [Tam giác có dấu !](design/U06/mau-4.png) hiện ngay từ đầu, sau đó các tia mở ra rồi thu vào. Khi giảm chuyển động, giữ hình và thay đổi độ dày viền. Ưu tiên cảnh báo hơn thông báo thưởng. Giữ rõ mắt, nòng súng và điểm đáp. Kiểm chứng thời gian báo đòn khi tắt tiếng và có chớp nòng tại T02.

### Bộ mockup U08 · Bản 01 đã duyệt

Chủ dự án duyệt [bộ mockup U08](design/U08/README.md) gồm HUD, [12 màn U05](design/U08/tong-quan.png), các trạng thái bổ sung và chuyển động U07. Phần nhìn đã được U09 thay. Khi triển khai, đối chiếu ba bản U09 [iPhone](design/U09/iphone.pdf), [iPad toàn màn hình](design/U09/ipad.pdf) và [iPad hẹp](design/U09/hep.pdf). [Khung vuông U08](design/U08/vuong.png) giữ nội dung, đổi kiểu theo cột trái.

- Ở cửa sổ 580 × 486 pt, thông báo nhận xung phải [tránh mũ ở đỉnh cú nhảy](design/U08/hep-dinh.png). Khi đổi cỡ, giữ thông báo dưới HP và tránh che nhân vật hoặc cảnh báo đòn.
- [Kết quả đo](design/U08/che-khuat.png) dựa trên vùng an toàn và kích thước ngón tay giả định. Cần thử tầm với, che khuất và đổi cỡ liên tục trên thiết bị thật.

## Thông số khởi đầu

| Thành phần | Giá trị thử | Mục đích |
|---|---|---|
| Chạy và nhảy | 8,5 ô/s, vận tốc lên 15 ô/s, trọng lực 36 ô/s² | Đỉnh khoảng 3,1 ô, tầm ngang lý tưởng 7,1 ô khi chạy đều. Chừa sai số cho tay người chơi |
| Dung sai | Cho nhảy tới 90 ms sau rời mép, nhớ lệnh nhảy sớm 110 ms trước tiếp đất | Mỗi lần chạm chỉ nhảy một lần. Nhảy hai lần chỉ có sau khi nhận giày, làm ở C08 |
| Người chơi | 5 HP, mất 1 HP/lần, miễn thương 0,8 s. Lõi cộng 1 HP tối đa một lần | Có thời gian thoát va chạm |
| Súng cơ bản | 1 sát thương mỗi 0,2 s, tầm 11 ô | Đạn tức thời, vô hạn, không nạp đạn |
| Xung ở MVP | 3 sát thương mỗi 0,8 s, tầm 7 ô, phá giáp | Mạnh ở phát đầu, sát thương duy trì thấp hơn súng cơ bản |
| Quái bò | 3 HP, báo hiệu 0,45 s rồi lao thẳng, nghỉ 1 s | Dạy nhảy tránh, không đẩy người chơi vào chuỗi mất máu |
| Lính canh ở MVP | 5 HP, báo hướng trước 0,7 s rồi phóng một viên chậm | Buộc chọn chỗ đứng. Không bắn từ ngoài khung nhìn |

## Hình và tiếng

- **U03 đã duyệt — [A3, bản nhân vật nhỏ hơn](design/U03/a3-nho.png).** Pixel art công nghiệp phủ rêu với nắng vàng xiên qua mái trạm thủy điện trên nền xanh lạnh. Tua-bin và thác nước lùi vào nền, gờ thép sáng liền nét giúp phân biệt mặt đáp với cạnh bên.
- Nhân vật đội mũ ngà sọc xanh, có kính tối ánh xanh, giáp vai và ba lô tròn hai vạch pin. Giữ rõ hướng súng và khoảng hở giữa hai chân. Tỉ lệ nhân vật trong ảnh là mốc tham khảo thị giác, chưa chốt kích thước hiển thị trong game.
- Giữ dây điện màu hổ phách nổi bật giữa các vùng phản sáng vàng. Đòn địch màu đỏ kèm hình tam giác và chuyển động. Dùng hình dạng và trạng thái sáng/tắt để vẫn hiểu khi tắt tiếng hoặc khó phân biệt màu.
- **U09 đã duyệt — [Lưới, atlas và bước chân](design/U09/sprite.png)**, thay khung hình và nhịp chạy của [U07](design/U07/README.md). Lớp chơi 32 px/ô, nền xa 16 px/ô. Thân và súng là hai lớp riêng cả khi chạy game. Xuất PNG trong suốt 1×, giữ nguyên khung. Đóng atlas thân, súng và chớp nòng riêng.
- Khung nhân vật 64 × 64 px chiếm 2 × 2 ô, gốc trên trái, neo chân (32, 64). Súng và nòng đặt theo bảng neo từng dáng trong [source.zip](design/U09/source.zip). Lật ngang thân, súng và chớp quanh trục qua chân khi quay trái. Hộp va chạm 16 × 26 đơn vị (1,0 × 1,625 ô), độc lập phần súng.
- Chạy 8 hình, đổi hình sau mỗi 0,31 ô đã đi, độc lập với mô phỏng. Lên và rơi mỗi pha 1 hình, đổi dáng ở đỉnh. Khi đáp, khuỵu 100 ms, không khóa điều khiển.
- Tách giật súng và chớp nòng khỏi vòng chạy. Mỗi phát gắn neo (0, 11) của chớp 40 × 24 px vào nòng theo dáng hiện tại. Phát 3 hình lần lượt trong 1, 2, 1 nhịp ở 60 Hz rồi tắt. Giữ cảnh báo U06 rõ khi chớp trùng lúc đáp.
- **Nguồn hình đã chốt ngày 30/12/2026** — Dùng A3 và hình dựng từ A3 trong game. Tạo thêm bằng AI cho nhân vật, nền, rêu và boss, luôn dựng từ một hình gốc rồi chỉnh theo lưới để các dáng không lệch nhau. Tile, cổng, công tắc, đạn và biểu tượng vẽ bằng script. Gói ngoài chỉ để bù chỗ thiếu, ưu tiên CC0.
- **Quyền dùng A3** — Hình do OpenAI ImageGen tạo. [Điều khoản OpenAI](https://openai.com/policies/row-terms-of-use/) giao quyền đầu ra cho người dùng. Hình chỉ tạo bằng câu lệnh có thể không được bảo hộ bản quyền nên khó cấm người khác dùng lại, đã chấp nhận. Đọc lại điều khoản gốc trước khi phát hành.
- Ở ART01, dựng một tư thế và một đoạn sàn từ bộ mẫu U09. Kiểm tra kích thước thật trên iPhone trước khi làm bộ hình trong game, gồm 4 hình đứng. Sprite và nền U09 là bản mẫu, được dùng làm điểm bắt đầu nhưng phải soát neo, viền và đường nối trước khi đưa vào app.
- Giữ bản vẽ và bản thu gốc trong `ArtSource/` ngoài app. Xuất PNG nền trong theo mẫu `runner_run_00.png` với [Aseprite](https://www.aseprite.org/docs/cli/), nhóm atlas theo tài nguyên dùng chung và từng khu. Soát đường nối tile, chân trượt, viền và điểm nòng trước khi nhân bản.
- Ưu tiên tiếng bắn, trúng đích, cảnh báo, bật điện và hồi phục. Tiếng thao tác phối từ bản thu mở bằng `ArtSource/Audio/make_sfx.py`, hướng có lực và hiện đại, súng thật pha điện tử. Nguồn và giấy phép ở [CREDITS](../ArtSource/Audio/CREDITS.md). Tiếng tự thu thì chỉnh bằng Audacity, lưu master WAV. Hạn chế tiếng bắn chồng nhau, ưu tiên cảnh báo. Thử một vòng ambient riêng cho trạm sau khi SFX rõ. Nhạc có thể hoãn.
- Với mỗi gói ngoài, lưu nguồn, người tạo, giấy phép, yêu cầu ghi công và quyền phân phối lại trước khi đưa vào repo. Với đầu ra AI, lưu công cụ và điều kiện sử dụng, soát tính nhất quán và nguồn tham chiếu. Không nhập sprite, âm thanh hoặc bố cục màn từ game tham khảo.
