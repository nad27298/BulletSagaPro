# Làm việc với BulletSagaPro

Trả lời và viết tài liệu bằng tiếng Việt. Dùng tiếng Anh cho tên Swift. Giữ iOS 18+, chơi đơn offline, nội dung nguyên bản. Chủ dự án quyết định sản phẩm, review, thử máy và quản lý Git.

## Hai luồng song song

| Luồng | Phạm vi ghi | Mốc và quyết định | Bàn giao local |
|---|---|---|---|
| MVP | Mã, project, tài nguyên và tài liệu chính, ngoài `docs/future/` | [Roadmap chính](docs/ROADMAP.md) | [HANDOFF.md](HANDOFF.md) |
| Thiết kế sau MVP | Chỉ `docs/future/` | [Roadmap tương lai](docs/future/ROADMAP.md) | [HANDOFF riêng](docs/future/HANDOFF.md) |

- Chọn luồng theo mã việc hoặc yêu cầu của chủ dự án, không theo model. Mã WD thuộc thiết kế sau MVP. Nếu mở từ root cho luồng này, đọc thêm [quy tắc riêng](docs/future/AGENTS.md). Mặc định dùng luồng MVP khi không có chỉ dẫn khác.
- Mỗi luồng có một người ghi. Hai luồng được chạy đồng thời trong phạm vi riêng. Bảng này là nơi tra cứu chung. Khi bắt đầu, xem mã đang làm và điểm dừng của bên kia nếu có bàn giao local. Đọc lại trước khi dùng kết quả có liên quan. Khi khác máy hoặc worktree, đối chiếu roadmap bên kia và nêu rõ nếu chưa có trạng thái mới nhất.
- Chỉ cập nhật roadmap và bàn giao của luồng mình. Khi cần phối hợp, ghi mã liên quan, điều đã chốt và điều cần bên kia xác nhận trong bàn giao của mình. Trỏ đến nguồn thay vì sao chép tiến độ. Không tự mở việc hoặc sửa file bên kia.
- Chủ dự án quyết định chuyển thiết kế tương lai sang triển khai. Khi có quyết định, người phụ trách MVP thêm mã và liên kết đúng bản đã duyệt vào roadmap chính. Duyệt ý tưởng chưa cấp quyền code.

## Đầu phiên

1. Đọc bàn giao của luồng mình trước khi làm việc. Trong các mục sau, `HANDOFF.md` và roadmap là của luồng đang làm. Nếu thiếu bàn giao trên clone hoặc worktree mới, chỉ tạo bản local cho luồng mình từ trạng thái thực và roadmap. Không đoán quyết định đã duyệt.
2. Kiểm tra branch, `git status --short` và diff liên quan. Đối chiếu mã và cấu hình nếu ghi chú đã cũ. Ưu tiên yêu cầu mới nhất của chủ dự án.
3. Chỉ mở phần cần thiết của [roadmap](docs/ROADMAP.md), [thiết kế](docs/GAME_DESIGN.md) hoặc [kiến trúc](docs/ARCHITECTURE.md). Kế hoạch không tự cấp quyền triển khai mốc tiếp theo.
4. Với công việc theo roadmap, mỗi luồng chat xử lý một mã. Tìm đúng dòng theo mã và đọc phần được dẫn chiếu. Nếu chủ dự án chỉ yêu cầu tiếp tục, lấy mã đang dở hoặc mã kế trong HANDOFF và đối chiếu roadmap. Không tự chuyển từ plan sang code.

## Trong phiên

- Mỗi việc có một kết quả quan sát được, phạm vi file và tiêu chí xong. Với thay đổi phức tạp, xác minh luồng, chủ sở hữu trạng thái, callback và vòng đời trước khi đề xuất kế hoạch.
- Nếu có skill tương ứng, dùng `ios-complex-logic-change` cho điều tra/lập kế hoạch, `implement-code-change` cho triển khai, thêm `app-resizability` khi đụng layout UIKit thích ứng. Chỉ dùng `ios-regression-case-review` khi được yêu cầu hoặc kế hoạch đã duyệt có bước đó.
- Ưu tiên thay đổi nhỏ, tận dụng mẫu sẵn có. Không sửa ngoài phạm vi, định dạng lại cả file, thêm dependency hoặc tầng kiến trúc dự phòng. Không thay đổi dữ liệu người chơi âm thầm.
- Trong từng luồng, nếu chủ dự án chia nhỏ việc song song, phân file và giao kèo dữ liệu trước. Một người tích hợp cập nhật roadmap và bàn giao của luồng. Không ghi đè diff của nhau.
- Sửa `BulletSagaPro/Game/` hoặc `BulletSagaProTests/` thì tự chạy unit test ngay khi code xong, trước khi báo chủ dự án, và chạy lại khi review, build và thử app. Đổi luật chơi, map, tiến trình hoặc save thì thêm test trong cùng mã. Test đỏ là chưa xong. Không sửa test chỉ để cho qua, nếu luật đổi có chủ ý thì nêu rõ. Không test giao diện và hiệu ứng, phần đó kiểm bằng app.
- Lệnh unit test, thay tên máy ảo và iOS theo `xcrun simctl list devices available` nếu máy không có. Phải ghi `OS`, thiếu thì Xcode chỉ tìm ở iOS mới nhất:

  ```bash
  xcodebuild test -project BulletSagaPro.xcodeproj -scheme BulletSagaPro -destination "platform=iOS Simulator,name=iPhone 17 Pro,OS=26.4" -parallel-testing-enabled NO -collect-test-diagnostics never
  ```

- Ngoài lệnh unit test trên, không build, chạy app, compiler, parser hoặc type-check nếu chưa được yêu cầu rõ. Không tự commit, push, stage, reset hoặc xóa thay đổi của người khác.

## Cuối phiên hoặc khi đổi agent

- Kiểm tra diff đúng phạm vi và `git diff --check` cho file được theo dõi. Kiểm tra riêng file mới. Phân biệt điều đã đọc, đã chạy và cần thử máy.
- Cập nhật tài liệu gốc khi quyết định hoặc mốc thực sự thay đổi. Cập nhật `HANDOFF.md` bằng cách thay trạng thái cũ, giữ việc dở còn liên quan. Mục tiêu dưới 250 từ, không chép hội thoại hoặc lịch sử commit.
- Mẫu gồm **bối cảnh/nhánh**, **đã xong**, **đang làm**, **còn vướng và chưa kiểm chứng**, **mã kế tiếp, điểm dừng và file cần đọc**. Ghi rõ nếu chưa được phép code.
- Tiến độ chỉ ghi ở `HANDOFF.md`, không duy trì bản riêng trong bộ nhớ của agent.
- `/HANDOFF.md` và `/docs/future/HANDOFF.md` được ignore. Không thêm cưỡng bức, không chứa bí mật. Git không đồng bộ hai file này giữa các máy hoặc worktree. Chuyển nội dung riêng nếu đổi môi trường.

## Gợi ý mở chat tiếp theo

Áp dụng cùng cách chọn cho cả hai luồng. Luôn đưa hai lựa chọn để chủ dự án chọn một, không gán cố định Astra cho thiết kế hay Opus cho MVP.

- Trong mục này ở câu trả lời và cuối `HANDOFF.md`, ghi **Model gợi ý** trước prompt. Chọn một model mỗi nhà và nêu ngắn gọn lý do theo việc kế tiếp. Với việc nhỏ đã rõ cách làm, ưu tiên OpenAI 6.2 Sol và Anthropic Sonnet 5.6. Với thiết kế phức tạp, điều tra lỗi khó hoặc nhiều trạng thái tương tác, cân nhắc OpenAI Astra và Anthropic Opus 5.6. Chủ dự án chọn model.
- Khi hoàn thành hoặc bàn giao công việc, kết thúc câu trả lời bằng mục **Chat tiếp theo — [mã] · [tên việc]**. Nêu ngắn gọn vì sao nên làm việc này và kết quả cần có.
- Nếu việc hiện tại còn dở, chờ duyệt hoặc chờ thử máy, giữ nguyên mã và nêu rõ cần quyết định hay bổ sung kết quả gì. Khi đã xong, chọn một mã chưa xong có đủ điều kiện theo roadmap. Không tự coi đề xuất là đã duyệt.
- Đưa đúng một prompt trong khối `text` để người dùng sao chép. Ghi tên dự án, mã, mục tiêu, tài liệu cần đọc và điểm dừng. Lưu cùng prompt ở cuối `HANDOFF.md`, thay prompt cũ. Không tự chạy prompt.
