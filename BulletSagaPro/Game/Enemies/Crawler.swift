//
//  Crawler.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Quái bò trên mặt đất phẳng: tuần tra, báo đòn, lao rồi nghỉ. Đếm giờ theo bước mô phỏng.
struct Crawler {
    enum State {
        case patrolling
        case telegraphing(stepsRemaining: Int)
        case lunging(stepsRemaining: Int)
        case resting(stepsRemaining: Int)
    }

    static let size = CGSize(width: 24, height: 16)
    /// 0,45 giây ở 60 bước/giây.
    private static let telegraphSteps = 27
    /// 0,6 giây, đi tối đa 6 ô.
    private static let lungeSteps = 36
    /// 1 giây.
    private static let restSteps = 60
    /// 2 ô/s với 16 đơn vị/ô.
    private static let patrolSpeed: CGFloat = 2 * 16
    private static let lungeSpeed: CGFloat = 10 * 16
    /// Khoảng cách ngang giữa hai tâm để bắt đầu báo đòn.
    private static let sightRange: CGFloat = 5 * 16

    /// ID của quái trong map.
    let id: String
    /// Điểm giữa đáy.
    private(set) var position: CGPoint
    /// -1 nhìn trái, 1 nhìn phải. Khóa từ lúc báo đòn tới hết lúc nghỉ.
    private(set) var facing = -1
    private(set) var state = State.patrolling
    private(set) var health = 3
    // Giới hạn của tâm để cả thân nằm trong vùng tuần tra.
    private let patrolMinX: CGFloat
    private let patrolMaxX: CGFloat

    /// Bắt đầu ở giữa vùng tuần tra, `floorY` là mặt đất.
    init(id: String, patrolMinX: CGFloat, patrolMaxX: CGFloat, floorY: CGFloat) {
        self.id = id
        self.patrolMinX = patrolMinX + Self.size.width / 2
        self.patrolMaxX = patrolMaxX - Self.size.width / 2
        position = CGPoint(x: (patrolMinX + patrolMaxX) / 2, y: floorY)
    }

    var frame: CGRect {
        CGRect(
            x: position.x - Self.size.width / 2,
            y: position.y,
            width: Self.size.width,
            height: Self.size.height
        )
    }

    /// Chạm vào người chơi có gây mất máu không. Lúc nghỉ là khoảng an toàn để đi qua.
    var isHarmful: Bool {
        switch state {
        case .patrolling, .telegraphing, .lunging:
            return true
        case .resting:
            return false
        }
    }

    /// Gọi đúng một lần mỗi bước, sau khi người chơi di chuyển.
    mutating func step(playerFrame: CGRect, solids: [CGRect], deltaTime: CGFloat) {
        switch state {
        case .patrolling:
            patrol(playerFrame: playerFrame, solids: solids, deltaTime: deltaTime)
        case .telegraphing(let stepsRemaining):
            if stepsRemaining > 1 {
                state = .telegraphing(stepsRemaining: stepsRemaining - 1)
            } else {
                lunge(stepsRemaining: Self.lungeSteps, solids: solids, deltaTime: deltaTime)
            }
        case .lunging(let stepsRemaining):
            lunge(stepsRemaining: stepsRemaining, solids: solids, deltaTime: deltaTime)
        case .resting(let stepsRemaining):
            if stepsRemaining > 1 {
                state = .resting(stepsRemaining: stepsRemaining - 1)
            } else {
                state = .patrolling
                patrol(playerFrame: playerFrame, solids: solids, deltaTime: deltaTime)
            }
        }
    }

    /// Không đổi trạng thái đang chạy. Trả về `true` đúng một lần, ở phát làm hết máu.
    mutating func takeDamage(_ amount: Int) -> Bool {
        guard health > 0 else {
            return false
        }

        health = max(0, health - amount)
        return health == 0
    }

    private mutating func patrol(playerFrame: CGRect, solids: [CGRect], deltaTime: CGFloat) {
        if canSee(playerFrame) {
            let offset = playerFrame.midX - position.x
            if offset != 0 {
                facing = offset > 0 ? 1 : -1
            }
            state = .telegraphing(stepsRemaining: Self.telegraphSteps)
            return
        }

        // Cũng là đường về khi cú lao đã đưa quái ra ngoài vùng.
        if position.x <= patrolMinX {
            facing = 1
        } else if position.x >= patrolMaxX {
            facing = -1
        }
        let distanceToEdge = facing > 0 ? patrolMaxX - position.x : position.x - patrolMinX
        let distance = min(Self.patrolSpeed * deltaTime, distanceToEdge)
        _ = move(by: CGFloat(facing) * distance, solids: solids)
    }

    /// Đi một bước lao, `stepsRemaining` tính cả bước này.
    private mutating func lunge(stepsRemaining: Int, solids: [CGRect], deltaTime: CGFloat) {
        let isBlocked = move(by: CGFloat(facing) * Self.lungeSpeed * deltaTime, solids: solids)
        if isBlocked || stepsRemaining <= 1 {
            state = .resting(stepsRemaining: Self.restSteps)
        } else {
            state = .lunging(stepsRemaining: stepsRemaining - 1)
        }
    }

    // Chưa xét tường che tầm nhìn: phòng thử không có chỗ nào bị ngăn mà vẫn trong tầm.
    private func canSee(_ playerFrame: CGRect) -> Bool {
        let current = frame
        return abs(playerFrame.midX - position.x) <= Self.sightRange
            && playerFrame.minY < current.maxY
            && playerFrame.maxY > current.minY
    }

    /// Chặn ở mặt vật cản gần nhất. Trả về `true` khi bị chặn.
    private mutating func move(by distance: CGFloat, solids: [CGRect]) -> Bool {
        let current = frame
        let halfWidth = Self.size.width / 2
        let unblocked = position.x + distance
        var target = unblocked

        for solid in solids where solid.minY < current.maxY && solid.maxY > current.minY {
            if distance > 0, solid.minX >= current.maxX {
                target = min(target, solid.minX - halfWidth)
            } else if distance < 0, solid.maxX <= current.minX {
                target = max(target, solid.maxX + halfWidth)
            }
        }

        position.x = target
        return target != unblocked
    }
}
