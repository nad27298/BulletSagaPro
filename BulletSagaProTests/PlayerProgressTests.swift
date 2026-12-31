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
        #expect(progress.complete("x-1", in: Self.regions) == nil)
        #expect(progress == PlayerProgress())
    }

    private static func makeRegion(
        _ id: String,
        levels: [String],
        upgrades: [String: String] = [:],
        boss: String? = nil
    ) -> LevelRegion {
        LevelRegion(
            id: id,
            levels: levels.map { LevelRegion.Level(id: $0, completionUpgradeID: upgrades[$0]) },
            bossLevelID: boss
        )
    }
}
