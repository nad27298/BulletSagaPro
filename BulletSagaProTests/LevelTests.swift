//
//  LevelTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct LevelCatalogTests {
    /// Tự bao gồm ải mới thêm vào danh mục.
    @Test("Mọi ải trong danh mục đều có map hợp lệ")
    func everyLevelLoads() throws {
        let levelIDs = LevelCatalog.regions.flatMap(\.levels).map(\.id)
        #expect(!levelIDs.isEmpty)
        #expect(Set(levelIDs).count == levelIDs.count)

        for levelID in levelIDs {
            #expect(try LevelCatalog.loadMap(id: levelID).id == levelID)
        }
    }

    @Test("Boss cuối khu phải thuộc chính khu đó")
    func bossBelongsToRegion() {
        for region in LevelCatalog.regions {
            if let bossLevelID = region.bossLevelID {
                #expect(region.levels.contains { $0.id == bossLevelID })
            }
        }
    }

    /// Save dùng các ID này, đổi là người chơi mất tiến trình.
    @Test("Mọi khu và ải có tên, khu trước khu khác phải có boss")
    func regionsAreReadyForMap() {
        for region in LevelCatalog.regions {
            #expect(!region.name.isEmpty)
            #expect(region.levels.allSatisfy { !$0.name.isEmpty })
        }
        #expect(LevelCatalog.regions.dropLast().allSatisfy { $0.bossLevelID != nil })
    }

    @Test("Dữ liệu mẫu có đủ ải mở, khóa, khu khóa và khu chưa phát hành")
    func samplesCoverMapStates() {
        let regions = SampleLevels.regions
        let progress = SampleLevels.makeProgress(completedCount: 1)

        #expect(progress.status(of: "sample-s01", in: regions) == .completed)
        #expect(progress.status(of: "sample-s02", in: regions) == .open)
        #expect(progress.status(of: "sample-s03", in: regions) == .lockedByLevel("sample-s02"))
        #expect(progress.status(of: "sample-b-s01", in: regions) == .lockedByBoss("sample-s04"))

        let unreleasedID = SampleLevels.unreleasedLevelID
        #expect(SampleLevels.maps.contains { $0.id == unreleasedID })
        #expect(progress.status(of: unreleasedID, in: regions) == nil)
        #expect(!progress.canEnter(unreleasedID, in: regions))
    }

    @Test("Tiến trình mẫu có vũ khí, qua phòng 1-2 thì tăng HP tối đa")
    func samplesGrantGear() {
        let ids = SampleLevels.healthUpgradeIDs
        let beforeUpgrade = SampleLevels.makeProgress(completedCount: 1)
        #expect(beforeUpgrade.weaponIDs == ["sample-pulse"])
        #expect(beforeUpgrade.maximumHealth(healthUpgradeIDs: ids) == 5)
        #expect(SampleLevels.makeProgress(completedCount: 2).maximumHealth(healthUpgradeIDs: ids) == 6)
    }

    @Test("Phòng mẫu có mốc đều hợp lệ và có phòng không mốc để đối chiếu")
    func sampleCheckpointsAreValid() throws {
        let maps = SampleLevels.maps.filter { $0.checkpoint != nil }
        #expect(maps.map(\.id).contains("sample-s02"))
        #expect(maps.map(\.id).contains("sample-b-s06"))
        #expect(maps.count < SampleLevels.maps.count)
        for map in maps {
            try map.validate()
        }
    }

    @Test("ID đã phát hành không đổi")
    func releasedIDsAreStable() {
        #expect(LevelCatalog.regions.first?.id == "a01")
        #expect(LevelCatalog.firstLevelID == "a01-s01")
        #expect(LevelCatalog.label(for: "a01-s01") == "1-1")
    }

    @Test("Ải không tồn tại thì báo lỗi")
    func unknownLevelFails() {
        #expect(throws: LevelMapError.self) {
            try LevelCatalog.loadMap(id: "khong-co")
        }
    }

    /// ID nguồn linh kiện sẽ vào save từ P01.
    @Test("1-1 có đúng một quái, giữ ID và vùng tuần tra")
    func firstLevelCrawlerIsStable() throws {
        let crawlers = try LevelCatalog.loadMap(id: "a01-s01").crawlers
        #expect(crawlers.map(\.id) == ["crawler-01"])
        #expect(crawlers.first?.patrolMinX == 19 * LevelMap.tileSize)
        #expect(crawlers.first?.patrolMaxX == 25 * LevelMap.tileSize)
    }

    @Test("1-1: đứng trên bục mới bắn tới công tắc")
    func firstLevelSwitchNeedsPlatform() throws {
        let map = try LevelCatalog.loadMap(id: "a01-s01")
        func shoot(fromTileX x: CGFloat, y: CGFloat) -> Shot.Hit {
            BasicGun.shoot(
                from: LevelMap.tilePoint(x: x, y: y),
                facing: 1,
                solids: map.solids + [map.door.rect],
                targets: [map.exitSwitch.rect]
            ).hit
        }

        #expect(shoot(fromTileX: 41, y: 4) == .target(0))
        #expect(shoot(fromTileX: 44, y: 2) != .target(0))
    }
}

struct LevelMapValidationTests {
    @Test("Map mẫu hợp lệ")
    func sampleIsValid() throws {
        try makeMap().validate()
        try makeMap(checkpoint: checkpoint()).validate()
        try makeMap(secondCrawler: crawler(patrol: 5...9)).validate()
        try makeMap(patrol: nil, checkpoint: checkpoint()).validate()
    }

    @Test("Mỗi lỗi dựng map đều bị phát hiện đúng lý do")
    func reportsInvalidMaps() {
        let cases: [(map: LevelMap, reason: String)] = [
            (makeMap(spawn: tile(12, 2)), "trong vật cản"),
            (makeMap(spawn: tile(22.5, 2)), "trong vật cản"),
            (makeMap(spawn: tile(-3, 2)), "ngoài phòng"),
            (makeMap(spawn: tile(3, 5)), "không có mặt đỡ"),
            (makeMap(spawn: tile(28, 2)), "trong vùng cổng"),
            (makeMap(switchID: ""), "thiếu ID"),
            (makeMap(switchID: "gate"), "bị trùng"),
            (makeMap(opensDoorID: "door-khac"), "cửa không tồn tại"),
            (makeMap(patrol: 16...17), "hẹp hơn thân quái"),
            (makeMap(patrol: 11...18), "vướng vật cản"),
            (makeMap(gateX: 40), "gate nằm ngoài phòng"),
            (makeMap(checkpoint: checkpoint(id: "")), "thiếu ID"),
            (makeMap(checkpoint: checkpoint(id: "door")), "bị trùng"),
            (makeMap(checkpoint: checkpoint(zoneX: 31)), "checkpoint nằm ngoài phòng"),
            (makeMap(checkpoint: checkpoint(zoneX: 2)), "chồng lên điểm xuất hiện"),
            (makeMap(checkpoint: checkpoint(respawn: tile(-3, 2))), "điểm hồi sinh nằm ngoài phòng"),
            (makeMap(checkpoint: checkpoint(respawn: tile(12, 2))), "điểm hồi sinh nằm trong vật cản"),
            (makeMap(checkpoint: checkpoint(respawn: tile(22.5, 2))), "điểm hồi sinh nằm trong vật cản"),
            (makeMap(checkpoint: checkpoint(respawn: tile(28, 2))), "điểm hồi sinh nằm trong vùng cổng"),
            (makeMap(checkpoint: checkpoint(respawn: tile(8, 5))), "điểm hồi sinh không có mặt đỡ"),
            (makeMap(checkpoint: checkpoint(respawn: tile(17, 2))), "điểm hồi sinh nằm trong vùng tuần tra của crawler."),
            (makeMap(secondCrawler: crawler(id: "", patrol: 5...9)), "thiếu ID"),
            (makeMap(secondCrawler: crawler(id: "crawler", patrol: 5...9)), "ID crawler bị trùng"),
            (makeMap(secondCrawler: crawler(patrol: 5...6)), "crawler-b hẹp hơn thân quái"),
            (makeMap(secondCrawler: crawler(patrol: 5...12)), "crawler-b vướng vật cản"),
            (
                makeMap(secondCrawler: crawler(patrol: 5...9), checkpoint: checkpoint()),
                "điểm hồi sinh nằm trong vùng tuần tra của crawler-b"
            )
        ]

        for (map, reason) in cases {
            let error = #expect(throws: LevelMapError.self, "Phải báo: \(reason)") {
                try map.validate()
            }
            #expect(error?.message.contains(reason) == true, "Phải báo: \(reason)")
        }
    }

    private func tile(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        LevelMap.tilePoint(x: x, y: y)
    }

    private func checkpoint(
        id: String = "checkpoint",
        zoneX: CGFloat = 7,
        respawn: CGPoint = LevelMap.tilePoint(x: 8, y: 2)
    ) -> LevelMap.Checkpoint {
        LevelMap.Checkpoint(
            id: id,
            rect: LevelMap.tileRect(x: zoneX, y: 2, width: 2, height: 12),
            respawnPoint: respawn
        )
    }

    private func crawler(id: String = "crawler-b", patrol: ClosedRange<CGFloat>) -> LevelMap.CrawlerSpawn {
        LevelMap.CrawlerSpawn(
            id: id,
            patrolMinX: patrol.lowerBound * LevelMap.tileSize,
            patrolMaxX: patrol.upperBound * LevelMap.tileSize
        )
    }

    /// Phòng 32 × 14 ô có một bục, đơn vị là ô trừ `spawn`. `patrol` là `nil` thì không có quái đầu.
    private func makeMap(
        spawn: CGPoint = LevelMap.tilePoint(x: 3, y: 2),
        switchID: String = "switch",
        opensDoorID: String = "door",
        patrol: ClosedRange<CGFloat>? = 15...20,
        secondCrawler: LevelMap.CrawlerSpawn? = nil,
        gateX: CGFloat = 27,
        checkpoint: LevelMap.Checkpoint? = nil
    ) -> LevelMap {
        LevelMap(
            id: "test",
            size: CGSize(width: 32 * LevelMap.tileSize, height: 14 * LevelMap.tileSize),
            groundY: 2 * LevelMap.tileSize,
            spawnPoint: spawn,
            solids: [
                LevelMap.tileRect(x: 0, y: 0, width: 32, height: 2),
                LevelMap.tileRect(x: 10, y: 2, width: 4, height: 2)
            ],
            exitSwitch: LevelMap.ExitSwitch(
                id: switchID,
                rect: LevelMap.tileRect(x: 20, y: 2.5, width: 1, height: 1),
                opensDoorID: opensDoorID
            ),
            door: LevelMap.Door(
                id: "door",
                rect: LevelMap.tileRect(x: 22, y: 2, width: 1, height: 12),
                signPoint: LevelMap.tilePoint(x: 12, y: 8)
            ),
            crawlers: [patrol.map { crawler(id: "crawler", patrol: $0) }, secondCrawler].compactMap { $0 },
            gate: LevelMap.Gate(
                id: "gate",
                rect: LevelMap.tileRect(x: gateX, y: 2, width: 4, height: 12),
                lampBase: LevelMap.tilePoint(x: 27.5, y: 2)
            ),
            checkpoint: checkpoint
        )
    }
}
