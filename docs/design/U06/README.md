# U06 · Hệ thống UI dùng chung

**Bản 01 · Đã duyệt, phần nhìn được [U09](../U09/README.md) thay** — [Quyết định](../../GAME_DESIGN.md#hệ-thống-ui-dùng-chung) · [PDF bốn trang](he-thong-ui.pdf) · [Màu và chữ](mau-1.png) · [HUD](mau-2.png) · [Trạng thái](mau-3.png) · [Cảnh báo](mau-4.png)

Bộ mẫu dựa trên [A3 nhỏ](../U03/a3-nho.png), [bố trí U04](../U04/README.md) và [luồng U05](../U05/README.md). Giữ các quyết định trong [thiết kế](../../GAME_DESIGN.md). Chữ, cách nhấn nút, ký hiệu chọn và diễn biến cảnh báo dưới đây là đề xuất U06. Hình nền dùng lại nguyên mẫu nên có thể thấy kiểu nút cũ. Xem các mẫu tách riêng để duyệt trạng thái mới.

## Màu và chữ

| Vai trò | Màu đề xuất | Cách dùng |
|---|---|---|
| Nền và bảng | Mực `#091724`, thép `#122C3B` | Dùng nền đặc sau chữ, chừa hình ảnh A3 cho vùng chơi. |
| Nội dung | Ngà `#F5F6E9`, xám `#BCCFD9`, viền `#63879A` | Ngà cho chữ chính, xám cho mô tả và lý do khóa. Viền tách ô HP rỗng và ranh giới nút. |
| Hành động chính | Ngọc `#72EAD7` | HP, hướng, Nhảy, Tiếp tục, Ở lại. Nút sáng dùng chữ mực. |
| Hành động cần chú ý | Hổ phách `#FFC661` | Bắn, Tương tác, ải đang xem, Rời lượt. Luôn kèm hình hoặc chữ cụ thể. |
| Đòn địch | San hô `#FF665A` trên lõi `#260F1B` | Tam giác và dấu !, có viền ngoài tối. Tránh dùng hình này cho thưởng hoặc rơ-le. |

Tỉ lệ tương phản tính từ độ chói tương đối sRGB của các cặp màu đặc. Chữ ngà và xám trên thép lần lượt 13,28 và 9,02 trên 1. Chữ mực trên ngọc và hổ phách lần lượt 12,47 và 11,64 trên 1. Viền trên thép đạt 3,77 trên 1. Chưa đo nền động hay lớp trong suốt.

- Chữ hệ thống iOS có dấu tiếng Việt. Bản PDF dùng Arial và Arial Bold để minh họa. Cỡ chữ / chiều cao dòng tính bằng pt. Tiêu đề đậm 28/34, thông báo đậm 20/26, nút đậm 17/22, nội dung thường 16/22, nhãn HUD đậm 12/16 đi cùng biểu tượng.
- Khi hẹp, cho phép nội dung xuống dòng và xếp nút hộp thoại theo chiều dọc. Giữ đủ dấu ở “Đã mở mô-đun xung” và “Thử lại từ đầu ải”. Không thu nhỏ vùng chạm để vừa chữ.
- Khoảng cách 4 pt giữa hình và nhãn, 8 pt giữa vùng Nhảy và Bắn, 12 pt giữa hai nút hộp thoại, lề nhóm 16 pt và bảng 24 pt.

## Thành phần và hành vi

![Trạng thái thường, nhấn, chọn và vô hiệu hóa](mau-3.png)

| Thành phần | Vùng chạm | Phản hồi |
|---|---|---|
| HP | Chỉ hiển thị | Dấu cộng và 5 ô, tăng lên 6 sau lõi đầu tiên. Giữ viền ô trống. Khi hết HP, chờ chọn hồi sinh theo U05. |
| ◀ và ▶ | Liền 144 × 68 pt | Tô đặc phía đang giữ, thêm vạch trong. Trượt đổi hướng, nhả về trung tính. Nét đứt trong bảng chỉ là chú thích. |
| Nhảy và Bắn | Mặt 60 × 60 pt, chạm 68 × 68 pt, tâm cách 76 pt | Giữ Bắn rồi trượt trái sang Nhảy. Giữ phản hồi Bắn trong khi nhảy một lần. Muốn lặp phải trở về Bắn rồi trượt lại. Chạm riêng Nhảy không bắn. |
| Tạm dừng, Đổi súng, Tương tác | 48 × 48 pt | Hai vạch dọc, súng có mũi tên, mũi tên qua cửa. Đổi súng cập nhật hình vũ khí hiện tại. Ẩn Tương tác ngoài vùng cổng. Chỉ chạm mới được vào cổng. |
| Nút menu và hộp thoại | Cao ít nhất 48 pt, rộng tối thiểu 44 pt | Nhấn đổi nền và hiện vạch trong, nhả bỏ vạch. Không để nút tức thời ở trạng thái đã chọn. Rời lượt có cảnh báo bỏ mốc, Ở lại là lựa chọn an toàn. |
| Ải trên bản đồ | Mẫu 66 × 60 pt | Viền kép và hình thoi cho ải đang xem. Dấu ✓ và chữ Đã qua cho ải hoàn thành. Ải khóa vẫn xem được điều kiện, chỉ vô hiệu hóa nút vào ải. Nếu chọn ải khóa giữ cả viền chọn và ổ khóa. Nội dung chưa phát hành ẩn. |
| Âm thanh | Thanh kéo cao tối thiểu 44 pt, nút cao 48 pt | Hiện phần trăm. Đề xuất khi tắt tất cả thì khóa thanh kéo, giữ mức cũ, hiện Đã tắt và Bật lại. Ẩn Âm nền nếu chưa có. Xong trở về đúng màn trước, không tự tiếp tục trận. |
| Thông báo | Không nhận chạm | Xung hiện ngắn trong trận, không che hai cụm tay. Kết quả 1-5 ghi rõ 5 → 6 HP tối đa lần đầu, lần sau ghi đã nhận và giữ 6 HP. |

Mọi vùng chạm nằm trong safe area, tối thiểu 44 × 44 pt. Khi camera cuộn, giữ HUD cố định. Khi cửa sổ đổi cỡ, đo lại khoảng trống và tránh cụm hệ thống iPad. Giữ khoảng hở giữa hai tay và không dịch tâm Nhảy, Bắn khi ẩn Tương tác. Đối chiếu [iPhone](../U04/iphone.png), [iPad hẹp](../U04/ipad-hep.png) và [iPad rộng](../U04/ipad.png).

## Tín hiệu không phụ thuộc màu hoặc âm thanh

![Ba pha báo đòn, bản màu và đơn sắc](mau-4.png)

- Đòn địch có tam giác và dấu ! ngay từ pha đầu. Tia mở ra rồi thu vào. Khi giảm chuyển động, giữ hình và thay đổi độ dày viền. Ưu tiên cảnh báo nếu trùng thông báo thưởng. Không che nòng súng, mắt hoặc điểm đáp.
- Điện bật dùng dây liền sáng và lõi vuông đặc. Điện tắt giữ vỏ, lõi rỗng. Người chơi có thể phân biệt rơ-le với cảnh báo nhờ hình học.
- Mẫu đơn sắc minh họa khả năng phân biệt bằng hình. Chưa mô phỏng từng dạng rối loạn sắc giác, chưa thử người dùng hoặc chạy game. Tại T02 cần kiểm tra thời gian báo đòn khi tắt tiếng và có chớp nòng. Tại U08 cần đối chiếu kích thước thật, dấu tiếng Việt và cửa sổ iPad.

**Đã duyệt** bộ màu, chữ, khoảng cách, quy tắc trạng thái và cảnh báo trong bốn trang. Thời lượng hiệu ứng và thay đổi camera vẫn để mở.
