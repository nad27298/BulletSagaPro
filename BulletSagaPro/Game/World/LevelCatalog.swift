//
//  LevelCatalog.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Các ải đã có trong bản này.
enum LevelCatalog {
    static let firstLevelID = "a01-s01"

    /// Các khu theo thứ tự chơi. Khu 01 chưa có boss cuối khu.
    static let regions = [
        LevelRegion(
            id: "a01",
            levels: [LevelRegion.Level(id: firstLevelID, completionUpgradeID: nil)],
            bossLevelID: nil
        )
    ]

    private static let maps = [a01s01]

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
            LevelMap.tileRect(x: 55, y: 2, width: 5, height: 4)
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
        crawler: LevelMap.CrawlerSpawn(
            id: "crawler-01",
            patrolMinX: 19 * LevelMap.tileSize,
            patrolMaxX: 25 * LevelMap.tileSize
        ),
        // Gồm cả hố bên phải khối cuối vì rơi xuống đó không nhảy lên lại được.
        // Đèn đứng trên khối x = 55…60.
        gate: LevelMap.Gate(
            id: "gate-exit",
            rect: LevelMap.tileRect(x: 59, y: 2, width: 4, height: 12),
            lampBase: LevelMap.tilePoint(x: 59.5, y: 6)
        )
    )
}
