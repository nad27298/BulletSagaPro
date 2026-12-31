//
//  SaveStore.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import Foundation
import Observation
import OSLog

/// Giữ tiến trình và lượt dở dùng chung cho mọi cửa sổ, mỗi lần đổi thì ghi ra file.
@Observable
final class SaveStore {
    enum Problem {
        /// Không còn bản nào đọc được. Không ghi gì cho tới khi đọc lại được hoặc người chơi chọn chơi mới.
        case unreadable
        /// File của bản game mới hơn. Không ghi gì trong phiên này để giữ nguyên file.
        case newerSchema
        /// Lần ghi gần nhất lỗi, thử lại ở lần đổi kế tiếp hoặc khi vào nền.
        case writeFailed
    }

    private(set) var data: SaveData
    private(set) var problem: Problem?
    /// Tiến trình đang dùng lấy từ bản dự phòng, để báo cho người chơi.
    private(set) var didRestoreBackup = false

    /// Scene của cửa sổ đang giữ lượt đã lưu, `nil` khi lượt đó từ lần mở app trước hoặc cửa sổ đã đóng.
    @ObservationIgnored private weak var runOwner: AnyObject?
    /// Nội dung gần nhất chắc chắn đã nằm trong file. Lần ghi sau đưa nó vào bản dự phòng.
    private var savedData: SaveData?
    @ObservationIgnored private var isWriting = false
    private let fileURL: URL
    private let backupURL: URL
    private let writeQueue = DispatchQueue(label: "SaveStore.write")

    /// `initialProgress` khác `nil` thì bỏ qua file đang có và ghi đè bằng tiến trình này.
    init(fileURL: URL, initialProgress: PlayerProgress? = nil) {
        self.fileURL = fileURL
        backupURL = fileURL.deletingPathExtension().appendingPathExtension("backup.json")
        if let initialProgress {
            data = SaveData(revision: 1, progress: initialProgress)
            write()
            return
        }

        data = SaveData()
        open()
    }

    static func defaultURL(fileName: String) -> URL {
        URL.applicationSupportDirectory.appending(path: fileName)
    }

    var hasUnsavedChanges: Bool {
        savedRevision != data.revision
    }

    /// Còn ải đã qua hoặc thưởng chưa vào file, không tính lượt dở. Luôn `false` khi đang ngừng ghi.
    var hasUnsavedProgress: Bool {
        canWrite && data.progress != (savedData?.progress ?? PlayerProgress())
    }

    private var savedRevision: Int {
        savedData?.revision ?? 0
    }

    private var canWrite: Bool {
        problem != .unreadable && problem != .newerSchema
    }

    /// Lượt có thể tiếp tục, `nil` khi một cửa sổ đang chơi lượt đó.
    var resumableRun: SavedRun? {
        runOwner == nil ? data.run : nil
    }

    func updateProgress(_ change: (inout PlayerProgress) -> Void) {
        update { change(&$0.progress) }
    }

    /// Ghi lượt của `owner`, thay lượt đang lưu kể cả của cửa sổ khác.
    func saveRun(_ run: SavedRun, owner: AnyObject) {
        runOwner = owner
        update { $0.run = run }
    }

    /// Như `saveRun`, nhưng bỏ qua khi cửa sổ khác đang giữ lượt đã lưu.
    func refreshRun(_ run: SavedRun, owner: AnyObject) {
        guard runOwner === owner else {
            return
        }

        update { $0.run = run }
    }

    /// Bỏ lượt đã lưu nếu là của `owner`.
    func clearRun(owner: AnyObject) {
        guard runOwner === owner else {
            return
        }

        update { $0.run = nil }
    }

    /// Ghi ải đã qua cùng thưởng, cộng kho và bỏ lượt của `owner` trong một lần ghi.
    /// `items` là mức đầy đủ của các nguồn cần chốt, theo ID nguồn.
    func complete(
        _ levelID: String,
        collecting items: [String: Int] = [:],
        in regions: [LevelRegion],
        owner: AnyObject
    ) {
        let ownsRun = runOwner === owner
        update {
            $0.progress.collect(items)
            $0.progress.complete(levelID, in: regions)
            if ownsRun {
                $0.run = nil
            }
        }
    }

    /// Đọc lại file khi lần trước không đọc được, vì lỗi đọc có thể chỉ là tạm thời.
    func reload() {
        guard problem == .unreadable else {
            return
        }

        open()
    }

    /// Bắt đầu tiến trình mới khi không còn bản nào đọc được. Các file cũ được đổi tên để giữ lại.
    /// Lúc này bản chính hoặc bản dự phòng đọc lại được thì dùng bản đó thay vì bắt đầu mới.
    /// Trả về `false` và không ghi gì nếu không giữ được file cũ.
    func startOver() -> Bool {
        guard problem == .unreadable else {
            return false
        }

        open()
        // Bỏ từng file một, vì bản chính lỗi đọc đĩa thì chưa ai xem tới bản dự phòng.
        for url in [fileURL, backupURL] where problem == .unreadable {
            guard setAside(url) else {
                return false
            }
            open()
        }
        return problem != .unreadable
    }

    /// Người chơi đã thấy thông báo phục hồi.
    func acknowledgeRestore() {
        didRestoreBackup = false
    }

    /// Chờ ghi xong mọi thay đổi. Dùng khi app vào nền hoặc khi cần biết ngay kết quả.
    func flush() {
        // Lần ghi đang chạy có thể là bản cũ hơn, chờ nó xong để không đè lên bản cuối.
        writeQueue.sync {}
        guard canWrite, hasUnsavedChanges, let bytes = encode(data) else {
            return
        }

        let backupBytes = savedData.flatMap(encode)
        let succeeded = writeQueue.sync { [fileURL, backupURL] in
            Self.writeFiles(bytes, to: fileURL, backupBytes: backupBytes, to: backupURL)
        }
        finishWriting(data, succeeded: succeeded)
    }

    private func open() {
        switch Self.read(from: fileURL) {
        case .valid(let loaded):
            data = loaded
            savedData = loaded
            problem = nil
            upgradeSchema()
        case .newerSchema:
            problem = .newerSchema
        case .unreadable:
            problem = .unreadable
        case .missing:
            // Có thể app tắt giữa lúc phục hồi, khi file lỗi đã đổi tên mà bản chính chưa kịp ghi.
            openBackup(isMainMissing: true)
        case .corrupt:
            openBackup(isMainMissing: false)
        }
    }

    /// Ghi lại ngay save của schema cũ, trường mới đã có giá trị mặc định từ lúc đọc.
    private func upgradeSchema() {
        guard data.schema < SaveData.currentSchema else {
            return
        }

        data.schema = SaveData.currentSchema
        // Khác bản đã lưu để được ghi.
        data.revision += 1
        write()
    }

    private func openBackup(isMainMissing: Bool) {
        switch Self.read(from: backupURL) {
        case .valid(let backup):
            guard setAside(fileURL) else {
                problem = .unreadable
                return
            }

            data = backup
            data.schema = SaveData.currentSchema
            // Khác bản đã lưu để bản chính được ghi lại ngay.
            data.revision += 1
            savedData = backup
            problem = nil
            didRestoreBackup = true
            write()
        case .newerSchema:
            problem = .newerSchema
        case .missing where isMainMissing:
            data = SaveData()
            savedData = nil
            problem = nil
        case .missing, .corrupt, .unreadable:
            problem = .unreadable
        }
    }

    /// Đổi tên file lỗi để giữ lại, không đè lên file nào. File không có thì coi như xong.
    private func setAside(_ url: URL) -> Bool {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return true
        }

        let time = Int(Date.now.timeIntervalSince1970 * 1000)
        let keptURL = url.deletingPathExtension().appendingPathExtension("corrupt-\(time).json")
        do {
            try FileManager.default.moveItem(at: url, to: keptURL)
            return true
        } catch {
            Logger().error("Không giữ được file lỗi: \(error, privacy: .public)")
            return false
        }
    }

    private func update(_ change: (inout SaveData) -> Void) {
        var next = data
        change(&next)
        guard next != data else {
            return
        }

        next.revision += 1
        data = next
        write()
    }

    /// Mỗi lúc chỉ một lần ghi. Thay đổi đến trong lúc đó được gom vào lần ghi sau.
    private func write() {
        guard canWrite, !isWriting, hasUnsavedChanges, let bytes = encode(data) else {
            return
        }

        isWriting = true
        let written = data
        let backupBytes = savedData.flatMap(encode)
        writeQueue.async { [weak self, fileURL, backupURL] in
            let succeeded = Self.writeFiles(bytes, to: fileURL, backupBytes: backupBytes, to: backupURL)
            Task { @MainActor [weak self] in
                self?.isWriting = false
                self?.finishWriting(written, succeeded: succeeded)
            }
        }
    }

    private func finishWriting(_ written: SaveData, succeeded: Bool) {
        // `flush()` có thể đã ghi bản mới hơn trước khi kết quả này về tới, lúc đó bỏ qua kết quả.
        if written.revision > savedRevision {
            guard succeeded else {
                problem = .writeFailed
                return
            }

            savedData = written
            problem = nil
        }
        // Ghi tiếp thay đổi đến trong lúc chờ.
        write()
    }

    private func encode(_ data: SaveData) -> Data? {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            return try encoder.encode(data)
        } catch {
            Logger().error("Không mã hóa được save: \(error, privacy: .public)")
            problem = .writeFailed
            return nil
        }
    }

    private enum FileContent {
        case missing
        case valid(SaveData)
        case newerSchema
        case corrupt
        /// Lỗi đọc đĩa, chưa biết nội dung có hỏng hay không.
        case unreadable
    }

    /// Đọc riêng schema, vì phần còn lại của bản mới hơn có thể đã đổi cấu trúc.
    private struct Header: Decodable {
        let schema: Int
    }

    private static func read(from url: URL) -> FileContent {
        let bytes: Data
        do {
            bytes = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            return .missing
        } catch {
            Logger().error("Không đọc được save: \(error, privacy: .public)")
            return .unreadable
        }

        do {
            let schema = try JSONDecoder().decode(Header.self, from: bytes).schema
            guard schema <= SaveData.currentSchema else {
                return .newerSchema
            }
            guard schema >= 1 else {
                return .corrupt
            }
            return .valid(try JSONDecoder().decode(SaveData.self, from: bytes))
        } catch {
            Logger().error("Save bị hỏng: \(error, privacy: .public)")
            return .corrupt
        }
    }

    /// Ghi bản dự phòng trước bản chính. Kết quả chỉ tính theo bản chính.
    private nonisolated static func writeFiles(
        _ bytes: Data,
        to url: URL,
        backupBytes: Data?,
        to backupURL: URL
    ) -> Bool {
        if let backupBytes {
            _ = writeFile(backupBytes, to: backupURL)
        }
        return writeFile(bytes, to: url)
    }

    private nonisolated static func writeFile(_ bytes: Data, to url: URL) -> Bool {
        do {
            // Thư mục Application Support chưa có ở lần cài đầu.
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try bytes.write(to: url, options: .atomic)
            return true
        } catch {
            Logger().error("Không ghi được save: \(error, privacy: .public)")
            return false
        }
    }
}
