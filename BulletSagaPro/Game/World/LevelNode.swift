//
//  LevelNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

/// Hình của một ải. Sàn và bục dùng tile, còn tường, công tắc, cửa, đèn, quái và gói linh kiện là hình khối tạm. Đổi ải thì thay cả node.
/// Chỉ vẽ theo trạng thái được truyền vào, không giữ trạng thái chơi.
final class LevelNode: SKNode {
    /// Hình và hiệu ứng riêng của một quái, giữ tới khi đổi ải để hồi sinh dùng lại.
    private struct CrawlerVisual {
        let id: String
        let node = CrawlerNode()
        let defeatBurst = DefeatBurst()
    }

    /// Gói đã nhặt ở cổng, đang bay về người. Chỉ để nhìn.
    private struct PulledDrop {
        let node: PartsNode
        let start: CGPoint
        var age = 0
    }

    /// Số bước gói bay từ chỗ nằm tới người.
    private static let pullDuration = 18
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
    private let crawlerVisuals: [CrawlerVisual]
    /// Hình của các gói đang nằm trong ải, theo ID nguồn.
    private var dropNodes: [String: PartsNode] = [:]
    private var pulledDrops: [PulledDrop] = []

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
        crawlerVisuals = map.crawlers.map { CrawlerVisual(id: $0.id) }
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

        for (index, visual) in crawlerVisuals.enumerated() {
            // Dưới tường để dáng lùi lấy đà và lao không vẽ đè lên bục.
            // Mỗi con một lớp để mắt và chớp trắng không vẽ đè lên thân con khác khi chồng nhau.
            visual.node.zPosition = -0.5 - CGFloat(index) * 0.3
            addChild(visual.node)

            visual.defeatBurst.zPosition = 2
            addChild(visual.defeatBurst)
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Gọi một lần mỗi frame, sau khi mô phỏng xong. `crawlers` chỉ gồm con còn sống.
    /// `playerCenter` là đích của các gói đang bay.
    func render(
        switchDoor: SwitchDoor,
        crawlers: [Crawler],
        drops: [PartsDrop],
        playerCenter: CGPoint,
        isGoalLit: Bool,
        isCheckpointLit: Bool
    ) {
        switchDoorNode.render(switchDoor)
        goalLamp.fillColor = isGoalLit ? Self.amber : Self.ink
        checkpointLamp?.fillColor = isCheckpointLit ? Self.amber : Self.ink
        for visual in crawlerVisuals {
            let crawler = crawlers.first { $0.id == visual.id }
            visual.node.isHidden = crawler == nil
            if let crawler {
                visual.node.render(crawler)
            }
            visual.node.hitFlash.render()
            visual.defeatBurst.render()
        }
        renderDrops(drops)
        renderPulledDrops(to: playerCenter)
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể phát hiệu ứng mới ở bước đó.
    func stepEffects() {
        for visual in crawlerVisuals {
            visual.node.hitFlash.step()
            visual.defeatBurst.step()
        }
        for index in pulledDrops.indices {
            pulledDrops[index].age += 1
        }
    }

    func stopEffects() {
        for visual in crawlerVisuals {
            visual.node.hitFlash.stop()
            visual.defeatBurst.stop()
        }
        for drop in pulledDrops {
            drop.node.removeFromParent()
        }
        pulledDrops = []
    }

    func playCrawlerHit(id: String) {
        visual(of: id)?.node.hitFlash.play()
    }

    func playCrawlerDefeat(id: String, at point: CGPoint) {
        visual(of: id)?.defeatBurst.play(at: point)
    }

    /// Cho các gói vừa được hút ở cổng bay về người.
    func playPull(_ drops: [PartsDrop]) {
        for drop in drops {
            // Gói vừa rơi ở chính bước này thì chưa có node.
            let node = dropNodes[drop.id] ?? makeDropNode(id: drop.id)
            dropNodes[drop.id] = nil
            pulledDrops.append(PulledDrop(node: node, start: CGPoint(x: drop.frame.midX, y: drop.frame.midY)))
        }
    }

    private func renderPulledDrops(to target: CGPoint) {
        for drop in pulledDrops {
            // Chậm lúc đầu, nhanh dần khi tới gần.
            let progress = min(1, CGFloat(drop.age) / CGFloat(Self.pullDuration))
            let eased = progress * progress
            drop.node.position = CGPoint(
                x: drop.start.x + (target.x - drop.start.x) * eased,
                y: drop.start.y + (target.y - drop.start.y) * eased
            )
            if drop.age >= Self.pullDuration {
                drop.node.removeFromParent()
            }
        }
        pulledDrops.removeAll { $0.age >= Self.pullDuration }
    }

    private func renderDrops(_ drops: [PartsDrop]) {
        let currentIDs = Set(drops.map(\.id))
        for (id, node) in dropNodes where !currentIDs.contains(id) {
            node.removeFromParent()
            dropNodes[id] = nil
        }

        for drop in drops {
            let node = dropNodes[drop.id] ?? makeDropNode(id: drop.id)
            node.position = CGPoint(x: drop.frame.midX, y: drop.frame.midY)
        }
    }

    private func makeDropNode(id: String) -> PartsNode {
        let node = PartsNode(diameter: PartsDrop.size.height)
        // Trên địa hình và đèn, dưới người chơi.
        node.zPosition = 0.5
        addChild(node)
        dropNodes[id] = node
        return node
    }

    private func visual(of crawlerID: String) -> CrawlerVisual? {
        crawlerVisuals.first { $0.id == crawlerID }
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
