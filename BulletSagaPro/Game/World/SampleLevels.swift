//
//  SampleLevels.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

#if DEBUG
import CoreGraphics
import Foundation

/// Phòng mẫu để thử cổng và bản đồ, thay toàn bộ danh mục khi chạy với tham số `-sampleLevels`.
/// ID riêng để không lẫn với ải thật.
enum SampleLevels {
    static let isEnabled = ProcessInfo.processInfo.arguments.contains("-sampleLevels")

    /// Khu 3 có map nhưng không khai báo ở đây, như một khu chưa phát hành.
    static let regions = [
        LevelRegion(
            id: "sample",
            name: "Khu mẫu một",
            levels: makeLevels(firstRegionMaps),
            bossLevelID: "sample-s04"
        ),
        LevelRegion(
            id: "sample-b",
            name: "Khu mẫu hai",
            levels: makeLevels(secondRegionMaps),
            bossLevelID: nil
        )
    ]

    static let maps = firstRegionMaps + secondRegionMaps + [makeStandardRoom(id: unreleasedLevelID)]

    static let unreleasedLevelID = "sample-c-s01"

    /// Riêng với save thật.
    static let saveFileName = "save-sample.json"

    /// Nhận khi qua phòng 1-2.
    static let healthUpgradeIDs: Set<String> = ["sample-core"]

    /// Tiến trình ghi đè save mẫu lúc mở app, đặt bằng `-sampleCompleted N` với N là số ải đầu coi như đã qua.
    /// `nil` khi không có tham số đó, lúc này đọc save mẫu đang có.
    static var initialProgress: PlayerProgress? {
        let arguments = ProcessInfo.processInfo.arguments
        guard isEnabled,
              let index = arguments.firstIndex(of: "-sampleCompleted"),
              index + 1 < arguments.count,
              let count = Int(arguments[index + 1]) else {
            return nil
        }

        return makeProgress(completedCount: count)
    }

    static func makeProgress(completedCount: Int) -> PlayerProgress {
        var progress = PlayerProgress()
        for level in regions.flatMap(\.levels).prefix(max(0, completedCount)) {
            progress.complete(level.id, in: regions)
        }
        // Chưa có vật phẩm để nhặt, thêm sẵn để thấy vũ khí còn trong save.
        if completedCount > 0 {
            progress.collectWeapon("sample-pulse")
        }
        return progress
    }

    private static let firstRegionMaps = [
        makeRoom(
            id: "sample-s01",
            width: 32,
            spawn: LevelMap.tilePoint(x: 3, y: 2),
            patrols: [10...16],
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
            // Hai quái liền nhau trước mốc, để thử hạ từng con rồi hồi sinh.
            patrols: [15...21, 10...14],
            switchX: 30,
            doorX: 34,
            gateX: 39,
            // Giữa quái và công tắc, để thử hồi sinh khi cửa còn đóng và đã mở.
            checkpointX: 26
        ),
        // Cố ý sai: xuất hiện trong tường trái, để thử cổng có đích lỗi.
        makeRoom(
            id: "sample-s03",
            width: 32,
            spawn: LevelMap.tilePoint(x: 0.5, y: 2),
            patrols: [10...16],
            switchX: 18,
            doorX: 22,
            gateX: 27
        ),
        // Qua phòng này thì mở khu 2.
        makeStandardRoom(id: "sample-s04")
    ]

    private static let secondRegionMaps = (1...6).map {
        // Sau cửa, để thử sang ải và hoàn thành khi đã có mốc.
        makeStandardRoom(id: "sample-b-s0\($0)", checkpointX: 23)
    }

    private static func makeLevels(_ maps: [LevelMap]) -> [LevelRegion.Level] {
        maps.enumerated().map { index, map in
            LevelRegion.Level(
                id: map.id,
                name: "Phòng \(index + 1)",
                completionUpgradeID: map.id == "sample-s02" ? "sample-core" : nil
            )
        }
    }

    private static func makeStandardRoom(id: String, checkpointX: CGFloat? = nil) -> LevelMap {
        makeRoom(
            id: id,
            width: 32,
            spawn: LevelMap.tilePoint(x: 3, y: 2),
            patrols: [10...16],
            switchX: 18,
            doorX: 22,
            gateX: 27,
            checkpointX: checkpointX
        )
    }

    /// Phòng cao 14 ô, mọi thứ trên mặt đất, cổng kéo tới tường phải.
    /// Vùng mốc rộng 2 ô, hồi sinh ở giữa. Đơn vị là ô, trừ `spawn` và `platforms`.
    /// Quái đánh số ID theo thứ tự trong `patrols`.
    private static func makeRoom(
        id: String,
        width: CGFloat,
        spawn: CGPoint,
        platforms: [CGRect] = [],
        patrols: [ClosedRange<CGFloat>],
        switchX: CGFloat,
        doorX: CGFloat,
        gateX: CGFloat,
        checkpointX: CGFloat? = nil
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
            crawlers: patrols.enumerated().map { index, patrol in
                LevelMap.CrawlerSpawn(
                    id: "crawler-0\(index + 1)",
                    patrolMinX: patrol.lowerBound * LevelMap.tileSize,
                    patrolMaxX: patrol.upperBound * LevelMap.tileSize
                )
            },
            gate: LevelMap.Gate(
                id: "gate-exit",
                rect: LevelMap.tileRect(x: gateX, y: 2, width: width - 1 - gateX, height: 12),
                lampBase: LevelMap.tilePoint(x: gateX + 0.5, y: 2)
            ),
            checkpoint: checkpointX.map { x in
                LevelMap.Checkpoint(
                    id: "checkpoint-01",
                    rect: LevelMap.tileRect(x: x, y: 2, width: 2, height: 12),
                    respawnPoint: LevelMap.tilePoint(x: x + 1, y: 2)
                )
            }
        )
    }
}
#endif
