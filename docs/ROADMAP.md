# Roadmap BulletSagaPro

**Một mã = một luồng chat = một kết quả có thể review.** Các tiêu đề nhóm chỉ để tra cứu. Mặc định làm theo thứ tự bảng. Chỉ làm mã được giao và dừng sau bàn giao. Có thể mở thẳng dòng bằng `rg -F '| F01 |' docs/ROADMAP.md`.

- Mọi dòng chưa đánh dấu đều chưa bắt đầu. Xem cuối `HANDOFF.md` ở root để lấy mã và prompt mở chat tiếp theo.
- Trạng thái ghi cạnh tên việc khi thay đổi. Dùng “đang làm”, “chờ duyệt”, “chờ thử máy”, “bị chặn” hoặc “xong”. Chỉ ghi xong khi có bằng chứng đáp ứng cột cuối. Việc đang dở và bằng chứng còn thiếu để trong HANDOFF local.
- Mã ghi “bạn thử” cần chủ dự án thử trên máy thật theo [phiếu thử](#phiếu-thử-trên-máy-thật). Chỉ T02 dừng chờ trả lời, T04 và T05 không chặn, T03 bắt buộc trước khi phát hành.
- Mã tài liệu hoặc plan chỉ viết quyết định, phạm vi và tiêu chí cần thiết vào đúng tài liệu gốc. Khi kế hoạch cần dùng qua nhiều phiên, lưu ngắn gọn cạnh nhóm việc. Không tạo file cho từng chat.
- Nếu một mã cần hai kết quả có thể duyệt độc lập, tách trước khi triển khai, ví dụ F03a và F03b. Giữ mã cũ để tra cứu. Không tự triển khai mã mới. Chỉ thêm chi tiết cho chặng sắp làm.

## Từ template tới phòng chơi

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| D01 | Thiết kế và roadmap · xong | Quy tắc vượt ải, công nghệ và phạm vi MVP đã ghi nhận |
| D02 | Lập plan khung chơi · xong | Đối chiếu App, ContentView, Persistence và project.pbxproj. Ghi phạm vi F01–F03, quyết định đã duyệt và ca thử vào mục dưới. Chưa sửa app |
| F01 | Nhúng SpriteView · xong, theo dõi nền xám | Mở app thấy một phòng tĩnh có sàn và nhân vật mẫu. SwiftUI vẽ lại không tạo scene mới. Giữ store và model cũ |
| F02 | Khung nhìn và hướng · xong | Khung ngang hợp lệ hiển thị đúng phòng khi đổi kích thước theo phương án đã duyệt. Chưa làm camera bám |
| F03 | Pause và tiếp tục · xong | Mất active thì dừng, trở lại cần bấm tiếp tục. Không tự bỏ pause hoặc nhảy thời gian |
| F04 | Bước mô phỏng · xong | Thời gian tiến theo bước cố định, giới hạn khi giật và reset mốc khi resume |
| F05 | Nhận đa chạm · xong | Hiển thị trạng thái trái/phải, nhảy và bắn. Hủy chạm hoặc pause không giữ lệnh cũ |
| F06 | Chạy và va chạm ngang · xong | Đổi hướng, nhả để dừng, không xuyên tường |
| F07 | Nhảy và tiếp đất · xong | Nhảy lên bục, rơi khỏi mép, chạm trần. Giữ nút không nhảy kép |
| F08 | Camera bám · xong | Bám người chơi, dừng ở biên, HUD đứng yên |

## D02 · Kế hoạch triển khai khung chơi

Mục tiêu là giữ nguyên phòng qua các lần SwiftUI vẽ lại, đổi kích thước và gián đoạn trong cùng lượt. Các bước dưới đây theo [thiết kế vòng đời và hiển thị](ARCHITECTURE.md#vòng-đời-và-hiển-thị).

### Quyết định đã duyệt

- **F01** — Thay toàn bộ màn danh sách mẫu và ngắt Core Data ở cả app lẫn preview. Dữ liệu cũ vẫn trên máy nhưng không còn giao diện xem hoặc sửa.
- **F02** — Chỉ hỗ trợ ngang trái/phải trên iPhone. Giữ cả bốn hướng iPad, cho chơi khi chiều rộng cửa sổ lớn hơn chiều cao. Khung vuông hoặc dọc chặn chơi và hiện hướng dẫn xoay máy hoặc mở rộng cửa sổ.
- **F03** — Lượt mới tự bắt đầu đúng một lần khi app active và khung hợp lệ. Đang chơi mà bấm **Tạm dừng**, mất active hoặc mất khung hợp lệ do xoay hay đổi kích thước thì dừng. Chỉ chạy lại khi app active, khung hợp lệ và người chơi bấm **Tiếp tục**. Bỏ qua thời gian nghỉ.

### 1. F01 · Hiển thị một phòng tĩnh

**File** — [BulletSagaProApp.swift](../BulletSagaPro/App/BulletSagaProApp.swift), [ContentView.swift](../BulletSagaPro/App/ContentView.swift), thêm `BulletSagaPro/Game/GameScene.swift` trong nhóm đồng bộ của app target.

- Hiện `BulletSagaProApp` lấy `PersistenceController.shared`, khiến [Persistence.swift](../BulletSagaPro/Legacy/Persistence.swift) gọi `loadPersistentStores`. Giữ `WindowGroup → ContentView`, bỏ khởi tạo controller, truyền context và import Core Data ở hai file giao diện.
- Thay `NavigationView`, fetch, thêm/xóa và định dạng `Item.timestamp` bằng `SpriteView`. Preview mở trực tiếp `ContentView`, bỏ `PersistenceController.preview`.
- Giữ một `GameScene` trong `@State` của từng `ContentView`, tạo khi bắt đầu lượt nếu chưa có. Trong `didMove(to:)`, chỉ dựng world, sàn và nhân vật mẫu nếu chưa dựng. Gắn lại view không thêm node hoặc đặt lại vị trí.

### 2. F02 · Hiển thị phòng theo cửa sổ

**File** — [project.pbxproj](../BulletSagaPro.xcodeproj/project.pbxproj#L245), `ContentView.swift`, `Game/GameScene.swift`.

- Info.plist được sinh tự động. Trong Debug và Release của app target, bỏ riêng `UIInterfaceOrientationPortrait` khỏi `INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone` theo phương án duyệt. Giữ cấu hình iPad và họ thiết bị `1,2`.
- SwiftUI đo khung chứa game và safe area ngay từ đầu và khi thay đổi. Bỏ qua kích thước bằng 0 khi tính tỉ lệ, chặn chơi cho tới khi có khung hợp lệ. Giữ `SpriteView` trong cùng cây view, phủ hướng dẫn khi cần. F02 chỉ xác định điều kiện hiển thị cho phòng tĩnh.
- Dùng `.resizeFill` và camera cố định. Khi gắn scene hoặc `didChangeSize(_:)`, căn camera vào giữa phòng, scale đều hai trục để thấy khoảng 12 ô dọc, 16 đơn vị/ô, chiều ngang theo tỉ lệ thực. Không đổi tọa độ world. Dùng safe area cho lớp SwiftUI kể cả khi chỉ đổi bên phần khuyết màn hình.

### 3. F03 · Dừng và tiếp tục đúng lượt

**File** — `ContentView.swift` quản lý trạng thái từng cửa sổ và nút SwiftUI. `Game/GameScene.swift` quản lý thời gian frame.

1. Đọc `scenePhase` tại view chứa game. Khi khởi tạo và mỗi lần phase hoặc điều kiện khung đổi, xét cả hai. Chỉ bắt đầu lượt mới khi active và khung hợp lệ.
2. Đang chơi mà bấm **Tạm dừng**, mất active hoặc mất khung hợp lệ thì ghi nhận cần tiếp tục. Dùng cùng điều kiện để dừng scene và chặn tương tác với phòng. Không dùng `SpriteView(isPaused:)`, xem kết quả F03. Các lần inactive → background liên tiếp giữ nguyên trạng thái.
3. Khi active, ưu tiên hướng dẫn nếu khung chưa hợp lệ. Khi khung hợp lệ và đang dừng, hiện **Tiếp tục** ngoài SpriteView. Việc trở lại active hay xoay máy không tự xóa trạng thái dừng.
4. Khi bấm, kiểm tra lại active, khung và trạng thái dừng. Xóa mốc frame cũ trước khi cho chạy, lấy frame đầu làm mốc với thời gian trôi bằng 0. Bỏ qua lần bấm lặp. F04 sẽ xóa thêm phần dư mô phỏng, F05 sẽ xóa input khi dừng.

### Ca kiểm tra sau khi được phép triển khai

| Mã | Thao tác | Kết quả cần thấy |
|---|---|---|
| F01 | Mở mới, mở trên bản có Item cũ và mở preview | Thấy sàn và nhân vật. Breakpoint ở init controller không chạy, store cũ còn nguyên |
| F01 | Buộc SwiftUI vẽ lại, gắn lại cùng scene | Cùng định danh scene, số node không tăng |
| F02 | Mở iPhone từ tư thế dọc, xoay qua hai chiều ngang | Chỉ chơi ngang, hình không méo, hướng dẫn và nút không bị che |
| F02 | Trên iPad giữ máy ngang, thu cửa sổ qua vuông tới dọc rồi mở rộng | Hướng dẫn hiện rồi ẩn đúng ngưỡng, phòng giữ vị trí và tỉ lệ |
| F03 | Mở lần đầu khi inactive hoặc khung dọc rồi đủ điều kiện | Tự bắt đầu đúng một lần, không cần bấm Tiếp tục |
| F03 | Đang chơi, mở rồi đóng Trung tâm điều khiển hoặc khóa máy lâu rồi quay lại cùng lượt | Frame dừng, chờ bấm tiếp tục, frame đầu không cộng thời gian nghỉ |
| F03 | Đang chơi trên iPad, chỉ thu cửa sổ tới vuông rồi mở rộng khi vẫn active | Dừng ngay khi khung vuông, chờ bấm Tiếp tục khi khung ngang trở lại, không cộng thời gian nghỉ |
| F03 | Pause thủ công, thu cửa sổ, về nền, trở lại và mở rộng theo cả hai thứ tự | Chỉ cho tiếp tục khi đủ hai điều kiện, bấm nhanh hai lần chỉ chạy lại một lần |

### Rủi ro và phạm vi giữ nguyên

- Phòng tĩnh không chứng minh được pause. Khi thử F03, quan sát `update(_:)` và thời gian giữa các frame bằng debugger. Khởi động lại sau khi tiến trình bị hủy là lượt mới.
- Giữ `Persistence.swift`, model và store. Không migrate, xóa dữ liệu hay đổi deployment target (app 18.0, project 27.0). Chưa làm camera bám, mô phỏng bước cố định, đa chạm, âm thanh hoặc lưu lượt.

### Kết quả xác nhận F01

Chủ dự án đã chốt F01. Theo dõi nền xám trong Preview và khi ép gắn lại. Nếu gặp trong luồng mở app, xoay máy hoặc đổi kích thước cửa sổ bình thường, xử lý ngay trong F02.

- Build thành công trên Xcode 27.1. Trên iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4, bản F01 nguyên bản hiện sàn và nhân vật khi cài mới và khi nâng cấp bản Core Data mẫu có một `Item`.
- Cài mới không sinh store. Bản thử ghi log không gọi `PersistenceController.init` khi mở app có store cũ. Các tệp SQLite, WAL và SHM giữ nguyên SHA-256 qua cả bản thử và bản F01 nguyên bản.
- Bản thử xác nhận cùng định danh `GameScene` qua lần SwiftUI vẽ lại và hai lần `didMove(to:)`, với 4 node con ở cả hai lần. Sau khi ép gắn lại, iPad vẫn hiện phòng. iPhone hiện nền xám cả khi thay `SpriteView` ngay và khi tháo trước khi gắn lại.
- Preview của `ContentView` trên iPhone Duo 27.1 có lúc hết thời gian khởi chạy. Sau hai ảnh mặc định hiện phòng, chọn Display → Inner hai lần, Outer rồi về mặc định đều cho ảnh xám. Chưa thử máy thật.
- iPhone 17 Pro 26.4, bản đo riêng F01Detach. Sau 1 giây ép SwiftUI vẽ lại, giây thứ 2 tháo `SpriteView`, giây thứ 3 đổi `.id` và gắn lại cùng scene. Hai lần mở lại cho một lần hiện phòng và một lần xám kéo dài cả khi đưa app ra nền rồi quay lại. Bản chính giữ `SpriteView` trong cây sau khi tạo scene.
- Khi xám, LLDB thấy `SKView` 402 × 778 giữ đúng scene 320 × 192, world nằm ở (160, 96), màu nền đúng, cả view và scene đều không pause. `SKScene.update(_:)` vẫn chạy theo display link. Nghi vấn nằm ở khâu hiển thị frame sau khi thay view. Chưa xác định lỗi cụ thể hoặc chứng minh Preview cùng nguyên nhân.

### Kết quả xác nhận F02

- Build Debug thành công trên Xcode 27.1 với bundle ID thử riêng. Info.plist của bản build có hai hướng ngang trên iPhone và bốn hướng trên iPad.
- iPhone 17 Pro Simulator 26.4 mở từ tư thế dọc và xoay qua hai chiều ngang. Phòng luôn ngang, nhân vật ở giữa, phần khuyết bên trái hoặc phải đều nằm ngoài sàn.
- iPad Pro 13-inch (M5) Simulator 26.4 hiện hướng dẫn khi dọc và hiện phòng khi ngang. Giữ máy ngang, kéo cửa sổ từ 1376 × 1032 qua ngưỡng vuông tới 375 × 782 rồi mở thành 1376 × 486 pt. Hướng dẫn đủ chữ, tránh các nút cửa sổ và ẩn khi mở rộng. Điều kiện khung vuông được đối chiếu trong mã (`width > height`), không dừng kéo tại đúng 1:1.
- Camera giữ 12 ô dọc. Đường kính đầu nhân vật theo hai trục chênh tối đa 1 px trên ảnh đo. Khung hẹp thấy ít sàn hơn ở hai bên. Không gặp nền xám trong các ca trên.

### Kết quả xác nhận F03

- Build Debug thành công trên Xcode 27.1 với bundle ID thử riêng. Thử trên iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4. Đo frame bằng bản sao có ghi log, sau đó thử mở, dừng và tiếp tục lại trên iPhone bằng bản mã gốc.
- Bản đầu dùng `SpriteView(isPaused:)` khiến phòng xám và `update(_:)` không chạy ở mọi lần mở. Trên iOS 26.4, đổi tham số này sau khi tạo view không có tác dụng ở cả hai chiều. Đã bỏ tham số, `GameScene.isRunning` tự đặt `isPaused` của scene.
- SpriteKit tự bỏ pause khi app trở lại từ Trung tâm điều khiển hoặc màn hình khóa. `update(_:)` chặn và đặt lại pause ngay, không cộng thời gian.
- Lượt mới tự bắt đầu một lần khi mở ở khung ngang, và khi iPad mở ở khung dọc rồi xoay ngang.
- Trung tâm điều khiển và khóa máy khoảng 30 giây trên iPhone đều dừng và chờ bấm. Sau mọi lần tiếp tục, `frameDelta` đầu bằng 0, các frame sau khoảng 1/60 giây, cùng định danh scene.
- Thu cửa sổ iPad khi app vẫn active thì dừng giữa 646 × 632 và 626 × 632, mở rộng thì chờ bấm. Không dừng kéo tại đúng 1:1.
- Pause thủ công, thu cửa sổ, khóa máy, trở lại rồi mở rộng thì đạt. Thứ tự ngược dùng xoay ngang trên màn hình khóa thay cho mở rộng cửa sổ, cũng đạt. Hai lần chạm liên tiếp chỉ chạy lại một lần.
- Đổi cửa sổ iPad giữa hai khung ngang khi đang dừng thì phòng vẽ lại đúng tỉ lệ. Khi đang chơi thì không bị dừng.
- Chưa thử máy thật và iOS 18.

### Kết quả xác nhận F04

- `GameScene` tích lũy `frameDelta`, chạy bước 1/60 giây, tối đa 4 bước mỗi frame, bỏ các bước quá hạn và giữ phần lẻ. Đổi `isRunning` xóa phần dư. `step()` mới chỉ tăng `stepCount`.
- Build Debug và đo trên iPhone 17 Pro Simulator 26.4 bằng bản sao có ghi log, bundle ID thử riêng. Nhịp ổn định 60 bước/giây. Ép frame dài 0,5 giây chỉ thêm 4 bước. Pause thủ công và về nền rồi mở lại: `stepCount` đứng yên, tiếp tục không chạy bù.
- Lần đo đầu, sau khi tiếp tục có khoảng 13% frame chạy 0 bước và 13% chạy 2 bước do `delta` dao động đúng ngưỡng. Đã sửa: `delta` lệch dưới 1 ms so với 1/60 giây được tính đúng một bước. Đo lại, frame đều đặn chạy 1 bước.
- Chưa thử iPad, máy thật và iOS 18.

### Kết quả xác nhận F05

- `GameInput` giữ các ngón đang chạm và lần nhấn đang chờ, `GameScene` sở hữu. Mỗi `step()` lấy một lệnh, mỗi lần nhấn nhảy dùng đúng một bước. `ended` giữ lần nhấn đang chờ, `cancelled` xóa. Đổi `isRunning`, kích thước hoặc vùng an toàn xóa toàn bộ input.
- Chủ dự án duyệt hai hành vi. Ngón giữ qua pause phải nhấc lên rồi chạm lại. Khi giữ bắn, phải trượt về nút bắn mới trượt nhảy được lần nữa.
- Build Debug, thử trên iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4 với bundle ID thử riêng. Bản sao có ghi log chạy 18 kiểm tra bằng thời gian frame và sự kiện giả lập đều đạt, gồm frame 0 và 4 bước, hủy trước bước, giữ nhảy 2 giây, trượt bắn → nhảy và nhả từng ngón riêng.
- Chạm mô phỏng trên iPhone: đổi hướng bằng trượt, hai ngón cùng lúc, giữ qua pause rồi tiếp tục, app khác chen ngang khi đang giữ đều đúng. Trung tâm điều khiển mở lúc không giữ nút. Xoay giữa hai chiều ngang thì nút vẫn nằm trong vùng an toàn và nhận chạm.
- iPad: hai ngón, thu cửa sổ còn ngang rồi nhảy, thu tới dọc, mở rộng, tiếp tục rồi nhảy đều đúng.
- Khi iPad ở dạng cửa sổ, dòng trạng thái tạm bị nút điều khiển cửa sổ che một phần. Nút bắn nằm sát tay nắm đổi kích thước, xem lại ở U04.
- Chưa thử hai ngón thật nhấc lệch thời điểm, bấm Tạm dừng khi ngón khác đang giữ, thu cửa sổ iPad khi đang giữ nút, máy thật và iOS 18.

### Kết quả xác nhận F06

- `PlayerBody` giữ vị trí, hướng nhìn và hộp va chạm 16 × 26 đơn vị. Chạy 7 ô/s, nhả thì dừng ngay, mỗi bước xét mặt tường giữa vị trí cũ và mới. Gốc world là góc dưới trái phòng.
- Phòng thử tạm rộng 16 ô, sàn đất cao tới y = 2 ô, hai tường dày 1 ô. Camera cố định. Chủ dự án duyệt bề rộng này.
- Build Debug trên Xcode 27.1, chạy bản gốc trên iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4. Giữ nút vào hai tường thì nhân vật dừng sát mặt tường, mắt quay đúng hướng và giữ hướng khi dừng. Trên iPhone, trượt một ngón từ phải sang trái đổi hướng, pause rồi tiếp tục giữ nguyên vị trí.
- Trên iPhone, sát tường trái nhân vật bị nút phải (bán trong suốt) che một phần.
- Chưa thử cửa sổ iPad hẹp với bản này (khung hẹp hơn 4:3 sẽ cắt hai tường cho tới F08), máy thật và iOS 18.

### Kết quả xác nhận F07

- `PlayerBody` thêm trọng lực, nhảy và va chạm dọc theo bảng thông số. Khi bị chặn, vị trí gán thẳng vào mặt vật cản. Nhớ lệnh nhảy sớm 110 ms, cho nhảy 90 ms sau rời mép. Độ cao nhảy cố định, nhả nút sớm không nhảy thấp hơn.
- `GameScene.solids` gồm sàn, hai tường, bục tạm x = 6…10, y = 2…4 và khối treo tạm x = 12…15, y = 5…6. Chủ dự án duyệt bố cục này. Pause giữ vị trí và vận tốc, xóa lệnh nhảy đang nhớ.
- Bản sao tạm chạy trên máy Mac với bước 1/60 giây đều đạt: đỉnh nhảy 3,125 ô, chạm trần rồi rơi ngay, giữ nút 3 giây và trượt bắn → nhảy chỉ nhảy một lần, bấm giữa không trung không nhảy kép, 2 triệu bước ngẫu nhiên không xuyên vật cản. Do làm tròn theo bước, thực tế nhảy được tới bước thứ 5 sau rời mép (khoảng 83 ms) và nhớ lệnh bấm trước tối đa 6 bước (khoảng 100 ms).
- Build Debug, chạy bản gốc trên iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4. Cả hai: chạy và nhảy lên bục, rơi khỏi mép. Riêng iPhone: từ bục lên khối treo, chạm trần, giữ nút 2,5 giây, trượt bắn → nhảy, pause khi đang chạm trần rồi tiếp tục thì rơi xuống đất.
- Chưa thử máy thật, iOS 18, cửa sổ iPad hẹp và cảm giác dung sai bằng tay.

### Kết quả xác nhận F08

- `CameraFollow` giữ điểm nhìn, cập nhật trong `GameScene.step()`. Nhìn trước 2 ô, người chơi lùi quá 1,5 ô mới đổi hướng, tối đa 14 ô/s ngang và 8 ô/s dọc. Độ cao chỉ đổi khi tiếp đất hoặc rơi thấp hơn. `GameScene` giới hạn theo nửa khung nhìn mỗi lần vẽ và khi đổi kích thước, nên đang dừng vẫn đúng.
- Phòng thử 64 × 14 ô, chủ dự án duyệt. Bục cao 2 ô tại x = 10…15, 28…33, 36…42, 48…53; khối treo x = 16…19, y = 5…6; khối x = 55…60 cao tới y = 6.
- Build Debug. iPad Pro 13-inch (M5) Simulator 26.4: dừng ở hai biên, nhích lùi ngắn camera đứng yên, lên theo bục, HUD đứng yên. Thu cửa sổ tới dọc thì chặn chơi, mở rộng lại hai cỡ ngang khi đang dừng thì tường vẫn sát mép, tiếp tục được. Phần iPad thử khi các bục còn rộng hơn 1 ô, sau đó đã sửa bề rộng và không thử lại trên iPad.
- iPhone 17 Pro Simulator 26.4, bản cuối: camera bám, lên và xuống theo bục, khe giữa hai bục đủ 3 ô, xoay sang chiều ngang còn lại vẫn đúng.
- Ảnh chụp giữa cú nhảy tại chỗ trên iPhone: nhân vật lên cao còn địa hình giữ nguyên từng điểm so với lúc đứng, camera không rung.
- Sát biên, nút điều khiển che một phần nhân vật, xem lại ở U04.
- Chưa thử bậc hai tầng x = 48…60, nhảy qua khe 3 ô, máy thật, iOS 18 và cảm giác camera bằng tay.

### Điểm dừng

D02 đã chốt kế hoạch và các lựa chọn trên. Mỗi mã cần yêu cầu triển khai riêng. Khi làm từng mã, kiểm tra diff đúng phạm vi, `git diff --check` và file mới, ghi kết quả thử tương ứng trên iPhone/iPad iOS/iPadOS 18+ trước khi đánh dấu xong.

## UI/UX Design & Art Direction

Bắt đầu khi F08 đã xong. Dùng chính phòng chơi F08 để đánh giá bố cục, chuyển động và khả năng đọc tình huống trên màn hình nhỏ. Đạn, quái, sát thương và phần thưởng chỉ xuất hiện dưới dạng minh họa ở giai đoạn này. Ghi riêng giả định cần kiểm tra khi có gameplay tương ứng.

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| U01 | Đánh giá prototype F08 | Chú thích ảnh và clip chạy, đổi hướng, nhảy, tiếp đất, camera chạm biên và pause trên iPhone/iPad. Đánh dấu vùng ngón tay che, khoảng nhìn phía trước, độ rõ của mép bục và vấn đề cần giải quyết theo mức ưu tiên |
| U02 | Nghiên cứu game tham khảo | Lập bảng so sánh theo vấn đề U01. Ưu tiên game đi cảnh bắn súng mã nguồn mở có repo, ảnh và bản chơi hoặc video thực tế. Bổ sung game thương mại có UI/UX, đồ họa và chuyển động tốt. Mỗi nhận xét có nguồn, ví dụ cụ thể, lý do hiệu quả và cách áp dụng hoặc loại bỏ |
| U03 | Chọn hướng mỹ thuật | So sánh các phương án nguyên bản trên cùng khung hình F08, gồm hướng pixel art công nghiệp phủ rêu hiện có. Đánh giá bản sắc, độ rõ khi chuyển động và công sức sản xuất. Chủ dự án duyệt một bảng mẫu gồm dáng nhân vật, địa hình, phân lớp nền, màu, ánh sáng và tín hiệu nguy hiểm |
| U04 | Bố trí gameplay và HUD | Duyệt bản phác trên ảnh F08 ở khung ngang hẹp và rộng. Thể hiện HP, đổi súng, tương tác, pause, vùng chạm và đường trượt hai ngón khi vừa chạy vừa bắn rồi nhảy. Kiểm tra ngón tay không che đường đạn, điểm đáp hoặc cảnh báo |
| U05 | Luồng màn hình chính | Duyệt sơ đồ và bản phác từ mở game, tiếp tục hoặc chọn ải trên bản đồ đến chơi, tạm dừng, chỉnh âm thanh, hồi sinh, nhận thưởng và về bản đồ. Ghi hành động chính, đường quay lại và trạng thái ải khóa, mở, ẩn |
| U06 | Hệ thống UI | Có bảng thành phần dùng chung cho HUD và menu với màu theo chức năng, kiểu chữ tiếng Việt, biểu tượng, khoảng cách, kích thước vùng chạm và trạng thái thường, nhấn, chọn, vô hiệu hóa. Cảnh báo vẫn hiểu được khi tắt tiếng hoặc khó phân biệt màu |
| U07 | Quy trình hình ảnh và chuyển động | Minh họa một ví dụ từ bản gốc đến sprite, atlas và hiệu ứng. Ghi tỉ lệ, điểm neo, tên file, cách xuất, nhịp frame, thời điểm phát và kết thúc. Dùng chuỗi hình chạy → nhảy → đáp kèm lớp chớp nòng riêng để kiểm tra chân, nòng súng và độ rõ của cảnh báo |
| U08 | Duyệt bộ mockup | Trình bày mockup hoàn chỉnh theo U03–U07 ở kích thước hiển thị thực trên iPhone và iPad, gồm cảnh chơi có HUD, các màn hình U05 và đoạn chuyển động mẫu. Ghi phiên bản, phản hồi, điểm đã sửa và quyết định duyệt của chủ dự án |
| U09 | Rà soát độc lập · xong | Chủ dự án đã duyệt năm quyết định trong [U09](design/U09/README.md#năm-quyết-định-đã-duyệt), ghi vào GAME_DESIGN, ARCHITECTURE và các bảng dưới. Chưa sửa mã |

**Quy tắc thiết kế**

- Chỉ học nguyên lý từ nguồn tham khảo. Với dự án mở, dẫn tới phần mã liên quan và phân biệt giấy phép mã với tài nguyên. Không sao chép bố cục, tạo hình, animation hay asset. Dùng [Hình và tiếng](GAME_DESIGN.md#hình-và-tiếng) làm cơ sở, ghi rõ đề xuất thay đổi để duyệt.
- Đối chiếu [Hai ngón cái](GAME_DESIGN.md#hai-ngón-cái) và [Vòng đời và hiển thị](ARCHITECTURE.md#vòng-đời-và-hiển-thị). Giữ vùng chạm tối thiểu 44 × 44 pt trong safe area, HUD cố định khi camera di chuyển. Kiểm tra cả khi cửa sổ iPad đổi kích thước.
- Lưu quyết định đã duyệt và liên kết tới bản thiết kế trong `GAME_DESIGN.md`. Tại T02, đối chiếu giả định về chiến đấu với phòng chơi thật. Muốn đổi phần đã duyệt, ghi vấn đề và phạm vi ảnh hưởng trước khi sửa.

**Điểm dừng** — U08 và U09 đã duyệt, có thể lập kế hoạch C01. Giai đoạn này chỉ làm nghiên cứu và thiết kế. HUD và menu triển khai theo HUD01, UI01 và W04, hiệu ứng và bộ hình trong game theo các mã FX và ART bên dưới. Mỗi mã cần yêu cầu triển khai riêng.

## Prototype · một phòng

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| C01 | Súng cơ bản · xong | Giữ bắn đúng nhịp, trúng bia gần nhất, tường chắn đạn, kể cả khi đứng sát tường |
| FX01 | Hiệu ứng bắn dùng chung · xong | Chớp nòng theo hướng súng, tự dọn khi kết thúc. Không thay sát thương |
| C02 | Quái bò · xong | Tuần tra, báo đòn, lao và nghỉ trong giới hạn phòng |
| C03 | Máu quái · xong | Nhận sát thương và bị loại đúng một lần |
| C04 | Máu người chơi · xong | Mất máu có thời gian miễn thương, hết máu chơi lại từ đầu phòng |
| FX02 | Phản hồi trúng đòn · xong | Người và quái cùng dùng hiệu ứng, không còn hiệu ứng cũ sau reset |
| C05 | Công tắc và cửa · xong | Bắn trúng mở cửa một lần. Bắn lại không đóng |
| HUD01 | HUD và camera chừa chỗ cho tay · xong | Bố trí nút U04, HP. Trượt ngang Bắn → Nhảy đúng, chân và mắt không bị nút che ở hai biên. Dùng hình khối, chưa cần sprite |
| T01 | Ghép phòng thử · xong | Chơi hết [phòng mẫu](GAME_DESIGN.md#phòng-thử-đầu-tiên) rồi reset. Chưa save hoặc chuyển ải |

### Kết quả xác nhận C01

- `BasicGun` trong `Combat.swift` đếm nhịp 12 bước và tìm vật gần nhất trong 11 ô. `GameScene.step()` bắn sau khi nhân vật di chuyển. Chạm khi đang chờ nhịp được nhớ một lần. Pause xóa lần nhớ và tia, giữ thời gian chờ.
- Chủ dự án duyệt chưa làm trợ ngắm 0,35 ô, xem lại sau C02 khi có quái thật. Điểm trúng không xa hơn nòng thì bỏ tia, chỉ vẽ dấu trúng. Tia, dấu trúng, bốn bia và số đếm trên nhãn là tạm.
- Build Debug, iPhone 17 Pro Simulator. Giữ 5 giây ra 26 phát cách đều 0,2 giây. Chỉ bia gần trong hai bia thẳng hàng bị trúng, từ cả hai phía. Bục chắn bia 3, bia 4 ngoài 11 ô không trúng. Sát tường hai hướng chỉ có dấu trúng. Đứng chồng lên bia vẫn trúng. Trượt Bắn → Nhảy nhảy một lần và vẫn bắn. Chuyển app khi đang giữ rồi tiếp tục thì không tự bắn.
- Nhớ lần chạm, thả không sinh phát thừa, hủy chạm và tường thắng khi bằng khoảng cách: kiểm bằng đoạn thử chạy riêng mã `Combat.swift` và `GameInput.swift`, chưa thao tác trong app.
- Chưa thử nút Tạm dừng và xoay máy khi đang giữ Bắn, iPad, iOS 18, máy thật và cảm giác bấm bằng tay.

### Kết quả xác nhận FX01

- `MuzzleFlash.swift` vẽ chớp ba hình khối tạm theo nhịp 1, 2, 1 bước mô phỏng. Chớp là con của `playerNode` tại (13, 13) nên đi theo người và lật theo hướng súng. Pause xóa chớp. `Combat.swift` không đổi.
- Chủ dự án duyệt giữ tia và dấu trúng C01, vẽ chớp đè lên tường khi đứng sát, và mỗi phát mới luôn hiện hình đầu một lần kể cả khi giật hình.
- Build Debug, iPhone 17 Pro Simulator, đo trên video 60 fps. Chạm một lần ra chớp 1, 2, 2, 3 khung. Giữ 5 giây ra 26 chớp cùng nhịp, cách đều 12 khung. Nòng đúng 13 đơn vị ở cả hai hướng, khi chạy và nhảy. Sát tường quay trái chớp vẽ đè tường, hình 3 nằm ngoài mép phòng.
- Tạm dừng và chuyển app khi đang giữ Bắn rồi Tiếp tục thì không còn chớp cũ và không tự bắn. Một lần Simulator khựng khoảng 0,1 giây, phát đó chỉ hiện hình đầu như đã duyệt.
- Chưa thử quay đầu đúng lúc chớp đang hiện, Tạm dừng đúng lúc chớp đang hiện, đứng chồng lên bia, iPad, iOS 18, 30 fps, máy thật.

### Kết quả xác nhận C02

- `Crawler.swift` giữ luật, `CrawlerNode.swift` vẽ hình khối tạm theo trạng thái, cảnh báo theo U06. Tuần tra x=19…25 ở 2 ô/s. Thấy người trong 5 ô cùng tầm cao, từ cả hai phía. Báo đòn 27 bước và khóa hướng, lao 10 ô/s tối đa 6 ô, nghỉ 60 bước. Pause giữ nguyên phần còn lại.
- Chủ dự án duyệt cho lao ra ngoài vùng tuần tra và bỏ bục treo x=16…19 vì chạm trần làm cú nhảy né quá ngắn. Bỏ bia 1 và 2 của C01, hai bia còn lại đánh số lại. Đạn xuyên quái tới C03, chạm quái chưa mất máu tới C04.
- Build Debug, iPhone 17 Pro Simulator, đo trên video 60 fps: báo đòn 27 khung, nghỉ 60 khung. Báo đòn đúng từ hai phía, nhảy tại chỗ né được, dừng sát bục x=15 và x=28. Tạm dừng khi tuần tra, báo đòn, lao và nghỉ đều đứng hình rồi chạy tiếp. Ra màn hình chính khi quái đang tuần tra thì về màn Tạm dừng. Xoay giữa hai chiều ngang vẫn chạy. Nhịp bắn và bia 2 như cũ.
- Đã sửa trong lúc thử: thân quái vẽ đè lên bục khi lùi lấy đà, nay nằm dưới lớp tường.
- Biên tuần tra, về vùng sau khi lao, đứng trên bục không kích hoạt và cửa sổ nhảy né ở x=15,5…18,9: kiểm bằng đoạn thử chạy riêng mã `Crawler.swift` và `PlayerBody.swift`.
- Chưa thử iPad (quái phía sau có thể báo đòn sát mép khung), iOS 18, 30 fps, máy thật và cảm giác né bằng tay. Chưa xét tường che tầm nhìn vì phòng này không có trường hợp đó.

### Kết quả xác nhận C03

- `Crawler` giữ 3 HP, `BasicGun` gây 1 sát thương. `GameScene` xét hộp quái cùng danh sách bia. Phát thứ ba đặt quái về `nil` và ẩn hình, nên không thể bị loại lần hai. HP trên nhãn là tạm.
- Chủ dự án duyệt chưa làm trợ ngắm vì đứng trên đất đã bắn trúng, xem lại khi có mục tiêu ở độ cao khác. Dáng nghỉ cao 0,85 thay 0,7 để khớp đường đạn. Trúng đạn không ngắt đòn. Quái không hồi sinh tới khi mở lại app, reset phòng thuộc C04 và T01.
- Build Debug, iPhone 17 Pro Simulator, đo trên video 60 fps. Giữ Bắn hạ quái ở khung 0, 12 và 24. Trúng khi tuần tra, báo đòn, lao và nghỉ đều trừ 1 HP, cú lao vẫn chạy tiếp. Hạ lúc báo đòn thì hình và cảnh báo mất cùng khung. Tạm dừng ở 2 HP và ra màn hình chính ở 1 HP đều giữ đúng HP. Quái đã loại không hiện lại sau pause, đạn đi tiếp tới bục. Quay lưng, bắn từ trên bục và bắn khi đang rơi không trúng. Bia 2 và nhịp bắn như cũ.
- Tầm đúng 11 ô, đứng chồng lên quái và HP không âm: kiểm bằng đoạn thử chạy riêng mã `Combat.swift` và `Crawler.swift`.
- Chưa thử bắn bia 1, iPad, iOS 18, 30 fps, máy thật. Giữ Bắn sớm có thể hạ quái trước khi nó lao (24 bước so với 27 bước báo đòn), đánh giá ở T02.

### Kết quả xác nhận C04

- `PlayerHealth.swift` giữ 5 HP và 48 bước miễn thương. `GameScene.step()` xét hộp quái chồng hộp người sau khi bắn, nên hạ quái cùng bước thì không mất máu.
- Chủ dự án duyệt: chạm lúc báo đòn và lao thì mất 1 HP, lúc nghỉ an toàn. Hết máu chơi lại ngay, màn chờ chọn thuộc UI01. Reset toàn bộ phòng như lúc mở app, gồm quái, súng, camera, số đếm và ngón đang giữ.
- HP trên nhãn là tạm, chưa có phản hồi trúng đòn (FX02).
- Build Debug, iPhone 17 Pro Simulator, đo trên video 60 fps. Miễn thương đúng 48 khung, đứng yên mất 1 HP mỗi lần quái tấn công. Lần trúng thứ năm đưa phòng về ban đầu trong cùng khung, không còn tia hay chớp cũ. Hết máu khi đang giữ ◀ và Bắn thì đứng yên tới khi nhấc tay. Tạm dừng khi đang miễn thương giữ đúng phần còn lại. Ra màn hình chính giữ đúng HP. Quái đã loại không hiện lại sau pause.
- Quái nghỉ chồng lên người không gây hại. Đứng chồng tới khi quái hết nghỉ thì mất 1 HP ngay. Nhảy tại chỗ né được, nhưng nhảy khoảng 12 bước sau khi báo đòn thì rơi trúng đuôi quái. Đánh giá ở T02.
- Hạ quái cùng bước va chạm không mất máu, HP không âm và cửa sổ nhảy né: kiểm bằng đoạn thử chạy riêng mã trong `Game`.
- Chưa thử ra màn hình chính đúng lúc đang miễn thương, tự đi vào quái đang báo đòn, reset sau khi trúng bia, iPad, iOS 18, 30 fps, máy thật.

### Kết quả xác nhận FX02

- `HitEffects.swift` có `HitFlash` (chớp trắng 4 bước, người và quái dùng chung) và `DefeatBurst` (6 mảnh trong 12 bước khi quái bị hạ). Thân người nhấp nháy mỗi 8 bước theo `PlayerHealth`, chớp nòng không bị mờ. Sát thương và hành vi quái không đổi.
- Chủ dự án duyệt: pause giữ nguyên hiệu ứng, chỉ reset phòng mới xóa. Chưa xử lý Giảm chuyển động của iOS.
- Build Debug, iPhone 17 Pro Simulator, đo trên video 60 fps. Chớp trắng 3–4 khung. Miễn thương nhấp nháy đủ 48 khung và kết thúc rõ. Quái chớp trắng khi trúng đạn. Hạ quái lúc báo đòn thì thân và cảnh báo mất cùng khung, mảnh vỡ mờ dần rồi tự dọn. Tạm dừng giữa pha mờ 3 giây thì đứng hình, Tiếp tục chạy đúng phần còn lại. Sau khi hết máu, người và quái về trạng thái đầu, không còn hiệu ứng.
- Chưa thử quay đầu lúc đang nhấp nháy, reset đúng lúc chớp quái hoặc mảnh vỡ đang hiện, Tạm dừng lúc chớp quái hoặc mảnh vỡ, iPad, iOS 18, 30 fps, máy thật.

### Quyết định đã duyệt cho C05

- Công tắc tại x=46, y=4,5, không cản đường. Cửa tại x=51, y=4…14, đứng trên khối x=48…53, giữ địa hình F08.
- Trúng một lần thì dây sáng 0,5 giây rồi cửa mở. Bắn lại không đổi gì.
- Bỏ hai bia thử C01. Cho phép nhảy từ đất bắn trúng công tắc. Chưa làm trợ ngắm.
- Đèn cửa nhìn từ x=6 theo phòng thử để T01.

### Kết quả xác nhận C05

- `SwitchDoor.swift` giữ luật, `SwitchDoorNode.swift` vẽ hình khối tạm. Cửa đang đóng nằm trong vật cản của người, quái và đạn. Trúng lần đầu thì dây sáng 30 bước rồi mở. Review sau khi code chỉ sửa việc dựng lại đường dây mỗi frame.
- Build Debug, iPhone 17 Pro Simulator. Đứng đất ở x=44 bắn không kích hoạt. Người dừng sát cửa đóng, đạn không qua. Đứng sau cửa bắn ngược vào công tắc thì dây sáng. Tạm dừng giữa lúc dây sáng 5 giây thì đứng hình, Tiếp tục thì cửa mở. Bắn thêm không đổi gì, đi xuyên được.
- Bản sao tạm (spawn trên bục x=38, 1 HP, quái chuyển tới x=43…48): một phát từ gần đầu trái bục mở cửa, chết thì cửa đóng và dây tắt, bắn lại mở được.
- Đúng hai đầu bục, nhảy từ đất bắn trúng và mở ở đúng bước 30: kiểm bằng đoạn thử chạy riêng mã `Combat.swift`, `PlayerBody.swift` và `SwitchDoor.swift`.
- Chưa thử chuyển app lúc dây đang sáng, xoay máy, iPad, iOS 18, 30 fps, máy thật. Dòng trạng thái tạm đè lên tấm cửa khi đứng cạnh.

### Quyết định đã duyệt cho HUD01

- Đổi súng và Tương tác chưa hiện, chỉ chừa chỗ theo U04 tới khi có súng thứ hai và cổng.
- Camera hạ 16 ô/s, lên giữ 8 ô/s, để điểm đáp không nằm dưới nút khi nhảy từ khối cao xuống sát tường phải.
- Dòng trạng thái thử chỉ có ở bản Debug, cỡ 11 pt dưới HP, bỏ ở T01.
- Chưa có vòng hồi xung, chữ hướng dẫn dưới nút, mũ nhân vật cạnh HP và nhãn VoiceOver cho nút trong SpriteKit.

### Kết quả xác nhận HUD01

- `GameHUD.swift` vẽ nút, HP và tính vùng chạm. `GameInput` không đổi. `CameraFollow` giữ độ cao chân, `GameScene.updateCamera()` cộng khoảng chừa theo khung.
- Build Debug và Release đạt. iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4.
- Đã sửa trong lúc thử: cảnh nâng lên làm Dynamic Island che mắt khi đứng sát tường. Camera nay lùi qua mép phòng theo vùng an toàn để mặt trong của tường nằm ngoài vùng bị che, tường và sàn vẽ kéo ra ngoài.
- Đã sửa sau T01: phóng cửa sổ iPad ra toàn màn hình thì HP và nút Tạm dừng nằm thấp hơn khoảng 20 pt tới khi xoay máy, do iPadOS 26.4 còn báo vùng an toàn của cửa sổ nhỏ. Nay khi cửa sổ phủ kín màn hình, lề trên lấy theo thanh trạng thái. Đã thử trên iPad Simulator: thu nhỏ và phóng to hai lượt, xoay dọc rồi ngang.
- iPhone: giữ Bắn, trượt sang Nhảy, về Bắn rồi trượt lại ra đúng 2 lần nhảy và vẫn bắn. Chạm riêng Nhảy không bắn. Chạy phải bằng ngón trái cùng lúc trượt nhảy đúng. Sát hai tường thấy đủ chân và mắt, kể cả khi Dynamic Island ở cùng bên với tường phải. Chân đứng cách đáy 124 pt.
- HP 5 → 1 → chơi lại đúng số vạch, còn 1 HP đổi màu và nhấp nháy. App khác chen ngang khi đang giữ ◀ và Bắn rồi Tiếp tục thì không còn lệnh cũ.
- Bản sao tạm (spawn trên khối x=55…60): nhảy xuống sát tường phải, chân thấp nhất cách đáy 106 pt, vùng chạm cao 94 pt, đo trên video. Bản sao 1 HP: Tạm dừng thì đứng hình, xoay sang chiều ngang còn lại khi đang dừng vẫn đúng khung.
- iPad: toàn màn hình, cửa sổ khoảng 584 × 485 pt và gần vuông đều đúng. HP nằm dưới nút điều khiển cửa sổ, Bắn không chạm tay nắm. Cửa sổ dọc chặn chơi. Trượt nhảy đúng ở cửa sổ hẹp.
- Chưa thử Giảm chuyển động, đổi cỡ cửa sổ hoặc xoay máy đúng lúc đang giữ nút, biên phải trên iPad, iOS 18, 30 fps, máy thật và tầm với bằng tay.

### Quyết định đã duyệt cho T01

- Đèn báo ở x=12, y=8 lặp lại đèn cửa, có dây tới cửa. Cả hai sáng khi cửa mở.
- Đèn đích ở x=59,5 trên khối cuối. Vùng đích x=59…63 gồm cả hố bên phải vì rơi xuống không nhảy lên lại được. Tính khi chạm đất.
- Thời gian tính riêng lượt hiện tại, về 0 khi hết máu, không cộng lúc tạm dừng. Chỉ hiện ở màn kết quả.

### Kết quả xác nhận T01

- `GameScene` tự dừng khi tới đích rồi gọi `onFinish` một lần. `ContentView` hiện thời gian và nút Thử lại. Dòng trạng thái Debug đã bỏ.
- Build Debug và Release đạt. iPhone 17 Pro và iPad Pro 13-inch (M5) Simulator 26.4.
- Đã sửa trong lúc thử: khi Thử lại, cảnh cuối của lượt cũ lóe lên 1 khung. Lớp kết quả nay mờ dần 0,15 giây, nằm trên SpriteView và nền không nhận chạm, nên ngón đặt xuống ngay lúc đó vẫn điều khiển được.
- Chơi hết phòng từ x=3 bằng hai ngón trên iPhone, iPad toàn màn hình và cửa sổ khoảng 525 × 468 pt. Kết thúc đúng khi tới đèn và khi rơi xuống hố. Ở cả ba khung, đèn báo thấy được ngay từ x=3.
- Tới đích khi còn giữ ▶ và Bắn thì không còn lệnh cũ. Thử lại nhiều lần đều về 5 HP, quái, cửa, đèn và camera ban đầu.
- Tạm dừng khoảng 39 giây rồi chơi tiếp, thời gian ghi 8,0 giây. Hết máu thì tính lại từ 0, lệch dưới 0,1 giây so với video.
- Ra màn hình chính và xoay ngang chiều kia trên iPhone, xoay dọc rồi ngang trên iPad: màn kết quả vẫn giữ nguyên.
- Chưa thử bấm Thử lại khi ngón khác vẫn giữ nút, qua phòng mà không hạ quái, iOS 18, 30 fps, máy thật.

## Phiếu thử trên máy thật

Chủ dự án duyệt thứ tự này ngày 30/12/2026. Có bốn mốc thử theo thứ tự T02 → T04 → T05 → T03. Các mã khác không chờ máy thật.

- **T02 · Dừng chờ** — Tầm nhảy, tốc độ và cỡ nút ảnh hưởng cả 5 ải nên cần trả lời trước A01.
- **T04, T05 · Không chặn** — Tới nơi thì nhắc một câu. Chưa thử thì ghi “dồn vào T03” cạnh tên việc rồi làm mã kế tiếp.
- **T03 · Bắt buộc trước khi phát hành** — Gồm cả câu hỏi T04, T05 chưa trả lời. Không chặn việc phát triển tiếp.

- **Trước khi giao phiếu** — Agent kiểm tra trên Simulator những gì làm được, ghi cách cài lên máy và chỗ cần chơi tới. Phiếu chỉ hỏi điều phải cầm máy mới biết.
- **Trả lời** — Mỗi câu ghi “được” hoặc “chưa”, thêm vài chữ nếu chưa. Ví dụ: `1 được, 2 chưa: hay bấm nhầm Bắn`.
- **Sau khi thử** — Câu “chưa” thành một mã sửa riêng. Với T02, làm trước A01. Chủ dự án có thể chọn bỏ qua, ghi lại lý do.

**T02 · Cảm giác chơi** — khoảng 10–15 phút, trước A01. Làm theo [phiếu T02 từng bước](PHIEU_THU_T02.md), gồm cách cài, cách chơi và 15 câu hỏi. Mục tiêu chủ dự án nêu ngày 31/12/2026: game nhẹ nhàng, dễ chơi, chơi vui. Đã trả lời, xem [kết quả T02](#kết-quả-t02).

**T04 · Ải 1-1 hoàn chỉnh** — nên thử trước A01-S02.

1. Luôn nhìn ra chỗ nào đứng được, chỗ nào chỉ là nền?
2. Độ dài và độ khó của ải vừa phải?
3. Chạy, nhảy với hình thật vẫn nhạy như lúc dùng hình khối?
4. Chơi hết ải không thấy khựng hoặc máy nóng bất thường?
5. Có thấy linh kiện rơi, nhặt dễ và tự tìm được cách nâng lần đầu sau khi có 5 linh kiện? Đồ và số cộng có che điểm đáp không?

**T05 · Nhịp mini boss** — nên thử trước ART05.

1. Mỗi lần trúng đòn, bạn hiểu vì sao mình trúng?
2. Có đủ thời gian né sau tín hiệu báo đòn?
3. Có lúc rõ ràng để phản công?
4. Thua rồi vẫn muốn thử lại?
5. Với 5 HP và súng cấp 1 có thắng được không? Với 7 HP trước lõi có còn cần né không?

**T03 · Đánh giá MVP** — cuối khu 01, theo dòng T03 và các quan sát bên dưới bảng. Lúc này nên nhờ thêm người chưa từng chơi. Chủ dự án đã biết lời giải nên câu hỏi “có tự hiểu đèn báo và công tắc không” chỉ kết luận được ở mốc này.

## Hệ thống dùng chung cho MVP

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| D03 | Plan dữ liệu ải · xong | Chốt một ví dụ 1-1, ID, điều kiện mở, checkpoint, thưởng và cách đọc map. Không viết importer tổng quát |
| W01 | Đọc một map · xong | Dựng lại phòng từ dữ liệu. Báo được lỗi spawn hoặc ID sai |
| W02 | Tiến trình · xong | Qua ải mở ải kế. Nhận nâng cấp theo ID một lần, chơi lại không cộng dồn. Chỉ boss cuối khu mở khu kế |
| W03 | Cổng chuyển ải · xong | Hai phòng mẫu nối được, chạm liên tiếp chỉ chuyển một lần. Đích lỗi giữ phòng cũ. Tách node của ải khỏi `GameScene` theo [quyết định D03](#quyết-định-đã-duyệt-cho-d03) |
| UI01 | Cột menu dùng chung · xong | Áp dụng cho Trang chính, Tạm dừng, Hết HP, Rời lượt và Âm thanh. Đi đủ đường quay lại của U05 bằng dữ liệu mẫu |
| Q01 | Unit test luật chơi · xong | Target `BulletSagaProTests` chạy đạt cho luật hiện có. Các mã sau thêm test cùng lúc với tính năng |
| W04 | Bản đồ · xong | Chọn lại ải đã mở, khu bị khóa vẫn hiện, khu chưa phát hành ẩn. Dùng dữ liệu mẫu để kiểm tra đủ ba trạng thái |
| W05 | Checkpoint · xong | Chết ở ải dài hồi sinh đúng mốc. Chơi lại hoặc đổi ải xóa mốc của lượt cũ. Gom trạng thái một lượt vào một struct theo [quyết định D03](#quyết-định-đã-duyệt-cho-d03) |
| W06 | Lưu và tiếp tục · xong | Dùng dữ liệu mẫu kiểm tra mở lại app giữ cả vũ khí nhặt giữa ải và nâng cấp, tính đúng HP tối đa. Không lưu node. Bản đồ cảnh báo trước khi bỏ mốc của lượt đã lưu, theo [quyết định W05](#quyết-định-đã-duyệt-cho-w05) |
| W07 | Phục hồi save · xong | File hỏng có đường phục hồi, schema mới hơn không bị ghi đè |
| FX03 | Hiệu ứng chuyển ải · xong | Mờ vào/ra dùng chung, pause giữa chừng không kẹt cổng |
| S01 | Âm thanh thao tác · xong | Bắn, trúng đòn và mở cổng có âm thanh phân biệt, tắt được |
| ART01 | Bộ hình mẫu khu 01 · xong | Sàn, bục và nhân vật đứng đủ rõ, đủ nhanh ở lưới 32 px/ô. Phần nhìn trên máy thật xác nhận ở T02. Nguồn hình đã chốt là A3, theo [Hình và tiếng](GAME_DESIGN.md#hình-và-tiếng) |
| T02 | Thử cảm giác chơi · xong | Trả lời [phiếu T02](PHIEU_THU_T02.md) trên ải 1-1, xem [kết quả T02](#kết-quả-t02) |
| C07 | Tăng tốc độ chạy · xong | Chạy 8,5 ô/s, lực nhảy và quái giữ nguyên |
| D04 | Linh kiện và nâng cấp · xong | Đã duyệt [luật D04](GAME_DESIGN.md#d04--linh-kiện-và-nâng-cấp), chỉnh theo [11 mục sau review](#thay-đổi-sau-review-d04-và-u10), [danh sách cho U10](#phạm-vi-u10) và thứ tự P01–P07 trong [bảng khu 01](#khu-01--mvp-năm-ải). Chưa triển khai |
| U10 | Thiết kế vật phẩm và màn nâng cấp · xong | Đã duyệt [bản 02](design/U10/README.md), mockup theo kiểu A3 và hệ thống UI U06, trên iPhone và iPad: biểu tượng linh kiện, vật phẩm từng ải, giày, lõi, cấp súng và giáp. Đồ rơi, lúc nhặt và số linh kiện trong trận không che điểm đáp. Màn nâng cấp đủ trạng thái mua được, thiếu, tối đa. Màn Hoàn thành hiện đồ vừa nhận, Bản đồ hiện ải còn vật phẩm chưa lấy. Chưa sửa mã. Làm trước A01, hình thật đưa vào game ở ART04 |

### Quyết định đã duyệt cho D03

- Map viết bằng giá trị Swift `LevelMap`, kiểm tra xong mới dựng scene. Chỉ xem lại Tiled khi cần chỉnh trực quan.
- 1-1 có ID `a01-s01`, lấy địa hình phòng thử làm mẫu. Luôn mở, không checkpoint, không thưởng vĩnh viễn. Hoàn thành khi chạm đất trong vùng cổng, sau đó mở 1-2.
- ID ải không đổi khi đã dùng trong save, nhãn `1-1` tách riêng. ID vật duy nhất trong ải. ID vũ khí và nâng cấp duy nhất toàn game.
- Đích của cổng suy từ thứ tự ải trong danh mục, không ghi trong map.
- Được vào ải khi là ải đầu khu 01, đã hoàn thành, đã được cấp quyền, ải liền trước trong khu đã hoàn thành, hoặc là ải đầu của khu sau khi đã hạ boss cuối khu trước.
- Checkpoint gồm ID, vùng kích hoạt và điểm hồi sinh. Thưởng là ID thêm vào tập hợp: xung ghi khi nhặt, lõi ghi cùng lúc thắng 1-5.
- Trường mới chỉ thêm ở mã dùng tới: tiến trình ở W02, checkpoint ở W05, nhiều quái ở C09, đồ rơi và vật phẩm theo P01–P06, mô-đun xung ở C06.
- Tách dần `GameScene`: dữ liệu phòng ở W01, node của ải ở W03, `PlayerNode` ở ART01 hoặc ART02, trạng thái một lượt vào một struct ở W05. Giữ vòng lặp frame, thứ tự mô phỏng và input trong scene. Tiến trình và save nằm ngoài scene.
- Ở W03, xem lại vùng cổng 1-1 vì hiện gồm cả hố bên phải khối cuối.

### Quyết định đã duyệt cho W03

- Còn ải kế trong khu: chạm đất trong vùng cổng thì ghi hoàn thành, phòng vẫn chạy và hiện Tương tác. Hết ải thì dừng và hiện kết quả như T01.
- Kiểm tra quyền và map đích trước, đạt mới thay phòng trong cùng frame. Đích lỗi giữ nguyên phòng, vị trí, HP và báo trên HUD.
- Sang ải là lượt mới: đầy HP, ngón đang giữ phải chạm lại. Điểm xuất hiện không được nằm trong vùng cổng.
- 1-1: khối cuối kéo tới x=63 để bỏ hố. Vùng cổng x=59…63, y=6…14.
- Phòng mẫu trong `SampleLevels.swift`, chỉ có ở bản Debug, bật bằng tham số chạy `-sampleLevels`. Phòng 3 cố ý lỗi.

### Quyết định đã duyệt cho UI01

- Về bản đồ mở màn Bản đồ tạm dùng cột menu chung, liệt kê các ải vào được. W04 thay màn này.
- Thử lại từ Tạm dừng thì hỏi trước. Thử lại từ Hết HP và Hoàn thành thì không.
- Nền Trang chính tạm là phòng đang dừng. Tranh A3 dời sang ART03 theo [quyết định ART01](#quyết-định-đã-duyệt-cho-art01).
- Màn Hoàn thành dùng cột chung, nút chính là Về bản đồ.
- Tiếp tục lượt dở và Hồi sinh tại mốc chỉ có trong preview tới W05 và W06. Tùy chọn âm thanh lưu bằng UserDefaults, S01 mới phát tiếng.

### Quyết định đã duyệt cho W04

- Nền vẽ tạm bằng màu mực và thép. Tranh đập và nhân vật để ART03, vì tranh vẽ sẵn năm bục trong khi mới có 1-1.
- Mỗi lần xem một khu. Nút sang khu kề có ổ khóa khi khu đó chưa mở, chỉ hiện khi có từ hai khu.
- Khu chưa phát hành là khu không khai báo trong `LevelCatalog.regions`, không có cờ ẩn.
- Mở Bản đồ thì chọn sẵn ải nên chơi, qua hết thì chọn ải xa nhất.
- Tên khu và ải nằm trong danh mục, là chữ tạm. A01 đã chốt tên, đưa vào danh mục khi dựng từng ải.

### Quyết định đã duyệt cho W05

- Mỗi ải có tối đa một mốc. Chạm vùng mốc là kích hoạt, kể cả khi đang nhảy.
- Hồi sinh giữ công tắc đã bắn, cổng đã tới và thời gian lượt. Quái, súng, HP và camera về đầu.
- Đã có mốc thì Thử lại từ Tạm dừng và Hết HP về mốc. Thử lại từ Hoàn thành về đầu ải.
- Hết HP cùng bước chạm mốc hoặc cổng thì không ghi nhận mốc hoặc cổng đó.
- W05 cảnh báo mất mốc ở Rời lượt. Cảnh báo trên Bản đồ làm ở W06, vì trước đó tới Bản đồ thì lượt đã bị bỏ hoặc đã xong.

### Quyết định đã duyệt cho W06

- Tới cổng thì xóa lượt đã lưu, nên tắt app ở cổng 1-2 thì lần sau hiện Bắt đầu 1-3. Lượt đang chơi vẫn giữ mốc như W05.
- File hỏng hoặc schema mới hơn: vẫn cho chơi, báo ở Trang chính và không ghi gì trong phiên đó. W07 thêm phục hồi, bản dự phòng và nút thử lưu lại, đồng thời [thay quy tắc cho file hỏng](#quyết-định-đã-duyệt-cho-w07).
- Ải dở có mốc hiện hai nút Từ đầu và Tiếp tục trên Bản đồ. Chỉ cảnh báo khi mất mốc, chưa có mốc thì không hỏi.
- Lượt lưu gồm ID ải và mốc tùy chọn (ID, công tắc, thời gian). Mốc không còn trong map thì về đầu ải.
- Hai cửa sổ iPad dùng chung một chỗ lưu lượt. Cửa sổ bắt đầu, tiếp tục hoặc chạm mốc gần nhất giữ chỗ đó, chỉ cửa sổ này được xóa lượt.
- Chưa lưu súng đang chọn. C06 thêm trường này và phải đọc được save cũ.

### Quyết định đã duyệt cho W07

- Bản dự phòng `save.backup.json` là bản đã ghi thành công liền trước, nên phục hồi có thể mất thay đổi cuối.
- Bản chính hỏng hoặc thiếu thì tự dùng bản dự phòng rồi báo ở Trang chính, không hỏi trước. File lỗi được đổi tên để giữ lại, game không tự xóa.
- Không còn bản nào đọc được thì hiện màn phục hồi với Đọc lại và Chơi mới, không cho chơi tạm. Chơi mới phải xác nhận, và nếu lúc đó còn bản đọc lại được thì dùng bản đó.
- Schema mới hơn vẫn cho chơi tạm, không ghi và không có Chơi mới.
- Ghi lỗi thì Trang chính có Thử lưu lại. Rời lượt khi ải đã qua hoặc thưởng chưa ghi được thì hỏi trước, vẫn cho rời. Cổng sang ải kế không bị chặn.

### Quyết định đã duyệt cho FX03

- Vào ải từ cổng, Trang chính và Bản đồ dùng chung một hiệu ứng: mờ ra đen 0,15 giây, đổi ải lúc đen hẳn, mờ vào 0,2 giây. Thử lại, Hồi sinh và Tiếp tục không dùng.
- Mô phỏng đứng yên suốt hiệu ứng. Ngón đặt xuống trong lúc mờ có tác dụng ngay khi vào ải, ngón giữ từ ải cũ phải chạm lại. Tương tác ẩn từ lúc bắt đầu mờ.
- Dừng giữa chừng thì vào hẳn ải mới, vì lượt đã lưu là của ải đó. Tiếp tục thì chơi ngay, không mờ lại.
- Quyền và map đích kiểm tra trước khi mờ. Đích lỗi thì báo ngay, không có hiệu ứng.
- Giảm chuyển động vẫn giữ mờ vì không có gì di chuyển.

### Quyết định đã duyệt cho S01

- Năm tiếng phối từ bản thu mở, súng thật pha điện tử: bắn, trúng quái, người trúng đòn, bật điện và cửa mở. Mở cổng ở đây là cửa mở sau khi bắn công tắc, không phải cổng sang ải.
- Bật điện kêu lúc trúng công tắc, cửa mở kêu lúc cửa thật sự mở nên pause giữa chừng vẫn khớp.
- Dừng thì cắt mọi tiếng, riêng đòn làm hết HP vẫn kêu. Tiếp tục không phát lại phần bị cắt.
- Mỗi loại chỉ một tiếng tại một thời điểm, các loại khác nhau được chồng.
- Âm lượng bằng bình phương của mức, mặc định 8/10. Tắt tất cả giữ mức cũ.
- Chưa làm tiếng quái báo đòn, âm nền, tiếng menu, tiếng sang ải và nghe thử trong bảng Âm thanh.

### Quyết định đã duyệt cho ART01

- Dùng tile cho sàn và mọi bục. Tường, công tắc, cửa, đèn, quái, tia và mảnh vỡ giữ hình khối tạm.
- Chỉ có dáng đứng, nên người trượt khi chạy tới ART02.
- Camera thấy 11,5–13,75 ô dọc, vì dải 11,5–13 không có mức khớp cho iPhone Air, Plus, Pro Max và iPad Pro 11.
- Tranh A3 ở Trang chính dời sang ART03.
- Mặt đáp không có vệt nắng vàng và không dùng tấm có sọc hổ phách, để không lẫn với mạch điện. Nền phòng tạm nâng lên `#183A46` vì chân nhân vật rất tối.

### Kết quả xác nhận W01

- `LevelMap.swift` giữ dữ liệu và kiểm tra, `LevelCatalog.swift` chứa `a01-s01`. `GameScene(map:)` dựng phòng từ map. Map lỗi thì `ContentView` hiện thông báo, không tạo scene.
- Build Debug và Release đạt, không có cảnh báo từ mã. iPhone 17 Pro Simulator.
- Bản sao tạm: mọi số của map trùng với hằng số phòng cũ. 13 map sai đều báo đúng lỗi, gồm điểm xuất hiện (trong bục, trong cửa, ngoài phòng, lơ lửng), ID vật trùng hoặc trống, công tắc trỏ sai cửa, vùng tuần tra (hẹp, đảo ngược, vướng bục), cổng ngoài phòng, ID ải sai hoặc trùng. Đã xem trên màn hình thông báo công tắc trỏ sai cửa.
- Chơi bằng hai ngón từ x=3 tới đích: hạ quái, bắn công tắc, cửa mở, hiện màn kết quả. Thử lại và hết máu đều về đúng trạng thái đầu. Tạm dừng rồi Tiếp tục đúng.
- iPad Pro 13-inch (M5) Simulator 26.4, bản Debug: chơi toàn màn hình tới đích, Thử lại và hết máu đều đúng. Xoay dọc giữa lúc chơi thì chặn, xoay ngang lại thì chờ Tiếp tục và giữ HP. Cửa sổ dọc chặn chơi, cửa sổ ngang hẹp chạy và nhảy đúng, phóng lại toàn màn hình thì HUD về đúng chỗ.
- Chưa thử lại trên iOS 18 và máy thật sau thay đổi này.

### Kết quả xác nhận W02

- `PlayerProgress.swift` giữ ải đã qua, quyền đã cấp và nâng cấp, kèm quy tắc vào ải. `LevelCatalog.regions` khai báo khu `a01`, hiện chỉ có `a01-s01`. `BulletSagaProApp` giữ tiến trình, chưa lưu file.
- Tới cổng thì `GameScene` tự dừng, `ContentView` ghi tiến trình rồi mới hiện kết quả.
- Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã.
- Bản thử tạm với danh mục mẫu hai khu: 14 kiểm tra đều đạt, gồm mở ải kế, nhận nâng cấp một lần, chỉ boss cuối khu mở khu sau, thêm và chèn ải sau khi phát hành, ID lạ không đổi tiến trình.
- iPad Pro 13-inch (M5) Simulator, bản sao tạm có ghi log: tới đích, Thử lại, hết HP về đầu ải, rồi tới đích lần nữa. Mỗi lần tới đích ghi đúng một lần, tiến trình vẫn chỉ có `a01-s01`.
- Chưa thử hai cửa sổ iPad cùng lúc, iOS 18 và máy thật.

### Kết quả xác nhận W03

- `LevelNode.swift` giữ hình của một ải, đổi ải thì thay cả node. `GameScene` báo tới cổng, hết ải và xin sang ải kế. `ContentView` ghi tiến trình, kiểm tra quyền và map đích.
- Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã. Bản Release bỏ qua `-sampleLevels`.
- Phòng mẫu trên iPad Pro 13-inch (M5) Simulator 26.4: hai ngón chạm cùng lúc rồi chạm thêm chỉ sang phòng 2 một lần, đầy HP, camera và địa hình đúng. Giữ Phải lúc chuyển thì phòng mới đứng yên. Trượt Bắn → Nhảy → Tương tác không chuyển. Rời cổng thì ẩn nút, quay lại thì hiện. Chạm lúc tạm dừng không chuyển.
- Đích lỗi ở phòng 2 giữ nguyên phòng, vị trí và HP, thông báo mất khi rời cổng. Bản sao tạm lỗi đúng một lần: chạm lại thì sang được. Hết HP tại cổng thì về đầu phòng, đầy HP.
- Cửa sổ iPad khoảng 570 × 485 pt và đổi cỡ khi đang ở cổng: nút, thông báo và vùng chạm đúng chỗ. iPhone 17 Pro Simulator: sang phòng 2 và đích lỗi đúng.
- 1-1 trên iPad, bản Release: chơi từ đầu tới cổng, hiện kết quả, không có nút Tương tác, không còn hố, Thử lại đúng.
- Sửa sau khi xem trên máy ảo: nền thông báo đậm hơn vì dây sáng phía sau lẫn vào chữ.
- Màn hình đen trên iPad Simulator 26.4 khi tắt cưỡng bức rồi mở lại app ngay lúc cửa sổ vừa phóng to: không do mã game. Một app chỉ có nền đỏ cũng bị khi làm cùng chuỗi. Lúc đó game vẫn chạy đủ khung hình nhưng hệ thống không hiện cửa sổ. Chờ 5 giây rồi mở lại thì bình thường. Không sửa mã, để ý khi thử iPad thật.
- Chưa thử hai cửa sổ iPad cùng lúc, chuyển app đúng lúc sang phòng, iOS 18 và máy thật.

### Kết quả xác nhận UI01

- `App/Menu/` giữ cột menu và bảng Âm thanh. `ContentView` giữ màn hiện tại và lớp mở trên nó. Mở app vào Trang chính, không tự chạy.
- Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã. Bản Release bỏ qua `-sampleLevels`.
- iPhone 17 Pro Simulator 26.4: đủ đường quay lại của Trang chính, Tạm dừng, Hết HP, Rời lượt, Âm thanh và Hoàn thành. Mở menu rồi quay lại không đổi vị trí người và quái. Chuyển app ở từng màn đó thì vẫn ở đúng màn, đang chơi thì chờ ở Tạm dừng. Mức âm còn sau khi mở lại app.
- Phòng mẫu: Bản đồ liệt kê đúng ải vào được. Ải 1-3 lỗi thì báo và ở lại menu, từ cả Bản đồ và Trang chính. Cổng có đích lỗi vẫn như W03.
- iPad Pro 13-inch (M5) Simulator 26.4: toàn màn hình và cửa sổ khoảng 580 × 475 pt đúng bố cục. Xoay dọc rồi ngang lúc chơi thì chờ ở Tạm dừng, ở bảng Âm thanh thì vẫn ở đó.
- Sửa khi thử: bộ lọc mất màu của SpriteKit làm trống cảnh lúc hết HP nên chuyển sang SwiftUI. Mặt nút không còn biến mất vài khung khi nhả. Menu vừa hiện không nhận chạm trong 0,3 giây, vì chạm nhanh hai lần vào Về bản đồ từng bấm luôn Rời lượt.
- Hết HP cùng lúc chạm cổng chỉ kiểm tra bằng đọc mã: ưu tiên Hết HP, không ghi tiến trình.
- Chưa thử Giảm chuyển động, VoiceOver, hai cửa sổ iPad cùng lúc, iOS 18, 30 fps và máy thật.

### Kết quả xác nhận W04

- `App/Menu/MapScreen.swift` thay cột menu tạm. `PlayerProgress.status(of:in:)` trả trạng thái từng ải và dùng lại `canEnter`. `ContentView` giữ ải đang xem.
- 63 test đạt, gồm 7 test mới. Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã.
- Phòng mẫu nay có khu 1 bốn ải, khu 2 sáu ải và một khu 3 không khai báo. Chạy với `-sampleLevels -sampleCompleted N` để coi N ải đầu là đã qua.
- iPhone 17 Pro Simulator 26.4: N = 0, 1, 3, 10 và bản không tham số đúng trạng thái, khu 3 không hiện. Qua boss mẫu 1-4 thì khu 2 mở ngay. Ải 1-3 lỗi thì báo và ở lại, chọn ải khác thì hết báo. Vào Bản đồ từ Trang chính, Tạm dừng, Hết HP và Hoàn thành đều đúng. Chuyển app rồi quay lại vẫn giữ ải đang xem.
- iPad Pro 13-inch (M5) Simulator 26.4: toàn màn hình và cửa sổ khoảng 600 × 485 pt đúng bố cục, cuộn ngang và căn giữa ải đang xem. Đổi cỡ, xoay dọc rồi ngang vẫn giữ ải. Qua ải ở một cửa sổ thì Bản đồ ở cửa sổ kia cập nhật.
- Sửa khi thử: dấu ✓ làm ải đã qua bị báo là đang chọn trong cây trợ năng.
- Rà lại mã sau khi xong: không phải sửa mã game. Test đạt trên cả iOS 26.4 và 18.6. Khu thử 40 ải mở Bản đồ căn giữa đúng ải đang xem trên cả hai bản.
- Chạm liên tiếp hai lần vào Về bản đồ ở Tạm dừng thì dừng ở Rời lượt, không bấm lan.
- Chưa thử bật VoiceOver, Giảm chuyển động, các luồng khác trên iOS 18 và máy thật.

### Kết quả xác nhận W05

- `LevelRun.swift` giữ trạng thái một lượt. `GameScene` vẫn giữ vòng lặp frame, thứ tự mô phỏng và input. `LevelMap.checkpoint` tùy chọn, có kiểm tra khi đọc map.
- 74 test đạt trên iPhone 17 Pro Simulator 26.4, gồm 11 test mới. Có test gọi thẳng `GameScene.update(_:)` cho hết HP, hồi sinh, chơi lại, đổi ải, tới cổng và giật dài.
- Phòng mẫu 1-2 có mốc trước công tắc, các phòng khu 2 có mốc sau cửa.
- Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã. Bản Release bỏ qua `-sampleLevels`, 1-1 vào được và không có đèn mốc.
- iPhone 17 Pro Simulator 26.4, phòng mẫu 1-2: hồi sinh từ Tạm dừng và Hết HP đúng mốc, đầy HP, quái có lại, cửa đã mở vẫn mở. Đích lỗi và chuyển app giữ mốc. Tới cổng rồi quay lại chết vẫn về mốc, 1-2 vẫn tính đã qua. Rời lượt xóa mốc. Chết khi chưa có mốc thì về đầu ải.
- Khu mẫu 2: sang 2-2 mất mốc của 2-1. Hoàn thành 2-6 rồi Thử lại thì về đầu ải, cửa đóng, đèn mốc tắt.
- iPad Pro 13-inch (M5) Simulator 26.4: cửa sổ nhỏ, đổi cỡ và xoay lúc Hết HP rồi hồi sinh, toàn màn hình đều đúng camera và HUD.
- Sửa khi thử: đèn mốc cao bằng đầu người nên lúc hồi sinh trông như cái mũ, nâng cột từ 24 lên 38 đơn vị.
- Chưa thử: giữ ngón qua lúc hết HP rồi hồi sinh, hai cửa sổ iPad cùng lúc, chơi hết 1-1 sau thay đổi này, VoiceOver, Giảm chuyển động, iOS 18 và máy thật.

### Kết quả xác nhận W06

- `Save/SaveStore.swift` đọc và ghi `save.json`, `Save/SaveData.swift` là nội dung file. HP tối đa tính từ nâng cấp, HUD dựng số vạch theo đó.
- 90 test đạt trên iPhone 17 Pro Simulator 26.4, gồm các test mới cho mở lại save, ghi lỗi rồi thử lại, file hỏng, schema mới hơn, khôi phục tại mốc và hai chủ lượt.
- `-sampleLevels` dùng `save-sample.json`. Thêm `-sampleCompleted N` thì ghi đè file mẫu, không có thì đọc file đang có. Qua phòng 1-2 mẫu thì HP tối đa lên 6.
- Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã. Bản Release bỏ qua `-sampleLevels`, đóng rồi mở lại hiện Tiếp tục · 1-1.
- iPhone 17 Pro Simulator 26.4, phòng mẫu 1-2: buộc tắt app rồi Tiếp tục đúng khi chưa có mốc, có mốc với cửa đóng và cửa đã mở, luôn đầy HP. Tới cổng thì lần sau hiện Bắt đầu 1-3. Ở lại giữ ải đang xem, Bỏ mốc vào từ đầu ải với 6 vạch HP. Vào ải lỗi 1-3 thì mốc còn nguyên. Vào nền ghi lại thời gian. File hỏng hiện thông báo và không đổi sau khi chơi.
- iPad Pro 13-inch (M5) Simulator 26.4: cửa sổ B không hiện Tiếp tục khi A đang giữ lượt, đóng A thì B hiện Tiếp tục ngay trong cùng tiến trình. Thanh hai nút trên Bản đồ vừa cửa sổ khoảng 520 pt.
- Sửa khi rà mã: thay đổi ngay sau khi vào nền, lúc kết quả lần ghi trước chưa về, từng không được ghi cho tới lần đổi kế tiếp. Đã có test.
- Chưa thử: hai cửa sổ cùng chơi (mới có test cho luật giữ lượt), hết bộ nhớ máy khi ghi, VoiceOver, thao tác trên iOS 18 và máy thật. Vũ khí nhặt giữa ải mới kiểm tra bằng test, C06 thử lại bằng thao tác thật.

### Kết quả xác nhận W07

- `SaveStore` đọc riêng schema trước khi đọc cả file, xoay bản dự phòng, giữ file lỗi và phục hồi. `ContentView` có màn phục hồi, xác nhận Chơi mới, Thử lưu lại và màn hỏi khi rời lượt.
- 97 test đạt trên iPhone 17 Pro Simulator 26.4, gồm các test mới cho xoay bản, phục hồi, schema mới hơn đổi cấu trúc, chơi mới, lỗi đọc đĩa và tiến trình chưa ghi. Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã.
- iPhone 17 Pro Simulator 26.4, phòng mẫu: bản chính hỏng thì khôi phục và báo, schema 2 thì file không đổi. Cả hai bản hỏng thì thử đủ Đọc lại, Ở lại, Chơi mới, hai file lỗi còn nguyên.
- Bỏ quyền ghi thư mục rồi hoàn thành 2-6: thử đủ Thử lưu lại, Ở lại, Vẫn về bản đồ. Trả quyền rồi bấm Thử lưu lại ở Trang chính thì ghi đủ. Chỉ mất lượt dở thì rời lượt không bị hỏi.
- iPad Pro 13-inch (M5) Simulator 26.4: hai cửa sổ cùng ở màn xác nhận, một bên Chơi mới thì bên kia về Trang chính ngay.
- Sửa khi rà mã: Chơi mới từng gạt cả bản dự phòng còn tốt khi bản chính chỉ lỗi đọc đĩa. Đã có test. Sửa khi thử: thông báo hai dòng làm nút Thử lưu lại bị cắt trên iPhone.
- Chưa thử: đầy bộ nhớ thật, bốn hàng nút Trang chính trên iPhone thấp hơn, VoiceOver, iOS 18 và máy thật.

### Kết quả xác nhận FX03

- `LevelTransition.swift` giữ lượt sắp vào và độ mờ. `GameScene.enter` bắt đầu hiệu ứng, tấm đen nằm dưới HUD.
- 101 test đạt trên iPhone 17 Pro Simulator 26.4, gồm 4 test mới. Build Debug và Release cho Simulator đạt, không có cảnh báo từ mã.
- Phần lớn thử bằng bản sao tạm kéo mỗi pha lên 5 giây và đặt điểm xuất hiện gần cổng.
- iPhone 17 Pro Simulator 26.4: giữ Phải khi qua cổng thì đứng yên ở ải mới. Cổng 1-2 và Bản đồ có đích lỗi thì báo, không mờ. Chạm hai lần vào nút vào ải chỉ vào một lần. Tạm dừng ở cả hai pha và về màn hình chính lúc mờ ra đều chờ ở ải mới, save đúng ải.
- iPad Pro 13-inch (M5) Simulator 26.4: xoay dọc lúc mờ ra thì chờ ở Tạm dừng, đổi cỡ cửa sổ giữa hiệu ứng thì tấm đen vẫn phủ kín.
- Bản thật trên iPhone, bật Giảm chuyển động, quay video lúc vào 1-2 từ Bản đồ: không lóe phòng cũ.
- Sửa sau khi thử: ngón đặt xuống trong lúc mờ ra từng bị bỏ qua tới khi chạm lại. Đã thử lại giữ Phải ngay sau khi bấm Bắt đầu, giữ Phải qua cổng và chạm Tương tác ba lần liên tiếp.
- Chưa thử: hai cửa sổ cùng chuyển ải, VoiceOver, 30 fps, iOS 18 và máy thật.

### Kết quả xác nhận S01

- 109 unit test đạt trên iPhone 17 Pro Simulator 26.4, gồm mức âm, file tiếng trong bundle và tiếng phát ra khi bắn, trúng quái, mất HP, bật điện, cửa mở.
- Bản đầu tự tổng hợp nghe giống tiếng bíp nên đã thay bằng bản phối từ bản thu mở. Chủ dự án nghe và duyệt cả năm tiếng mới ngày 31/12/2026.
- Tiếng súng dùng bản thu của Vincent Sevedge, coi như CC BY 3.0. Trước khi phát hành phải ghi công trong app hoặc trang giới thiệu, hoặc thay bản thu. Xem [CREDITS](../ArtSource/Audio/CREDITS.md).
- Chưa có kết quả riêng trên máy thật cho nút im lặng, nhạc app khác, cuộc gọi, rút tai nghe và độ trễ khi giữ Bắn 30 giây. Nếu khựng thì xét `AVAudioEngine` thành thay đổi riêng.

### Kết quả xác nhận ART01

- `ArtSource/Area01/export.py` xuất bốn atlas `Runner`, `Weapons`, `Effects`, `Area01`. `PlayerNode` giữ thân, súng và hai hiệu ứng, neo nòng (13, 13,5). `PixelGrid` chọn số ô camera và căn pixel. Mô phỏng và đường đạn không đổi.
- 114 unit test đạt, gồm 5 test mới. Build Debug, iPhone 17 Pro Simulator 26.4.
- Ảnh chụp gốc: mọi mép pixel của sàn và người nằm trên lưới 3 px. Chân chạm mép sàn và mép bục. Quay trái, quay phải và sát tường trái, phải đều đúng.
- Video: chớp nòng ra từ nòng khi đứng, chạy và nhảy, cách đều 12 khung. Chớp trúng đòn 4 khung theo đúng dáng, sau đó nhấp nháy. Hết HP, thử lại, qua cổng và Tạm dừng ở phòng mẫu đều đúng.
- Khi sát bục, đầu súng và chớp vẽ đè lên bục như đã nêu trong plan.
- Review sau khi code: khối cao 4 ô cuối ải nay có đủ hai hàng tấm thay vì nửa dưới tối trơn, bỏ một lần gán vị trí người thừa.
- iPhone 17 Pro Max: thấy 13,75 ô, chơi từ đầu ải tới khi mở cửa, quay đầu liên tục khi giữ Bắn thì súng và chớp lật đúng hướng, Tạm dừng khi đang giữ Bắn không để lại chớp.
- iPad Pro 13: cửa sổ nhỏ gần vuông, kéo rộng khi đang chơi rồi phóng toàn màn hình đều đúng khung. Mép pixel của sàn nằm trên lưới 5 px ở toàn màn hình, 3 px ở cửa sổ vừa.
- Chưa thử iPad mini, iPad Pro 11, quay đầu trúng đúng khung đang chớp, iOS 18, máy thật. Chưa đo FPS, số node và draw call.

### Kết quả xác nhận ART02

- `PlayerAnimation` chọn dáng từ vị trí và trạng thái chạm đất sau mỗi bước. `PlayerNode` đổi thân, bóng trắng, súng và nòng theo dáng. Mô phỏng và đường đạn không đổi.
- `export.py` xuất 21 dáng kèm bóng trắng. Bỏ `idle_01`, `idle_03` vì trùng hình và `hurt_00` vì chưa dùng.
- Bản đầu có 8 hình chạy, đổi hình mỗi 5 đơn vị. Chủ dự án thử máy thật ngày 31/12/2026 thấy hơi chậm và chưa mượt, rồi chọn bản C: 16 hình, bước ngắn còn 80%, đổi hình mỗi 2 đơn vị. Chân guồng từ 3,4 lên 4,25 vòng mỗi giây. `run_cycle.py` dựng hình từ script U09. Tốc độ chạy không đổi.
- Đáp khi đang chạy thì chạy tiếp ngay, không khuỵu, vì khuỵu 100 ms sẽ trượt chân khoảng 0,85 ô. Đẩy vào tường thì đứng.
- 127 unit test đạt với bản C, có test đối chiếu dáng trong mã với `sockets.csv`. Build Debug, iPhone 17 Pro Simulator 26.4.
- Bản C trên iPhone 17 Pro Simulator 26.4: chạy hai hướng, quay đầu và bật nhảy đúng, gần như mỗi khung một hình, chân chạm sàn, chớp ở đầu nòng. Các mục xem trên app bên dưới làm với bản đầu.
- Video 60 hình/giây: chạy hai hướng, nhảy, rơi, đáp, dừng và quay đầu đổi dáng đúng. Khuỵu đủ 6 khung khi đáp đứng yên. Chớp ra từ nòng khi chạy, rơi và khuỵu. Tạm dừng giữa lúc nhảy rồi Tiếp tục, hết HP rồi thử lại đều đúng.
- Khi khuỵu, tia cao hơn nòng 4 px hình vì độ cao đạn cố định 13 đơn vị, đã nêu trong plan.
- Review sau khi code: 26 hình khớp nguồn từng pixel. Trúng đòn khi đang chạy thì bóng trắng đổi theo dáng. Sang ải ở phòng mẫu giữa lúc nhảy thì về dáng đứng, không khuỵu nhầm. Mã game không phải sửa, chỉ giới hạn số bước của ba vòng lặp trong test.
- iPad Pro 13 Simulator 26.4: toàn màn hình và cửa sổ nhỏ đều đổi dáng đúng, chân chạm sàn, chớp ở đầu nòng. Trúng đòn khi đang rơi thì bóng trắng đúng dáng rơi. Thu nhỏ cửa sổ giữa lúc nhảy, người vẫn rơi và đáp bình thường.
- Chủ dự án thử bản C trên máy thật ngày 31/12/2026: đã mượt, ART02 đạt.
- Bản C chưa thử trên iPad. Chưa thử iPad mini, iPad Pro 11 và iOS 18.

### Kết quả xác nhận C09

- `LevelMap.crawlers` là danh sách quái có ID, được phép rỗng. `validate()` kiểm tra từng con và báo đúng ID sai.
- `LevelRun.crawlers` chỉ giữ con còn sống. Chơi lại, hồi sinh và mở lại save đều dựng đủ quái từ map. Save giữ schema 1, không lưu quái.
- Đạn trúng con gần nhất. Nhiều con chạm cùng bước chỉ mất 1 HP. Mỗi con có hình và hiệu ứng riêng theo ID.
- 1-1 giữ một `crawler-01` với vùng tuần tra cũ. Phòng mẫu `sample-s02` có thêm `crawler-02` tuần tra x = 10…14.
- 132 unit test đạt trên iPhone 17 Pro Simulator 26.4, gồm 5 test mới.
- Review sau khi code: không thấy lỗi logic. Sửa lớp vẽ để mắt và chớp trắng của một con không đè lên thân con khác khi chồng nhau. Chạy lại 132 test và build Debug đều đạt.
- iPhone 17 Pro Simulator 26.4, `sample-s02`: hạ con gần thì con xa vẫn tuần tra. Hai con báo đòn và lao độc lập. Hạ cả hai rồi Thử lại tại mốc thì có lại đủ, đầy HP. Hết HP rồi hồi sinh tại mốc chơi tiếp được.
- 1-1 trên cùng Simulator: một quái, bắn công tắc, qua cửa và tới Hoàn thành như trước.
- Chủ dự án xác nhận C09 đạt ngày 31/12/2026.
- Chưa thấy rõ lúc hai con chồng hẳn lên nhau hoặc bị bắn khi đang chồng. Chưa thử iPad, iOS 18 và máy thật.

### Kết quả xác nhận P01

- `PlayerProgress` có thêm `parts`, `gunLevel`, `armorLevel` và `collectedItemIDs`. `SavedRun.Checkpoint` có thêm `parts` và `collectedItemIDs`. Chưa nơi nào thay đổi các giá trị này, P02–P04 dùng tới.
- Mở save v1 thì giữ tiến trình và lượt dở, không cấp bù, ghi lại ngay với schema 2. Phục hồi từ bản dự phòng v1 cũng vậy. Không ghi được thì file v1 còn nguyên.
- Save mẫu và thật vẫn tách theo tên file như trước.
- Hai file v1 mẫu trong `BulletSagaProTests/Fixtures/` do app ghi, chép nguyên từ Simulator. File có checkpoint lấy từ save mẫu vì 1-1 chưa có checkpoint.
- Review sau khi code: không thấy lỗi logic. Thêm test cho save v1 lỗi đọc tạm thời rồi Đọc lại hoặc Chơi mới.
- 139 unit test đạt trên iPhone 17 Pro Simulator 26.4, gồm 7 test mới. Build Debug và Release đều đạt.
- Cùng Simulator, cài đè lên save v1: save thật giữ 1-1 đã qua và lượt dở. Save mẫu tiếp tục đúng mốc, bật công tắc rồi mở lại vẫn giữ, tới cổng thì ghi ải và nâng cấp. Bản chính hỏng thì phục hồi từ bản dự phòng v1 và giữ file lỗi.
- Bản app trước P01 gặp save v2 sẽ báo save mới hơn và ngừng ghi.
- Chủ dự án xác nhận P01 đạt ngày 31/12/2026.
- Chưa thử cài đè trên máy thật, iPad và iOS 18.

### Kết quả xác nhận P02

- `LevelRun` giữ gói đang rơi, ID đã nhặt và linh kiện tạm. ID dạng `a01-s01/crawler-01`, mỗi nguồn nhận một lần. Hết HP cùng bước chạm gói thì không nhận.
- `PartsDrop` đặt gói ở điểm gần nhất mà **người đứng được**, cùng mặt sàn với quái và không bị tường hay cửa đóng ngăn. Lý do: khe cao 1 ô dưới P4 của 1-2 quái chui vừa còn người thì không.
- `+5` hiện khoảng 0,75 giây trên chỗ nhặt, ẩn khi chồng dấu `!`. Tổng tạm nằm cạnh HP. Gói và bánh răng là hình tạm, chờ ART04.
- Để lại cho P03: mức đã nhặt còn 1, giữ phần tạm tại mốc, hút gói ở cổng và cộng kho. Hiện hồi sinh, sang ải hoặc rời lượt đều về 0, nên chưa phát hành P02 riêng.
- 150 unit test đạt trên iPhone 17 Pro Simulator 26.4, gồm 11 test mới. Build Debug đạt. Review sau khi code không thấy lỗi phải sửa.
- Simulator 26.4: iPhone 17 Pro chơi 1-1 tới Hoàn thành, `sample-s02` nhặt hai gói, tạm dừng và thử lại tại mốc. iPad Pro 13 toàn màn hình và cửa sổ khoảng 590 pt không chồng nút.
- Chủ dự án xác nhận P02 đạt ngày 31/12/2026.
- Chưa thử máy thật, iOS 18 và Giảm chuyển động. Chỗ rơi dưới bục thấp mới kiểm bằng unit test vì chưa có map nào như vậy.

### Kết quả xác nhận P03

- Chạm cổng thì hút gói sót, rồi cộng kho, ghi ID nguồn, mở ải và bỏ lượt dở trong một lần cập nhật. Sau cổng, nhặt gói nào vào kho ngay gói đó.
- Mức 5 hay 1 tính theo ID nguồn trong kho lúc chốt, nên hai cửa sổ cùng chốt một nguồn thì bên sau chỉ được 1. Số tạm trên HUD khi đó có thể cao hơn số vào kho, P06 hiện số thực.
- Hồi sinh và mở lại app giữ phần đã nhặt tại mốc. Quái đã cho đồ trước mốc không rơi lại.
- Bộ đếm về 0 ngay khi chốt, kể cả lúc gói còn đang bay, khác U10-05 trang 11. Gói bay khoảng 0,3 giây, chỉ là hình. Ải cuối và Giảm chuyển động thì gói biến mất ngay.
- Để lại cho P06: thông báo đã vào kho. Hiện chỉ có `+N` và số về 0.
- Review và chơi thử tìm ra một lỗi, đã sửa: bộ đếm nháy tổng cũ một frame khi chạm cổng.
- 158 unit test đạt trên iPhone 17 Pro Simulator 26.4, gồm 8 test mới. Build Debug và Release đều đạt.
- Simulator 26.4 với phòng mẫu: iPhone 17 Pro thử mốc, hồi sinh, mở lại, hút gói, nhặt sau cổng và chơi lại. iPad Pro 13 thử hai cửa sổ cùng một nguồn, kho 5 rồi 6.
- Chủ dự án xác nhận P03 đạt ngày 31/12/2026.
- Chưa thử máy thật, iOS 18 và Giảm chuyển động. Ghi lỗi lúc chốt mới kiểm bằng unit test.

### Kết quả T02

- Chủ dự án thử ngày 31/12/2026 trên iPhone 16 Pro Max, iOS 27.3. Cả 15 câu đã trả lời, không có câu “chưa”, vui 4/5.
- Được: nút bấm, trượt Bắn sang Nhảy, tầm nhảy, giữ Bắn từ xa, mất máu khi đứng chồng, độ rõ, độ mượt, tiếng và độ khó.
- Tốc độ chạy hơi chậm, muốn nhanh hơn chút khi map dài. Né quái được 4/5 lần, cũng thấy chậm.
- Hỏi về địa hình cao vì hiện chỉ nhảy được một lần trước khi chạm đất.
- Vui nhất là bắn và nhảy. Chán nhất là mới chỉ có bắn quái mở cổng.
- Muốn quái rơi vật phẩm để nâng cấp súng, trang phục và đồ dùng. Mỗi ải có vật phẩm khác nhau, chơi lại ải cũ rơi ít hoặc không rơi, boss khó hơn cho vật phẩm lớn hơn. Chủ dự án duyệt đưa bản nhỏ vào [thiết kế MVP](GAME_DESIGN.md#phát-triển-nhân-vật-trong-năm-ải-mvp--đã-duyệt), thay quyết định “chưa cho rơi đồ”. Trang phục, túi đồ và đồ ngẫu nhiên để sau MVP.
- Thứ tự đã duyệt: C07 → D04 → U10 → A01 → ART02 → C09 → P01–P06 → A01-S01. C10 làm trước A01-S02, C08 làm trước A01-S03.

### Kết quả xác nhận C07

- `PlayerBody.runSpeed` từ 7 lên 8,5 ô/s, thời gian ở trên không giữ nguyên nên tầm nhảy từ 5,8 lên 7,1 ô. Không đổi luật nào khác.
- 114 unit test đạt, không phải sửa test. Build Debug đạt.
- Chạy riêng `PlayerBody` và `Crawler`: nhảy tại chỗ né quái có cùng khoảng thời gian an toàn như trước. Vừa chạy tới vừa nhảy thì khoảng an toàn còn 23 bước thay vì 25.
- iPhone 17 Pro Simulator 26.4: chơi từ đầu tới màn Hoàn thành trong 8,4 giây, qua mọi bục, công tắc và cửa, camera theo kịp.
- Chủ dự án xác nhận tốc độ vừa ngày 31/12/2026. Chưa có số lần né quái ở tốc độ mới, xem lại ở T04. Chưa thử iPad.

### Thay đổi sau review D04 và U10

Chủ dự án duyệt đủ 11 mục ngày 31/12/2026. Luật chi tiết ở [D04](GAME_DESIGN.md#d04--linh-kiện-và-nâng-cấp), hình ở [U10 bản 02](design/U10/README.md), duyệt cùng ngày. Lần duyệt này gồm ba lựa chọn: hai súng dùng chung thời gian chờ, giữ Lính canh trong MVP bằng mã C10, súng cấp 3 có vệt đạn lõi trắng và chớp nòng lớn hơn.

| Mục | Thay đổi | Nơi làm |
|---|---|---|
| P0-1 | Mức 5 và 20 giữ theo từng nguồn tới khi chốt lần đầu, bỏ cấp bù save v1 | P01, P03, P07 |
| P0-2 | Chạm cổng thì tự hút gói đang rơi, sau cổng nhặt là cộng kho ngay | P03, P07 |
| P0-3 | Save v2 đọc được file v1 thật, gồm cả checkpoint | P01 |
| P1-1 | Giá mỗi nhánh 5 rồi 25 | P04 |
| P1-2 | Súng cấp 3 bắn 8 bước/phát, có vệt đạn và chớp nòng riêng | P04 |
| P1-3 | Cấp súng rút hồi xung 48, 42, 36 bước. Hai súng chung thời gian chờ | P04, C06 |
| P1-4 | Mở Nâng cấp từ Tạm dừng mọi lúc, Hết HP, Hoàn thành, có chấm báo | P05, P07 |
| P1-5 | Thông báo không chồng bộ đếm khi có 8 HP | P06 |
| P1-6 | Màn nhận lõi theo U09, thêm +20, thời gian, Nâng cấp và Thử lại | P07 |
| P1-7 | Lệnh mua kèm cấp đích, khóa nút ít nhất 0,3 giây | P04, P05 |
| P1-8 | Thêm C09 cho nhiều quái và C10 cho Lính canh | C09, C10 |

### Phạm vi U10

D04 đã duyệt danh sách cần vẽ. U10 dừng ở mockup trên iPhone, iPad toàn màn hình và cửa sổ hẹp. Dùng kiểu A3, hệ thống UI U06 và các cập nhật phần nhìn đã duyệt ở U09. ART04 đưa hình thật vào game.

| Mã hình | Nội dung |
|---|---|
| I01–I02 | Linh kiện thường màu đồng và gói lớn của mini boss |
| I03–I07 | Cầu chì đồng, giày phản lực, mô-đun xung, tụ điện xanh, lõi năng lượng |
| I08–I10 | Súng liên thanh cấp 1, 2, 3 |
| I11–I13 | Giáp cấp 1, 2, 3 |

Kiểm tra món nhặt được ở cỡ trong trận và trên menu. Chưa thay sprite nhân vật theo giáp hay làm lại hoạt ảnh cầm súng.

| Mã | Cảnh và trạng thái cần duyệt |
|---|---|
| U10-01 | Quái vừa rơi đồ |
| U10-02 | Chạm nhặt nguồn chưa nhặt +5, nguồn đã nhặt +1 và bộ đếm tạm. Kiểm tra HUD 8 HP cùng các nút, không che điểm đáp hoặc đòn báo trước |
| U10-03 | Bục cầu chì ở 1-1 trước và sau khi có giày |
| U10-04 | Thông báo nhận giày, xung và món bí mật. Không chồng bộ đếm khi có 8 HP và số hai chữ số |
| U10-05 | Chạm cổng tự hút gói còn rơi, cộng kho và chỉ chỗ nâng cấp. Nhặt sau cổng cộng kho ngay |
| U10-06 | Bản đồ có nút Nâng cấp kèm chấm báo, phân biệt ải còn món và đã lấy hết |
| U10-07 | Tạm dừng giữa ải, Tạm dừng sau cổng và Hết HP đều vào được Nâng cấp |
| U10-08 | Nâng cấp khi đủ tiền, thiếu tiền và tối đa |
| U10-09 | Mua thành công, thay đổi chỉ số và số dư, đang ghi, ghi lỗi và thử lại |
| U10-10 | Nhận lõi 1-5 theo bố cục U09, tăng HP theo cấp giáp, +20, thời gian, Nâng cấp và Thử lại |
| U10-11 | Thắng lại 1-5, chỉ nhận linh kiện chơi lại |
| U10-12 | Bắn súng cấp 1 và cấp 3, nhìn là phân biệt được |

### Kết quả xác nhận Q01

- `BulletSagaProTests` dùng Swift Testing, có 56 test cho di chuyển, HP, súng, quái, công tắc và cửa, input, map và tiến trình. Không sửa mã game, không lộ lỗi mới.
- Ải mới thêm vào danh mục tự được kiểm tra map. ID ải đã phát hành có test giữ cố định.
- Chạy đạt trên iPhone 17 Pro Simulator 26.4, khoảng 25 giây khi đã build sẵn. Build Release vẫn đạt và không kèm test.
- Trên bản sao tạm, làm hỏng 16 luật, mỗi file luật hai chỗ: test bắt được cả 16.
- Chưa phủ `GameScene`: thứ tự một bước mô phỏng, hết HP cùng lúc chạm cổng, camera. W05 đã phủ một phần, xem [kết quả W05](#kết-quả-xác-nhận-w05).
- Quy tắc chạy test ghi trong `AGENTS.md`.

## Khu 01 · MVP năm ải

[Hướng phát triển nhân vật](GAME_DESIGN.md#hướng-phát-triển-nhân-vật) đã duyệt. [A01](design/A01/README.md) đã chốt vị trí quái và đồ theo [ngân sách D04](GAME_DESIGN.md#d04--linh-kiện-và-nâng-cấp), có cuộc chạm trán cho phép dùng cả hai cách đánh ở 1-4. Các mã dựng ải lấy tọa độ và ID từ đó, xem thêm [việc các mã sau cần biết](design/A01/README.md#việc-các-mã-sau-cần-biết). P01–P06 có thể dùng phòng thử và hình tạm trước A01-S01.

| Mã | Việc duy nhất | Điểm dừng |
|---|---|---|
| A01 | Thiết kế khu 01 · xong | Đã duyệt [bản 01](design/A01/README.md): tên, bộ tile, sơ đồ có tọa độ, quái, vật phẩm và ID của [5 ải](GAME_DESIGN.md#phạm-vi-nội-dung). Phần sau 1-5 chỉ là ý tưởng. Chưa triển khai |
| ART02 | Animation di chuyển · xong | Đứng, chạy, nhảy và rơi không trượt chân khi chuyển trạng thái. Dùng `PlayerNode` và bảng neo trong `ArtSource/Area01/source/sockets.csv` |
| C09 | Nhiều quái trong ải · xong | `LevelMap` khai báo danh sách quái, mỗi con có ID cố định. `LevelRun` chạy, reset và hồi sinh từng con độc lập. 1-1 chơi như cũ. Có test |
| P01 | Kho linh kiện và save v2 · xong | Đọc file v1 thật bằng `decodeIfPresent`, gồm save có checkpoint, rồi ghi lại với `schema = 2`. Giữ quyền và tiến trình, không cấp bù, không báo hỏng. Tách save mẫu và thật. Có test bằng file v1 mẫu |
| P02 | Rơi và nhặt linh kiện · xong | Quái rơi gói ở chỗ an toàn, chạm nhận một lần theo ID nguồn, hiện số cộng và tổng tạm |
| P03 | Chốt thưởng và checkpoint · xong | Chạm cổng tự hút gói đang rơi và cộng kho một lần, sau cổng nhặt là cộng ngay. Nguồn chưa nhặt giữ mức đầy đủ khi chơi lại, nguồn đã nhặt còn 20%. Bỏ lượt mất phần tạm. Hồi sinh và mở lại đúng mốc, hai cửa sổ không nhận trùng mức đầy đủ của một nguồn |
| P04 | Luật nâng súng và giáp | Mỗi nhánh giá 5 rồi 25. Liên thanh 12, 10, 8 bước, chuẩn bị sẵn hồi xung 48, 42, 36 bước cho C06. Lệnh mua kèm cấp đích, gọi hai lần chỉ mua một cấp. Áp dụng ở lần vào ải hoặc hồi sinh kế tiếp. Súng cấp 3 có vệt đạn và chớp nòng riêng |
| P05 | Màn Nâng cấp | Mở từ Bản đồ, Tạm dừng mọi lúc và Hết HP, đóng về đúng chỗ. Chấm báo khi mua được. Khóa nút ít nhất 0,3 giây sau khi mua. Đủ trạng thái mua, thiếu, tối đa, đang ghi và thử lưu lại không trừ tiền lần nữa |
| P06 | Vật phẩm riêng và Bản đồ | Đánh dấu ải còn món, chốt cầu chì và tụ điện một lần tại cổng. Báo thưởng giữa ải, thông báo không chồng bộ đếm ở 8 HP. Giày, xung và lõi lần lượt ở C08, C06 và P07 |
| A01-S01 | Dựng 1-1 | Giữ địa hình hiện có, thêm bục cầu chì. Bắn mở cổng, ghi hoàn thành, quái rơi linh kiện. Thấy cầu chì trên cao, đường chính chỉ cần nhảy một lần |
| ART03 | Tile, cổng và nền khu 01 | 1-1 dùng hình thật đúng lưới 32 px/ô, mép bục rõ, giữ 60 FPS. Phần chạy trên máy thật xác nhận ở T04 hoặc T03. Thay nền tạm của Bản đồ bằng tranh đập và nhân vật U09, không để lộ ải chưa phát hành. Thêm tranh A3 cho Trang chính |
| T04 | Thử ải 1-1 hoàn chỉnh · bạn thử | Trả lời [phiếu T04](#phiếu-thử-trên-máy-thật). Không chặn, chưa thử thì dồn vào T03 |
| C10 | Lính canh | 5 HP, báo hướng trước 0,7 giây rồi phóng một viên chậm né được, không bắn từ ngoài khung nhìn. Rơi linh kiện như quái thường. Dùng hình tạm, có test |
| A01-S02 | Dựng 1-2 | Hạ quái bò và Lính canh thì cửa mở, không có công tắc. Đường chính chỉ cần nhảy một lần. Quay lại từ bản đồ được |
| C06 | Mô-đun xung | Lưu ngay khi nhặt, đổi súng, phá giáp rơ-le. Hồi xung theo cấp súng. Đổi súng giữ phần chờ còn lại, không bắn sớm hơn. Mở lại trước khi qua ải vẫn có xung |
| C08 | Nhảy hai lần | Qua 1-2 nhận giày một lần, giữ khi mở lại app, quay lại 1-1 lấy được cầu chì. Chưa có giày thì nhảy như cũ |
| A01-S03 | Dựng 1-3 | Tìm mô-đun trên đường nhánh rồi mở lối ra |
| A01-S04 | Dựng 1-4 | Vượt chướng ngại dưới áp lực chiến đấu, rơi không mất máu, lấy tụ điện ở đường phụ, hồi sinh đúng checkpoint không nhân đồ |
| ART04 | Quái và vật phẩm khu 01 | Quái đủ dáng tuần tra, báo đòn, tấn công và hồi. Cảnh báo vẫn rõ khi tắt tiếng. Không đổi hành vi |
| B01 | Thiết kế mini boss | Chốt nhịp đánh, tín hiệu né, vùng sát thương và thưởng |
| B02 | Hành vi mini boss | Một vòng báo đòn, đánh và hồi có thể né, reset được khi thua |
| T05 | Thử nhịp mini boss · bạn thử | Trả lời [phiếu T05](#phiếu-thử-trên-máy-thật) với boss bằng hình khối. Không chặn, chưa thử thì dồn vào T03 |
| ART05 | Bộ hình mini boss | Hình khớp nhịp đánh đã chốt, vùng sát thương không lệch hình |
| P07 | Thưởng boss và kết quả | Thắng thì gói boss tự về, lần đầu 20, sau đó 4. Lõi +1 HP một lần. Màn kết quả theo U09 và U10-10, có phần vừa nhận, mức HP theo cấp giáp, thời gian, Nâng cấp và Thử lại |
| A01-S05 | Dựng 1-5 | Thắng mini boss là xong ải, không có cổng. Nhận thưởng một lần, về bản đồ, khu 02 chưa mở |
| T03 | Đánh giá MVP · bạn thử | Ghi kết quả chơi offline 1-1 đến 1-5, chơi lại, mở lại app, lặp cổng và đo FPS trên máy mốc. Tách từng lỗi thành việc riêng. Đối chiếu app với U04–U10 trên iPhone và iPad, ghi rõ chỗ lệch thiết kế |

Ở T03, ghi thêm các quan sát sau trong cùng lượt đánh giá.

- Nhặt xung, chờ lưu rồi mở lại trước khi xong 1-3. Vẫn phá được rơ-le. Ở 1-4, người chơi chọn súng nào khi được tự do chọn, vì sao?
- Qua 1-5 lần đầu với 5 HP tối đa. Sau khi lưu và mở lại, người chơi có nhận ra mức 6 HP và tự chọn quay lại ải nào không? Thử lại 1-2 với xung, sau đó thắng lại 1-5. HP tối đa vẫn là 6. Ghi nhận nếu có thể đứng yên chịu đòn để thắng.
- Chơi liền 5 ải với súng cấp 1 và 5 HP, không cần cày. Kiểm tra thu nhập chính 40 trước boss, 60 khi nhặt đủ cả năm ải. Bỏ sót một gói rồi quay lại, gói đó vẫn cho 5. Quay lại 1-1 lấy cầu chì và thử nhặt lại hai món bí mật, mỗi món chỉ cộng 5 một lần.
- Thử với giáp cấp 2 và 3, nhận lõi tăng 6 → 7 và 7 → 8 HP. Chơi lại ở 8 HP vẫn cần né. Kiểm tra hồi sinh, hai cửa sổ, bấm mua liên tiếp và thử ghi lại khi lỗi không làm sai số dư.

## Mở rộng sau MVP

Dùng kết quả T03 để chọn tối đa một thử nghiệm về [tiến trình nhân vật](GAME_DESIGN.md#sau-mvp-mở-rộng-theo-kết-quả-chơi) cho đợt kế nếu có vấn đề cụ thể. Linh kiện và nâng cấp cơ bản đã đưa vào MVP ở D04. Chưa cam kết XP, trang phục, túi đồ hoặc đồ ngẫu nhiên theo lịch phát hành.

Bản 1.0 hướng tới 20 ải trong khu 01. Khi bắt đầu đợt tiếp, tạo một nhóm nhỏ cho 1-6 đến 1-10. Kiểm tra save đã qua 1-5 mở được 1-6. Chỉ mở khu 02 sau boss 1-20 khi khu 02 phát hành.

Khi thêm khu, tạo một mã thiết kế A02 rồi từng mã A02-S01, A02-S02… cho ải sắp làm. Nếu cần cơ chế, hiệu ứng hoặc bộ hình mới, tách thành mã dùng chung trước ải đầu tiên sử dụng nó. Một phiên dựng ải chỉ lắp nội dung đã có. Khi bảng dài, chuyển nhóm đã xong sang tài liệu khu tương ứng và giữ liên kết ở đây.
