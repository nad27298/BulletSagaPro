# U05 · Luồng màn hình chính

**Bản 01 · Đã duyệt cả bốn lựa chọn** — [Quyết định trong thiết kế](../../GAME_DESIGN.md#luồng-màn-hình-chính--u05-đã-duyệt) · [Sơ đồ và 12 bản phác tại thời điểm trình duyệt](luong-man-hinh.pdf). Các số dưới đây trùng với số trên bản phác. Trang 2 minh họa lúc đã qua 1-2, trang 3 lấy ví dụ 1-4 có mốc, trang 4 minh họa các sự kiện riêng ở 1-3 và 1-5.

![Sơ đồ điều hướng U05](so-do.png)

## Bốn lựa chọn đã duyệt

| Điểm quyết định | Phương án đã duyệt | Lý do |
|---|---|---|
| 1 · Mở game | Chỉ có một nút chính tùy tiến trình. Dùng **Bắt đầu 1-1**, **Tiếp tục · mã ải**, hoặc **Bản đồ** khi đã hết nội dung và không còn lượt dở. | Tránh nút Tiếp tục trỏ vào một lượt đã kết thúc. |
| 2 · Rời lượt | Từ Tạm dừng hoặc Hết HP, chọn Về bản đồ rồi xác nhận. **Rời lượt** bỏ mốc của lượt đó. **Ở lại** giữ nguyên màn trước. | Phân biệt chủ động bỏ lượt với đóng ứng dụng rồi mở lại. |
| 3 · Hồi sinh và thưởng | Khi hết HP, chờ chạm nút ghi rõ đích. Khi nhặt xung, chỉ thông báo trong trận. Kết quả 1-5 chờ bấm Về bản đồ. | Cho người chơi chọn nghỉ khi thua mà không ngắt nhịp mỗi lần nhặt đồ. |
| 4 · Âm thanh | Dùng chung một bảng từ Trang chính và Tạm dừng. Hai mức Hiệu ứng và Âm nền, thêm Tắt tất cả. Xong quay về nơi mở. | Chỉnh âm khi đang dừng không làm game chạy lại. Chỉ hiện Âm nền khi đã có âm nền. |

## Hành động và đường quay lại

| Màn | Thao tác chính | Quay lại hoặc ngoại lệ |
|---|---|---|
| 01 · Trang chính | Lần đầu vào 1-1. Nếu đã đóng ứng dụng, Tiếp tục khôi phục đầy HP ở mốc hợp lệ hoặc đầu ải, giữ tiến trình đã lưu. Cũng có thể mở 02 hoặc 06. | Sau khi bỏ lượt và còn nội dung, đề xuất vào ải đầu tiên đã mở nhưng chưa qua. Không khôi phục đạn, quái hay vị trí giữa cú nhảy. |
| 02–03 · Bản đồ | Chạm một ải để xem thông tin, sau đó chọn Vào ải hoặc Chơi lại. Đổi lựa chọn chưa làm mất mốc. | Trang chính → 01. Nếu có lượt lưu, đề xuất cho Tiếp tục khi chọn đúng ải dở. Nếu vào ải khác hoặc chơi lại từ đầu, cảnh báo bỏ mốc trước khi đổi. Hủy thì ở lại bản đồ. |
| 04 · Trong ải | Giữ [HUD U04](../U04/README.md). Pause → 05. Hết HP → 07. Nhận xung → 09. Đạt mục tiêu → 10 hoặc 11. | Nếu hết HP cùng lúc chạm cổng, ưu tiên hồi sinh. Khi mất active hoặc cửa sổ vuông/dọc, dừng và xóa thao tác. Khung không hợp lệ hiện hướng dẫn xoay hoặc mở rộng. |
| 05 · Tạm dừng | Tiếp tục giữ đúng vị trí và HP hiện tại, chỉ khi active và khung ngang hợp lệ. Thử lại dùng đích như 07. Âm thanh → 06. Về bản đồ → 08. | Không tự chạy lại sau gián đoạn, đóng tùy chọn hay mở rộng iPad. Đề xuất xác nhận trước khi Thử lại làm mất vị trí hiện tại. |
| 06 · Âm thanh | Chỉnh từng mức, Tắt tất cả hoặc Bật lại với mức trước đó. Các số 80% và 40% chỉ là ví dụ. | Xong → 01 hoặc 05. Lưu tùy chọn riêng, tôn trọng chế độ im lặng. Không phát lại tiếng trận đấu khi còn dừng. |
| 07 · Hết HP | Ải dài hoặc boss nhiều giai đoạn có mốc trong lượt → **Hồi sinh tại mốc**. Ải ngắn hoặc chưa có mốc → **Thử lại từ đầu ải**. | Về bản đồ → 08. Không quay lại trận với 0 HP. Giữ vũ khí và nâng cấp đã nhận. |
| 08 · Xác nhận rời | Rời lượt → bản đồ với quyền mở và thưởng đã ghi nhận. Nếu chưa có mốc, đổi lời cảnh báo thành “Lần sau bạn sẽ chơi từ đầu ải”. | Ở lại → 05 hoặc 07 theo nơi mở. Không tự hồi sinh. |
| 09 · Mô-đun xung | Ghi quyền sở hữu ngay khi nhặt ở 1-3. Đổi súng bằng biểu tượng U04. | Thông báo tự ẩn, vẫn ở 04. Giữ xung kể cả khi chưa qua ải. Không nhận lại khi chơi lại. |
| 10 · Cổng thường | 1-1 đến 1-4 ghi nhận hoàn thành, mở ải kế và thưởng một lần nếu có. Trong vùng cổng, chạm mới vào Tương tác để sang thẳng ải kế. | Có thể rời vùng trước khi chạm. Khi chuyển, khóa thao tác lặp. Đích lỗi thì giữ ải cũ và cho thử lại. Chỉ bỏ mốc lượt cũ sau khi chuyển thành công. |
| 11 · Kết quả 1-5 | Thắng mini boss lần đầu nhận lõi, hiện **HP tối đa 5 → 6**. Chơi lại hiện **Đã nhận lõi · HP tối đa 6**, không cộng thêm. | Về bản đồ → 12. Không có nút nhận lần hai. Cuối MVP chưa mở khu 02. |
| 12 · Bản đồ sau thưởng | Dùng lại 02. Người chơi tự chọn ải. Mẫu 1-2 minh họa lựa chọn sau khi chạm, không tự chọn hộ. Chơi lại từ đầu với xung và 6 HP tối đa. | Trang chính → 01. Chơi lại không khóa ngược các ải. |

### Phân biệt trạng thái trên bản đồ

- **Đã mở** có nút Vào ải. **Đã qua** có dấu chọn và nút Chơi lại. Viền sáng chỉ lựa chọn hiện tại, kể cả khi chọn xem ải khóa.
- **Đã phát hành nhưng khóa** vẫn hiện điều kiện. Ví dụ 1-4 cần qua 1-3. Không cho vào. Khi có thêm khu đã phát hành, dùng biểu tượng khóa và điều kiện thắng boss cuối khu trước.
- **Chưa phát hành** ẩn hoàn toàn. MVP chỉ vẽ 1-1 đến 1-5. Khi phát hành 1-6, người đã hoàn thành 1-5 có quyền vào. Không dùng mini boss 1-5 làm boss cuối khu.

### Khi bản lưu gặp lỗi

Chưa có bản lưu mới cho bắt đầu lần đầu. Nếu bản lưu hỏng, thử bản dự phòng và giữ bản lỗi. Nếu phiên bản mới hơn, báo không tương thích và ngừng ghi. Không tự tạo lượt đè lên dữ liệu lỗi. Nếu ghi thất bại, giữ thay đổi và cho thử lưu lại, không báo đã lưu. Đề xuất giữ màn hiện tại trước khi rời lượt nếu còn phần thưởng chưa ghi thành công.

### Phạm vi

Đối chiếu [tiến trình và phần thưởng](../../GAME_DESIGN.md#tiến-trình-đã-chốt), [vòng đời](../../ARCHITECTURE.md#vòng-đời-và-hiển-thị), [khu vực và ải](../../ARCHITECTURE.md#khu-vực-và-ải), [lưu offline](../../ARCHITECTURE.md#lưu-offline) và [U05](../../ROADMAP.md#uiux-design--art-direction). Bản phác tĩnh dùng [A3 nhỏ](../U03/a3-nho.png) và [ảnh HUD U04](../U04/iphone.png) làm nền chung. Cổng, vị trí vật phẩm và cảnh riêng từng ải chưa được dựng. Đây là bản duyệt điều hướng. Kích thước, màu trạng thái và thử thao tác trên máy còn cần kiểm chứng.
