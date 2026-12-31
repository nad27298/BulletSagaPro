# Kiến trúc đề xuất

**Công nghệ đã duyệt** — Swift, SwiftUI cho giao diện ứng dụng và SpriteKit cho màn chơi. Đề xuất giữ một app target. Chưa thêm package. Đây là lựa chọn cho iOS 18+ offline, chưa có benchmark hay gameplay trong repo.

## So sánh theo chi phí làm xong chương đầu

| Phương án | Lợi thế trong dự án này | Chi phí và điều kiện xem lại |
|---|---|---|
| SwiftUI + SpriteKit | [SpriteKit](https://developer.apple.com/documentation/spritekit) vẽ 2D qua Metal, [SpriteView](https://developer.apple.com/documentation/spritekit/spriteview) nhúng scene trực tiếp từ iOS 14. Dùng lại Swift, Xcode và quy trình debug hiện có | Cần tự làm điều khiển, quy ước map và kiểm tra dữ liệu. Phù hợp khi số khu ít |
| Godot | [TileMapLayer và TileSet](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html) hỗ trợ vẽ nhiều lớp và tái dùng địa hình | Học editor, scene và GDScript, thêm bước [xuất sang Xcode](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html). Ưu tiên nếu dựng nhiều màn bằng editor hoặc Android trở thành yêu cầu sớm |
| Unity | [Bộ công cụ 2D](https://docs.unity3d.com/6000.0/Documentation/Manual/Unity2D.html) có sprite, tilemap và physics | Thêm C#, editor và quy trình quản lý asset. Đáng cân nhắc nếu nhóm đã dùng Unity hoặc cần hệ sinh thái của nó |
| SwiftUI Canvas hoặc Metal trực tiếp | Giữ Swift và toàn quyền vẽ | Phải tự ghép thêm camera, quản lý sprite và nhiều công cụ. Chưa có yêu cầu render đặc biệt để bù công sức |

Đây là đánh giá cho một người làm, không xếp hạng tốc độ engine. Sau khi làm ải 1-2, đo thời gian dựng và sửa một phòng. Nếu phần lớn thời gian dành cho công cụ, thử dựng đúng phòng đó trong Godot trước khi đầu tư thêm vào importer.

## Ranh giới và thư mục

Tạo dần dưới [BulletSagaPro/](../BulletSagaPro/) khi có tính năng. Trong `Game/`, chia theo tính năng: luật và hình của cùng một vật nằm chung folder, `Core/` giữ scene, input và camera. Core Data mẫu không còn dùng nằm ở `Legacy/`. Giữ entry point hiện tại. Không cần ECS, event bus, singleton toàn game, package nội bộ hay protocol cho từng lớp.

| Vị trí dự kiến | Trách nhiệm |
|---|---|
| `App/ContentView.swift` | Giữ một `GameScene` ổn định bằng SwiftUI State cho mỗi cửa sổ. Hiển thị SpriteView, giữ trạng thái màn và lớp menu. Chuyển trạng thái ứng dụng cho scene |
| `App/Menu/` | Cột menu dùng chung và bảng Âm thanh. Chỉ nhận dữ liệu và hành động, không giữ trạng thái phiên |
| `Game/Core/GameScene.swift` | Điều phối frame, world node, camera và ánh xạ touch. Dựng node một lần. Không tạo lại scene khi SwiftUI vẽ lại |
| `Game/Core/GameHUD.swift` | Vẽ nút chơi, HP và tính vùng chạm theo khung, vùng an toàn. Không giữ trạng thái chơi |
| `Game/Player/`, `Game/Combat/`, `Game/Enemies/` | Giá trị Swift cho vị trí, vận tốc, HP, thời gian chờ và quy tắc va chạm. Node chỉ thể hiện kết quả |
| `Game/World/` | `LevelMap` giữ dữ liệu một ải và tự kiểm tra. `LevelCatalog` khai báo khu, thứ tự ải và tìm map theo ID, chỉ trả về map hợp lệ. `PlayerProgress` giữ tiến trình và quy tắc vào ải. Node của vật trong ải |
| `Resources/`, `Assets.xcassets/` | Âm thanh và atlas đã xuất. Xác minh tài nguyên có trong bundle và tên không trùng |
| `Save/` | `SaveStore` giữ tiến trình và lượt dở cho mọi cửa sổ, đọc file, kiểm tra schema và ghi tuần tự. `SaveData` là nội dung file |

Trạng thái hiện tại nằm ở [App](../BulletSagaPro/App/BulletSagaProApp.swift), [ContentView](../BulletSagaPro/App/ContentView.swift) và [Persistence](../BulletSagaPro/Legacy/Persistence.swift). Core Data đang lưu `Item.timestamp`. Không có tiến trình game để migrate. Theo [D02](ROADMAP.md#d02--kế-hoạch-triển-khai-khung-chơi), F01 sẽ bỏ giao diện Item và ngắt Core Data mẫu ở cả app lẫn preview. Giữ `Persistence.swift`, model và store trên máy.

## Vòng đời và hiển thị

- Dùng [scenePhase](https://developer.apple.com/documentation/swiftui/scenephase) tại view chứa game. Trạng thái phiên gồm đang chơi, tạm dừng và kết thúc. Hiệu ứng chuyển ải do `GameScene` giữ trong `LevelTransition`: mô phỏng đứng yên, ải chỉ đổi lúc màn đen hẳn hoặc khi scene dừng. Giữ lý do ứng dụng không hoạt động riêng để khi active lại không tự bỏ pause của người chơi.
- iPhone chỉ hỗ trợ ngang trái/phải. iPad giữ bốn hướng. Khi cửa sổ vuông hoặc dọc, chặn chơi và hướng dẫn xoay máy hoặc mở rộng cửa sổ.
- Mở app vào Trang chính, lượt mới chỉ bắt đầu khi người chơi chọn. Menu phủ lên cùng một `GameScene` đang dừng, không gỡ hoặc tạo lại scene. Màn nền và lớp mở trên nó là hai giá trị riêng, đóng lớp là về đúng nơi mở. Khi hết HP, scene tự dừng và chờ chọn. Khi đang chơi mà mất active, mất khung hợp lệ hoặc người chơi bấm Tạm dừng, xóa input, dừng mô phỏng, âm thanh và hiệu ứng. Khi active và khung hợp lệ trở lại, chờ người chơi bấm Tiếp tục. Khi tiếp tục, đặt lại mốc thời gian và phần dư. Nút tiếp tục thuộc SwiftUI để vẫn nhận được chạm khi SpriteView dừng.
- Bật [đa chạm](https://developer.apple.com/documentation/uikit/uiview/ismultipletouchenabled) trên SKView lúc scene gắn vào view. Theo dõi từng touch, xử lý cả ended và cancelled. Nút chơi thuộc cùng scene, không để lớp SwiftUI trong suốt chặn input. Giữ HUD tần suất cao trong SpriteKit.
- Thử `.resizeFill`, cập nhật camera và vùng chạm khi kích thước hoặc safe area thay đổi. SwiftUI truyền vùng an toàn theo hệ tọa độ của view, chuyển sang hệ HUD một lần. World dùng 16 đơn vị/ô. Camera thấy 11,5–13,75 ô dọc ở landscape, mở rộng chiều ngang theo tỉ lệ thật. `PixelGrid` chọn số ô để mỗi pixel hình khớp số nguyên pixel màn hình, cửa sổ không có mức khớp thì dùng 12 ô. HUD gắn camera, dùng thẳng đơn vị pt vì con của camera không chịu scale của camera.
- **Camera chừa chỗ cho tay · U09 đã duyệt, xong ở HUD01.** Khoảng từ chân tới đáy khung là số lớn hơn giữa 2 ô và 124 pt đổi ra ô. `CameraFollow` chỉ giữ độ cao chân đã làm mượt, `GameScene.updateCamera()` cộng khoảng chừa theo khung hiện tại và hạ giới hạn dưới của phòng tương ứng. Thân sàn vẽ thêm dưới y = 0. Camera hạ 16 ô/s, lên 8 ô/s. Ở hai biên, camera lùi qua mép phòng để mặt trong của tường nằm trong vùng an toàn, tránh Dynamic Island. Cảnh nâng khoảng 1,7 ô trên iPhone, 1,1 ô trên iPad hẹp và 0 trên iPad rộng. Kiểm tra lại trần và đỉnh nhảy ở bậc cao nhất.
- Menu và bản đồ ở SwiftUI, dùng `Shape` vát góc, `fontWidth` và ảnh nền. Một cột menu chung cho Trang chính, Tạm dừng, Âm thanh, Hết HP và Rời lượt.
- Camera có vùng chết ngang ±1,5 ô, nhìn trước 2 ô theo hướng chạy, ít bám theo cú nhảy ngắn. Giới hạn theo nửa khung nhìn. Căn giữa khi map nhỏ hơn viewport. Camera và người chơi được căn theo pixel màn hình tại bước vẽ, không làm tròn tọa độ mô phỏng.

## Một frame

Theo [chu trình SpriteKit](https://developer.apple.com/documentation/spritekit/responding-to-frame-cycle-events), đặt gameplay ở `update(_:)`. Chọn va chạm hình chữ nhật tự xử lý vì chỉ có sàn và bục tĩnh, cần kiểm soát nhảy chính xác. Tránh đồng thời cho SKPhysicsBody hay SKAction di chuyển cùng nhân vật.

1. Nhận trạng thái giữ và hàng đợi ngắn cho lần nhấn. Frame đầu chỉ đặt mốc. Tích lũy chênh lệch thời gian, chạy bước 1/60 s, tối đa 4 bước/frame. Bỏ thời gian quá hạn khi giật dài. Chênh lệch lệch dưới 1 ms so với 1/60 s được làm tròn thành một bước để tránh xen kẽ 0 và 2 bước. Không làm mất lần chạm ở frame có 0 bước hoặc dùng lặp khi có nhiều bước.
2. Mỗi bước xử lý hướng, nhảy, trọng lực và chuyển động theo từng trục. Kiểm tra các mặt vật cản đi qua từ vị trí cũ đến mới. Chặn ở mặt gần nhất, xóa vận tốc theo pháp tuyến. Chỉ nhận đứng đất khi đáp xuống hoặc có mặt đỡ. Hoãn dốc, bục động và sàn xuyên một chiều.
3. Cập nhật quái theo tuần tra → báo đòn → tấn công → hồi. Bắn bằng đoạn thẳng từ `position.x`, cao 13 đơn vị trên chân, tới giao điểm gần nhất trong tầm. Tầm tính từ điểm này, không phụ thuộc dáng hay nòng. Tường chặn trước mục tiêu, kiểm tra đường nhìn cả khi có trợ ngắm. Đạn chậm của địch kiểm tra đoạn di chuyển mỗi bước. Tính cooldown theo giây mô phỏng.
4. Áp sát thương, loại quái chết, xử lý nhặt đồ và tương tác. Ưu tiên hồi sinh nếu chết cùng bước với chạm cổng. Một ID chỉ nhận thưởng một lần. Dừng các bước còn lại khi rời trạng thái chơi.
5. Đồng bộ node, camera, HUD, phát hiệu ứng một lần theo sự kiện. Chớp và tia sáng vẽ từ nòng tới điểm trúng. Chỉ báo SwiftUI khi menu hoặc trạng thái phiên đổi. Tách hàm khi có hành vi thực, tránh biến scene thành nơi chứa mọi luật.

### Lớp hình · U09 đã duyệt

- World giữ 16 đơn vị/ô. Sprite 32 px/ô đặt kích thước node bằng nửa số pixel, nền 16 px/ô đặt bằng số pixel. Cả hai lọc nearest.
- Nhân vật gồm node thân và node súng con, neo theo bảng dáng trong [source.zip](design/U09/source.zip). Khung chạy lấy từ quãng đường đã đi, không dùng SKAction lặp theo thời gian.
- Tối đa ba lớp trong suốt phủ toàn màn. Đo ở ART03 khi có nền thật, bỏ tia nắng động trước nếu vượt 16,7 ms/frame.

## Khu vực và ải

- Một danh mục nội dung chỉ gồm các khu đã phát hành, thứ tự ải, ID ải boss cuối khu và điều kiện mở. Tách mỗi ải thành dữ liệu riêng gồm map, mục tiêu, vị trí xuất hiện, checkpoint nếu có và thưởng. Dùng chung GameScene. Chỉ tải map được chọn.
- Dùng chung quy tắc kiểm tra quyền vào ải cho bản đồ, cổng và khôi phục save. Bản đồ hiển thị khu bị khóa, từ chối chuyển nếu chưa đủ điều kiện. Khi hoàn thành, ghi nhận ID ải, mở khóa và thưởng một lần trong cùng thay đổi tiến trình. Cổng chỉ điều hướng sau đó.
- Phân biệt cuối bản phát hành với cuối khu. Hoàn thành 1-5 trong MVP chưa thắng boss khu. Khi có bản bổ sung 1-6, suy ra quyền vào từ 1-5 đã hoàn thành. Giữ các quyền đã cấp khi mở rộng danh mục. Không đánh số lại ID cũ.
- Checkpoint thuộc một lượt của một ải. Bỏ checkpoint khi chọn chơi lại hoặc sang ải khác. Đề xuất lưu mốc hồi sinh cùng ID ải đang chơi để tiếp tục sau khi đóng app. Khi chết, áp dụng [quy tắc hồi sinh](GAME_DESIGN.md#tiến-trình-đã-chốt).

### Tiến trình nhân vật trong MVP

- Dùng dữ liệu sẵn có trong [save](#lưu-offline). ID ải hoàn thành quyết định đường đi. ID vũ khí đã mở và ID nâng cấp quyết định năng lực. Khi nhặt xung ở 1-3, ghi quyền sở hữu ngay cả khi chưa qua ải. Khi chơi lại, cho dùng xung đã có để xử lý rơ-le.
- Với mỗi mở khóa duy nhất, dùng chính ID vũ khí hoặc nâng cấp để kiểm tra đã nhận. Khi nhận lõi, thêm ID một lần và tính lại HP tối đa từ HP cơ bản cùng tập nâng cấp. Không cộng dồn khi tải save, hồi sinh hay nhận lại cùng sự kiện. HP hiện tại và thời gian chờ bắn thuộc lượt chơi.
- Khi thêm hệ thống mới, chỉ lưu lựa chọn hoặc giá trị gốc cần khôi phục và quy định cách đọc save cũ ở mốc đó. MVP chưa cần trường XP, cấp, túi đồ, bộ tính chỉ số tổng quát hoặc hệ thống phân phối vật phẩm.

## Từ phòng thử tới bản đồ

Theo [quyết định D03](ROADMAP.md#quyết-định-đã-duyệt-cho-d03), map viết bằng giá trị Swift `LevelMap`, tọa độ gốc dưới trái. Chỉ dùng [Tiled JSON](https://doc.mapeditor.org/en/stable/reference/json-map-format/) khi cần chỉnh trực quan, lúc đó chuyển dữ liệu sang `LevelMap`. Thử một map orthogonal hữu hạn, ô 16 × 16, chỉ đọc object layer trước. Vẽ nền riêng. Không viết trình đọc toàn bộ Tiled.

- Mỗi khu và mỗi ải có ID bền vững. Lớp `solid` dùng rect, `spawn` dùng point có tên, `enemy` có loại và tuyến tuần tra, `gate` có ID và vùng chạm, đích suy từ thứ tự ải trong danh mục, `trigger` có ID cờ tiến trình. ID lưu game do tác giả đặt, không phụ thuộc thứ tự object.
- Nếu dùng Tiled, quy đổi tại loader. Map cao H pixel, rect góc trên trái (x,y) kích thước (w,h) có tâm SpriteKit (x+w/2, H-y-h/2). Point dùng (x,H-y). Từ chối layer offset, xoay và kiểu chưa hỗ trợ. Kiểm tra ID trùng, đích thiếu, spawn trong tường và điều kiện khóa đường về.
- Khi tương tác hợp lệ, khóa input, kiểm tra dữ liệu đích trước khi bỏ world cũ. Trong cùng scene, thay world node, xóa đạn và callback cũ, đặt spawn ngoài cổng, đặt camera rồi mở input nếu ứng dụng active. Nếu thất bại, giữ ải cũ và cho thử lại. Không phụ thuộc callback của animation đã pause.

## Lưu offline

Một slot `Codable` JSON trong [Application Support](https://developer.apple.com/documentation/foundation/url/applicationsupportdirectory). Snapshot gồm phiên bản schema, số thứ tự, ID ải đang chơi và checkpoint tùy chọn, ID ải hoàn thành và quyền đã mở, vũ khí đã mở và đang chọn, tập ID nâng cấp, công tắc và mục tiêu. Tính HP tối đa từ nâng cấp. Khi mở lại, xuất hiện đầy máu tại checkpoint hợp lệ hoặc đầu ải với tiến trình đã lưu. Không lưu node, đạn, quái hay vị trí giữa cú nhảy.

- Ghi sau khi hoàn thành ải, đổi ải, kích hoạt checkpoint, nhận thưởng bền vững, đổi súng hoặc mở đường. Gom thay đổi cùng bước thành một snapshot. Khi vào nền cố ghi phần còn bẩn, không chờ sự kiện thoát app.
- Chụp dữ liệu giá trị trên main actor. Một luồng ghi tuần tự giữ thứ tự snapshot, không chuyển SKNode sang nền. Trước mỗi lần ghi, đưa bản đã ghi thành công liền trước vào bản dự phòng, rồi [ghi nguyên tử](https://developer.apple.com/documentation/foundation/nsdata/writingoptions/atomic). Chỉ xác nhận đã lưu khi đúng phiên bản ghi thành công. Lỗi ghi giữ trạng thái bẩn và báo thử lại.
- Đọc và kiểm tra schema cùng ID trước khi áp dụng. Đọc riêng số schema trước, vì bản mới hơn có thể đã đổi cấu trúc. File hỏng thử bản dự phòng `save.backup.json`, đổi tên file lỗi để giữ lại. Schema mới hơn thì ngừng ghi và báo không tương thích. Không tự reset. Chỉ khởi tạo mới khi chưa có save hoặc người chơi xác nhận.
- Schema hiện tại là 2. Save v1 đọc xong được ghi lại ngay với schema 2, bản dự phòng giữ nội dung v1 tới lần ghi kế. Trường thêm sau v1 đọc bằng `decodeIfPresent` với mặc định, trường có từ v1 vẫn bắt buộc để nhận ra file hỏng.
- Core Data chỉ đáng xem lại khi thật sự có nhu cầu truy vấn nhiều quan hệ. Dùng UserDefaults cho tùy chọn âm thanh, không làm nguồn thứ hai cho tiến trình.

## Hiệu năng và âm thanh

Mục tiêu 60 fps, khoảng 16,7 ms/frame trên iPhone yếu nhất có thể thử. Đo trên máy thật với Instruments, xem frame chậm, CPU, cấp phát và bộ nhớ sau 20 lần qua cổng. Kiểm tra số node và draw call bằng [SKView](https://developer.apple.com/documentation/spritekit/skview). Dùng lại texture cùng khu qua [SKTextureAtlas](https://developer.apple.com/documentation/spritekit/sktextureatlas), chỉ thêm pool khi số đo cho thấy cần.

`SoundPlayer` phát tiếng thao tác bằng [AVAudioPlayer](https://developer.apple.com/documentation/avfaudio/avaudioplayer), mỗi `GameScene` giữ một bộ. Không dùng `SKAction.playSoundFileNamed` vì không chỉnh được âm lượng và action đứng lại khi scene pause. Audio session `.ambient` theo nút im lặng và không ngắt nhạc của app khác. Scene dừng thì cắt tiếng, tiếp tục không phát lại phần bị cắt. Đo độ trễ và số tiếng đồng thời trước khi cân nhắc AVAudioEngine.
