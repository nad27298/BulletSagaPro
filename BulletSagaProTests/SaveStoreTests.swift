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

    @Test("File hỏng hoặc schema mới hơn thì không bị ghi đè", arguments: [false, true])
    func neverOverwritesUnreadableFile(isNewerSchema: Bool) throws {
        defer { cleanUp() }
        let bytes = isNewerSchema
            ? try JSONEncoder().encode(SaveData(schema: SaveData.currentSchema + 1))
            : Data("{ hỏng".utf8)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try bytes.write(to: fileURL)

        let store = SaveStore(fileURL: fileURL)
        #expect(store.problem == .unreadable)
        store.updateProgress { $0.collectWeapon("pulse") }
        store.flush()

        #expect(store.problem == .unreadable)
        #expect(store.data.progress.weaponIDs == ["pulse"])
        #expect(try Data(contentsOf: fileURL) == bytes)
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

    private func cleanUp() {
        try? FileManager.default.removeItem(at: directory)
    }
}
