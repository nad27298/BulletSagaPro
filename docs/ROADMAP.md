# Roadmap BulletSagaPro

**Một mã = một luồng chat = một kết quả có thể review.** Các tiêu đề nhóm chỉ để tra cứu. Mặc định làm theo thứ tự bảng. Chỉ làm mã được giao và dừng sau bàn giao. Có thể mở thẳng dòng bằng `rg -F '| F01 |' docs/ROADMAP.md`.

- Mọi dòng chưa đánh dấu đều chưa bắt đầu. Xem cuối `HANDOFF.md` ở root để lấy mã và prompt mở chat tiếp theo.
- Trạng thái ghi cạnh tên việc khi thay đổi. Dùng “đang làm”, “chờ duyệt”, “chờ thử máy”, “bị chặn” hoặc “xong”. Chỉ ghi xong khi có bằng chứng đáp ứng cột cuối. Việc đang dở và bằng chứng còn thiếu để trong HANDOFF local.
- Mã tài liệu hoặc plan chỉ viết quyết định, phạm vi và tiêu chí cần thiết vào đúng tài liệu gốc. Khi kế hoạch cần dùng qua nhiều phiên, lưu ngắn gọn cạnh nhóm việc. Không tạo file cho từng chat.
- Nếu một mã cần hai kết quả có thể duyệt độc lập, tách trước khi triển khai, ví dụ F03a và F03b. Giữ mã cũ để tra cứu. Không tự triển khai mã mới. Chỉ thêm chi tiết cho chặng sắp làm.

## Từ template tới phòng chơi

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| D01 | Thiết kế và roadmap · xong | Quy tắc vượt ải, công nghệ và phạm vi MVP đã ghi nhận |
| D02 | Lập plan khung chơi | Đối chiếu App, ContentView, Persistence và project.pbxproj. Ghi phạm vi F01–F03, quyết định còn mở và ca thử vào mục dưới. Chưa sửa app |
| F01 | Nhúng SpriteView | Mở app thấy một phòng tĩnh có sàn và nhân vật mẫu. SwiftUI vẽ lại không tạo scene mới. Giữ store và model cũ |
| F02 | Khung nhìn và hướng | Khung ngang hợp lệ hiển thị đúng phòng khi đổi kích thước theo phương án đã duyệt. Chưa làm camera bám |
| F03 | Pause và tiếp tục | Mất active thì dừng, trở lại cần bấm tiếp tục. Không tự bỏ pause hoặc nhảy thời gian |
| F04 | Bước mô phỏng | Thời gian tiến theo bước cố định, giới hạn khi giật và reset mốc khi resume |
| F05 | Nhận đa chạm | Hiển thị trạng thái trái/phải, nhảy và bắn. Hủy chạm hoặc pause không giữ lệnh cũ |
| F06 | Chạy và va chạm ngang | Đổi hướng, nhả để dừng, không xuyên tường |
| F07 | Nhảy và tiếp đất | Nhảy lên bục, rơi khỏi mép, chạm trần. Giữ nút không nhảy kép |
| F08 | Camera bám | Bám người chơi, dừng ở biên, HUD đứng yên |

### Đầu vào D02

Đề xuất iPhone ngang hai chiều, giữ iPad và tạm dừng khi khung dọc. Xác nhận phạm vi gỡ kết nối Core Data mẫu khi thay màn đầu. Giữ iOS 18.0 ở app target. Chưa duyệt xóa model hay dữ liệu. Tham chiếu [vòng đời](ARCHITECTURE.md#vòng-đời-và-hiển-thị). D02 kết thúc ở kế hoạch, F01 cần yêu cầu triển khai riêng.

## Prototype · một phòng

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| C01 | Súng cơ bản | Giữ bắn đúng nhịp, trúng bia gần nhất, tường chắn đạn |
| FX01 | Hiệu ứng bắn dùng chung | Chớp nòng theo hướng súng, tự dọn khi kết thúc. Không thay sát thương |
| C02 | Quái bò | Tuần tra, báo đòn, lao và nghỉ trong giới hạn phòng |
| C03 | Máu quái | Nhận sát thương và bị loại đúng một lần |
| C04 | Máu người chơi | Mất máu có thời gian miễn thương, hết máu chơi lại từ đầu phòng |
| FX02 | Phản hồi trúng đòn | Người và quái cùng dùng hiệu ứng, không còn hiệu ứng cũ sau reset |
| C05 | Công tắc và cửa | Bắn trúng mở cửa một lần. Bắn lại không đóng |
| T01 | Ghép phòng thử | Chơi hết [phòng mẫu](GAME_DESIGN.md#phòng-thử-đầu-tiên) rồi reset. Chưa save hoặc chuyển ải |
| T02 | Đánh giá prototype | Ghi kết quả thử hai ngón, nhảy khoảng 3 ô, hiểu công tắc và lỗi cần sửa. Thiếu dữ liệu máy thì ghi chờ thử |

## Hệ thống dùng chung cho MVP

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| D03 | Plan dữ liệu ải | Chốt một ví dụ 1-1, ID, điều kiện mở, checkpoint, thưởng và cách đọc map. Không viết importer tổng quát |
| W01 | Đọc một map | Dựng lại phòng từ dữ liệu. Báo được lỗi spawn hoặc ID sai |
| W02 | Tiến trình | Qua ải mở ải kế, chơi lại không nhân thưởng. Chỉ boss cuối khu mở khu kế |
| W03 | Cổng chuyển ải | Hai phòng mẫu nối được, chạm liên tiếp chỉ chuyển một lần. Đích lỗi giữ phòng cũ |
| W04 | Bản đồ | Chọn lại ải đã mở, khu bị khóa vẫn hiện, khu chưa phát hành ẩn. Dùng dữ liệu mẫu để kiểm tra đủ ba trạng thái |
| W05 | Checkpoint | Chết ở ải dài hồi sinh đúng mốc. Chơi lại hoặc đổi ải xóa mốc của lượt cũ |
| W06 | Lưu và tiếp tục | Đóng mở app giữ tiến trình và quyền đã mở. Không lưu node |
| W07 | Phục hồi save | File hỏng có đường phục hồi, schema mới hơn không bị ghi đè |
| FX03 | Hiệu ứng chuyển ải | Mờ vào/ra dùng chung, pause giữa chừng không kẹt cổng |
| S01 | Âm thanh thao tác | Bắn, trúng đòn và mở cổng có âm thanh phân biệt, tắt được |

## Khu 01 · MVP năm ải

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| A01 | Thiết kế khu 01 | Chốt chủ đề, bộ tile, quái, nhịp chơi và phần thưởng cho [5 ải](GAME_DESIGN.md#phạm-vi-nội-dung). Chỉ lên ý tưởng cho phần sau |
| ART01 | Bộ hình mẫu khu 01 | Một đoạn sàn và nhân vật đứng đủ rõ trên màn hình đích |
| ART02 | Animation di chuyển | Đứng, chạy, nhảy và rơi không trượt chân khi chuyển trạng thái |
| A01-S01 | Dựng 1-1 | Tái dùng phòng thử, bắn mở cổng và ghi hoàn thành |
| A01-S02 | Dựng 1-2 | Qua nhóm quái mới mở cửa, quay lại từ bản đồ được |
| C06 | Mô-đun xung | Nhặt một lần, đổi súng, phá giáp rơ-le. Giữ khi chơi lại |
| A01-S03 | Dựng 1-3 | Tìm mô-đun trên đường nhánh rồi mở lối ra |
| A01-S04 | Dựng 1-4 | Vượt chướng ngại dưới áp lực chiến đấu, chết hồi sinh đúng checkpoint |
| B01 | Thiết kế mini boss | Chốt nhịp đánh, tín hiệu né, vùng sát thương và thưởng |
| B02 | Hành vi mini boss | Một vòng báo đòn, đánh và hồi có thể né, reset được khi thua |
| A01-S05 | Dựng 1-5 | Thắng mini boss, nhận thưởng một lần, về bản đồ, khu 02 chưa mở |
| T03 | Đánh giá MVP | Ghi kết quả chơi offline 1-1 đến 1-5, chơi lại, mở lại app, lặp cổng và đo FPS trên máy mốc. Tách từng lỗi thành việc riêng |

## Mở rộng sau MVP

Bản 1.0 hướng tới 20 ải trong khu 01. Khi bắt đầu đợt tiếp, tạo một nhóm nhỏ cho 1-6 đến 1-10. Kiểm tra save đã qua 1-5 mở được 1-6. Chỉ mở khu 02 sau boss 1-20 khi khu 02 phát hành.

Khi thêm khu, tạo một mã thiết kế A02 rồi từng mã A02-S01, A02-S02… cho ải sắp làm. Nếu cần cơ chế, hiệu ứng hoặc bộ hình mới, tách thành mã dùng chung trước ải đầu tiên sử dụng nó. Một phiên dựng ải chỉ lắp nội dung đã có. Khi bảng dài, chuyển nhóm đã xong sang tài liệu khu tương ứng và giữ liên kết ở đây.
