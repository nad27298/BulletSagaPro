//
//  PlayerAnimationTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Foundation
import Testing
@testable import BulletSagaPro

struct PlayerAnimationTests {
    private static let runPoses: [PlayerPose] = [
        .run0, .run1, .run2, .run3, .run4, .run5, .run6, .run7,
        .run8, .run9, .run10, .run11, .run12, .run13, .run14, .run15
    ]
    /// Đủ cho một cú nhảy, để vật lý hỏng thì test đỏ chứ không treo.
    private static let maxSteps = 120
    private static let floor = CGRect(x: -2000, y: -32, width: 4000, height: 32)

    @Test("Dáng khớp bảng neo của hình nguồn")
    func matchesSocketTable() throws {
        let file = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appending(path: "ArtSource/Area01/source/sockets.csv")
        let lines = try String(contentsOf: file, encoding: .utf8).split(whereSeparator: \.isNewline)
        let header = lines[0].split(separator: ",").map(String.init)
        let rows = lines.dropFirst().map { line in
            Dictionary(uniqueKeysWithValues: zip(header, line.split(separator: ",").map(String.init)))
        }

        for pose in PlayerPose.allCases {
            let row = try #require(rows.first { $0["pose"] == pose.rawValue })
            func value(_ key: String) throws -> CGFloat {
                CGFloat(try #require(row[key].flatMap { Double($0) }))
            }
            // Hình 32 px/ô, phòng 16 đơn vị/ô, trục y ngược nhau.
            #expect(pose.weaponOffset.x == (try value("weaponDX")) / 2)
            #expect(pose.weaponOffset.y == -(try value("weaponDY")) / 2)
            #expect(pose.muzzleOffset.x == (try value("muzzleX") - value("footX")) / 2)
            #expect(pose.muzzleOffset.y == (try value("footY") - value("muzzleY")) / 2)
        }
    }

    @Test("Chạy đổi hình mỗi 2 đơn vị rồi lặp lại, như nhau ở hai hướng", arguments: [-1.0, 1])
    func runsByDistance(direction: Double) {
        var animation = PlayerAnimation()
        animation.step(position: .zero, isGrounded: true)
        #expect(animation.pose == .idleHigh)

        // Bước đầu chỉ vào nhịp chạy, quãng đường tính từ đó.
        for index in 0..<100 {
            animation.step(position: CGPoint(x: direction * Double(index + 1), y: 0), isGrounded: true)
            #expect(animation.pose == Self.runPoses[index / 2 % 16])
        }
    }

    @Test("Ở tốc độ chạy thật, mỗi bước mô phỏng đều đổi hình và bỏ qua nhiều nhất một hình")
    func changesPoseEveryStep() throws {
        var body = PlayerBody(position: .zero)
        var animation = PlayerAnimation()
        advance(&body, &animation, direction: 1)
        advance(&body, &animation, direction: 1)
        var previous = try #require(Self.runPoses.firstIndex(of: animation.pose))
        for _ in 0..<60 {
            advance(&body, &animation, direction: 1)
            let index = try #require(Self.runPoses.firstIndex(of: animation.pose))
            #expect([1, 2].contains((index - previous + 16) % 16))
            previous = index
        }
    }

    @Test("Đổi hướng khi đang chạy thì giữ nhịp chân")
    func keepsPhaseWhenTurning() {
        var animation = PlayerAnimation()
        for x in [0.0, 2, 4, 6] {
            animation.step(position: CGPoint(x: x, y: 0), isGrounded: true)
        }
        #expect(animation.pose == .run2)
        animation.step(position: CGPoint(x: 4, y: 0), isGrounded: true)
        #expect(animation.pose == .run3)
    }

    @Test("Đứng yên đổi hai hình thở sau mỗi 24 bước")
    func breathesWhenIdle() {
        var animation = PlayerAnimation()
        var poses: [PlayerPose] = []
        for _ in 0..<96 {
            poses.append(animation.pose)
            animation.step(position: .zero, isGrounded: true)
        }
        let cycle = Array(repeating: PlayerPose.idleHigh, count: 24) + Array(repeating: .idleLow, count: 24)
        #expect(poses == cycle + cycle)
    }

    @Test("Nhảy thì lên tới đỉnh rồi rơi, đáp thì khuỵu đúng 6 bước")
    func jumpsAndLands() {
        var body = PlayerBody(position: .zero)
        var animation = PlayerAnimation()
        advance(&body, &animation)
        #expect(animation.pose == .idleHigh)

        advance(&body, &animation, jumpPressed: true)
        #expect(animation.pose == .rise)
        var hasFallen = false
        for _ in 0..<Self.maxSteps {
            let previousY = body.position.y
            advance(&body, &animation)
            guard !body.isGrounded else {
                break
            }
            hasFallen = body.position.y <= previousY
            #expect(animation.pose == (hasFallen ? .fall : .rise))
        }
        #expect(hasFallen)
        #expect(body.isGrounded)

        for _ in 0..<6 {
            #expect(animation.pose == .land)
            advance(&body, &animation)
        }
        #expect(animation.pose == .idleHigh)
    }

    @Test("Chạm trần thì rơi, không giữ dáng lên")
    func fallsAfterCeiling() {
        let solids = [Self.floor, CGRect(x: -100, y: 40, width: 200, height: 16)]
        var body = PlayerBody(position: .zero)
        var animation = PlayerAnimation()
        advance(&body, &animation, solids: solids)
        advance(&body, &animation, jumpPressed: true, solids: solids)
        for _ in 0..<Self.maxSteps where body.frame.maxY < 40 {
            advance(&body, &animation, solids: solids)
        }
        #expect(body.frame.maxY == 40)
        advance(&body, &animation, solids: solids)
        #expect(animation.pose == .fall)
    }

    @Test("Chạy khỏi mép thì chuyển sang dáng rơi")
    func fallsOffLedge() {
        var body = PlayerBody(position: .zero)
        var animation = PlayerAnimation()
        let ledge = [CGRect(x: -50, y: -32, width: 60, height: 32)]
        advance(&body, &animation, solids: ledge)
        for _ in 0..<Self.maxSteps where body.isGrounded {
            advance(&body, &animation, direction: 1, solids: ledge)
        }
        #expect(!body.isGrounded)
        #expect(animation.pose == .fall)
    }

    @Test("Đáp khi đang chạy thì chạy tiếp từ hình đầu, không khuỵu")
    func runsOnAfterLanding() {
        var animation = PlayerAnimation()
        animation.step(position: CGPoint(x: 0, y: 5), isGrounded: false)
        animation.step(position: CGPoint(x: 2, y: 0), isGrounded: true)
        #expect(animation.pose == .run0)
    }

    @Test("Đang khuỵu mà chạy hoặc nhảy thì đổi dáng ngay")
    func leavesLandingEarly() {
        var landing = PlayerAnimation()
        landing.step(position: CGPoint(x: 0, y: 5), isGrounded: false)
        landing.step(position: .zero, isGrounded: true)
        #expect(landing.pose == .land)

        var running = landing
        running.step(position: CGPoint(x: 2, y: 0), isGrounded: true)
        #expect(running.pose == .run0)
        var jumping = landing
        jumping.step(position: CGPoint(x: 0, y: 4), isGrounded: false)
        #expect(jumping.pose == .rise)
    }

    @Test("Đẩy vào tường thì đứng, không chạy tại chỗ")
    func standsAgainstWall() {
        let solids = [Self.floor, CGRect(x: 30, y: 0, width: 16, height: 200)]
        var body = PlayerBody(position: .zero)
        var animation = PlayerAnimation()
        for _ in 0..<30 {
            advance(&body, &animation, direction: 1, solids: solids)
        }
        #expect(body.frame.maxX == 30)
        #expect([.idleHigh, .idleLow].contains(animation.pose))
    }

    private func advance(
        _ body: inout PlayerBody,
        _ animation: inout PlayerAnimation,
        direction: Int = 0,
        jumpPressed: Bool = false,
        solids: [CGRect] = [floor]
    ) {
        body.step(direction: direction, jumpPressed: jumpPressed, solids: solids, deltaTime: 1 / 60)
        animation.step(position: body.position, isGrounded: body.isGrounded)
    }
}
