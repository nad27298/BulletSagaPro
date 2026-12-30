# U03 · Hướng mỹ thuật khu 01

**Đã duyệt [A3, bản nhân vật nhỏ hơn](a3-nho.png)** — [Quyết định](../../GAME_DESIGN.md#hình-và-tiếng). Phần dưới giữ nội dung lúc trình duyệt.

**Cập nhật 30/12/2026** — Đã chốt dùng A3 làm nguồn hình cho game. Các giới hạn về quyền sử dụng ghi bên dưới không còn áp dụng, xem [Hình và tiếng](../../GAME_DESIGN.md#hình-và-tiếng).

**Bản 01.** Đề xuất **A — Trạm thủy điện phủ rêu**, với gờ sàn liền nét như B. Bánh tua-bin và nước rò cho thấy công năng cũ của trạm. Một đường điện hổ phách chạy qua lớp thép ẩm có thể dẫn mắt từ công tắc tới cổng trong ải 1-1. Đó cũng là lý do nên dành màu này cho phần có thể bật điện.

## Ba cách thể hiện cùng phòng F08

![Từ trên xuống là trạm thủy điện phủ rêu, cầu dẫn bằng gốm và hang thủy triều](so-sanh.png)

Cả ba dùng [ảnh F08 trên iPhone](../U01/phone.png) làm mẫu. Nhìn từ trái qua phải có bục lửng, nhân vật quay phải trước bậc đầu, hai mặt đáp ngang nhau và sàn liên tục dưới khe. Ẩn nút và chữ để đánh giá riêng hình nền và địa hình. Đây là tranh dựng lại, có sai lệch tỉ lệ và vị trí. Dùng ảnh gốc khi đo khoảng cách và vùng tay.

| Từ trên xuống | Bản sắc | Dự kiến khi chạy, nhảy và cuộn cảnh | Công sức tương đối cho 5 ải |
|---|---|---|---|
| **A · Trạm thủy điện phủ rêu** — pixel art | Tua-bin tròn sau những tấm thép vuông. Mảng rêu nhỏ làm nổi tuổi đời của trạm. | Mũ sáng và ba lô cho biết hướng. Gờ thép nổi trên mặt tối. Đinh tán dày có thể tạo cảm giác rung khi cuộn. Bỏ rêu nhô lên sàn bên trái. | **Vừa.** Dùng lại tấm giữa, hai đầu gờ, mối nối và ổ điện. Cần biến thể rêu và kiểm tra đường ráp tile. |
| **B · Cầu dẫn gốm** — mảng hình học phẳng | Gốm màu kem, bóng tím và cánh đo gió trong nắng khô. | Dễ xác định hai đầu bục nhất trong ba ảnh. Mặt cầu xa cũng sáng như nền đáp. Trời cam làm giảm độ nổi của dây điện. | **Thấp nhất với địa hình.** Ít họa tiết, đổi nhịp bằng hình khối. Cần thống nhất lại nét nhân vật với nền phẳng nếu chọn B. |
| **C · Hang thủy triều** — tranh màu bột | Vòm đá, nước tím và cụm sinh vật phát sáng. | Vành đá sáng đọc rõ khi đứng. Phản chiếu ngang dễ lẫn với mặt đáp khi rơi. Đốm sáng cạnh khe tranh sự chú ý với tín hiệu nhỏ. | **Cao nhất.** Cần nối nét cọ qua nhiều đoạn, tách lớp nước và căn lại ánh sáng khi đổi địa hình. |

Đánh giá từ ảnh tĩnh, có đối chiếu thời điểm [nhân vật đáp lên bục ở giây 2,35 trên iPad](../U01/wide.mp4). Chưa chạy ba hướng trong game. Nếu ưu tiên tốc độ sản xuất, B là phương án dự phòng. Nếu giữ [hướng hiện tại](../../GAME_DESIGN.md#hình-và-tiếng), A tận dụng được lưới pixel và ngôn ngữ tín hiệu sẵn có.

## Bảng mẫu đề nghị duyệt · A

![Trạm phủ rêu, bốn tư thế của thợ bảo trì, mẫu gờ thép và ổ điện, tám màu và ba pha báo nguy](bang-mau.png)

| Thành phần | Quy tắc đề xuất |
|---|---|
| Dáng nhân vật | Thợ bảo trì mặc áo ngọc, mũ ngà, kính xanh sáng phía trước và ba lô vuông phía sau. Đổi kính cam trong ảnh so sánh sang xanh để tách khỏi mạch điện. Đứng vững, chạy sải chân, lên co gối, rơi đưa một chân xuống. Khi thu về 32 × 32 px, ưu tiên giữ kính, khoảng hở hai chân và hướng nòng. |
| Địa hình | Mỗi ô 16 px. Thử gờ thép sáng 1–2 px chạy liền tới hai góc, mặt đứng tối, rêu chỉ bám dưới gờ. Không cho chi tiết trang trí lấp khe 3 ô. Ổ điện vuông có lõi thay đổi độ sáng khi kích hoạt. |
| Phân lớp | Xa là sương và tua-bin mờ. Lớp giữa gồm ống, dây võng và nước rò. Lớp chơi có nét góc rõ nhất. Hạ tương phản cạnh ngang trên vách phải của bảng mẫu vì trông giống một bục thứ ba. |
| Ánh sáng | Ánh lạnh từ trên phải, dịu sau lưng nhân vật. Mạch điện tắt có vỏ tối, khi bật sáng tuần tự về phía cổng. Bỏ chấm cam trang trí trên nòng trong bản vẽ thật để tránh nhầm với công tắc. |
| Báo nguy | Ba hình bên dưới là ba pha của một tín hiệu. Tam giác viền tối → sáng dấu chấm than → bật hai tia ngắn. Đặt tại nguồn đòn, tránh phủ chân và gờ đáp. Giữ hình và chuyển động khi tắt âm hoặc mất màu. Chưa quy định thời lượng hay loại đòn. |

**Tám màu thử**, theo thứ tự từ trái sang phải. Mã màu là giá trị đề xuất để vẽ lại.

| Mực | Nền | Thép | Rêu | Áo | Mũ | Điện | Nguy hiểm |
|---|---|---|---|---|---|---|---|
| `#0C1422` | `#435F79` | `#A9BFD1` | `#8C953F` | `#55C4B7` | `#FAE7CA` | `#FFB642` | `#DE5248` |

### Giới hạn duyệt

- [U01](../U01/README.md) và [U02](../U02/README.md) đặt ra ba vấn đề. Bảng này xử lý phần mỹ thuật của P2. P1, phần P2 bị ngón che và P3 vẫn cần kiểm tra với HUD thật trên khung hẹp và rộng. Không suy ra nút đã hết che nhân vật từ tranh ẩn HUD.
- Các tư thế minh họa chưa phải sprite đồng bộ điểm neo. Khi vẽ thật cần giữ neo giữa chân, kiểm tra điểm nòng riêng, làm rõ đế giày lúc đáp. Chưa xác nhận cảnh báo đủ rõ giữa đạn và chớp nòng cho đến T02.
- Nguồn hình là ảnh F08 của dự án và OpenAI ImageGen tích hợp. Ảnh so sánh dùng F08, bảng mẫu dùng thêm hàng A. Chỉ dùng để duyệt nội bộ. Chưa xác minh điều kiện phân phối riêng cho hai ảnh. Không nhập vào app hay dùng trực tiếp làm atlas.

**Quyết định** — Đã chọn hướng A, bản A3 với nhân vật nhỏ hơn. B và C không chọn.

## A2 · Trạm phủ rêu với nét pixel mịn hơn · Không chọn, phát triển tiếp thành A3

![A2 với thép xanh đậm, rêu tươi và ánh sáng qua mái trạm](a2.png)

Giữ cảnh và nhân vật A. Thay các đốm gỉ nhỏ bằng mảng thép lớn, khe thông gió và đường ghép có chủ ý. Viền sáng mảnh làm rõ mặt đáp. Ánh xanh qua mái và sương nước tạo chiều sâu. So với A, rêu tươi và nguồn sáng mạnh hơn nên cần giảm độ sáng ở miệng thác và gờ tường phải để chúng không giống mặt sàn.

Ảnh chỉ minh họa hướng thị giác. Ưu tiên thử thay đổi màu, ánh sáng và mật độ họa tiết trên lưới hiện tại. Nếu nhân vật vẫn thô ở kích thước chơi, có thể so sánh bản vẽ 64 × 64 px với 32 × 32 px ở cùng chiều cao hiển thị. Tăng số pixel đòi hỏi vẽ lại và kiểm tra từng tư thế. Chưa đổi kích thước sprite, va chạm hay lưới thế giới.

Nguồn A2 là OpenAI ImageGen tích hợp, dùng bang-mau.png và ảnh F08 của dự án. Cùng giới hạn sử dụng như bản 01.

## A3 · Nắng qua mái trạm · Đã duyệt bản nhỏ hơn

![A3 với nắng vàng trên nền xanh lạnh](a3.png)

[So với A2](a2.png), mũ có sọc xanh và tai nghe, vai có giáp, ba lô tròn có hai vạch pin. Nắng xiên qua mái tạo viền sáng quanh mũ, tua-bin và mép thép. Nền thác tối hơn. Cần tiết chế phản sáng vàng trên sàn để ổ điện hổ phách vẫn là điểm tương tác dễ nhận ra.

[Bản thử nhân vật nhỏ hơn](a3-nho.png) giữ rõ khoảng giữa hai chân và hướng súng. Chiều cao ước lượng theo ảnh giảm từ 19% xuống 17% khung, vẫn lớn hơn 14% ở A2. Khi so sánh độ rõ cần tính đến chênh lệch này. Đề xuất giữ ánh sáng A3, ưu tiên sọc mũ và hình ba lô khi thu nhỏ, giản lược khóa đai và khớp giáp.

Hai ảnh concept do OpenAI ImageGen tích hợp tạo từ A2, bản nhỏ dùng thêm A3. Cùng giới hạn sử dụng như bản 01. Chưa thay đổi tỉ lệ nhân vật trong game hay chốt hướng mỹ thuật.
