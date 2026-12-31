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

    @Test("Chốt ở cổng ghi kho, nguồn, ải và bỏ lượt trong một lần đổi, ghi lỗi rồi thử lại không cộng thêm")
    func completingBanksPartsOnce() throws {
        defer { cleanUp() }
        let window = Window()
        let store = SaveStore(fileURL: fileURL)
        store.saveRun(Self.checkpointRun, owner: window)
        store.flush()
        try setDirectoryWritable(false)
        let revision = store.data.revision
        store.complete("a-1", collecting: ["a-1/x": 5, "a-1/y": 5], in: Self.regions, owner: window)
        #expect(store.data.revision == revision + 1)
        store.flush()
        #expect(store.problem == .writeFailed)
        #expect(store.hasUnsavedProgress)

        try setDirectoryWritable(true)
        store.flush()
        store.flush()
        let reopened = SaveStore(fileURL: fileURL)
        #expect(reopened.data.progress.parts == 10)
        #expect(reopened.data.progress.collectedItemIDs == ["a-1/x", "a-1/y"])
        #expect(reopened.data.progress.completedLevelIDs == ["a-1"])
        #expect(reopened.data.run == nil)
    }

    @Test("Hai cửa sổ chốt cùng nguồn: một bên nhận đủ, bên sau nhận 1, lượt đang lưu còn nguyên")
    func secondWindowGetsLess() {
        defer { cleanUp() }
        let first = Window()
        let second = Window()
        let store = SaveStore(fileURL: fileURL)
        store.saveRun(Self.checkpointRun, owner: second)
        store.complete("a-1", collecting: ["a-1/x": 5], in: Self.regions, owner: first)
        #expect(store.data.progress.parts == 5)
        #expect(store.data.run == Self.checkpointRun)

        store.complete("a-1", collecting: ["a-1/x": 5], in: Self.regions, owner: second)
        #expect(store.data.progress.parts == 6)
        #expect(store.data.run == nil)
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

    @Test("Save v1 do app ghi giữ tiến trình và lượt dở, rồi được ghi lại với schema 2")
    func upgradesVersion1() throws {
        defer { cleanUp() }
        let old = try fixture("save-v1")
        try writeFiles(main: old, backup: nil)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == nil)
        #expect(!store.didRestoreBackup)
        #expect(!store.hasUnsavedProgress)
        #expect(store.data.progress.completedLevelIDs == ["a01-s01"])
        #expect(store.resumableRun == SavedRun(levelID: "a01-s01", checkpoint: nil))
        expectNoParts(store.data.progress)
        store.flush()
        #expect(!store.hasUnsavedChanges)

        let written = try decode(fileURL)
        #expect(written == store.data)
        #expect(written.schema == 2)
        #expect(written.revision == 6)
        #expect(try decode(backupURL).schema == 1)
        #expect(try decode(backupURL).progress == written.progress)

        // Đã là schema 2 thì mở lại không ghi thêm.
        let reopened = SaveStore(fileURL: fileURL)
        #expect(reopened.data == written)
        #expect(!reopened.hasUnsavedChanges)
        #expect(try keptFiles().isEmpty)
    }

    @Test("Save v1 có checkpoint thì tiếp tục đúng mốc sau khi chuyển schema")
    func upgradesVersion1Checkpoint() throws {
        defer { cleanUp() }
        try writeFiles(main: fixture("save-v1-checkpoint"), backup: nil)
        SaveStore(fileURL: fileURL).flush()

        let store = SaveStore(fileURL: fileURL)
        #expect(store.data.schema == 2)
        #expect(store.data.progress.completedLevelIDs == ["sample-s01"])
        #expect(store.data.progress.unlockedLevelIDs == ["sample-s02"])
        #expect(store.data.progress.weaponIDs == ["sample-pulse"])
        expectNoParts(store.data.progress)

        let saved = try #require(store.resumableRun)
        let checkpoint = try #require(saved.checkpoint)
        #expect(checkpoint.parts == 0)
        #expect(checkpoint.collectedItemIDs.isEmpty)
        let map = try #require(SampleLevels.maps.first { $0.id == saved.levelID })
        let run = LevelRun(map: map, maximumHealth: 5, restoring: checkpoint)
        #expect(run.activeCheckpoint?.id == "checkpoint-01")
        #expect(!run.switchDoor.isActivated)
        #expect(run.stepCount == 1951)
        #expect(run.savedRun == saved)
    }

    @Test("Bản chính hỏng thì phục hồi từ bản dự phòng v1, giữ nâng cấp và công tắc, ghi bản chính với schema 2")
    func upgradesVersion1Backup() throws {
        defer { cleanUp() }
        // Viết tay, vì các file v1 mẫu chưa có nâng cấp và công tắc đã bật.
        let backup = Data("""
        {
          "schema": 1,
          "revision": 7,
          "progress": {
            "completedLevelIDs": ["a-1"],
            "unlockedLevelIDs": ["a-2"],
            "upgradeIDs": ["core"],
            "weaponIDs": ["pulse"]
          },
          "run": {
            "levelID": "a-1",
            "checkpoint": {"id": "checkpoint", "isSwitchActivated": true, "stepCount": 120}
          }
        }
        """.utf8)
        let corrupt = Data("{ hỏng".utf8)
        try writeFiles(main: corrupt, backup: backup)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.didRestoreBackup)
        store.flush()
        #expect(try keptFiles() == [corrupt])

        let written = try decode(fileURL)
        #expect(written.schema == 2)
        #expect(written.revision == 8)
        #expect(written.progress.completedLevelIDs == ["a-1"])
        #expect(written.progress.unlockedLevelIDs == ["a-2"])
        #expect(written.progress.upgradeIDs == ["core"])
        #expect(written.progress.weaponIDs == ["pulse"])
        #expect(written.run == Self.checkpointRun)
        expectNoParts(written.progress)
    }

    @Test("Không ghi được lúc chuyển schema thì file v1 còn nguyên, ghi được thì thành schema 2")
    func keepsVersion1WhenUpgradeFails() throws {
        defer { cleanUp() }
        let old = try fixture("save-v1")
        try writeFiles(main: old, backup: nil)
        try setDirectoryWritable(false)

        let store = SaveStore(fileURL: fileURL)
        store.flush()
        #expect(store.problem == .writeFailed)
        #expect(!store.hasUnsavedProgress)
        #expect(store.data.progress.completedLevelIDs == ["a01-s01"])
        #expect(try Data(contentsOf: fileURL) == old)

        try setDirectoryWritable(true)
        store.flush()
        #expect(store.problem == nil)
        #expect(try decode(fileURL) == store.data)
        #expect(try decode(fileURL).schema == 2)
    }

    @Test("Save v1 lỗi đọc tạm thời thì Đọc lại hoặc Chơi mới vẫn dùng file đó và chuyển schema", arguments: [false, true])
    func upgradesVersion1AfterReadError(startsOver: Bool) throws {
        defer { cleanUp() }
        // Thư mục nằm đúng chỗ của file nên đọc lỗi mà không phải nội dung hỏng.
        try FileManager.default.createDirectory(at: fileURL, withIntermediateDirectories: true)
        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .unreadable)

        try FileManager.default.removeItem(at: fileURL)
        try fixture("save-v1").write(to: fileURL)
        if startsOver {
            #expect(store.startOver())
        } else {
            store.reload()
        }
        store.flush()
        #expect(store.problem == nil)
        #expect(store.data.progress.completedLevelIDs == ["a01-s01"])
        #expect(try decode(fileURL) == store.data)
        #expect(try decode(fileURL).schema == 2)
        #expect(try keptFiles().isEmpty)
    }

    @Test("Save v2 giữ kho, cấp và phần tạm tại mốc khi đọc rồi ghi lại")
    func keepsVersion2Fields() throws {
        defer { cleanUp() }
        let bytes = Data("""
        {
          "schema": 2,
          "revision": 3,
          "progress": {
            "completedLevelIDs": [],
            "unlockedLevelIDs": [],
            "upgradeIDs": [],
            "weaponIDs": [],
            "parts": 12,
            "gunLevel": 3,
            "armorLevel": 2,
            "collectedItemIDs": ["a-1/crawler-01"]
          },
          "run": {
            "levelID": "a-2",
            "checkpoint": {
              "id": "checkpoint",
              "isSwitchActivated": false,
              "stepCount": 60,
              "parts": 6,
              "collectedItemIDs": ["a-2/crawler-01", "a-2/crawler-02"]
            }
          }
        }
        """.utf8)
        try writeFiles(main: bytes, backup: nil)
        let store = SaveStore(fileURL: fileURL)
        #expect(!store.hasUnsavedChanges)
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()

        let written = try decode(fileURL)
        #expect(written.progress.weaponIDs == ["pulse"])
        #expect(written.progress.parts == 12)
        #expect(written.progress.gunLevel == 3)
        #expect(written.progress.armorLevel == 2)
        #expect(written.progress.collectedItemIDs == ["a-1/crawler-01"])
        #expect(written.run?.checkpoint?.parts == 6)
        #expect(written.run?.checkpoint?.collectedItemIDs == ["a-2/crawler-01", "a-2/crawler-02"])
    }

    @Test("Save v1 thiếu trường vốn phải có thì vẫn là hỏng, không thành tiến trình trống")
    func rejectsIncompleteVersion1() throws {
        defer { cleanUp() }
        let main = Data(#"{"schema": 1, "revision": 1, "progress": {"completedLevelIDs": ["a-1"]}}"#.utf8)
        try writeFiles(main: main, backup: nil)
        let store = SaveStore(fileURL: fileURL)
        store.flush()
        #expect(store.problem == .unreadable)
        #expect(try Data(contentsOf: fileURL) == main)
    }

    /// Save cũ không được cấp bù linh kiện.
    private func expectNoParts(_ progress: PlayerProgress) {
        #expect(progress.parts == 0)
        #expect(progress.gunLevel == 1)
        #expect(progress.armorLevel == 1)
        #expect(progress.collectedItemIDs.isEmpty)
    }

    /// File save do app bản schema 1 ghi ra, chép nguyên từ máy ảo.
    private func fixture(_ name: String) throws -> Data {
        let url = try #require(Bundle(for: Window.self).url(forResource: name, withExtension: "json"))
        return try Data(contentsOf: url)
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
