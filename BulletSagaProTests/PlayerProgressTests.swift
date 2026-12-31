//
//  PlayerProgressTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import Testing
@testable import BulletSagaPro

struct PlayerProgressTests {
    /// Hai khu, `a-3` là boss cuối khu a, `a-2` thưởng nâng cấp.
    private static let regions = [
        makeRegion("a", levels: ["a-1", "a-2", "a-3"], upgrades: ["a-2": "gun"], boss: "a-3"),
        makeRegion("b", levels: ["b-1", "b-2"])
    ]

    @Test("Người chơi mới chỉ vào được ải đầu")
    func startsWithFirstLevel() {
        let progress = PlayerProgress()
        #expect(progress.enterableLevelIDs(in: Self.regions) == ["a-1"])
        #expect(progress.nextUncompletedLevelID(in: Self.regions) == "a-1")
    }

    @Test("Qua ải thì mở ải kế và vẫn vào lại được ải cũ")
    func completingUnlocksNext() {
        var progress = PlayerProgress()
        progress.complete("a-1", in: Self.regions)

        #expect(progress.enterableLevelIDs(in: Self.regions) == ["a-1", "a-2"])
        #expect(progress.nextUncompletedLevelID(in: Self.regions) == "a-2")
    }

    @Test("Chỉ boss cuối khu mở khu kế")
    func onlyBossUnlocksNextRegion() {
        var progress = PlayerProgress()
        progress.complete("a-1", in: Self.regions)
        progress.complete("a-2", in: Self.regions)
        #expect(!progress.canEnter("b-1", in: Self.regions))

        progress.complete("a-3", in: Self.regions)
        #expect(progress.canEnter("b-1", in: Self.regions))
        #expect(!progress.canEnter("b-2", in: Self.regions))
    }

    @Test("Khu chưa có boss thì không mở khu kế")
    func regionWithoutBossKeepsNextLocked() {
        let regions = [
            Self.makeRegion("a", levels: ["a-1"]),
            Self.makeRegion("b", levels: ["b-1"])
        ]
        var progress = PlayerProgress()
        progress.complete("a-1", in: regions)

        #expect(!progress.canEnter("b-1", in: regions))
        #expect(progress.nextUncompletedLevelID(in: regions) == nil)
    }

    @Test("Nâng cấp chỉ nhận một lần, chơi lại không đổi tiến trình")
    func upgradeIsGrantedOnce() {
        var progress = PlayerProgress()
        progress.complete("a-1", in: Self.regions)
        #expect(progress.complete("a-2", in: Self.regions) == "gun")

        let saved = progress
        #expect(progress.complete("a-2", in: Self.regions) == nil)
        #expect(progress == saved)
        #expect(progress.upgradeIDs == ["gun"])
    }

    @Test("Nguồn mới cộng đủ, nguồn đã chốt còn 20%")
    func collectedSourceGivesLess() {
        var progress = PlayerProgress()
        progress.collect(["a-1/crawler-01": 5])
        #expect(progress.parts == 5)

        progress.collect(["a-1/crawler-01": 5, "a-1/crawler-02": 5])
        #expect(progress.parts == 11)
        #expect(progress.collectedItemIDs == ["a-1/crawler-01", "a-1/crawler-02"])

        // Cùng ID vật ở ải khác là nguồn khác.
        progress.collect(["a-2/crawler-01": 5])
        #expect(progress.parts == 16)
    }

    @Test("Bản sau thêm thưởng cho ải cũ thì chơi lại vẫn nhận")
    func upgradeAddedLaterIsGranted() {
        let oldRegions = [Self.makeRegion("a", levels: ["a-1"])]
        let newRegions = [Self.makeRegion("a", levels: ["a-1"], upgrades: ["a-1": "gun"])]
        var progress = PlayerProgress()
        #expect(progress.complete("a-1", in: oldRegions) == nil)
        #expect(progress.complete("a-1", in: newRegions) == "gun")
    }

    @Test("Bản sau chèn ải vào giữa không khóa lại ải đã mở")
    func insertedLevelKeepsUnlocks() {
        var progress = PlayerProgress()
        progress.complete("a-1", in: Self.regions)
        let newRegions = [Self.makeRegion("a", levels: ["a-1", "a-moi", "a-2", "a-3"])]

        #expect(progress.canEnter("a-2", in: newRegions))
        #expect(progress.canEnter("a-moi", in: newRegions))
        #expect(!progress.canEnter("a-3", in: newRegions))
    }

    @Test("ID lạ không vào được và không đổi tiến trình")
    func unknownLevelIsIgnored() {
        var progress = PlayerProgress()
        #expect(!progress.canEnter("x-1", in: Self.regions))
        #expect(progress.status(of: "x-1", in: Self.regions) == nil)
        #expect(progress.complete("x-1", in: Self.regions) == nil)
        #expect(progress == PlayerProgress())
    }

    @Test("Bản đồ: ải đã qua, đã mở và khóa kèm ải cần qua")
    func statusWithinRegion() {
        var progress = PlayerProgress()
        progress.complete("a-1", in: Self.regions)

        #expect(progress.status(of: "a-1", in: Self.regions) == .completed)
        #expect(progress.status(of: "a-2", in: Self.regions) == .open)
        #expect(progress.status(of: "a-3", in: Self.regions) == .lockedByLevel("a-2"))
    }

    @Test("Bản đồ: khu khóa báo boss khu trước, hạ boss chỉ mở ải đầu")
    func statusOfLockedRegion() {
        var progress = PlayerProgress()
        #expect(progress.status(of: "b-1", in: Self.regions) == .lockedByBoss("a-3"))
        #expect(progress.status(of: "b-2", in: Self.regions) == .lockedByBoss("a-3"))

        for levelID in ["a-1", "a-2", "a-3"] {
            progress.complete(levelID, in: Self.regions)
        }
        #expect(progress.status(of: "b-1", in: Self.regions) == .open)
        #expect(progress.status(of: "b-2", in: Self.regions) == .lockedByLevel("b-1"))
    }

    @Test("Bản đồ: khu trước chưa có boss thì khu sau khóa mà không trỏ tới ải nào")
    func statusWithoutBoss() {
        let regions = [
            Self.makeRegion("a", levels: ["a-1"]),
            Self.makeRegion("b", levels: ["b-1"])
        ]
        var progress = PlayerProgress()
        progress.complete("a-1", in: regions)

        #expect(progress.status(of: "b-1", in: regions) == .lockedByBoss(nil))
    }

    @Test("Bản đồ: trạng thái luôn khớp quyền vào, kể cả sau khi chơi lại và chèn ải")
    func statusMatchesPermission() {
        let newRegions = [
            Self.makeRegion("a", levels: ["a-1", "a-moi", "a-2", "a-3"], boss: "a-3"),
            Self.makeRegion("b", levels: ["b-1", "b-2"])
        ]
        var progress = PlayerProgress()
        for levelID in ["a-1", "a-2", "a-1"] {
            progress.complete(levelID, in: Self.regions)
        }

        #expect(progress.status(of: "a-2", in: newRegions) == .completed)
        #expect(progress.status(of: "a-3", in: newRegions) == .open)
        for regions in [Self.regions, newRegions] {
            for level in regions.flatMap(\.levels) {
                let status = progress.status(of: level.id, in: regions)
                #expect(status?.canEnter == progress.canEnter(level.id, in: regions))
            }
        }
    }

    @Test("Bản đồ chọn sẵn ải nên chơi, qua hết thì chọn ải xa nhất")
    func suggestsLevel() {
        var progress = PlayerProgress()
        #expect(progress.suggestedLevelID(in: Self.regions) == "a-1")

        progress.complete("a-1", in: Self.regions)
        #expect(progress.suggestedLevelID(in: Self.regions) == "a-2")

        for level in Self.regions.flatMap(\.levels) {
            progress.complete(level.id, in: Self.regions)
        }
        #expect(progress.suggestedLevelID(in: Self.regions) == "b-2")
    }

    private static func makeRegion(
        _ id: String,
        levels: [String],
        upgrades: [String: String] = [:],
        boss: String? = nil
    ) -> LevelRegion {
        LevelRegion(
            id: id,
            name: id,
            levels: levels.map { LevelRegion.Level(id: $0, name: $0, completionUpgradeID: upgrades[$0]) },
            bossLevelID: boss
        )
    }
}
