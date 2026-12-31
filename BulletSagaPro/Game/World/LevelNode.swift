//
//  LevelNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Hình của một ải. Sàn và bục dùng tile, còn tường, công tắc, cửa, đèn và quái là hình khối tạm. Đổi ải thì thay cả node.
/// Chỉ vẽ theo trạng thái được truyền vào, không giữ trạng thái chơi.
final class LevelNode: SKNode {
    /// Phần sàn và tường vẽ thêm ngoài phòng, chỉ để nhìn khi camera lùi qua mép.
    private static let outerExtension = 12 * LevelMap.tileSize
    private static let goalLampHeight: CGFloat = 24
    /// Cao hơn đầu người vì lúc hồi sinh người đứng ngay trước cột đèn.
    private static let checkpointLampHeight: CGFloat = 38
    private static let amber = SKColor(red: 1, green: 0.72, blue: 0.25, alpha: 1)
    private static let steel = SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1)
    private static let ink = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
    /// Phần thân sàn sâu dưới hàng tấm thép.
    private static let deepFloor = SKColor(red: 7 / 255, green: 19 / 255, blue: 28 / 255, alpha: 1)
    /// Tấm thép 2 × 2 ô, lặp theo thứ tự này.
    private static let panelNames = ["panel_seam", "panel_plain", "panel_vent", "panel_plain"]

    private let switchDoorNode: SwitchDoorNode
    // Vòng rỗng khi chưa tới, đĩa đặc khi tới.
    private let goalLamp = SKShapeNode(circleOfRadius: 5)
    // Vuông để phân biệt với đèn đích, `nil` khi ải không có mốc.
    private let checkpointLamp: SKShapeNode?
    private let crawlerNode = CrawlerNode()
    private let defeatBurst = DefeatBurst()

    init(map: LevelMap) {
        switchDoorNode = SwitchDoorNode(
            switchRect: map.exitSwitch.rect,
            doorRect: map.door.rect,
            floorY: map.groundY,
            signPoint: map.door.signPoint
        )
        checkpointLamp = map.checkpoint.map { _ in
            SKShapeNode(rectOf: CGSize(width: 9, height: 9))
        }
        super.init()

        for rect in map.solids {
            let drawnRect = Self.drawnRect(for: rect, roomSize: map.size)
            // Khối hẹp hơn 2 ô là tường.
            if rect.width < 2 * LevelMap.tileSize {
                addChild(Self.makeBlock(drawnRect))
            } else {
                addChild(Self.makeFloor(drawnRect, panelRows: Int(rect.height / (2 * LevelMap.tileSize))))
            }
        }

        // Trên địa hình vì cửa đứng trên khối, dưới người chơi.
        switchDoorNode.zPosition = 0.25
        addChild(switchDoorNode)

        buildLamp(goalLamp, at: map.gate.lampBase, height: Self.goalLampHeight)
        if let checkpoint = map.checkpoint, let checkpointLamp {
            buildLamp(checkpointLamp, at: checkpoint.respawnPoint, height: Self.checkpointLampHeight)
        }

        // Dưới tường để dáng lùi lấy đà và lao không vẽ đè lên bục.
        crawlerNode.zPosition = -0.5
        addChild(crawlerNode)

        defeatBurst.zPosition = 2
        addChild(defeatBurst)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong. `crawler` là `nil` khi đã bị loại.
    func render(switchDoor: SwitchDoor, crawler: Crawler?, isGoalLit: Bool, isCheckpointLit: Bool) {
        switchDoorNode.render(switchDoor)
        goalLamp.fillColor = isGoalLit ? Self.amber : Self.ink
        checkpointLamp?.fillColor = isCheckpointLit ? Self.amber : Self.ink
        crawlerNode.isHidden = crawler == nil
        if let crawler {
            crawlerNode.render(crawler)
        }
        crawlerNode.hitFlash.render()
        defeatBurst.render()
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể phát hiệu ứng mới ở bước đó.
    func stepEffects() {
        crawlerNode.hitFlash.step()
        defeatBurst.step()
    }

    func stopEffects() {
        crawlerNode.hitFlash.stop()
        defeatBurst.stop()
    }

    func playCrawlerHit() {
        crawlerNode.hitFlash.play()
    }

    func playCrawlerDefeat(at point: CGPoint) {
        defeatBurst.play(at: point)
    }

    /// Cột đèn bằng hình khối tạm, không cản đường.
    private func buildLamp(_ lamp: SKShapeNode, at base: CGPoint, height: CGFloat) {
        let post = SKSpriteNode(color: Self.steel, size: CGSize(width: 3, height: height))
        post.position = CGPoint(x: base.x, y: base.y + height / 2)
        post.zPosition = 0.25
        addChild(post)

        lamp.position = CGPoint(x: base.x, y: base.y + height)
        lamp.fillColor = Self.ink
        lamp.strokeColor = Self.amber
        lamp.lineWidth = 1.5
        lamp.zPosition = 0.35
        addChild(lamp)
    }

    /// Kéo dài khối chạm mép trái, phải hoặc đáy phòng ra ngoài. Va chạm vẫn dùng khối gốc.
    private static func drawnRect(for rect: CGRect, roomSize: CGSize) -> CGRect {
        let left = rect.minX <= 0 ? outerExtension : 0
        let right = rect.maxX >= roomSize.width ? outerExtension : 0
        let bottom = rect.minY <= 0 ? outerExtension : 0
        return CGRect(
            x: rect.minX - left,
            y: rect.minY - bottom,
            width: rect.width + left + right,
            height: rect.height + bottom
        )
    }

    /// Mép trên của mặt đáp trùng mép va chạm. Phần kéo dài ra ngoài đáy phòng là một màu để ít node.
    private static func makeFloor(_ rect: CGRect, panelRows: Int) -> SKNode {
        let tile = LevelMap.tileSize
        let floor = SKNode()
        let base = SKSpriteNode(color: deepFloor, size: rect.size)
        base.position = CGPoint(x: rect.midX, y: rect.midY)
        floor.addChild(base)

        func add(_ texture: SKTexture, x: CGFloat, top: CGFloat = rect.maxY, zPosition: CGFloat) {
            let sprite = SKSpriteNode(pixelArt: texture)
            sprite.anchorPoint = CGPoint(x: 0, y: 1)
            sprite.position = CGPoint(x: x, y: top)
            sprite.zPosition = zPosition
            floor.addChild(sprite)
        }

        func addPanels(_ texture: SKTexture, x: CGFloat) {
            for row in 0..<panelRows {
                add(texture, x: x, top: rect.maxY - CGFloat(row) * 2 * tile, zPosition: 0.05)
            }
        }

        let cap = SKTexture.pixelArt("floor_cap")
        let panels = panelNames.map { SKTexture.pixelArt($0) }
        let columns = Int((rect.width / tile).rounded())
        for pair in 0..<(columns / 2) {
            let x = rect.minX + CGFloat(pair) * 2 * tile
            addPanels(panels[pair % panels.count], x: x)
            add(cap, x: x, zPosition: 0.1)
        }

        // Bề rộng lẻ thì ô cuối dùng tấm hẹp và nửa mặt đáp.
        if !columns.isMultiple(of: 2) {
            let x = rect.maxX - tile
            addPanels(.pixelArt("panel_narrow"), x: x)
            let halfCap = SKTexture(rect: CGRect(x: 0, y: 0, width: 0.5, height: 1), in: cap)
            halfCap.filteringMode = .nearest
            add(halfCap, x: x, zPosition: 0.1)
        }
        return floor
    }

    private static func makeBlock(_ rect: CGRect) -> SKNode {
        let block = SKShapeNode(rect: rect)
        block.fillColor = SKColor(red: 0.17, green: 0.23, blue: 0.29, alpha: 1)
        block.strokeColor = steel
        block.lineWidth = 1
        return block
    }
}
