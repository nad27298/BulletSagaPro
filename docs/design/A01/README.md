# A01 · Thiết kế khu 01

**Bản 01 · Đã duyệt, 31/12/2026.** Chưa sửa mã. Số quái và thưởng theo [D04](../../GAME_DESIGN.md#d04--linh-kiện-và-nâng-cấp).

Khu **Trạm thủy điện** đi theo dòng nước: lấy nước → quay tua-bin → cấp điện → xả tràn → máy phát. Mỗi ải thêm đúng một điều mới.

| Ải | Tên | Rộng × cao | Điều mới | Quái | Mở lối ra |
|---|---|---|---|---|---|
| 1-1 | Cửa lấy nước | 64 × 14 | Chạy, nhảy, bắn | 1 quái bò | Bắn công tắc |
| 1-2 | Gian tua-bin | 80 × 14 | **Lính canh lần đầu** | 1 quái bò, 1 Lính canh | Hạ cả hai |
| 1-3 | Giếng cáp | 68 × 18 | Nhảy hai lần, xung | 1 quái bò, 1 Lính canh | Xung phá rơ-le bọc giáp |
| 1-4 | Đập tràn | 106 × 20 | Phối hợp, checkpoint | 2 quái bò, 1 Lính canh | Bắn rơ-le thường khi đang bị tấn công |
| 1-5 | Buồng máy phát | 42 × 16 | Mini boss | Mini boss | Thắng là xong ải |

Trước boss có 8 quái, tức 40 linh kiện, thêm cầu chì và tụ điện là 50. Boss cho 20.

## Quyết định đã duyệt

Chủ dự án duyệt cả sáu điểm ngày 31/12/2026.

1. **1-1 giữ nguyên địa hình đã thử ở T02, chỉ thêm bục cầu chì.** Đây là ải dạy chơi và đã được chấm là vừa.
2. **Lính canh có mặt ở 1-2, 1-3 và 1-4, mỗi ải một con.** Gặp một lần cho quen, rồi gặp lại trong tình huống khó hơn.
3. **Rơi ở 1-4 không mất máu.** Chỉ mất thời gian leo lại và gặp quái bò bên dưới. Không thêm hố chết hoặc sàn điện.
4. **Thắng 1-5 là xong ải, không có cổng.** Khớp màn kết quả U10-10.
5. **Chấp nhận ải có thể ngắn hơn mức 2–5 phút.** Đo ở T04 và T03 rồi mới xét kéo dài.
6. **Tên năm ải** như bảng trên.

## Tầm nhảy ở 8,5 ô/s

Tính từ mã hiện tại: lên 15 ô/s, trọng lực 36 ô/s². Cú hai lên 12 ô/s theo D04. Khoảng cách là quãng tâm người đi được khi giữ hướng.

| Đáp cao hơn chỗ nhảy | Một lần | Hai lần, bấm ở đỉnh | Hai lần, bấm muộn nhất |
|---:|---:|---:|---:|
| −4 ô | 8,9 | 12,4 | 14,9 |
| 0 | 7,1 | 10,9 | 12,8 |
| +1 | 6,5 | 10,4 | 12,1 |
| +2 | 5,7 | 9,9 | 11,4 |
| +3 | 4,3 | 9,3 | 10,5 |
| +4 | Không tới | 8,5 | 9,4 |
| +5 | Không tới | 7,1 | 7,4 |
| **Cao nhất** | **3,125** | **5,125** | 5,125 |

Khe hở giữa hai mép bục có thể rộng hơn số trong bảng tối đa 1 ô, vì thân người rộng 1 ô. Khi đặt bục, tôi giữ mức thoải mái hơn:

- **Đường chính một lần nhảy:** lên tối đa 2 ô, khe tối đa 5 ô.
- **Đường chính có giày:** lên tối đa 4 ô, khe tối đa 7 ô nếu cùng độ cao.
- **Chỗ cần giày:** cao hơn mọi chỗ đứng gần đó ít nhất 4 ô.
- **Đường phụ:** khe tới 8 ô.

## Quy ước

- Tọa độ theo ô, gốc dưới trái. Bục ghi `x, y, rộng, cao`. Mọi ải có sàn y = 0…2 và tường dày 1 ô hai bên. Bục là khối đặc, không nhảy xuyên từ dưới lên.
- Tọa độ quái là vùng tuần tra. Quái bò luôn ở y = 2 và cần thêm 6 ô sàn phẳng mỗi bên, hoặc một khối chặn, vì cú lao đi tới 6 ô.
- ID vật chỉ duy nhất trong một ải, như `crawler-01` hiện nay. Kho lưu dùng chung cho mọi ải, nên `collectedItemIDs` phải ghi kèm ải: `a01-s02/crawler-01`. Nếu không, nhặt ở 1-1 sẽ làm mất mức 5 linh kiện ở các ải sau.
- ID quyền: giày `upgrade-boots`, lõi `upgrade-core`, xung `weapon-pulse`.

**Lính canh, giả định để đặt map, C10 chốt lại:** đứng yên, thân 1 × 1,5 ô, thấy người cùng độ cao trong 10 ô và không bị che. Báo 0,7 giây rồi bắn ngang một viên 5 ô/s, cao 0,8 ô so với chân. Đứng tại chỗ nhảy qua viên đạn có khoảng 0,4 giây để bấm. Súng thường bắn xa 11 ô nên có một chỗ đứng an toàn hẹp, dành cho người chịu tìm.

## 1-1 · Cửa lấy nước

![Sơ đồ 1-1](1-1.png)

- **Nhịp:** thấy cầu chì ngay chỗ xuất phát → bục P1 → quái bò → hai bục có khe 3 ô → đứng trên P3 bắn công tắc → qua cửa, lên cổng.
- **Bục:** P1 `10, 2, 5, 2` · P2 `28, 2, 5, 2` · P3 `36, 2, 6, 2` · P4 `48, 2, 5, 2` · P5 `55, 2, 8, 4` · **P6 mới** `4, 7, 3, 1`.
- **Vật:** `crawler-01` x = 19…25 · `switch-exit` `46, 4.5, 1, 1` · `door-exit` `51, 4, 1, 10` · `gate-exit` `59, 6, 4, 8` · đèn cửa (12, 8) · xuất phát (3, 2). Tất cả như mã hiện tại.
- **Vật phẩm:** `item-fuse` tại (5,5; 8). Từ P1 phải lên 4 ô: một lần nhảy hụt gần 0,9 ô, có giày thì dư 1,1 ô.
- **Checkpoint:** không.

## 1-2 · Gian tua-bin

![Sơ đồ 1-2](1-2.png)

- **Nhịp:** leo ba bậc → từ P3 xuống sân → chọn chỗ đứng: trên P4 tránh được quái bò nhưng nằm trong đường đạn, dưới đất thì ngược lại → hạ cả hai, cửa mở.
- **Bục:** P1 `8, 2, 4, 2` · P2 `15, 2, 5, 3` · P2b `20, 2, 4, 2` · P3 `24, 2, 6, 5` · P4 `42, 3, 5, 1` · P5 `52, 2, 6, 2`. P2b đỡ người nhảy hụt để không kẹt giữa hai khối.
- **Vật:** `crawler-01` x = 40…48 · **`guard-01` tại (54,5; 4), nhìn trái** · `door-exit` `64, 2, 1, 12` · `gate-exit` `74, 2, 5, 12` · đèn cửa (37, 8), nên có hai bóng cho hai quái.
- **Vật phẩm:** giày, nhận khi qua cổng lần đầu, không đặt trong map.
- **Checkpoint:** không, từ đầu ải tới sân đấu chỉ hơn 30 ô.

## 1-3 · Giếng cáp

![Sơ đồ 1-3](1-3.png)

- **Nhịp:** P1 cao 4 ô bắt dùng giày ngay → gặp rơ-le bọc giáp và cửa đóng, súng thường không phá được → dây cáp dẫn ngược lên P2 → nấp sau P4, qua Lính canh, nhặt xung → rơi xuống ngay cạnh rơ-le và phá.
- **Bục:** P1 `9, 2, 4, 4` · P2 `19, 5, 4, 1` · P3 `26, 9, 19, 1` · P4 `31, 10, 1, 1` (chỗ nấp) · P5 `57, 2, 10, 4`.
- **Vật:** `crawler-01` x = 30…38 · **`guard-01` tại (40, 10), nhìn trái** · `relay-exit` bọc giáp `48, 2.5, 1, 1` · `door-exit` `51, 2, 1, 16` · `gate-exit` `62, 6, 5, 12` · đèn cửa (16, 8).
- **Vật phẩm:** `item-pulse` tại (43,5; 10). Đã có xung thì món này không hiện, đi thẳng tới rơ-le được.
- **Checkpoint:** không. Xung lưu ngay khi nhặt nên hết HP không phải lấy lại.

## 1-4 · Đập tràn

![Sơ đồ 1-4](1-4.png)

- **Nhịp:** bốn bục qua dòng xả, quái bò chờ bên dưới → lên P5, chọn đi đường phụ hoặc tiếp tục → checkpoint → sân đấu → bắn rơ-le khi Lính canh còn đang bắn → cổng.
- **Bục chính:** P1 `8, 5, 4, 1` · P2 `17, 5, 4, 1` · P3 `26, 5, 4, 1` · P4 `35, 5, 4, 1` · P5 `44, 2, 10, 8` · P5b `54, 2, 3, 4` · P9 `68, 5, 5, 1` · P10 `80, 2, 6, 4`.
- **Đường phụ:** P6 `35, 11, 3, 1` · P7 `24, 11, 3, 1` · P8 `11, 12, 5, 1`. Khe P6–P7 và P7–P8 đều 8 ô. Rơi thì xuống lại đoạn đầu và leo lại được.
- **Vật:** `crawler-01` x = 20…28 · `crawler-02` x = 66…74 · **`guard-01` tại (82, 6), nhìn trái** · `relay-exit` không giáp `77, 9.5, 1, 1` · `door-exit` `90, 2, 1, 18` · `gate-exit` `100, 2, 5, 18` · đèn cửa (60, 10).
- **Vật phẩm:** `item-capacitor` tại (13, 13).
- **Checkpoint:** `checkpoint-01` vùng `50, 10, 2, 8`, hồi sinh tại (51, 10). Mốc nằm sau ngã rẽ nên tụ điện lấy trước đó được giữ. Mốc chỉ ghi lần chạm đầu, nên ai chạm mốc rồi mới quay lại lấy tụ điện và hết HP thì phải lấy lại.

**Sân đấu x = 57…86 giải được bằng cả hai súng:**

| Cách | Làm gì | Đổi lại |
|---|---|---|
| Liên thanh, giữ khoảng cách | Bắn quái bò từ xa. Lên P9 đấu với Lính canh ở 8,5–11 ô | Phải nhảy né đạn |
| Xung, áp sát | Hạ quái bò một phát, đi dưới P9 ngoài đường đạn, tới chân P10 nhảy lên bắn hai phát | Phải chờ 0,8 giây giữa hai phát ở cự ly gần |

Hạ Lính canh 5 HP mất 0,8 giây tính từ phát đầu với cả hai súng cấp 1, nên khác nhau ở vị trí chứ không ở sức mạnh. Rơ-le nằm cao hơn đường đạn: đứng trên P9 nhảy lên bắn vừa bật rơ-le vừa né đạn. Một lần nhảy ở trong tầm khoảng 18 bước, dài hơn nhịp súng 12 bước nên giữ Bắn là trúng.

## 1-5 · Buồng máy phát

![Sơ đồ 1-5](1-5.png)

- **Chốt ở A01:** hành lang x = 1…13, sân x = 13…41 phẳng hoàn toàn. Hai bục P1 `17, 5, 4, 1` và P2 `33, 5, 4, 1` cần giày. Dưới bục hở 3 ô. `boss-01` tại x = 28,5, khung 3 × 3 ô trên hình chỉ là chỗ giữ.
- **Vật phẩm:** lõi, cấp khi thắng lần đầu. Không checkpoint, vì hồi sinh cách boss chỉ hơn 20 ô.
- **Để B01:** cỡ thật, máu, đòn, cảnh báo, và việc boss bắt đầu lúc nào. Sân rộng hơn khung nhìn của cửa sổ hẹp (khoảng 14 ô), nên đòn từ ngoài khung phải có cảnh báo thấy được.

## Bộ tile

Cả khu dùng chung bộ ART01: `floor_cap` và bốn tấm `panel_*`. Cần thêm mặt dưới cho bục mỏng 1 ô, rồi mỗi ải một nhóm trang trí không va chạm. Hổ phách chỉ dùng cho mạch điện.

| Ải | Trang trí riêng | Nền |
|---|---|---|
| 1-1 | Lưới chắn rác, vệt nước, rêu | Nắng qua mái, thác xa |
| 1-2 | Vỏ tua-bin, bu-lông, lan can | Hàng tua-bin quay chậm |
| 1-3 | Máng cáp, sứ cách điện, tủ rơ-le | Giếng tối, ít nắng |
| 1-4 | Miệng ống xả, bê tông ướt | Thác nước gần |
| 1-5 | Vòng stato, đèn cảnh báo tắt | Máy phát lớn sau sân đấu |

## Khả năng qua khu với 5 HP, súng cấp 1

Mỗi ải bắt đầu đầy HP. Không ải nào có quá 3 quái, và 1-4 có checkpoint trước nhóm 2 quái. Rơi không mất máu. Không cửa nào cần cấp súng hay giáp. Đây là lập luận từ thiết kế, **chưa phải kết quả chơi thử**. Riêng boss phụ thuộc B01.

## Đã kiểm và chưa kiểm

Tôi viết lại phần di chuyển của `PlayerBody` trong một script tạm ngoài repo, rồi thử các cú nhảy từ mọi mặt đứng:

- 1-1 và 1-2 tới cổng bằng một lần nhảy khi cửa đã mở. Cửa đóng thì không tới được, kể cả có giày.
- 1-3 và 1-4 không qua được nếu thiếu giày, và có giày thì tới được mọi chỗ cần tới.
- Không thấy chỗ kẹt nào ở 1-1 đến 1-4 khi có đúng khả năng của ải đó.
- Các cú nhảy chính có ít nhất 24 bước bấm hợp lệ, tức 0,4 giây.
- Cầu chì không với tới bằng một lần nhảy.
- Vùng lao của mọi quái bò không có hố.

Chưa kiểm: trận đánh, độ khó, thời lượng, camera, HUD có che cầu chì ở góc trên trái không, và cảm giác trên máy.

## Việc các mã sau cần biết

| Mã | Điều cần |
|---|---|
| C09 | Danh sách quái theo ID. Mọi quái bò ở `groundY`, chưa cần độ cao riêng |
| P01–P03 | `collectedItemIDs` ghi kèm ID ải |
| C10 | Vị trí có độ cao riêng, xét vật che đường nhìn, chốt các số giả định ở trên |
| A01-S02 | Cửa mở khi hạ hết quái. `LevelMap` hiện bắt buộc có công tắc |
| C06 | Rơ-le bọc giáp, `item-pulse` |
| C08 | Bấm cú hai quá sớm sẽ thấp hơn, vì vận tốc đặt về 12 khi đang lên nhanh hơn. Cần quyết định bấm sát đất là cú hai hay nhớ cho lần chạm đất. Giữ nhớ lệnh 110 ms như hiện nay thì hai luật này xung đột |
| P07, A01-S05 | Kết thúc ải không qua cổng. `LevelMap` hiện bắt buộc có cổng, công tắc và cửa |

## Sau 1-5, chỉ là ý tưởng

- **1-6 đến 1-10:** xuống hầm ngập, bơm nước để đổi mực nước và mở lối.
- **1-11 đến 1-15:** lên thân đập ngoài trời, gió đẩy và bục di động.
- **1-16 đến 1-20:** trạm truyền tải, nối lại các mạch đã học, boss cuối khu.
