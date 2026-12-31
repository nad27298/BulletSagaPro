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
        /// File hỏng hoặc của bản mới hơn. Không ghi gì trong phiên này để giữ nguyên file.
        case unreadable
        /// Lần ghi gần nhất lỗi, thử lại ở lần đổi kế tiếp hoặc khi vào nền.
        case writeFailed
    }

    private(set) var data: SaveData
    private(set) var problem: Problem?

    /// Scene của cửa sổ đang giữ lượt đã lưu, `nil` khi lượt đó từ lần mở app trước hoặc cửa sổ đã đóng.
    @ObservationIgnored private weak var runOwner: AnyObject?
    @ObservationIgnored private var savedRevision: Int
    @ObservationIgnored private var isWriting = false
    private let fileURL: URL
    private let writeQueue = DispatchQueue(label: "SaveStore.write")

    /// `initialProgress` khác `nil` thì bỏ qua file đang có và ghi đè bằng tiến trình này.
    init(fileURL: URL, initialProgress: PlayerProgress? = nil) {
        self.fileURL = fileURL
        if let initialProgress {
            data = SaveData(revision: 1, progress: initialProgress)
            savedRevision = 0
            write()
            return
        }

        do {
            let loaded = try Self.load(from: fileURL)
            data = loaded
            savedRevision = loaded.revision
        } catch CocoaError.fileReadNoSuchFile {
            data = SaveData()
            savedRevision = 0
        } catch {
            Logger().error("Không đọc được save: \(error, privacy: .public)")
            data = SaveData()
            savedRevision = 0
            problem = .unreadable
        }
    }

    static func defaultURL(fileName: String) -> URL {
        URL.applicationSupportDirectory.appending(path: fileName)
    }

    var hasUnsavedChanges: Bool {
        savedRevision != data.revision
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

    /// Ghi ải đã qua cùng thưởng và bỏ lượt của `owner` trong một lần ghi.
    func complete(_ levelID: String, in regions: [LevelRegion], owner: AnyObject) {
        let ownsRun = runOwner === owner
        update {
            $0.progress.complete(levelID, in: regions)
            if ownsRun {
                $0.run = nil
            }
        }
    }

    /// Chờ ghi xong mọi thay đổi. Dùng khi app vào nền.
    func flush() {
        // Lần ghi đang chạy có thể là bản cũ hơn, chờ nó xong để không đè lên bản cuối.
        writeQueue.sync {}
        guard problem != .unreadable, hasUnsavedChanges, let bytes = encode() else {
            return
        }

        let url = fileURL
        let succeeded = writeQueue.sync {
            Self.writeFile(bytes, to: url)
        }
        finishWriting(revision: data.revision, succeeded: succeeded)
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
        guard problem != .unreadable, !isWriting, hasUnsavedChanges, let bytes = encode() else {
            return
        }

        isWriting = true
        let revision = data.revision
        let url = fileURL
        writeQueue.async { [weak self] in
            let succeeded = Self.writeFile(bytes, to: url)
            Task { @MainActor [weak self] in
                self?.isWriting = false
                self?.finishWriting(revision: revision, succeeded: succeeded)
            }
        }
    }

    private func finishWriting(revision: Int, succeeded: Bool) {
        // `flush()` có thể đã ghi bản mới hơn trước khi kết quả này về tới, lúc đó bỏ qua kết quả.
        if revision > savedRevision {
            guard succeeded else {
                problem = .writeFailed
                return
            }

            savedRevision = revision
            problem = nil
        }
        // Ghi tiếp thay đổi đến trong lúc chờ.
        write()
    }

    private func encode() -> Data? {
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

    private static func load(from url: URL) throws -> SaveData {
        let loaded = try JSONDecoder().decode(SaveData.self, from: Data(contentsOf: url))
        guard loaded.schema == SaveData.currentSchema else {
            throw CocoaError(.coderInvalidValue)
        }
        return loaded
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
