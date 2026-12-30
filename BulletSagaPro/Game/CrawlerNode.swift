//
//  CrawlerNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Hình khối tạm của quái bò, gốc ở giữa đáy. Dáng chỉ suy từ trạng thái mô phỏng nên pause thì đứng hình.
final class CrawlerNode: SKNode {
    // Nhóm thân và mắt để biến dạng mà không kéo theo cảnh báo.
    private let bodyNode = SKNode()
    private let warningNode = CrawlerNode.makeWarning()
    /// Con của thân nên đi theo dáng lùi, lao và nghỉ, không che cảnh báo.
    let hitFlash = HitFlash(size: Crawler.size)

    override init() {
        super.init()

        let shell = SKShapeNode(
            rect: CGRect(
                x: -Crawler.size.width / 2,
                y: 0,
                width: Crawler.size.width,
                height: Crawler.size.height
            ),
            cornerRadius: 5
        )
        shell.fillColor = SKColor(red: 0.55, green: 0.27, blue: 0.2, alpha: 1)
        shell.strokeColor = .clear
        bodyNode.addChild(shell)

        // Mắt lệch về trước, lật theo xScale của node.
        let eye = SKShapeNode(circleOfRadius: 2)
        eye.fillColor = .white
        eye.strokeColor = .clear
        eye.position = CGPoint(x: 7, y: 10)
        eye.zPosition = 0.1
        bodyNode.addChild(eye)

        hitFlash.zPosition = 0.2
        bodyNode.addChild(hitFlash)
        addChild(bodyNode)

        // Nằm trên người chơi và chớp nòng.
        warningNode.position = CGPoint(x: 0, y: Crawler.size.height + 5)
        warningNode.zPosition = 4
        addChild(warningNode)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong.
    func render(_ crawler: Crawler) {
        position = crawler.position
        xScale = CGFloat(crawler.facing)

        var offset: CGFloat = 0
        var stretch = CGSize(width: 1, height: 1)
        var bodyAlpha: CGFloat = 1
        var isWarning = false

        switch crawler.state {
        case .patrolling:
            break
        case .telegraphing(let stepsRemaining):
            // Lùi lấy đà và rung, đổi phía mỗi 2 bước.
            offset = (stepsRemaining / 2).isMultiple(of: 2) ? -3 : -1.5
            isWarning = true
        case .lunging:
            stretch = CGSize(width: 1.2, height: 0.85)
        case .resting:
            // Vẫn cao hơn đường đạn 13 đơn vị để phát trúng không trông như bay qua đầu.
            stretch = CGSize(width: 1.05, height: 0.85)
            bodyAlpha = 0.6
        }

        bodyNode.position.x = offset
        bodyNode.xScale = stretch.width
        bodyNode.yScale = stretch.height
        bodyNode.alpha = bodyAlpha
        warningNode.isHidden = !isWarning
    }

    // Tam giác san hô có dấu ! trên lõi tối theo bộ cảnh báo U06.
    private static func makeWarning() -> SKNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -8, y: 0))
        path.addLine(to: CGPoint(x: 8, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 14))
        path.closeSubpath()

        let coral = SKColor(red: 1, green: 0.4, blue: 0.35, alpha: 1)
        let triangle = SKShapeNode(path: path)
        triangle.fillColor = SKColor(red: 0.15, green: 0.06, blue: 0.11, alpha: 1)
        triangle.strokeColor = coral
        triangle.lineWidth = 2

        let bar = SKSpriteNode(color: coral, size: CGSize(width: 2, height: 4))
        bar.position = CGPoint(x: 0, y: 7)
        let dot = SKSpriteNode(color: coral, size: CGSize(width: 2, height: 1.5))
        dot.position = CGPoint(x: 0, y: 3)
        for mark in [bar, dot] {
            mark.zPosition = 0.1
            triangle.addChild(mark)
        }
        return triangle
    }
}
