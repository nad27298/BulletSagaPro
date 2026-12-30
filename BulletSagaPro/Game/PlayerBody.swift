//
//  PlayerBody.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Vị trí và va chạm của người chơi trong tọa độ phòng, gốc dưới trái, trục y hướng lên.
struct PlayerBody {
    static let size = CGSize(width: 16, height: 26)
    /// 7 ô/s với 16 đơn vị/ô.
    static let runSpeed: CGFloat = 7 * 16
    private static let jumpSpeed: CGFloat = 15 * 16
    private static let gravity: CGFloat = 36 * 16
    /// Thời gian còn được nhảy sau khi rời mép.
    private static let coyoteTime: CGFloat = 0.09
    /// Thời gian nhớ lệnh nhảy bấm trước khi tiếp đất.
    private static let jumpBufferTime: CGFloat = 0.11

    /// Điểm giữa hai bàn chân.
    private(set) var position: CGPoint
    /// -1 nhìn trái, 1 nhìn phải. Giữ hướng cuối khi dừng.
    private(set) var facing = 1
    private(set) var isGrounded = false
    private var verticalSpeed: CGFloat = 0
    private var coyoteRemaining: CGFloat = 0
    private var jumpBufferRemaining: CGFloat = 0

    init(position: CGPoint) {
        self.position = position
    }

    private var frame: CGRect {
        CGRect(
            x: position.x - Self.size.width / 2,
            y: position.y,
            width: Self.size.width,
            height: Self.size.height
        )
    }

    /// `direction` là -1, 0 hoặc 1.
    mutating func step(direction: Int, jumpPressed: Bool, solids: [CGRect], deltaTime: CGFloat) {
        if direction != 0 {
            facing = direction
            moveHorizontally(by: CGFloat(direction) * Self.runSpeed * deltaTime, solids: solids)
        }

        if jumpPressed {
            jumpBufferRemaining = Self.jumpBufferTime
        }
        if jumpBufferRemaining > 0, coyoteRemaining > 0 {
            verticalSpeed = Self.jumpSpeed
            jumpBufferRemaining = 0
            coyoteRemaining = 0
        }

        let distance = verticalSpeed * deltaTime - Self.gravity * deltaTime * deltaTime / 2
        verticalSpeed -= Self.gravity * deltaTime
        isGrounded = moveVertically(by: distance, solids: solids)

        coyoteRemaining = isGrounded ? Self.coyoteTime : max(0, coyoteRemaining - deltaTime)
        jumpBufferRemaining = max(0, jumpBufferRemaining - deltaTime)
    }

    mutating func clearBufferedJump() {
        jumpBufferRemaining = 0
    }

    // Xét mọi mặt vật cản nằm giữa vị trí cũ và mới rồi chặn ở mặt gần nhất.
    // Gán thẳng tọa độ mặt chặn để sai số cộng dồn không làm lọt hoặc mắc cạnh ở trục kia.
    private mutating func moveHorizontally(by distance: CGFloat, solids: [CGRect]) {
        let current = frame
        let halfWidth = Self.size.width / 2
        var target = position.x + distance

        for solid in solids where solid.minY < current.maxY && solid.maxY > current.minY {
            if distance > 0, solid.minX >= current.maxX {
                target = min(target, solid.minX - halfWidth)
            } else if distance < 0, solid.maxX <= current.minX {
                target = max(target, solid.maxX + halfWidth)
            }
        }

        position.x = target
    }

    /// Trả về `true` khi có mặt đỡ dưới chân.
    private mutating func moveVertically(by distance: CGFloat, solids: [CGRect]) -> Bool {
        let current = frame
        let unblocked = position.y + distance
        var target = unblocked

        for solid in solids where solid.minX < current.maxX && solid.maxX > current.minX {
            if distance > 0, solid.minY >= current.maxY {
                target = min(target, solid.minY - Self.size.height)
            } else if distance < 0, solid.maxY <= current.minY {
                target = max(target, solid.maxY)
            }
        }

        position.y = target
        guard target != unblocked else {
            return false
        }

        verticalSpeed = 0
        return distance < 0
    }
}
