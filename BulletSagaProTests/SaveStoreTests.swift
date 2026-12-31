//
//  SaveStoreTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import Foundation
import Testing
@testable import BulletSagaPro

/// Mỗi test dùng một thư mục tạm riêng, không đụng save của app.
struct SaveStoreTests {
    private final class Window {}

    private static let regions = [
        LevelRegion(
            id: "a",
            name: "a",
            levels: [
                LevelRegion.Level(id: "a-1", name: "a-1", completionUpgradeID: "core"),
                LevelRegion.Level(id: "a-2", name: "a-2", completionUpgradeID: nil)
            ],
            bossLevelID: nil
        )
    ]

    private static let checkpointRun = SavedRun(
        levelID: "a-1",
        checkpoint: SavedRun.Checkpoint(id: "checkpoint", isSwitchActivated: true, stepCount: 120)
    )

    private let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)

    private var fileURL: URL {
        directory.appending(path: "save.json")
    }

    private var backupURL: URL {
        directory.appending(path: "save.backup.json")
    }

    @Test("Chưa có file thì bắt đầu mới và chưa ghi gì")
    func startsEmpty() {
        let store = SaveStore(fileURL: fileURL)
        store.flush()
        #expect(store.data == SaveData())
        #expect(store.problem == nil)
        #expect(!FileManager.default.fileExists(atPath: fileURL.path))
    }

    @Test("Mở lại giữ vũ khí nhặt giữa ải, nâng cấp và lượt tại mốc")
    func reopenKeepsProgressAndRun() {
        defer { cleanUp() }
        let window = Window()
        let store = SaveStore(fileURL: fileURL)
        store.complete("a-1", in: Self.regions, owner: window)
        store.saveRun(Self.checkpointRun, owner: window)
        // Chưa qua ải của lượt này.
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()
        #expect(!store.hasUnsavedChanges)

        let reopened = SaveStore(fileURL: fileURL)
        #expect(reopened.data == store.data)
        #expect(reopened.data.progress.weaponIDs == ["pulse"])
        #expect(reopened.data.progress.upgradeIDs == ["core"])
        #expect(reopened.resumableRun == Self.checkpointRun)

        // HP tối đa không cộng dồn khi tải lại và nhận lại.
        reopened.complete("a-1", in: Self.regions, owner: window)
        #expect(reopened.data.progress.maximumHealth(healthUpgradeIDs: ["core"]) == 6)
        #expect(reopened.data.progress.maximumHealth(healthUpgradeIDs: []) == 5)
    }

    @Test("Đổi liên tiếp thì file giữ bản cuối, kể cả khi không vào nền")
    func keepsLatestChange() async throws {
        defer { cleanUp() }
        let store = SaveStore(fileURL: fileURL)
        for index in 0..<20 {
            store.updateProgress { $0.collectWeapon("weapon-\(index)") }
        }
        for _ in 0..<200 where store.hasUnsavedChanges {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(!store.hasUnsavedChanges)
        #expect(SaveStore(fileURL: fileURL).data == store.data)
    }

    @Test("Đổi ngay sau khi vào nền, lúc kết quả ghi trước chưa về, vẫn được ghi")
    func savesChangeRightAfterFlush() async throws {
        defer { cleanUp() }
        let store = SaveStore(fileURL: fileURL)
        store.updateProgress { $0.collectWeapon("first") }
        store.updateProgress { $0.collectWeapon("second") }
        store.flush()
        store.updateProgress { $0.collectWeapon("third") }
        for _ in 0..<200 where store.hasUnsavedChanges {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(SaveStore(fileURL: fileURL).data == store.data)
    }

    @Test("Tới cổng thì ghi ải đã qua và bỏ lượt trong cùng một lần đổi")
    func completingClearsRun() {
        defer { cleanUp() }
        let window = Window()
        let store = SaveStore(fileURL: fileURL)
        store.saveRun(Self.checkpointRun, owner: window)
        let revision = store.data.revision
        store.complete("a-1", in: Self.regions, owner: window)

        #expect(store.data.revision == revision + 1)
        #expect(store.data.run == nil)
        #expect(store.data.progress.completedLevelIDs == ["a-1"])
    }

    @Test("Ghi lỗi thì giữ thay đổi, lần sau ghi được")
    func retriesAfterWriteFailure() throws {
        defer { cleanUp() }
        // Một file nằm đúng chỗ của thư mục nên không ghi được.
        try Data().write(to: directory)
        let store = SaveStore(fileURL: fileURL, initialProgress: PlayerProgress())
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()
        #expect(store.problem == .writeFailed)
        #expect(store.hasUnsavedChanges)
        #expect(store.data.progress.weaponIDs == ["pulse"])

        try FileManager.default.removeItem(at: directory)
        store.flush()
        #expect(store.problem == nil)
        #expect(!store.hasUnsavedChanges)
        #expect(SaveStore(fileURL: fileURL).data == store.data)
    }

    @Test("Mỗi lần ghi, bản dự phòng giữ bản đã ghi liền trước")
    func backupKeepsPreviousSave() throws {
        defer { cleanUp() }
        let store = SaveStore(fileURL: fileURL)
        store.updateProgress { $0.collectWeapon("first") }
        store.flush()
        #expect(!FileManager.default.fileExists(atPath: backupURL.path))

        let first = store.data
        store.updateProgress { $0.collectWeapon("second") }
        store.flush()
        #expect(try decode(backupURL) == first)
        #expect(try decode(fileURL) == store.data)
    }

    @Test("Bản chính hỏng hoặc thiếu thì dùng bản dự phòng và giữ file lỗi", arguments: [false, true])
    func restoresFromBackup(isMainMissing: Bool) throws {
        defer { cleanUp() }
        var backup = SaveData(revision: 3, run: Self.checkpointRun)
        backup.progress.complete("a-1", in: Self.regions)
        let corrupt = Data("{ hỏng".utf8)
        try writeFiles(main: isMainMissing ? nil : corrupt, backup: JSONEncoder().encode(backup))

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == nil)
        #expect(store.didRestoreBackup)
        #expect(store.data.progress == backup.progress)
        #expect(store.resumableRun == Self.checkpointRun)
        store.flush()
        #expect(try keptFiles() == (isMainMissing ? [] : [corrupt]))

        let reopened = SaveStore(fileURL: fileURL)
        #expect(reopened.data == store.data)
        #expect(!reopened.didRestoreBackup)
    }

    @Test("Schema mới hơn, kể cả khi đã đổi cấu trúc, thì không file nào bị đổi", arguments: [false, true])
    func neverChangesNewerSchema(isInBackup: Bool) throws {
        defer { cleanUp() }
        let newer = Data(#"{"schema": \#(SaveData.currentSchema + 1), "progress": "khác"}"#.utf8)
        let main = isInBackup ? Data("{ hỏng".utf8) : newer
        let backup = isInBackup ? newer : try JSONEncoder().encode(SaveData(revision: 1))
        try writeFiles(main: main, backup: backup)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .newerSchema)
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()
        store.reload()

        #expect(store.problem == .newerSchema)
        #expect(!store.startOver())
        #expect(!store.hasUnsavedProgress)
        #expect(store.data.progress.weaponIDs == ["pulse"])
        #expect(try Data(contentsOf: fileURL) == main)
        #expect(try Data(contentsOf: backupURL) == backup)
        #expect(try keptFiles().isEmpty)
    }

    @Test("Không còn bản nào đọc được thì chỉ ghi sau khi chọn chơi mới, giữ mọi file lỗi", arguments: [false, true])
    func startsOverOnlyWhenAsked(hasBackup: Bool) throws {
        defer { cleanUp() }
        let main = Data("{ hỏng".utf8)
        let backup = Data(#"{"schema": 0}"#.utf8)
        try writeFiles(main: main, backup: hasBackup ? backup : nil)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .unreadable)
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()
        #expect(try Data(contentsOf: fileURL) == main)
        #expect(try keptFiles().isEmpty)

        #expect(store.startOver())
        #expect(store.problem == nil)
        #expect(store.data.progress == PlayerProgress())
        #expect(try Set(keptFiles()) == (hasBackup ? [main, backup] : [main]))

        // Cửa sổ khác bấm Chơi mới sau đó không được xóa tiến trình vừa có.
        store.updateProgress { $0.collectWeapon("new") }
        #expect(!store.startOver())
        store.flush()
        #expect(SaveStore(fileURL: fileURL).data.progress.weaponIDs == ["new"])
    }

    @Test("Không giữ lại được file lỗi thì không tạo tiến trình mới")
    func startOverNeedsKeptFile() throws {
        defer { cleanUp() }
        let main = Data("{ hỏng".utf8)
        try writeFiles(main: main, backup: nil)
        let store = SaveStore(fileURL: fileURL)
        try setDirectoryWritable(false)
        #expect(!store.startOver())
        try setDirectoryWritable(true)

        #expect(store.problem == .unreadable)
        #expect(try Data(contentsOf: fileURL) == main)
    }

    @Test("Lỗi đọc đĩa thì không đụng file nào, đọc lại được thì dùng bản chính")
    func reloadsAfterReadError() throws {
        defer { cleanUp() }
        // Thư mục nằm đúng chỗ của file nên đọc lỗi mà không phải nội dung hỏng.
        let saved = SaveData(revision: 5, run: Self.checkpointRun)
        try writeFiles(main: nil, backup: JSONEncoder().encode(SaveData(revision: 4)))
        try FileManager.default.createDirectory(at: fileURL, withIntermediateDirectories: true)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .unreadable)
        store.reload()
        #expect(store.problem == .unreadable)
        #expect(try keptFiles().isEmpty)

        try FileManager.default.removeItem(at: fileURL)
        try JSONEncoder().encode(saved).write(to: fileURL)
        store.reload()
        #expect(store.problem == nil)
        #expect(store.data == saved)
        #expect(!store.didRestoreBackup)
    }

    @Test("Chọn chơi mới khi còn bản dùng được thì dùng bản đó", arguments: [false, true])
    func startOverPrefersReadableSave(isMainReadableAgain: Bool) throws {
        defer { cleanUp() }
        let main = SaveData(revision: 5, run: Self.checkpointRun)
        let backup = SaveData(revision: 4, run: SavedRun(levelID: "a-2", checkpoint: nil))
        try writeFiles(main: nil, backup: JSONEncoder().encode(backup))
        try FileManager.default.createDirectory(at: fileURL, withIntermediateDirectories: true)
        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .unreadable)

        if isMainReadableAgain {
            try FileManager.default.removeItem(at: fileURL)
            try JSONEncoder().encode(main).write(to: fileURL)
        }
        #expect(store.startOver())
        #expect(store.problem == nil)
        #expect(store.didRestoreBackup == !isMainReadableAgain)
        #expect(store.data.run == (isMainReadableAgain ? main.run : backup.run))
        store.flush()
        #expect(SaveStore(fileURL: fileURL).data == store.data)
    }

    @Test("Ghi lỗi thì chỉ ải và thưởng tính là tiến trình chưa ghi, lượt dở thì không")
    func reportsUnsavedProgress() throws {
        defer { cleanUp() }
        let window = Window()
        let store = SaveStore(fileURL: fileURL)
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()
        try setDirectoryWritable(false)
        store.saveRun(Self.checkpointRun, owner: window)
        store.flush()
        #expect(store.problem == .writeFailed)
        #expect(store.hasUnsavedChanges)
        #expect(!store.hasUnsavedProgress)

        store.complete("a-1", in: Self.regions, owner: window)
        store.flush()
        #expect(store.hasUnsavedProgress)

        try setDirectoryWritable(true)
        store.flush()
        #expect(store.problem == nil)
        #expect(!store.hasUnsavedProgress)
        #expect(SaveStore(fileURL: fileURL).data == store.data)
    }

    @Test("Hai cửa sổ: chỉ bên giữ lượt mới xóa hoặc cập nhật được")
    func onlyOwnerChangesRun() {
        defer { cleanUp() }
        let first = Window()
        let second = Window()
        let store = SaveStore(fileURL: fileURL)
        let secondRun = SavedRun(levelID: "a-2", checkpoint: nil)

        store.saveRun(Self.checkpointRun, owner: first)
        #expect(store.resumableRun == nil)
        store.clearRun(owner: second)
        store.refreshRun(secondRun, owner: second)
        store.complete("a-2", in: Self.regions, owner: second)
        #expect(store.data.run == Self.checkpointRun)

        store.saveRun(secondRun, owner: second)
        store.clearRun(owner: first)
        #expect(store.data.run == secondRun)
        store.clearRun(owner: second)
        #expect(store.data.run == nil)
    }

    @Test("Cửa sổ giữ lượt đã đóng thì lượt tiếp tục được ở cửa sổ khác")
    func runIsResumableAfterOwnerIsGone() {
        defer { cleanUp() }
        let store = SaveStore(fileURL: fileURL)
        var window: Window? = Window()
        if let window {
            store.saveRun(Self.checkpointRun, owner: window)
        }
        #expect(store.resumableRun == nil)
        window = nil
        #expect(store.resumableRun == Self.checkpointRun)
    }

    private func writeFiles(main: Data?, backup: Data?) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try main?.write(to: fileURL)
        try backup?.write(to: backupURL)
    }

    private func decode(_ url: URL) throws -> SaveData {
        try JSONDecoder().decode(SaveData.self, from: Data(contentsOf: url))
    }

    /// Nội dung các file lỗi được giữ lại.
    private func keptFiles() throws -> [Data] {
        try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.contains(".corrupt-") }
            .map { try Data(contentsOf: $0) }
    }

    private func setDirectoryWritable(_ isWritable: Bool) throws {
        try FileManager.default.setAttributes(
            [.posixPermissions: isWritable ? 0o755 : 0o555],
            ofItemAtPath: directory.path
        )
    }

    private func cleanUp() {
        try? FileManager.default.removeItem(at: directory)
    }
}
