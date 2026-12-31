//
//  PlayerNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SpriteKit

/// Hình người chơi, gốc ở giữa hai bàn chân. Mới có một dáng đứng, chỉ vẽ theo trạng thái được truyền vào.
/// `GameScene` gọi `step()`, `render()` và `stop()` của hai hiệu ứng.
final class PlayerNode: SKNode {
    /// Nòng của dáng đứng so với chân khi quay phải: điểm (58, 37) trên khung 64 × 64 px có chân ở (32, 64).
    static let muzzleOffset = CGPoint(x: 13, y: 13.5)

    let muzzleFlash = MuzzleFlash()
    let hitFlash: HitFlash
    // Nhóm thân và súng để nhấp nháy mà không làm mờ chớp nòng.
    private let bodyNode = SKNode()

    override init() {
        hitFlash = HitFlash(shape: Self.makeSprite("runner_idle_00_flash"))
        super.init()

        addChild(bodyNode)
        bodyNode.addChild(Self.makeSprite("runner_idle_00"))
        let gun = Self.makeSprite("weapon_gun")
        gun.zPosition = 0.1
        bodyNode.addChild(gun)

        // Lật theo hướng súng cùng node này.
        muzzleFlash.position = Self.muzzleOffset
        muzzleFlash.zPosition = 2
        addChild(muzzleFlash)

        // Ngoài bodyNode để chớp trắng không bị mờ theo nhịp nhấp nháy.
        hitFlash.zPosition = 2.2
        addChild(hitFlash)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func render(facing: Int, isDimmed: Bool) {
        xScale = CGFloat(facing)
        bodyNode.alpha = isDimmed ? 0.35 : 1
    }

    /// Mọi lớp dùng chung khung 64 × 64 px với chân ở giữa cạnh đáy.
    private static func makeSprite(_ name: String) -> SKSpriteNode {
        let sprite = SKSpriteNode(pixelArt: .pixelArt(name))
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        return sprite
    }
}
