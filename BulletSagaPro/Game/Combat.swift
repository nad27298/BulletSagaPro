//
//  Combat.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Kết quả một phát bắn, theo tọa độ phòng.
struct Shot {
    enum Hit: Equatable {
        case nothing
        case wall
        /// Thứ tự của bia trong danh sách truyền vào.
        case target(Int)
    }

    let origin: CGPoint
    /// -1 là trái, 1 là phải.
    let facing: Int
    /// Khoảng cách từ `origin` tới điểm trúng, hoặc hết tầm khi không trúng gì.
    let distance: CGFloat
    let hit: Hit

    var end: CGPoint {
        point(at: distance)
    }

    func point(at distance: CGFloat) -> CGPoint {
        CGPoint(x: origin.x + CGFloat(facing) * distance, y: origin.y)
    }
}

/// Súng cơ bản: nhịp bắn theo bước mô phỏng, đạn tức thời đi ngang.
struct BasicGun {
    static let damage = 1
    /// 0,2 giây ở 60 bước/giây. Đếm bước nguyên vì trừ dần số thực sẽ lệch thành 13 bước.
    private static let cooldownSteps = 12
    /// 11 ô với 16 đơn vị/ô, tính từ tâm thân.
    private static let range: CGFloat = 11 * 16
    private static let heightAboveFeet: CGFloat = 13

    private var cooldownRemaining = 0
    // Một lần chạm trong lúc chờ nhịp được nhớ tới khi bắn được.
    private var hasBufferedPress = false

    /// Gọi đúng một lần mỗi bước. Trả về `true` khi bắn ở bước này.
    mutating func step(isFiring: Bool, firePressed: Bool) -> Bool {
        cooldownRemaining = max(0, cooldownRemaining - 1)
        if firePressed {
            hasBufferedPress = true
        }

        guard cooldownRemaining == 0, isFiring || hasBufferedPress else {
            return false
        }

        cooldownRemaining = Self.cooldownSteps
        hasBufferedPress = false
        return true
    }

    /// Giữ thời gian chờ để pause rồi tiếp tục không bắn nhanh hơn nhịp.
    mutating func clearBufferedPress() {
        hasBufferedPress = false
    }

    /// `feet` là điểm giữa hai bàn chân. Tường thắng khi bằng khoảng cách với bia.
    static func shoot(from feet: CGPoint, facing: Int, solids: [CGRect], targets: [CGRect]) -> Shot {
        let origin = CGPoint(x: feet.x, y: feet.y + heightAboveFeet)
        var distance = range
        var hit = Shot.Hit.nothing

        for solid in solids {
            if let solidDistance = hitDistance(from: origin, facing: facing, to: solid),
               solidDistance <= distance {
                distance = solidDistance
                hit = .wall
            }
        }

        for (index, target) in targets.enumerated() {
            guard let targetDistance = hitDistance(from: origin, facing: facing, to: target) else {
                continue
            }

            // Đúng hết tầm vẫn tính trúng, nhưng bằng khoảng cách với vật đã trúng thì không.
            if targetDistance < distance || (hit == .nothing && targetDistance == distance) {
                distance = targetDistance
                hit = .target(index)
            }
        }

        return Shot(origin: origin, facing: facing, distance: distance, hit: hit)
    }

    /// Khoảng cách ngang tới mặt gần của `rect`, bằng 0 khi `origin` đang nằm trong.
    private static func hitDistance(from origin: CGPoint, facing: Int, to rect: CGRect) -> CGFloat? {
        // Tính mép dưới, bỏ mép trên để tia không lọt qua khe giữa hai khối xếp chồng.
        guard rect.minY <= origin.y, origin.y < rect.maxY else {
            return nil
        }

        let near = facing > 0 ? rect.minX - origin.x : origin.x - rect.maxX
        let far = facing > 0 ? rect.maxX - origin.x : origin.x - rect.minX
        guard far > 0 else {
            return nil
        }

        return max(0, near)
    }
}
