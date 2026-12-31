//
//  LevelMap.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Dữ liệu tĩnh của một ải theo tọa độ phòng, gốc dưới trái, trục y hướng lên. Không giữ trạng thái chơi.
struct LevelMap {
    struct ExitSwitch {
        let id: String
        let rect: CGRect
        let opensDoorID: String
    }

    struct Door {
        let id: String
        let rect: CGRect
        /// Tâm đèn báo lặp lại đèn cửa, đặt gần chỗ xuất phát.
        let signPoint: CGPoint
    }

    struct CrawlerSpawn {
        /// Cố định khi ải đã phát hành, không phụ thuộc thứ tự trong `crawlers`.
        let id: String
        let patrolMinX: CGFloat
        let patrolMaxX: CGFloat
    }

    struct Gate {
        let id: String
        /// Vùng tính là tới đích khi người chơi chạm đất.
        let rect: CGRect
        /// Chân cột đèn đích.
        let lampBase: CGPoint
    }

    /// Mốc hồi sinh giữa ải.
    struct Checkpoint {
        let id: String
        /// Chạm vào là kích hoạt, kể cả khi đang nhảy.
        let rect: CGRect
        /// Điểm giữa hai bàn chân khi hồi sinh, cũng là chân cột đèn mốc.
        let respawnPoint: CGPoint
    }

    static let tileSize: CGFloat = 16

    /// ID bền vững, không đổi khi đã dùng trong save.
    let id: String
    let size: CGSize
    /// Mặt đất chính, cũng là giới hạn dưới của camera và chỗ đứng của quái bò.
    let groundY: CGFloat
    /// Điểm giữa hai bàn chân lúc xuất hiện.
    let spawnPoint: CGPoint
    let solids: [CGRect]
    let exitSwitch: ExitSwitch
    let door: Door
    /// Rỗng khi ải không có quái bò.
    let crawlers: [CrawlerSpawn]
    let gate: Gate
    /// `nil` khi ải ngắn, hết HP thì về đầu ải.
    var checkpoint: Checkpoint?

    /// Hình chữ nhật tính theo ô.
    static func tileRect(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: x * tileSize, y: y * tileSize, width: width * tileSize, height: height * tileSize)
    }

    /// Điểm tính theo ô.
    static func tilePoint(x: CGFloat, y: CGFloat) -> CGPoint {
        CGPoint(x: x * tileSize, y: y * tileSize)
    }

    /// Ném lỗi đầu tiên gặp phải. Không kiểm tra được ải có chơi qua được hay không.
    func validate() throws(LevelMapError) {
        try validateIDs()
        try validateSpawn()
        try validateCrawlers()

        for (objectID, rect) in [(exitSwitch.id, exitSwitch.rect), (door.id, door.rect), (gate.id, gate.rect)]
        where !bounds.contains(rect) {
            throw makeError("\(objectID) nằm ngoài phòng")
        }

        try validateCheckpoint()
    }

    private var bounds: CGRect {
        CGRect(origin: .zero, size: size)
    }

    private func patrolRect(of crawler: CrawlerSpawn) -> CGRect {
        CGRect(
            x: crawler.patrolMinX,
            y: groundY,
            width: crawler.patrolMaxX - crawler.patrolMinX,
            height: Crawler.size.height
        )
    }

    private func validateIDs() throws(LevelMapError) {
        var usedIDs = Set<String>()
        let objectIDs = [exitSwitch.id, door.id, gate.id] + crawlers.map(\.id) + [checkpoint?.id].compactMap { $0 }
        for objectID in objectIDs {
            guard !objectID.isEmpty else {
                throw makeError("có vật thiếu ID")
            }
            guard usedIDs.insert(objectID).inserted else {
                throw makeError("ID \(objectID) bị trùng")
            }
        }

        guard exitSwitch.opensDoorID == door.id else {
            throw makeError("\(exitSwitch.id) trỏ tới cửa không tồn tại \(exitSwitch.opensDoorID)")
        }
    }

    private func validateSpawn() throws(LevelMapError) {
        try validateStandingPoint(spawnPoint, name: "điểm xuất hiện")
    }

    /// Gọi sau `validateCrawlers()` vì cần vùng tuần tra hợp lệ.
    private func validateCheckpoint() throws(LevelMapError) {
        guard let checkpoint else {
            return
        }
        guard bounds.contains(checkpoint.rect) else {
            throw makeError("\(checkpoint.id) nằm ngoài phòng")
        }
        guard !checkpoint.rect.overlaps(PlayerBody(position: spawnPoint).frame) else {
            throw makeError("vùng của \(checkpoint.id) chồng lên điểm xuất hiện")
        }

        try validateStandingPoint(checkpoint.respawnPoint, name: "điểm hồi sinh")
        let respawnFrame = PlayerBody(position: checkpoint.respawnPoint).frame
        for crawler in crawlers where patrolRect(of: crawler).overlaps(respawnFrame) {
            throw makeError("điểm hồi sinh nằm trong vùng tuần tra của \(crawler.id)")
        }
    }

    private func validateStandingPoint(_ point: CGPoint, name: String) throws(LevelMapError) {
        let frame = PlayerBody(position: point).frame
        guard bounds.contains(frame) else {
            throw makeError("\(name) nằm ngoài phòng")
        }
        guard !isBlocked(frame) else {
            throw makeError("\(name) nằm trong vật cản")
        }
        guard !gate.rect.overlaps(frame) else {
            throw makeError("\(name) nằm trong vùng cổng")
        }

        let hasSupport = solids.contains {
            $0.maxY == frame.minY && $0.minX < frame.maxX && $0.maxX > frame.minX
        }
        guard hasSupport else {
            throw makeError("\(name) không có mặt đỡ")
        }
    }

    private func validateCrawlers() throws(LevelMapError) {
        for crawler in crawlers {
            // So sánh trước khi dựng CGRect vì chiều rộng âm sẽ bị đảo thành vùng hợp lệ.
            guard crawler.patrolMaxX - crawler.patrolMinX >= Crawler.size.width else {
                throw makeError("vùng tuần tra của \(crawler.id) hẹp hơn thân quái")
            }

            let patrol = patrolRect(of: crawler)
            guard bounds.contains(patrol), !isBlocked(patrol) else {
                throw makeError("vùng tuần tra của \(crawler.id) vướng vật cản hoặc ra ngoài phòng")
            }
        }
    }

    /// Tính cả cửa vì cửa đóng lúc bắt đầu.
    private func isBlocked(_ rect: CGRect) -> Bool {
        (solids + [door.rect]).contains { $0.overlaps(rect) }
    }

    private func makeError(_ reason: String) -> LevelMapError {
        LevelMapError(message: "Ải \(id): \(reason).")
    }
}

nonisolated struct LevelMapError: Error {
    let message: String
}

extension CGRect {
    /// Chỉ chạm mép không tính là chồng nhau.
    func overlaps(_ other: CGRect) -> Bool {
        minX < other.maxX && maxX > other.minX && minY < other.maxY && maxY > other.minY
    }
}
