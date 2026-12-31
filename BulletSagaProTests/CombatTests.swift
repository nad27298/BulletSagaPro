//
//  CombatTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct BasicGunTests {
    private static let near = CGRect(x: 50, y: 0, width: 16, height: 26)
    private static let far = CGRect(x: 100, y: 0, width: 16, height: 26)

    @Test("Giữ Bắn thì bắn đều nhịp")
    func holdingFiresEvenly() {
        var gun = BasicGun()
        let shots = (0..<120).filter { gun.step(isFiring: true, firePressed: $0 == 0) }
        let intervals = Set(zip(shots, shots.dropFirst()).map { $1 - $0 })

        #expect(shots.first == 0)
        #expect(intervals.count == 1)
        #expect(intervals.allSatisfy { $0 > 1 })
    }

    @Test("Bấm liên tục không nhanh hơn giữ nút")
    func mashingIsNotFaster() {
        var held = BasicGun()
        var mashed = BasicGun()
        let heldShots = (0..<120).filter { _ in held.step(isFiring: true, firePressed: false) }
        let mashedShots = (0..<120).filter { _ in mashed.step(isFiring: true, firePressed: true) }

        #expect(mashedShots == heldShots)
    }

    @Test("Chạm trong lúc chờ nhịp thì được nhớ đúng một phát")
    func remembersOnePress() {
        var gun = BasicGun()
        let firstShots = (0..<3).filter { _ in gun.step(isFiring: true, firePressed: true) }
        #expect(firstShots == [0])

        let laterShots = (0..<120).filter { _ in gun.step(isFiring: false, firePressed: false) }
        #expect(laterShots.count == 1)
    }

    @Test("Tạm dừng bỏ lần chạm đang nhớ")
    func clearsRememberedPress() {
        var gun = BasicGun()
        _ = gun.step(isFiring: true, firePressed: true)
        _ = gun.step(isFiring: true, firePressed: true)
        gun.clearBufferedPress()

        let laterShots = (0..<120).filter { _ in gun.step(isFiring: false, firePressed: false) }
        #expect(laterShots.isEmpty)
    }

    @Test("Trúng mục tiêu gần nhất, không phụ thuộc thứ tự")
    func hitsNearestTarget() {
        #expect(shoot(targets: [Self.far, Self.near]).hit == .target(1))
        #expect(shoot(targets: [Self.near, Self.far]).hit == .target(0))
    }

    @Test("Tường chắn đạn, mục tiêu trước tường vẫn trúng")
    func wallBlocksShot() {
        #expect(shoot(solids: [Self.near], targets: [Self.far]).hit == .wall)
        #expect(shoot(solids: [Self.far], targets: [Self.near]).hit == .target(0))
        #expect(shoot(solids: [Self.near], targets: [Self.near]).hit == .wall)
    }

    @Test("Đứng sát tường vẫn bị chắn")
    func adjacentWallBlocksShot() {
        let wall = CGRect(x: PlayerBody.size.width / 2, y: 0, width: 16, height: 100)
        #expect(shoot(solids: [wall], targets: [Self.near]).hit == .wall)
    }

    @Test("Đạn không lọt khe giữa hai khối xếp chồng")
    func doesNotSlipBetweenStackedBlocks() {
        let seamY = shoot().origin.y
        let lower = CGRect(x: 50, y: seamY - 16, width: 16, height: 16)
        let upper = CGRect(x: 50, y: seamY, width: 16, height: 16)
        #expect(shoot(solids: [lower, upper], targets: [Self.far]).hit == .wall)
    }

    @Test("Không trúng mục tiêu sau lưng, trên đầu hoặc quá tầm")
    func missesOutsideLine() {
        let above = CGRect(x: 50, y: 200, width: 16, height: 26)
        let tooFar = CGRect(x: 5000, y: 0, width: 16, height: 26)
        #expect(shoot(facing: -1, targets: [Self.near]).hit == .nothing)
        #expect(shoot(targets: [above]).hit == .nothing)
        #expect(shoot(targets: [tooFar]).hit == .nothing)
    }

    private func shoot(facing: Int = 1, solids: [CGRect] = [], targets: [CGRect] = []) -> Shot {
        BasicGun.shoot(from: .zero, facing: facing, solids: solids, targets: targets)
    }
}

struct SwitchDoorTests {
    @Test("Chưa bắn công tắc thì cửa không mở")
    func staysClosed() {
        var door = SwitchDoor()
        for _ in 0..<600 {
            door.step()
        }

        #expect(!door.isActivated)
        #expect(!door.isOpen)
    }

    @Test("Bắn trúng thì cửa mở sau một lúc rồi giữ mở")
    func opensAndStaysOpen() {
        var door = SwitchDoor()
        door.activate()
        #expect(!door.isOpen)

        for _ in 0..<600 {
            door.step()
        }
        #expect(door.isOpen)

        door.activate()
        door.step()
        #expect(door.isOpen)
        #expect(door.progress == 1)
    }

    @Test("Bắn lại lúc điện đang chạy không bắt đầu lại")
    func reactivationDoesNotRestart() {
        var door = SwitchDoor()
        door.activate()
        door.step()
        door.step()
        let progress = door.progress
        door.activate()

        #expect(progress > 0)
        #expect(door.progress == progress)
    }

    @Test("Báo vừa bật và vừa mở đúng một lần, cửa mở sẵn từ save thì không báo")
    func reportsEachChangeOnce() {
        var door = SwitchDoor()
        let activations = (0..<3).filter { _ in door.activate() }
        let openings = (0..<600).filter { _ in door.step() }
        #expect(activations == [0])
        #expect(openings.count == 1)

        var restored = SwitchDoor(isOpen: true)
        let hasActivated = restored.activate()
        let hasOpened = restored.step()
        #expect(!hasActivated)
        #expect(!hasOpened)
    }
}
