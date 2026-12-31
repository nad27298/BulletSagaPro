//
//  PartsDropTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

/// Tọa độ tính theo ô, sàn ở y = 2, phòng 60 × 14 ô.
struct PartsDropTests {
    @Test("Sàn trống thì gói nằm đúng chỗ quái bị hạ")
    func landsWhereEnemyFell() {
        #expect(landingX(from: 20.3) == 20.3 * LevelMap.tileSize)
    }

    /// Bục P4 của 1-2: khe dưới bục cao 1 ô, quái chui vừa còn người thì không.
    @Test("Dưới bục thấp thì gói ra mép gần nhất, bằng nhau thì bên trái", arguments: [
        (44, 41.5), (46, 47.5), (44.5, 41.5)
    ] as [(CGFloat, CGFloat)])
    func leavesLowGap(enemyX: CGFloat, expectedX: CGFloat) {
        let ledge = LevelMap.tileRect(x: 42, y: 3, width: 5, height: 1)
        #expect(landingX(from: enemyX, obstacles: [ledge]) == expectedX * LevelMap.tileSize)
    }

    @Test("Mép gần nhất bị tường hoặc cửa chặn thì gói ở phía còn lại")
    func doesNotCrossWall() {
        let ledge = LevelMap.tileRect(x: 42, y: 3, width: 5, height: 1)
        let door = LevelMap.tileRect(x: 47, y: 2, width: 1, height: 12)
        #expect(landingX(from: 46, obstacles: [ledge, door]) == 41.5 * LevelMap.tileSize)
    }

    @Test("Quái chết sát cửa đóng thì gói ở phía quái")
    func staysOnEnemySideOfDoor() {
        let door = LevelMap.tileRect(x: 30, y: 2, width: 1, height: 12)
        #expect(landingX(from: 29.25, obstacles: [door]) == 29.25 * LevelMap.tileSize)
    }

    @Test("Không có chỗ đứng nào thì giữ chỗ quái bị hạ")
    func fallsBackToEnemyPosition() {
        let ceiling = LevelMap.tileRect(x: 0, y: 3, width: 60, height: 1)
        #expect(landingX(from: 20, obstacles: [ceiling]) == 20 * LevelMap.tileSize)
    }

    @Test("Người đứng ở chỗ gói rơi thì chạm được gói")
    func isTouchedByStandingPlayer() {
        let drop = PartsDrop(id: "a/b", amount: 5, position: LevelMap.tilePoint(x: 20, y: 2))
        #expect(drop.frame.overlaps(PlayerBody(position: drop.position).frame))
    }

    private func landingX(from x: CGFloat, obstacles: [CGRect] = []) -> CGFloat {
        let point = LevelMap.tilePoint(x: x, y: 2)
        let landing = PartsDrop.landingPoint(
            near: point,
            solids: [LevelMap.tileRect(x: 0, y: 0, width: 60, height: 2)] + obstacles,
            roomSize: CGSize(width: 60 * LevelMap.tileSize, height: 14 * LevelMap.tileSize)
        )
        #expect(landing.y == point.y)
        return landing.x
    }
}
