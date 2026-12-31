//
//  LevelCatalog.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Các ải đã có trong bản này.
enum LevelCatalog {
    static let firstLevelID = regions[0].levels[0].id

    /// Các khu theo thứ tự chơi.
    static let regions: [LevelRegion] = {
        #if DEBUG
        if SampleLevels.isEnabled {
            return SampleLevels.regions
        }
        #endif
        return releasedRegions
    }()

    /// Các nâng cấp cộng 1 HP tối đa. Bản này chưa phát hành nâng cấp nào.
    static let healthUpgradeIDs: Set<String> = {
        #if DEBUG
        if SampleLevels.isEnabled {
            return SampleLevels.healthUpgradeIDs
        }
        #endif
        return []
    }()

    /// Khu 01 chưa có boss cuối khu.
    private static let releasedRegions = [
        LevelRegion(
            id: "a01",
            // Tên khu và ải là chữ tạm, A01 chốt.
            name: "Trạm thủy điện",
            levels: [LevelRegion.Level(id: a01s01.id, name: "Công tắc", completionUpgradeID: nil)],
            bossLevelID: nil
        )
    ]

    private static let maps: [LevelMap] = {
        #if DEBUG
        if SampleLevels.isEnabled {
            return SampleLevels.maps
        }
        #endif
        return [a01s01]
    }()

    /// Đích của cổng: ải liền sau trong cùng khu, `nil` khi đã hết ải của khu.
    static func nextLevelID(after levelID: String) -> String? {
        for region in regions {
            if let index = region.levels.firstIndex(where: { $0.id == levelID }) {
                return index + 1 < region.levels.count ? region.levels[index + 1].id : nil
            }
        }
        return nil
    }

    /// Nhãn hiện cho người chơi như `1-1`, theo thứ tự khu và ải. Tách khỏi ID.
    static func label(for levelID: String, in regions: [LevelRegion] = LevelCatalog.regions) -> String {
        for (regionIndex, region) in regions.enumerated() {
            if let levelIndex = region.levels.firstIndex(where: { $0.id == levelID }) {
                return "\(regionIndex + 1)-\(levelIndex + 1)"
            }
        }
        return levelID
    }

    /// Chỉ trả về map đã qua kiểm tra.
    static func loadMap(id: String) throws(LevelMapError) -> LevelMap {
        let matches = maps.filter { $0.id == id }
        guard let map = matches.first else {
            throw LevelMapError(message: "Không tìm thấy ải \(id).")
        }
        guard matches.count == 1 else {
            throw LevelMapError(message: "ID ải \(id) bị trùng.")
        }

        try map.validate()
        return map
    }

    /// Ải 1-1, đang dùng địa hình của phòng thử.
    private static let a01s01 = LevelMap(
        id: "a01-s01",
        size: CGSize(width: 64 * LevelMap.tileSize, height: 14 * LevelMap.tileSize),
        groundY: 2 * LevelMap.tileSize,
        spawnPoint: LevelMap.tilePoint(x: 3, y: 2),
        solids: [
            // Sàn và hai tường.
            LevelMap.tileRect(x: 0, y: 0, width: 64, height: 2),
            LevelMap.tileRect(x: 0, y: 2, width: 1, height: 12),
            LevelMap.tileRect(x: 63, y: 2, width: 1, height: 12),
            // Các bục.
            LevelMap.tileRect(x: 10, y: 2, width: 5, height: 2),
            LevelMap.tileRect(x: 28, y: 2, width: 5, height: 2),
            LevelMap.tileRect(x: 36, y: 2, width: 6, height: 2),
            LevelMap.tileRect(x: 48, y: 2, width: 5, height: 2),
            // Khối cuối kéo tới tường để không có hố phía sau cổng.
            LevelMap.tileRect(x: 55, y: 2, width: 8, height: 4)
        ],
        // Ngang đường đạn khi đứng trên bục x = 36…42, đứng dưới đất bắn không tới. Không cản đường.
        exitSwitch: LevelMap.ExitSwitch(
            id: "switch-exit",
            rect: LevelMap.tileRect(x: 46, y: 4.5, width: 1, height: 1),
            opensDoorID: "door-exit"
        ),
        // Cửa đứng trên khối x = 48…53 và cao tới trần, chỉ cản khi đang đóng.
        // Đứng ở x = 6 thì cửa ngoài khung nhìn, đèn báo vẫn nằm trong khung ở cửa sổ gần vuông.
        door: LevelMap.Door(
            id: "door-exit",
            rect: LevelMap.tileRect(x: 51, y: 4, width: 1, height: 10),
            signPoint: LevelMap.tilePoint(x: 12, y: 8)
        ),
        crawlers: [
            LevelMap.CrawlerSpawn(
                id: "crawler-01",
                patrolMinX: 19 * LevelMap.tileSize,
                patrolMaxX: 25 * LevelMap.tileSize
            )
        ],
        // Từ đèn tới tường phải, trên khối x = 55…63.
        gate: LevelMap.Gate(
            id: "gate-exit",
            rect: LevelMap.tileRect(x: 59, y: 6, width: 4, height: 8),
            lampBase: LevelMap.tilePoint(x: 59.5, y: 6)
        )
    )
}
