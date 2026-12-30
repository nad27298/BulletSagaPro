//
//  SampleLevels.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

#if DEBUG
import CoreGraphics
import Foundation

/// Phòng mẫu để thử cổng, thay toàn bộ danh mục khi chạy với tham số `-sampleLevels`.
/// ID riêng để không lẫn với ải thật.
enum SampleLevels {
    static let isEnabled = ProcessInfo.processInfo.arguments.contains("-sampleLevels")

    static let regions = [
        LevelRegion(
            id: "sample",
            levels: maps.map { LevelRegion.Level(id: $0.id, completionUpgradeID: nil) },
            bossLevelID: nil
        )
    ]

    static let maps = [
        makeRoom(
            id: "sample-s01",
            width: 32,
            spawn: LevelMap.tilePoint(x: 3, y: 2),
            patrol: 10...16,
            switchX: 18,
            doorX: 22,
            gateX: 27
        ),
        // Dài hơn và xuất hiện trên bục để thấy camera, địa hình đều đã đổi.
        makeRoom(
            id: "sample-s02",
            width: 44,
            spawn: LevelMap.tilePoint(x: 6, y: 4),
            platforms: [LevelMap.tileRect(x: 4, y: 2, width: 5, height: 2)],
            patrol: 15...21,
            switchX: 30,
            doorX: 34,
            gateX: 39
        ),
        // Cố ý sai: xuất hiện trong tường trái, để thử cổng có đích lỗi.
        makeRoom(
            id: "sample-s03",
            width: 32,
            spawn: LevelMap.tilePoint(x: 0.5, y: 2),
            patrol: 10...16,
            switchX: 18,
            doorX: 22,
            gateX: 27
        )
    ]

    /// Phòng cao 14 ô, mọi thứ trên mặt đất, cổng kéo tới tường phải. Đơn vị là ô, trừ `spawn` và `platforms`.
    private static func makeRoom(
        id: String,
        width: CGFloat,
        spawn: CGPoint,
        platforms: [CGRect] = [],
        patrol: ClosedRange<CGFloat>,
        switchX: CGFloat,
        doorX: CGFloat,
        gateX: CGFloat
    ) -> LevelMap {
        LevelMap(
            id: id,
            size: CGSize(width: width * LevelMap.tileSize, height: 14 * LevelMap.tileSize),
            groundY: 2 * LevelMap.tileSize,
            spawnPoint: spawn,
            solids: [
                LevelMap.tileRect(x: 0, y: 0, width: width, height: 2),
                LevelMap.tileRect(x: 0, y: 2, width: 1, height: 12),
                LevelMap.tileRect(x: width - 1, y: 2, width: 1, height: 12)
            ] + platforms,
            // Ngang đường đạn khi đứng trên mặt đất.
            exitSwitch: LevelMap.ExitSwitch(
                id: "switch-exit",
                rect: LevelMap.tileRect(x: switchX, y: 2.5, width: 1, height: 1),
                opensDoorID: "door-exit"
            ),
            door: LevelMap.Door(
                id: "door-exit",
                rect: LevelMap.tileRect(x: doorX, y: 2, width: 1, height: 12),
                signPoint: LevelMap.tilePoint(x: 12, y: 8)
            ),
            crawler: LevelMap.CrawlerSpawn(
                id: "crawler-01",
                patrolMinX: patrol.lowerBound * LevelMap.tileSize,
                patrolMaxX: patrol.upperBound * LevelMap.tileSize
            ),
            gate: LevelMap.Gate(
                id: "gate-exit",
                rect: LevelMap.tileRect(x: gateX, y: 2, width: width - 1 - gateX, height: 12),
                lampBase: LevelMap.tilePoint(x: gateX + 0.5, y: 2)
            )
        )
    }
}
#endif
