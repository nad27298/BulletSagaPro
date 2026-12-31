//
//  MuzzleFlash.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Chớp nòng ba hình, đếm tuổi theo bước mô phỏng. Gốc node đặt tại nòng, chớp mọc theo trục x dương.
final class MuzzleFlash: SKNode {
    /// Hình hiện ở từng tuổi, theo nhịp 1, 2, 1.
    private static let frameByAge = [0, 1, 1, 2]

    private let frames = ["muzzle_00", "muzzle_01", "muzzle_02"].map { MuzzleFlash.makeFrame($0) }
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

    private static func makeFrame(_ name: String) -> SKSpriteNode {
        let frame = SKSpriteNode(pixelArt: .pixelArt(name))
        // Nòng nằm ở (0, 11) trên khung 40 × 24 px, gốc trên trái.
        frame.anchorPoint = CGPoint(x: 0, y: 13.0 / 24)
        return frame
    }
}
