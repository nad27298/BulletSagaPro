//
//  PlayerTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct PlayerBodyTests {
    private static let step: CGFloat = 1 / 60
    private static let tile = LevelMap.tileSize
    /// Mặt đất ở y = 0.
    private static let floor = CGRect(x: -2000, y: -32, width: 4000, height: 32)

    @Test("Đứng yên trên sàn thì không lún, không trôi")
    func standsStill() {
        var body = makeGroundedBody()
        for _ in 0..<120 {
            advance(&body)
            #expect(body.position == .zero)
            #expect(body.isGrounded)
        }
    }

    @Test("Chạy vào tường hai phía thì dừng sát tường", arguments: [-1, 1])
    func stopsAtWall(direction: Int) {
        let walls = [
            Self.floor,
            CGRect(x: 100, y: 0, width: 16, height: 200),
            CGRect(x: -116, y: 0, width: 16, height: 200)
        ]
        var body = makeGroundedBody()
        for _ in 0..<180 {
            advance(&body, direction: direction, solids: walls)
        }

        #expect(direction > 0 ? body.frame.maxX == 100 : body.frame.minX == -100)
        #expect(body.facing == direction)
    }

    @Test("Nhả hướng thì dừng và giữ hướng nhìn cuối")
    func keepsFacingWhenStopped() {
        var body = makeGroundedBody()
        advance(&body, direction: -1)
        let stoppedX = body.position.x
        advance(&body)

        #expect(body.position.x == stoppedX)
        #expect(body.facing == -1)
    }

    @Test("Rơi nhanh không xuyên bục mỏng")
    func fallDoesNotTunnel() {
        let thinPlatform = CGRect(x: -50, y: 0, width: 100, height: 1)
        var body = PlayerBody(position: CGPoint(x: 0, y: 3000))
        for _ in 0..<600 where !body.isGrounded {
            advance(&body, solids: [thinPlatform])
        }

        #expect(body.isGrounded)
        #expect(body.position.y == 1)
    }

    /// Các ải dựng theo mức này: bậc 2 ô luôn lên được.
    @Test("Nhảy lên được bậc cao 2 ô")
    func jumpsOntoStep() {
        let ledge = CGRect(x: 40, y: 0, width: 200, height: 2 * Self.tile)
        var body = makeGroundedBody()
        advance(&body, direction: 1, jumpPressed: true, solids: [Self.floor, ledge])
        for _ in 0..<60 {
            advance(&body, direction: 1, solids: [Self.floor, ledge])
        }

        #expect(body.isGrounded)
        #expect(body.position.y == ledge.maxY)
    }

    @Test("Bấm nhảy liên tục giữa không trung không nhảy kép")
    func doesNotDoubleJump() {
        var single = makeGroundedBody()
        var mashing = single
        advance(&single, jumpPressed: true)
        advance(&mashing, jumpPressed: true)
        var airSteps = 0
        while !single.isGrounded, airSteps < 300 {
            #expect(mashing.position == single.position)
            advance(&single)
            advance(&mashing, jumpPressed: true)
            airSteps += 1
        }

        #expect(airSteps > 10)
        #expect(single.isGrounded)
    }

    @Test("Chạm trần thì rơi ngay, không xuyên trần")
    func ceilingStopsJump() {
        let ceiling = CGRect(x: -100, y: 40, width: 200, height: 16)
        var body = makeGroundedBody()
        advance(&body, jumpPressed: true, solids: [Self.floor, ceiling])
        var touchedCeiling = false
        for _ in 0..<120 where !body.isGrounded {
            let wasTouching = body.frame.maxY == ceiling.minY
            let previousY = body.position.y
            advance(&body, solids: [Self.floor, ceiling])
            #expect(body.frame.maxY <= ceiling.minY)
            if wasTouching {
                touchedCeiling = true
                #expect(body.position.y < previousY)
            }
        }

        #expect(touchedCeiling)
        #expect(body.isGrounded)
    }

    @Test("Bấm nhảy sớm một chút thì nhảy khi vừa tiếp đất")
    func buffersJumpBeforeLanding() {
        var body = makeBodyAboutToLand()
        advance(&body, jumpPressed: true)
        #expect(risesWithin(steps: 10, body: &body))
    }

    @Test("Xóa lệnh nhảy đang nhớ thì tiếp đất không nhảy")
    func clearsBufferedJump() {
        var body = makeBodyAboutToLand()
        advance(&body, jumpPressed: true)
        body.clearBufferedJump()
        #expect(!risesWithin(steps: 10, body: &body))
        #expect(body.isGrounded)
    }

    @Test("Vừa rời mép vẫn nhảy được, rời lâu thì không", arguments: [(2, true), (20, false)])
    func jumpsShortlyAfterLeavingLedge(stepsAfterLedge: Int, canJump: Bool) {
        let ledge = CGRect(x: -100, y: 0, width: 100, height: 16)
        var body = PlayerBody(position: CGPoint(x: -4, y: 16))
        advance(&body, solids: [ledge])
        var steps = 0
        while body.isGrounded, steps < 60 {
            advance(&body, direction: 1, solids: [ledge])
            steps += 1
        }
        #expect(!body.isGrounded)

        for _ in 1..<stepsAfterLedge {
            advance(&body, direction: 1, solids: [ledge])
        }
        let previousY = body.position.y
        advance(&body, direction: 1, jumpPressed: true, solids: [ledge])
        #expect((body.position.y > previousY) == canJump)
    }

    @Test("Bấm lung tung trong ải 1-1 không lọt vào vật cản")
    func randomInputNeverEntersSolids() throws {
        let map = try LevelCatalog.loadMap(id: "a01-s01")
        let solids = map.solids + [map.door.rect]
        var random = SeededGenerator(seed: 1)
        var body = PlayerBody(position: map.spawnPoint)
        var direction = 1
        var overlapCount = 0
        for _ in 0..<50_000 {
            if Int.random(in: 0..<40, using: &random) == 0 {
                direction = Int.random(in: -1...1, using: &random)
            }
            let jumpPressed = Int.random(in: 0..<20, using: &random) == 0
            advance(&body, direction: direction, jumpPressed: jumpPressed, solids: solids)
            overlapCount += solids.contains { $0.overlaps(body.frame) } ? 1 : 0
        }

        #expect(overlapCount == 0)
        #expect(CGRect(origin: .zero, size: map.size).contains(body.frame))
    }

    private func makeGroundedBody() -> PlayerBody {
        var body = PlayerBody(position: .zero)
        advance(&body)
        return body
    }

    /// Đang rơi, còn khoảng 3 bước nữa chạm đất.
    private func makeBodyAboutToLand() -> PlayerBody {
        var body = makeGroundedBody()
        advance(&body, jumpPressed: true)
        var previousY = body.position.y
        for _ in 0..<300 {
            advance(&body)
            let fallPerStep = previousY - body.position.y
            if fallPerStep > 0, body.position.y < fallPerStep * 3 {
                break
            }
            previousY = body.position.y
        }
        #expect(!body.isGrounded)
        return body
    }

    private func risesWithin(steps: Int, body: inout PlayerBody) -> Bool {
        for _ in 0..<steps {
            let previousY = body.position.y
            advance(&body)
            if body.position.y > previousY {
                return true
            }
        }
        return false
    }

    private func advance(
        _ body: inout PlayerBody,
        direction: Int = 0,
        jumpPressed: Bool = false,
        solids: [CGRect] = [Self.floor]
    ) {
        body.step(direction: direction, jumpPressed: jumpPressed, solids: solids, deltaTime: Self.step)
    }
}

struct PlayerHealthTests {
    @Test("Trúng đòn mất 1 HP rồi miễn thương một lúc")
    func hitGivesInvulnerability() {
        var health = PlayerHealth()
        let firstHit = health.takeHit()
        let hitWhileInvulnerable = health.takeHit()
        #expect(firstHit)
        #expect(!hitWhileInvulnerable)
        #expect(health.current == PlayerHealth.baseMaximum - 1)

        for _ in 0..<600 where health.isInvulnerable {
            health.step()
        }
        let laterHit = health.takeHit()
        #expect(laterHit)
        #expect(health.current == PlayerHealth.baseMaximum - 2)
    }

    @Test("Bị đánh liên tục thì hết HP, không xuống dưới 0")
    func depletesOnce() {
        var health = PlayerHealth()
        var hitCount = 0
        for _ in 0..<6000 {
            health.step()
            hitCount += health.takeHit() ? 1 : 0
        }

        #expect(hitCount == PlayerHealth.baseMaximum)
        #expect(health.current == 0)
        #expect(health.isDepleted)
    }

    @Test("Hết HP thì hình không mờ")
    func isNotDimmedWhenDepleted() {
        var health = PlayerHealth()
        _ = health.takeHit()
        #expect(health.isBlinkDimmed)

        while !health.isDepleted {
            health.step()
            _ = health.takeHit()
        }
        #expect(!health.isBlinkDimmed)
    }
}

/// Dãy số lặp lại được để lần chạy nào cũng cho cùng kết quả.
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}
