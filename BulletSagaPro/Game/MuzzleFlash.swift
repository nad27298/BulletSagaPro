//
//  MuzzleFlash.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Chớp nòng ba hình khối tạm, đếm tuổi theo bước mô phỏng. Gốc node đặt tại nòng, chớp mọc theo trục x dương.
final class MuzzleFlash: SKNode {
    /// Hình hiện ở từng tuổi, theo nhịp 1, 2, 1.
    private static let frameByAge = [0, 1, 1, 2]

    private let frames = [
        MuzzleFlash.makeFrame(red: 255, green: 182, blue: 66, size: CGSize(width: 19, height: 9), x: 0),
        MuzzleFlash.makeFrame(red: 255, green: 243, blue: 207, size: CGSize(width: 12, height: 6), x: 0),
        MuzzleFlash.makeFrame(red: 196, green: 100, blue: 24, size: CGSize(width: 4, height: 4), x: 10)
    ]
    private var age: Int?
    // Phát mới luôn hiện hình đầu một lần, kể cả khi một frame chạy nhiều bước.
    private var isNew = false

    override init() {
        super.init()
        for frame in frames {
            addChild(frame)
        }
        stop()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func play() {
        age = 0
        isNew = true
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `play()` ở bước đó.
    func step() {
        age? += 1
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong.
    func render() {
        guard let age else {
            return
        }

        if isNew {
            isNew = false
            show(0)
        } else if age < Self.frameByAge.count {
            show(Self.frameByAge[age])
        } else {
            stop()
        }
    }

    func stop() {
        age = nil
        isNew = false
        show(nil)
    }

    private func show(_ index: Int?) {
        for (frameIndex, frame) in frames.enumerated() {
            frame.isHidden = frameIndex != index
        }
    }

    private static func makeFrame(red: CGFloat, green: CGFloat, blue: CGFloat, size: CGSize, x: CGFloat) -> SKSpriteNode {
        let color = SKColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: 1)
        let frame = SKSpriteNode(color: color, size: size)
        frame.anchorPoint = CGPoint(x: 0, y: 0.5)
        frame.position = CGPoint(x: x, y: 0)
        return frame
    }
}
