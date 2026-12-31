//
//  GameInputTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct GameInputTests {
    private final class Finger {}

    private static let left = CGPoint(x: 20, y: 25)
    private static let right = CGPoint(x: 80, y: 25)
    private static let interact = CGPoint(x: 175, y: 25)
    private static let jump = CGPoint(x: 225, y: 25)
    private static let fire = CGPoint(x: 275, y: 25)

    // Giữ đối tượng để ID không bị dùng lại.
    private let fingerA = Finger()
    private let fingerB = Finger()

    private var idA: ObjectIdentifier {
        ObjectIdentifier(fingerA)
    }

    private var idB: ObjectIdentifier {
        ObjectIdentifier(fingerB)
    }

    @Test("Trượt ngón thì đổi hướng, nhả thì dừng")
    func movesAndStops() {
        var input = makeInput()
        input.began(idA, at: Self.left)
        #expect(input.consumeStep().direction == -1)

        input.moved(idA, to: Self.right)
        #expect(input.consumeStep().direction == 1)

        input.ended(idA)
        #expect(input.consumeStep() == GameInput.Command())
    }

    @Test("Vừa chạy vừa bắn bằng hai ngón")
    func movesAndFires() {
        var input = makeInput()
        input.began(idA, at: Self.right)
        input.began(idB, at: Self.fire)
        let first = input.consumeStep()
        let second = input.consumeStep()

        #expect(first == GameInput.Command(direction: 1, isFiring: true, firePressed: true))
        #expect(second == GameInput.Command(direction: 1, isFiring: true))
    }

    @Test("Chạm rồi nhả giữa hai bước vẫn nhảy đúng một lần")
    func quickTapJumpsOnce() {
        var input = makeInput()
        input.began(idA, at: Self.jump)
        input.ended(idA)

        #expect(input.consumeStep().jumpPressed)
        #expect(!input.consumeStep().jumpPressed)
    }

    @Test("Giữ nút nhảy chỉ tính một lần nhấn")
    func holdingJumpPressesOnce() {
        var input = makeInput()
        input.began(idA, at: Self.jump)
        let presses = (0..<60).filter { _ in input.consumeStep().jumpPressed }

        #expect(presses.count == 1)
        #expect(input.isJumpHeld)
    }

    @Test("Hủy chạm thì bỏ cả lệnh chưa xử lý", arguments: [CGPoint(x: 225, y: 25), CGPoint(x: 275, y: 25)])
    func cancelDropsPendingPress(point: CGPoint) {
        var input = makeInput()
        input.began(idA, at: point)
        input.cancelled(idA)

        #expect(input.consumeStep() == GameInput.Command())
    }

    @Test("Tạm dừng xóa mọi ngón và lệnh đang chờ")
    func resetDropsEverything() {
        var input = makeInput()
        input.isInteractEnabled = true
        input.began(idA, at: Self.right)
        input.began(idB, at: Self.fire)
        input.began(idB, at: Self.jump)
        input.began(idB, at: Self.interact)
        input.reset()

        #expect(input.consumeStep() == GameInput.Command())
        #expect(!input.isFireHeld)
    }

    @Test("Trượt Bắn sang Nhảy chỉ nhảy một lần, quay về Bắn mới nhảy tiếp")
    func slideFromFireJumpsOnce() {
        var input = makeInput()
        input.began(idA, at: Self.fire)
        _ = input.consumeStep()

        input.moved(idA, to: Self.jump)
        let slide = input.consumeStep()
        #expect(slide.jumpPressed)
        #expect(slide.isFiring)

        input.moved(idA, to: CGPoint(x: 226, y: 25))
        #expect(!input.consumeStep().jumpPressed)

        input.moved(idA, to: Self.fire)
        input.moved(idA, to: Self.jump)
        #expect(input.consumeStep().jumpPressed)
    }

    @Test("Tương tác chỉ nhận khi đứng ở cổng, rời cổng thì bỏ lệnh")
    func interactNeedsGate() {
        var input = makeInput()
        input.began(idA, at: Self.interact)
        #expect(!input.consumeStep().interactPressed)

        input.isInteractEnabled = true
        input.began(idB, at: Self.interact)
        input.isInteractEnabled = false
        #expect(!input.consumeStep().interactPressed)

        input.isInteractEnabled = true
        input.began(idB, at: Self.interact)
        #expect(input.consumeStep().interactPressed)
        #expect(!input.consumeStep().interactPressed)
    }

    @Test("Đổi bố cục thì bỏ ngón đang giữ, bố cục cũ thì giữ nguyên")
    func layoutChangeResets() {
        var input = makeInput()
        input.began(idA, at: Self.right)
        input.setLayout(input.layout)
        #expect(input.direction == 1)

        var newLayout = input.layout
        newLayout.moveZone.size.width += 10
        input.setLayout(newLayout)
        #expect(input.direction == 0)
    }

    private func makeInput() -> GameInput {
        var input = GameInput()
        input.setLayout(
            GameInput.Layout(
                moveZone: CGRect(x: 0, y: 0, width: 100, height: 50),
                jumpZone: CGRect(x: 200, y: 0, width: 50, height: 50),
                fireZone: CGRect(x: 250, y: 0, width: 50, height: 50),
                interactZone: CGRect(x: 150, y: 0, width: 50, height: 50)
            )
        )
        return input
    }
}
