# BulletSagaPro · Action RPG vượt ải

## Tiến trình đã chốt

Thế giới → khu vực → ải. Mỗi khu vực dự kiến 20–40 ải, có chủ đề, địa hình, quái và boss riêng. Mở đầu tại 1-1. Qua từng ải theo thứ tự. Chỉ hoàn thành ải boss cuối khu mới mở khu tiếp theo.

- **Đi tiếp** — Hoàn thành mục tiêu để kích hoạt cổng. Tương tác tại cổng để sang thẳng ải kế tiếp. Cuối phần nội dung hiện có, hiển thị kết quả và cho về bản đồ.
- **Bản đồ** — Chọn bất kỳ ải đã mở để chơi hoặc chơi lại. Hiển thị khu vực đã phát hành nhưng chưa mở với biểu tượng khóa và điều kiện mở. Ẩn nội dung chưa phát hành. Chơi lại không khóa ngược các ải đã mở.
- **Hết HP** — Ải ngắn chơi lại từ đầu. Ải dài hoặc boss nhiều giai đoạn hồi sinh tại checkpoint gần nhất đã kích hoạt trong lượt hiện tại. Chưa có checkpoint thì về đầu ải. Giữ tiến trình nhân vật và phần thưởng vĩnh viễn đã nhận.
- **Phát triển nhân vật** — Mang vũ khí và nâng cấp qua các ải. Cho người chơi lý do quay lại như một hốc thưởng chỉ tiếp cận được sau khi có mô-đun mới. Phần thưởng một lần không được cấp lại khi chơi lại.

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

Giữ phòng thử tập trung vào điều khiển. Trong MVP, kiểm chứng hai thay đổi mà người chơi có thể nhận ra ngay trong trận.

1. **Có thêm cách đánh.** Sau khi lấy xung ở 1-3, người chơi có thể áp sát hạ quái bò 3 HP trong một phát hoặc giữ khoảng cách bắn liên thanh. Ở 1-4, bố trí một cuộc chạm trán có cả hai cách giải. Quan sát lựa chọn khi không có rơ-le bắt buộc dùng xung.
2. **Nhân vật mạnh lên.** Lần đầu thắng mini boss 1-5, người chơi nhận lõi tăng 1 HP tối đa. Hiện rõ mức tăng từ 5 lên 6 HP ở kết quả. Khi chơi lại 1-2, người chơi có thể thử xung với nhóm quái quen và chịu thêm một lần trúng đòn. Không tăng sức quái theo HP người chơi.

Quái thường tạo áp lực và mở đường khi hoàn thành mục tiêu. Chưa cho rơi đồ hay XP. Cân cả năm ải ở 5 HP, không yêu cầu lặp ải để tăng sức mạnh. Thử lại 1-5 với 6 HP vẫn cần né đòn. Nếu một súng luôn tốt hơn, chỉnh khoảng cách giao tranh và nhịp địch trước khi thêm chỉ số.

MVP chỉ thử cảm giác mạnh lên và đổi chiến thuật. Lõi nằm cuối bản nên chưa đo được tác động lên hành trình dài. Ghi nhận người chơi tự quay lại đâu và vì sao trước khi đề nghị họ thử lại 1-2.

### Sau MVP, mở rộng theo kết quả chơi

- **Khám phá** — Nếu người chơi muốn quay lại nhưng thiếu mục tiêu, thử một hốc thưởng nhìn thấy từ lần đầu ở ải cũ, mở bằng xung. Dùng một phần thưởng cố định, nhận một lần. Giữ đường chính đi được khi bỏ qua hốc.
- **Lối xây dựng nhân vật** — Khi hai súng đã có vai trò riêng, thử một vị trí gắn nâng cấp có thể đổi, chẳng hạn chọn tăng tầm xung hoặc giảm thời gian chờ. Giữ khả năng phá giáp khi đổi. Chỉ mở rộng sang nhiều ô trang bị khi lựa chọn đầu tiên thực sự làm thay đổi cách đánh.
- **Vật phẩm từ quái** — Nếu các trận phụ thường bị bỏ qua, thử một vật phẩm hồi máu dùng ngay từ nhóm quái cụ thể. Đánh giá ảnh hưởng tới độ khó và việc lặp checkpoint trước khi cân nhắc vật liệu, túi đồ hoặc đồ rơi ngẫu nhiên.
- **XP và cấp độ** — Nếu các mốc nâng cấp quá thưa trên hành trình dài, thử XP từ lần đầu hoàn thành mục tiêu và cấp tăng nhẹ một chỉ số như HP tối đa. So sánh với trao nâng cấp trực tiếp. Chỉ giữ cấp độ nếu người chơi cảm nhận được tiến bộ mà không cần cày, không khóa ải theo cấp. Hoãn cây kỹ năng và chế tạo.

## Phòng thử đầu tiên

Dựng phòng bằng hình chữ nhật, rộng khoảng 64 ô, cao 14 ô. Gốc dưới trái. Mặt đất ở y=2, liên tục để người nhảy hụt có đường quay lại.

1. Spawn tại x=3. Từ x=6 nhìn thấy đèn cửa và dây dẫn. Bục x=10…15 cao hơn đất 2 ô cho phép tập nhảy, không phạt khi hụt.
2. Quái bò tuần tra x=19…25. Có thể bắn trên đất hoặc nhảy qua. Bục x=28…33 và x=36…42 cùng cao độ tạo khoảng trống 3 ô.
3. Đặt công tắc trên cột x=46 ngang nòng súng khi đứng trên bục cuối. Đứng dưới đất bắn không tới. Dây dẫn sáng dần về cửa x=51 khi trúng. Bắn lại không đóng cửa.
4. Đi xuyên cửa tới đèn cuối x=60. Hiện thời gian và nút thử lại. Reset toàn bộ phòng khi thử lại. Chưa cần map thứ hai hay ghi file.

Quan sát lần đầu không hướng dẫn. Nếu người chơi cứ bắn từ dưới đất, chỉnh đường ngắm, chiều cao bục và ánh sáng trước khi thêm chữ. Nếu có thể đứng yên bắn hết mọi thứ, đổi địa hình và nhịp tấn công trước khi tăng HP.

## Hai ngón cái

- Trái giữ vùng trái/phải, trượt qua giữa để đổi hướng. Nhả về trung tính. Giữ hướng nhìn cuối khi dừng.
- Phải chạm nhảy hoặc giữ bắn liên thanh. Trượt từ bắn sang nhảy để nhảy một lần mà vẫn bắn đến khi nhả. Chạm nhảy riêng không tự bắn. Thử thêm chiều trượt từ nhảy sang bắn nếu người chơi cần.
- Mỗi ngón giữ vai trò từ khi chạm tới khi rời hoặc bị hủy. Nút chính thử 60 pt, vùng chạm tối thiểu 44 × 44 pt theo [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/buttons), nằm trong safe area. Không che đường đạn bằng ngón phải.
- Bắn ngang theo hướng nhìn. Cho phép lệch dọc khoảng 0,35 ô với mục tiêu gần đường đạn, ưu tiên giao điểm gần nhất còn nhìn thấy. Không tự quay lưng, không bắn qua tường. Thử bỏ hỗ trợ nếu người chơi không đoán được mục tiêu.
- MVP đổi súng bằng chạm biểu tượng vũ khí. Cổng cần đứng trong vùng và chạm biểu tượng tương tác. Vào lại vùng sau khi rời mới cho quay ngược. Có pause, thử lại theo quy tắc hồi sinh và chỉnh âm thanh.

## Thông số khởi đầu

| Thành phần | Giá trị thử | Mục đích |
|---|---|---|
| Chạy và nhảy | 7 ô/s, vận tốc lên 15 ô/s, trọng lực 36 ô/s² | Đỉnh khoảng 3,1 ô, tầm ngang lý tưởng 5,8 ô khi chạy đều. Chừa sai số cho tay người chơi |
| Dung sai | Cho nhảy tới 90 ms sau rời mép, nhớ lệnh nhảy sớm 110 ms trước tiếp đất | Mỗi lần chạm chỉ nhảy một lần, không nhảy kép |
| Người chơi | 5 HP, mất 1 HP/lần, miễn thương 0,8 s. Lõi cộng 1 HP tối đa một lần | Có thời gian thoát va chạm |
| Súng cơ bản | 1 sát thương mỗi 0,2 s, tầm 11 ô | Đạn tức thời, vô hạn, không nạp đạn |
| Xung ở MVP | 3 sát thương mỗi 0,8 s, tầm 7 ô, phá giáp | Mạnh ở phát đầu, sát thương duy trì thấp hơn súng cơ bản |
| Quái bò | 3 HP, báo hiệu 0,45 s rồi lao thẳng, nghỉ 1 s | Dạy nhảy tránh, không đẩy người chơi vào chuỗi mất máu |
| Lính canh ở MVP | 5 HP, báo hướng trước 0,7 s rồi phóng một viên chậm | Buộc chọn chỗ đứng. Không bắn từ ngoài khung nhìn |

## Hình và tiếng

- Pixel art công nghiệp phủ rêu. Nền xanh xám ít tương phản, dây điện màu hổ phách, đòn địch đỏ kèm hình tam giác và chuyển động. Dùng hình dạng và trạng thái sáng/tắt để vẫn hiểu khi tắt tiếng hoặc khó phân biệt màu.
- Lưới 16 px/ô. Nhân vật trên canvas 32 × 32 px với điểm neo giữa hai chân. Hộp va chạm thử 0,8 × 1,7 ô, độc lập phần súng. Một bộ hình quay phải rồi lật ngang. Nòng súng có điểm gắn riêng.
- Sau khi phòng thử đạt yêu cầu, vẽ một tư thế và một đoạn sàn trong Aseprite. Kiểm tra kích thước thật trên iPhone rồi làm đứng 4 frame, chạy 6, lên/rơi mỗi pha 1. Giật súng và chớp nòng tách khỏi chân để tránh nhân số tổ hợp. Thử 8–12 frame hình/giây, mô phỏng độc lập.
- Giữ bản vẽ và bản thu gốc trong `ArtSource/` ngoài app. Xuất PNG nền trong theo mẫu `runner_run_00.png` với [Aseprite](https://www.aseprite.org/docs/cli/), nhóm atlas theo tài nguyên dùng chung và từng khu. Soát đường nối tile, chân trượt, viền và điểm nòng trước khi nhân bản.
- Ưu tiên tiếng bắn, trúng đích, cảnh báo, bật điện và hồi phục. Tự thu hoặc tổng hợp hiệu ứng gốc, chỉnh bằng Audacity, lưu master WAV. Hạn chế tiếng bắn chồng nhau, ưu tiên cảnh báo. Thử một vòng ambient riêng cho trạm sau khi SFX rõ. Nhạc có thể hoãn.
- Với mỗi gói ngoài, lưu nguồn, người tạo, giấy phép, yêu cầu ghi công và quyền phân phối lại trước khi đưa vào repo. Với đầu ra AI, lưu công cụ và điều kiện sử dụng, soát tính nhất quán và nguồn tham chiếu. Không nhập sprite, âm thanh hoặc bố cục màn từ game tham khảo.
