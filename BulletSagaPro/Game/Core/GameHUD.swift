//
//  GameHUD.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit
import UIKit

/// Nút chơi, HP và linh kiện của lượt bằng hình khối theo U04, U09. Là con của camera nên tính bằng pt, gốc ở giữa khung.
/// Chỉ vẽ và tính vùng chạm, không giữ trạng thái chơi.
final class GameHUD: SKNode {
    private static let ivory = SKColor(red: 0.98, green: 0.91, blue: 0.79, alpha: 1)
    private static let amber = SKColor(red: 1, green: 0.78, blue: 0.38, alpha: 1)
    private static let jade = SKColor(red: 0.45, green: 0.92, blue: 0.84, alpha: 1)
    private static let ink = SKColor(red: 0.03, green: 0.07, blue: 0.11, alpha: 1)
    private static let panelFill = ink.withAlphaComponent(0.55)
    private static let outline = ivory.withAlphaComponent(0.45)

    private static let touchSize: CGFloat = 68
    private static let faceSize: CGFloat = 60
    /// Khoảng hở giữa vùng chạm của Nhảy và Bắn, tâm hai nút cách nhau 76 pt.
    private static let touchGap: CGFloat = 8
    private static let moveWidth: CGFloat = 144
    private static let interactSize: CGFloat = 48
    /// Khoảng hở giữa vùng chạm của Tương tác và Nhảy.
    private static let interactGap: CGFloat = 14

    private static let cellSize = CGSize(width: 14, height: 20)
    private static let cellStep: CGFloat = 18
    private static let healthPadding: CGFloat = 10
    private static let healthPanelHeight = cellSize.height + 2 * healthPadding
    private static let partsPanelWidth: CGFloat = 75
    private static let partsGap: CGFloat = 8
    /// Khung cao từ mức này (iPad rộng) thì phóng HP và linh kiện.
    private static let largeHeight: CGFloat = 700
    private static let largeHealthScale: CGFloat = 1.35
    /// Nửa nhịp nhấp nháy khi còn 1 HP, tính theo bước mô phỏng.
    private static let lowHealthBlinkSteps = 24
    private static let travelErrorHeight: CGFloat = 32

    private let movePlate = SKShapeNode(
        rectOf: CGSize(width: GameHUD.moveWidth, height: GameHUD.faceSize),
        cornerRadius: 14
    )
    private let leftButton = HUDButton(
        icon: GameHUD.arrowPath(direction: -1),
        cornerRadius: 12,
        heldColor: GameHUD.ivory,
        idleStroke: nil
    )
    private let rightButton = HUDButton(
        icon: GameHUD.arrowPath(direction: 1),
        cornerRadius: 12,
        heldColor: GameHUD.ivory,
        idleStroke: nil
    )
    private let jumpButton = HUDButton(
        icon: GameHUD.jumpPath(),
        cornerRadius: GameHUD.faceSize / 2,
        heldColor: GameHUD.ivory,
        idleStroke: GameHUD.outline
    )
    private let fireButton = HUDButton(
        icon: GameHUD.firePath(),
        cornerRadius: GameHUD.faceSize / 2,
        heldColor: GameHUD.amber,
        idleStroke: GameHUD.amber.withAlphaComponent(0.7)
    )

    // Chỉ hiện khi đứng trong vùng cổng, không làm dịch Nhảy và Bắn.
    private let interactButton = HUDButton(
        icon: GameHUD.interactPath(),
        cornerRadius: 12,
        heldColor: GameHUD.amber,
        idleStroke: GameHUD.amber,
        faceSize: GameHUD.interactSize
    )
    private let travelErrorNode = GameHUD.makeTravelError()

    // Gốc ở góc trên trái để phóng to mà không lệch lề.
    private let healthNode = SKNode()
    /// Một vạch cho mỗi HP tối đa, dựng lại khi HP tối đa đổi.
    private var healthCells: [SKShapeNode] = []
    private let lowHealthOutline = SKShapeNode(
        rectOf: CGSize(width: GameHUD.cellSize.width + 5, height: GameHUD.cellSize.height + 5),
        cornerRadius: 5
    )
    // HP đang vẽ, chỉ đổi màu vạch khi khác.
    private var shownHealth: Int?
    // Con của `healthNode` nên phóng to và đổi chỗ cùng HP.
    private let partsNode = SKNode()
    private let partsLabel = SKLabelNode()
    private var shownParts: Int?

    override init() {
        super.init()

        movePlate.fillColor = Self.panelFill
        movePlate.strokeColor = Self.outline
        movePlate.lineWidth = 1.5
        let divider = SKSpriteNode(color: Self.outline, size: CGSize(width: 1, height: 28))
        divider.zPosition = 0.05
        movePlate.addChild(divider)
        addChild(movePlate)

        for button in [leftButton, rightButton, jumpButton, fireButton, interactButton] {
            button.zPosition = 0.1
            addChild(button)
        }

        interactButton.isHidden = true
        travelErrorNode.isHidden = true
        addChild(travelErrorNode)
        lowHealthOutline.fillColor = .clear
        lowHealthOutline.strokeColor = Self.ivory
        lowHealthOutline.lineWidth = 1.5
        addChild(healthNode)
        buildParts()
        buildHealth(maximum: PlayerHealth.baseMaximum)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Lề từ cạnh trái hoặc phải khung tới vùng chạm. Mức tối thiểu để tránh tay nắm đổi cỡ cửa sổ iPad.
    static func sideMargin(safeInset: CGFloat) -> CGFloat {
        max(safeInset + 12, 38)
    }

    static func topMargin(safeInset: CGFloat) -> CGFloat {
        safeInset + 12
    }

    private static func bottomMargin(safeInset: CGFloat) -> CGFloat {
        max(safeInset + 5, 26)
    }

    /// Đặt lại các cụm theo khung và trả về vùng chạm tương ứng.
    func layout(size: CGSize, safeAreaInsets: UIEdgeInsets) -> GameInput.Layout {
        let left = -size.width / 2 + Self.sideMargin(safeInset: safeAreaInsets.left)
        let right = size.width / 2 - Self.sideMargin(safeInset: safeAreaInsets.right)
        let bottom = -size.height / 2 + Self.bottomMargin(safeInset: safeAreaInsets.bottom)
        let top = size.height / 2 - Self.topMargin(safeInset: safeAreaInsets.top)

        let touchSize = CGSize(width: Self.touchSize, height: Self.touchSize)
        let moveZone = CGRect(x: left, y: bottom, width: Self.moveWidth, height: Self.touchSize)
        let fireZone = CGRect(origin: CGPoint(x: right - Self.touchSize, y: bottom), size: touchSize)
        let jumpZone = fireZone.offsetBy(dx: -(Self.touchSize + Self.touchGap), dy: 0)
        let interactZone = CGRect(
            x: jumpZone.minX - Self.interactGap - Self.interactSize,
            y: jumpZone.midY - Self.interactSize / 2,
            width: Self.interactSize,
            height: Self.interactSize
        )

        movePlate.position = CGPoint(x: moveZone.midX, y: moveZone.midY)
        leftButton.position = CGPoint(x: moveZone.midX - Self.moveWidth / 4, y: moveZone.midY)
        rightButton.position = CGPoint(x: moveZone.midX + Self.moveWidth / 4, y: moveZone.midY)
        jumpButton.position = CGPoint(x: jumpZone.midX, y: jumpZone.midY)
        fireButton.position = CGPoint(x: fireZone.midX, y: fireZone.midY)
        interactButton.position = CGPoint(x: interactZone.midX, y: interactZone.midY)

        let healthScale = size.height >= Self.largeHeight ? Self.largeHealthScale : 1
        healthNode.setScale(healthScale)
        healthNode.position = CGPoint(x: left, y: top)
        // Dưới hàng HP và Tạm dừng để không chạm nhau ở cửa sổ hẹp.
        travelErrorNode.position = CGPoint(
            x: 0,
            y: top - Self.healthPanelHeight * healthScale - Self.travelErrorHeight
        )

        return GameInput.Layout(
            moveZone: moveZone,
            jumpZone: jumpZone,
            fireZone: fireZone,
            interactZone: interactZone
        )
    }

    func render(
        input: GameInput,
        health: Int,
        maximumHealth: Int,
        parts: Int,
        stepCount: Int,
        showsTravelError: Bool
    ) {
        leftButton.isHeld = input.direction < 0
        rightButton.isHeld = input.direction > 0
        jumpButton.isHeld = input.isJumpHeld
        fireButton.isHeld = input.isFireHeld
        interactButton.isHeld = input.isInteractHeld
        interactButton.isHidden = !input.isInteractEnabled
        travelErrorNode.isHidden = !showsTravelError
        if maximumHealth != healthCells.count {
            buildHealth(maximum: maximumHealth)
        }
        renderHealth(health, stepCount: stepCount)
        renderParts(parts)
    }

    /// Gốc ở góc trên trái tấm nền, `buildHealth` đặt cạnh phải HP.
    private func buildParts() {
        let panel = SKShapeNode(
            rect: CGRect(
                x: 0,
                y: -Self.healthPanelHeight,
                width: Self.partsPanelWidth,
                height: Self.healthPanelHeight
            ),
            cornerRadius: 8
        )
        panel.fillColor = Self.panelFill
        panel.strokeColor = .clear
        partsNode.addChild(panel)

        let icon = PartsNode(diameter: 24)
        icon.position = CGPoint(x: 19, y: -Self.healthPanelHeight / 2)
        icon.zPosition = 0.1
        partsNode.addChild(icon)

        partsLabel.horizontalAlignmentMode = .left
        partsLabel.verticalAlignmentMode = .center
        partsLabel.position = CGPoint(x: 38, y: -Self.healthPanelHeight / 2)
        partsLabel.zPosition = 0.1
        partsNode.addChild(partsLabel)
    }

    private func renderParts(_ parts: Int) {
        guard parts != shownParts else {
            return
        }

        shownParts = parts
        partsLabel.attributedText = NSAttributedString(
            string: "\(parts)",
            attributes: [
                .font: UIFont.monospacedDigitSystemFont(ofSize: 20, weight: .semibold),
                .foregroundColor: Self.amber
            ]
        )
    }

    /// `maximum` ít nhất là 1.
    private func buildHealth(maximum: Int) {
        lowHealthOutline.removeFromParent()
        healthNode.removeAllChildren()
        // Vạch mới chưa có màu nên phải vẽ lại dù HP không đổi.
        shownHealth = nil

        let size = CGSize(
            width: CGFloat(maximum) * Self.cellStep - (Self.cellStep - Self.cellSize.width) + 2 * Self.healthPadding,
            height: Self.healthPanelHeight
        )
        let panel = SKShapeNode(
            rect: CGRect(x: 0, y: -size.height, width: size.width, height: size.height),
            cornerRadius: 8
        )
        panel.fillColor = Self.panelFill
        panel.strokeColor = .clear
        healthNode.addChild(panel)
        partsNode.position.x = size.width + Self.partsGap
        healthNode.addChild(partsNode)

        healthCells = (0..<maximum).map { _ in
            SKShapeNode(rectOf: Self.cellSize, cornerRadius: 3)
        }
        for (index, cell) in healthCells.enumerated() {
            cell.position = CGPoint(
                x: Self.healthPadding + Self.cellSize.width / 2 + CGFloat(index) * Self.cellStep,
                y: -size.height / 2
            )
            cell.lineWidth = 1.5
            cell.zPosition = 0.1
            healthNode.addChild(cell)
        }

        lowHealthOutline.isHidden = true
        // Con của vạch đầu nên nhấp nháy cùng vạch.
        healthCells[0].addChild(lowHealthOutline)
    }

    private func renderHealth(_ health: Int, stepCount: Int) {
        let isLow = health == 1
        if health != shownHealth {
            shownHealth = health
            let color = isLow ? Self.ivory : Self.jade
            for (index, cell) in healthCells.enumerated() {
                let isFull = index < health
                cell.fillColor = isFull ? color : .clear
                cell.strokeColor = isFull ? color : Self.outline
            }
            lowHealthOutline.isHidden = !isLow
        }

        let isDimmed = isLow
            && !UIAccessibility.isReduceMotionEnabled
            && !(stepCount / Self.lowHealthBlinkSteps).isMultiple(of: 2)
        healthCells[0].alpha = isDimmed ? 0.35 : 1
    }

    private static func arrowPath(direction: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: [
            CGPoint(x: 6 * direction, y: 0),
            CGPoint(x: -5 * direction, y: 9),
            CGPoint(x: -5 * direction, y: -9)
        ])
        path.closeSubpath()
        return path
    }

    /// Mũi tên lên trên một vạch đất.
    private static func jumpPath() -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: [
            CGPoint(x: 0, y: 13),
            CGPoint(x: 10, y: 2),
            CGPoint(x: 4, y: 2),
            CGPoint(x: 4, y: -7),
            CGPoint(x: -4, y: -7),
            CGPoint(x: -4, y: 2),
            CGPoint(x: -10, y: 2)
        ])
        path.closeSubpath()
        path.addRect(CGRect(x: -9, y: -13, width: 18, height: 3))
        return path
    }

    /// Viên đạn bay sang phải với ba vệt phía sau.
    private static func firePath() -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -5, y: 7))
        path.addLine(to: CGPoint(x: 5, y: 7))
        path.addQuadCurve(to: CGPoint(x: 16, y: 0), control: CGPoint(x: 13, y: 7))
        path.addQuadCurve(to: CGPoint(x: 5, y: -7), control: CGPoint(x: 13, y: -7))
        path.addLine(to: CGPoint(x: -5, y: -7))
        path.closeSubpath()
        path.addRect(CGRect(x: -13, y: 4, width: 5, height: 2.5))
        path.addRect(CGRect(x: -16, y: -1.25, width: 8, height: 2.5))
        path.addRect(CGRect(x: -13, y: -6.5, width: 5, height: 2.5))
        return path
    }

    /// Mũi tên đi vào khung cửa bên phải.
    private static func interactPath() -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: [
            CGPoint(x: -12, y: 1.5),
            CGPoint(x: -3, y: 1.5),
            CGPoint(x: -3, y: 6),
            CGPoint(x: 5, y: 0),
            CGPoint(x: -3, y: -6),
            CGPoint(x: -3, y: -1.5),
            CGPoint(x: -12, y: -1.5)
        ])
        path.closeSubpath()
        path.addRect(CGRect(x: 8.5, y: -12, width: 2.5, height: 24))
        path.addRect(CGRect(x: 0, y: 9.5, width: 8.5, height: 2.5))
        path.addRect(CGRect(x: 0, y: -12, width: 8.5, height: 2.5))
        return path
    }

    /// Thông báo khi ải kế không mở được, gốc ở giữa khung.
    private static func makeTravelError() -> SKNode {
        let label = SKLabelNode()
        label.attributedText = NSAttributedString(
            string: "Chưa mở được ải kế. Chạm lại để thử.",
            attributes: [
                .font: UIFont.systemFont(ofSize: 15, weight: .semibold),
                .foregroundColor: ivory
            ]
        )
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.zPosition = 0.1

        let panel = SKShapeNode(
            rectOf: CGSize(width: label.frame.width + 2 * healthPadding, height: travelErrorHeight),
            cornerRadius: 8
        )
        // Đậm hơn nền nút để dây sáng phía sau không lẫn vào chữ.
        panel.fillColor = ink.withAlphaComponent(0.9)
        panel.strokeColor = amber
        panel.lineWidth = 1.5
        panel.addChild(label)
        return panel
    }

    /// Mặt nút mặc định 60 pt. Khi nhấn, mặt sáng lên và quầng lan ra ngoài đầu ngón.
    private final class HUDButton: SKNode {
        private static let haloSpread: CGFloat = 8

        private let heldNode = SKNode()
        private let iconNode: SKShapeNode

        var isHeld = false {
            didSet {
                guard isHeld != oldValue else {
                    return
                }

                updateAppearance()
            }
        }

        /// `idleStroke` là `nil` khi nút nằm trên một tấm nền chung.
        init(
            icon: CGPath,
            cornerRadius: CGFloat,
            heldColor: SKColor,
            idleStroke: SKColor?,
            faceSize side: CGFloat = GameHUD.faceSize
        ) {
            iconNode = SKShapeNode(path: icon)
            super.init()

            let faceSize = CGSize(width: side, height: side)
            if let idleStroke {
                let idleFace = SKShapeNode(rectOf: faceSize, cornerRadius: cornerRadius)
                idleFace.fillColor = GameHUD.panelFill
                idleFace.strokeColor = idleStroke
                idleFace.lineWidth = 1.5
                addChild(idleFace)
            }

            let haloSide = side + 2 * Self.haloSpread
            let halo = SKShapeNode(
                rectOf: CGSize(width: haloSide, height: haloSide),
                cornerRadius: cornerRadius + Self.haloSpread
            )
            halo.fillColor = heldColor.withAlphaComponent(0.6)
            halo.strokeColor = .clear
            heldNode.addChild(halo)

            let heldFace = SKShapeNode(rectOf: faceSize, cornerRadius: cornerRadius)
            heldFace.fillColor = heldColor
            heldFace.strokeColor = .clear
            heldFace.zPosition = 0.1
            heldNode.addChild(heldFace)

            heldNode.zPosition = 0.1
            addChild(heldNode)

            iconNode.strokeColor = .clear
            iconNode.zPosition = 0.3
            addChild(iconNode)
            updateAppearance()
        }

        required init?(coder aDecoder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        private func updateAppearance() {
            heldNode.isHidden = !isHeld
            iconNode.fillColor = isHeld ? GameHUD.ink : GameHUD.ivory
        }
    }
}
