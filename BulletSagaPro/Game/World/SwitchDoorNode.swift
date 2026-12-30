//
//  SwitchDoorNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Hình khối tạm của công tắc, dây dẫn và cửa theo tọa độ phòng. Hình chỉ suy từ `SwitchDoor`.
/// Bật và tắt khác nhau cả hình (vòng rỗng, đĩa đặc) lẫn màu.
final class SwitchDoorNode: SKNode {
    private static let amber = SKColor(red: 1, green: 0.72, blue: 0.25, alpha: 1)
    private static let steel = SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1)
    private static let ink = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
    /// Dây đi cao hơn đường đạn để không lẫn với tia bắn.
    private static let wireRise: CGFloat = 8

    private let wirePoints: [CGPoint]
    private let litWire = SKShapeNode()
    private let switchLamp = SKShapeNode(circleOfRadius: 4)
    private let doorPanel: SKShapeNode
    private let doorLamp = SKShapeNode(circleOfRadius: 3)
    // Đèn báo đặt gần chỗ xuất phát, lặp lại đèn cửa vì cửa nằm ngoài khung nhìn.
    private let signLamp = SKShapeNode(circleOfRadius: 4)
    private let signWire: SKSpriteNode
    // Phần dây đang vẽ, `nil` khi tắt. Chỉ dựng lại đường khi tiến độ đổi.
    private var litProgress: CGFloat?

    /// `signPoint` là tâm đèn báo, dây đi ngang từ đó tới mép trái cửa.
    init(switchRect: CGRect, doorRect: CGRect, floorY: CGFloat, signPoint: CGPoint) {
        let wireY = switchRect.maxY + Self.wireRise
        wirePoints = [
            CGPoint(x: switchRect.midX, y: switchRect.maxY),
            CGPoint(x: switchRect.midX, y: wireY),
            CGPoint(x: doorRect.minX, y: wireY)
        ]
        doorPanel = SKShapeNode(rect: doorRect)
        signWire = SKSpriteNode(color: Self.steel, size: CGSize(width: doorRect.minX - signPoint.x, height: 1.5))
        super.init()

        // Cột đỡ chỉ để nhìn, không cản đường.
        let post = SKSpriteNode(color: Self.steel, size: CGSize(width: 3, height: switchRect.minY - floorY))
        post.position = CGPoint(x: switchRect.midX, y: (floorY + switchRect.minY) / 2)
        addChild(post)

        let box = SKShapeNode(rect: switchRect, cornerRadius: 3)
        box.fillColor = Self.ink
        box.strokeColor = .white
        box.lineWidth = 1
        box.zPosition = 0.1
        addChild(box)

        switchLamp.position = CGPoint(x: switchRect.midX, y: switchRect.midY)
        switchLamp.strokeColor = Self.amber
        switchLamp.lineWidth = 1.5
        switchLamp.zPosition = 0.2
        addChild(switchLamp)

        let dimWire = SKShapeNode(path: Self.path(along: wirePoints, fraction: 1))
        dimWire.strokeColor = Self.steel
        dimWire.lineWidth = 1.5
        addChild(dimWire)

        litWire.strokeColor = Self.amber
        litWire.lineWidth = 2
        litWire.zPosition = 0.1
        addChild(litWire)

        // Khung còn lại khi cửa mở để vẫn thấy chỗ vừa đi qua.
        let doorFrame = SKShapeNode(rect: doorRect)
        doorFrame.fillColor = .clear
        doorFrame.strokeColor = Self.steel
        doorFrame.lineWidth = 1
        doorFrame.alpha = 0.5
        addChild(doorFrame)

        doorPanel.fillColor = Self.steel
        doorPanel.strokeColor = .white
        doorPanel.lineWidth = 1
        doorPanel.zPosition = 0.1
        addChild(doorPanel)

        // Đèn cửa nằm ngang tầm dây, vẫn hiện sau khi tấm cửa biến mất.
        doorLamp.position = CGPoint(x: doorRect.midX, y: wireY)
        doorLamp.strokeColor = Self.amber
        doorLamp.lineWidth = 1.5
        doorLamp.zPosition = 0.2
        addChild(doorLamp)

        signWire.position = CGPoint(x: (signPoint.x + doorRect.minX) / 2, y: signPoint.y)
        addChild(signWire)

        signLamp.position = signPoint
        signLamp.strokeColor = Self.amber
        signLamp.lineWidth = 1.5
        signLamp.zPosition = 0.2
        addChild(signLamp)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong.
    func render(_ switchDoor: SwitchDoor) {
        switchLamp.fillColor = switchDoor.isActivated ? Self.amber : .clear
        let progress = switchDoor.isActivated ? switchDoor.progress : nil
        if progress != litProgress {
            litProgress = progress
            litWire.path = progress.map { Self.path(along: wirePoints, fraction: $0) }
        }
        doorPanel.isHidden = switchDoor.isOpen
        let lampColor = switchDoor.isOpen ? Self.amber : Self.ink
        doorLamp.fillColor = lampColor
        signLamp.fillColor = lampColor
        signWire.color = switchDoor.isOpen ? Self.amber : Self.steel
    }

    /// Đoạn đầu của đường gấp khúc, dài bằng `fraction` tổng chiều dài.
    private static func path(along points: [CGPoint], fraction: CGFloat) -> CGPath {
        let segments = Array(zip(points, points.dropFirst()))
        let lengths = segments.map { hypot($1.x - $0.x, $1.y - $0.y) }
        var remaining = lengths.reduce(0, +) * fraction

        let path = CGMutablePath()
        path.move(to: points[0])
        for ((start, end), length) in zip(segments, lengths) where remaining > 0 && length > 0 {
            let part = min(1, remaining / length)
            path.addLine(to: CGPoint(
                x: start.x + (end.x - start.x) * part,
                y: start.y + (end.y - start.y) * part
            ))
            remaining -= length
        }
        return path
    }
}
