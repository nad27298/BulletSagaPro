//
//  PartsNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SpriteKit

/// Bánh răng linh kiện bằng hình khối tạm, gốc ở tâm. Dùng chung cho gói rơi, số cộng và HUD.
final class PartsNode: SKNode {
    static let amber = SKColor(red: 1, green: 0.78, blue: 0.38, alpha: 1)
    static let ink = SKColor(red: 0.03, green: 0.07, blue: 0.11, alpha: 1)

    init(diameter: CGFloat) {
        super.init()

        let gear = SKShapeNode(path: Self.gearPath(radius: diameter / 2))
        gear.fillColor = Self.amber
        gear.strokeColor = Self.ink
        gear.lineWidth = diameter / 16
        addChild(gear)

        let hole = SKShapeNode(circleOfRadius: diameter * 0.16)
        hole.fillColor = Self.ink
        hole.strokeColor = .clear
        hole.zPosition = 0.05
        addChild(hole)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Tám răng, mỗi răng và mỗi khe gồm hai đỉnh.
    private static func gearPath(radius: CGFloat) -> CGPath {
        let pointCount = 32
        let path = CGMutablePath()
        path.addLines(between: (0..<pointCount).map { index in
            let angle = CGFloat(index) / CGFloat(pointCount) * 2 * .pi
            let distance = index % 4 < 2 ? radius : radius * 0.74
            return CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
        })
        path.closeSubpath()
        return path
    }
}

/// Số linh kiện vừa nhặt, hiện trên đầu người tại chỗ nhặt. Đếm tuổi theo bước mô phỏng nên pause thì đứng hình.
final class PartsPopup: SKNode {
    private static let duration = 45
    private static let riseDistance: CGFloat = 6
    private static let panelSize = CGSize(width: 36, height: 16)
    /// Chữ dựng lớn rồi thu nhỏ để vẫn nét khi camera phóng.
    private static let labelScale: CGFloat = 0.25

    private let content = SKNode()
    private let label = SKLabelNode()
    private var age: Int?
    // Số mới luôn hiện một lần, kể cả khi một frame chạy nhiều bước.
    private var isNew = false

    override init() {
        super.init()

        let panel = SKShapeNode(rectOf: Self.panelSize, cornerRadius: 3)
        panel.fillColor = PartsNode.ink.withAlphaComponent(0.85)
        panel.strokeColor = .clear
        content.addChild(panel)

        let icon = PartsNode(diameter: 11)
        icon.position.x = -10
        icon.zPosition = 0.1
        content.addChild(icon)

        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .center
        label.position.x = -2
        label.zPosition = 0.1
        label.setScale(Self.labelScale)
        content.addChild(label)

        addChild(content)
        stop()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// `feet` là điểm giữa hai bàn chân lúc nhặt. Số mới thay số đang hiện.
    func play(amount: Int, above feet: CGPoint) {
        label.attributedText = NSAttributedString(
            string: "+\(amount)",
            attributes: [
                .font: UIFont.systemFont(ofSize: 9 / Self.labelScale, weight: .semibold),
                .foregroundColor: PartsNode.amber
            ]
        )
        position = CGPoint(x: feet.x, y: feet.y + PlayerBody.size.height + 4 + Self.panelSize.height / 2)
        age = 0
        isNew = true
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `play(amount:above:)` ở bước đó.
    func step() {
        age? += 1
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong. Ẩn khi chồng một dấu báo đòn trong `warnings`.
    func render(warnings: [CGRect]) {
        guard let age else {
            return
        }
        guard isNew || age < Self.duration else {
            stop()
            return
        }

        isNew = false
        let progress = min(1, CGFloat(age) / CGFloat(Self.duration))
        content.position.y = UIAccessibility.isReduceMotionEnabled ? 0 : Self.riseDistance * progress
        let panelFrame = CGRect(
            x: position.x - Self.panelSize.width / 2,
            y: position.y + content.position.y - Self.panelSize.height / 2,
            width: Self.panelSize.width,
            height: Self.panelSize.height
        )
        isHidden = warnings.contains { $0.overlaps(panelFrame) }
    }

    func stop() {
        age = nil
        isNew = false
        isHidden = true
    }
}
