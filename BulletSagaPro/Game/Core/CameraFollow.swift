//
//  CameraFollow.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Điểm camera muốn nhìn, theo tọa độ phòng và chưa giới hạn theo khung nhìn.
struct CameraFollow {
    private static let lookAhead: CGFloat = 2 * 16
    /// Người chơi lùi quá đoạn này thì camera mới đổi hướng nhìn trước.
    private static let deadZone: CGFloat = 1.5 * 16
    private static let horizontalSpeed: CGFloat = 14 * 16
    private static let verticalSpeed: CGFloat = 8 * 16
    private static let heightAboveFeet: CGFloat = 4 * 16

    private(set) var focus: CGPoint
    private var direction: CGFloat = 1
    // Chỗ xa nhất người chơi đã tới theo hướng nhìn, camera đứng yên khi người chơi chưa vượt qua.
    private var leadX: CGFloat
    // Độ cao đứng gần nhất, để cú nhảy không kéo camera theo.
    private var groundY: CGFloat

    init(position: CGPoint) {
        leadX = position.x
        groundY = position.y
        focus = CGPoint(x: position.x + Self.lookAhead, y: position.y + Self.heightAboveFeet)
    }

    mutating func step(position: CGPoint, isGrounded: Bool, deltaTime: CGFloat) {
        let advance = (position.x - leadX) * direction
        if advance > 0 {
            leadX = position.x
        } else if -advance > Self.deadZone {
            direction = -direction
            leadX = position.x
        }

        if isGrounded || position.y < groundY {
            groundY = position.y
        }

        focus.x = Self.approach(
            focus.x,
            leadX + direction * Self.lookAhead,
            maxDistance: Self.horizontalSpeed * deltaTime
        )
        focus.y = Self.approach(
            focus.y,
            groundY + Self.heightAboveFeet,
            maxDistance: Self.verticalSpeed * deltaTime
        )
    }

    private static func approach(_ value: CGFloat, _ target: CGFloat, maxDistance: CGFloat) -> CGFloat {
        value + min(max(target - value, -maxDistance), maxDistance)
    }
}
