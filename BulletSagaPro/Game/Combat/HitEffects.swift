//
//  HitEffects.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Hình trắng phủ lên thân khi trúng đòn, người và quái dùng chung. Gốc node ở giữa đáy thân.
/// Đếm tuổi theo bước mô phỏng nên pause thì đứng hình.
final class HitFlash: SKNode {
    private static let duration = 4

    private var age: Int?
    // Đòn mới luôn hiện một lần, kể cả khi một frame chạy nhiều bước.
    private var isNew = false

    init(shape: SKNode) {
        super.init()
        addChild(shape)
        stop()
    }

    /// Khối bo góc, dùng khi chưa có hình thật.
    convenience init(size: CGSize) {
        let shape = SKShapeNode(
            rect: CGRect(x: -size.width / 2, y: 0, width: size.width, height: size.height),
            cornerRadius: 5
        )
        shape.fillColor = .white
        shape.strokeColor = .clear
        self.init(shape: shape)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func play() {
        age = 0
        isNew = true
        isHidden = false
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
        } else if age >= Self.duration {
            stop()
        }
    }

    func stop() {
        age = nil
        isNew = false
        isHidden = true
    }
}

/// Mảnh vỡ khi quái bị hạ. Gốc node ở tâm quái, mảnh bay ra và mờ dần theo bước mô phỏng.
final class DefeatBurst: SKNode {
    private static let duration = 12
    private static let coral = SKColor(red: 1, green: 0.4, blue: 0.35, alpha: 1)
    /// Quãng bay của từng mảnh khi hết hiệu ứng.
    private static let offsets = [
        CGVector(dx: -18, dy: 4),
        CGVector(dx: -11, dy: 16),
        CGVector(dx: -4, dy: 9),
        CGVector(dx: 5, dy: 18),
        CGVector(dx: 12, dy: 8),
        CGVector(dx: 19, dy: 2)
    ]

    private let pieces = DefeatBurst.offsets.indices.map { index in
        SKSpriteNode(
            color: index.isMultiple(of: 2) ? DefeatBurst.coral : .white,
            size: CGSize(width: 4, height: 4)
        )
    }
    private var age: Int?
    // Luôn hiện hình đầu một lần, kể cả khi một frame chạy nhiều bước.
    private var isNew = false

    override init() {
        super.init()
        for piece in pieces {
            addChild(piece)
        }
        stop()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func play(at point: CGPoint) {
        position = point
        age = 0
        isNew = true
        isHidden = false
        show(progress: 0)
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `play(at:)` ở bước đó.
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
        } else if age < Self.duration {
            show(progress: CGFloat(age) / CGFloat(Self.duration))
        } else {
            stop()
        }
    }

    func stop() {
        age = nil
        isNew = false
        isHidden = true
    }

    private func show(progress: CGFloat) {
        for (piece, offset) in zip(pieces, Self.offsets) {
            piece.position = CGPoint(x: offset.dx * progress, y: offset.dy * progress)
            piece.alpha = 1 - progress
        }
    }
}
