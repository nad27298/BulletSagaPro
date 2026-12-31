//
//  PlayerNode.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SpriteKit

/// Hình người chơi, gốc ở giữa hai bàn chân. Chọn dáng từ chuyển động được truyền vào.
/// `GameScene` gọi `step()`, `render()` và `stop()` của hai hiệu ứng.
final class PlayerNode: SKNode {
    private struct PoseTextures {
        let body: SKTexture
        let flash: SKTexture
    }

    let muzzleFlash = MuzzleFlash()
    let hitFlash: HitFlash
    // Nhóm thân và súng để nhấp nháy mà không làm mờ chớp nòng.
    private let bodyNode = SKNode()
    private let bodySprite: SKSpriteNode
    private let flashSprite: SKSpriteNode
    private let gunSprite = PlayerNode.makeSprite(.pixelArt("weapon_gun"))
    // Giữ sẵn để đổi dáng giữa trận không phải tìm hình.
    private let textures: [PlayerPose: PoseTextures]
    private var animation = PlayerAnimation()

    override init() {
        textures = Dictionary(uniqueKeysWithValues: PlayerPose.allCases.map { pose in
            (pose, PoseTextures(body: .pixelArt(pose.imageName), flash: .pixelArt(pose.imageName + "_flash")))
        })
        let imageName = PlayerPose.idleHigh.imageName
        bodySprite = Self.makeSprite(.pixelArt(imageName))
        flashSprite = Self.makeSprite(.pixelArt(imageName + "_flash"))
        hitFlash = HitFlash(shape: flashSprite)
        super.init()

        addChild(bodyNode)
        bodyNode.addChild(bodySprite)
        gunSprite.zPosition = 0.1
        bodyNode.addChild(gunSprite)

        // Lật theo hướng súng cùng node này.
        muzzleFlash.zPosition = 2
        addChild(muzzleFlash)

        // Ngoài bodyNode để chớp trắng không bị mờ theo nhịp nhấp nháy.
        hitFlash.zPosition = 2.2
        addChild(hitFlash)
        renderPose()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Nòng của dáng hiện tại so với chân khi quay phải.
    var muzzleOffset: CGPoint {
        animation.pose.muzzleOffset
    }

    /// Gọi đúng một lần mỗi bước, sau khi người di chuyển và trước khi bắn.
    func step(position: CGPoint, isGrounded: Bool) {
        animation.step(position: position, isGrounded: isGrounded)
    }

    /// Về dáng đứng khi thay lượt chơi, vì vị trí mới không nối tiếp vị trí cũ.
    func resetAnimation() {
        animation = PlayerAnimation()
    }

    func render(facing: Int, isDimmed: Bool) {
        xScale = CGFloat(facing)
        bodyNode.alpha = isDimmed ? 0.35 : 1
        renderPose()
    }

    private func renderPose() {
        let pose = animation.pose
        bodySprite.texture = textures[pose]?.body
        flashSprite.texture = textures[pose]?.flash
        gunSprite.position = pose.weaponOffset
        muzzleFlash.position = pose.muzzleOffset
    }

    /// Mọi lớp dùng chung khung 64 × 64 px với chân ở giữa cạnh đáy.
    private static func makeSprite(_ texture: SKTexture) -> SKSpriteNode {
        let sprite = SKSpriteNode(pixelArt: texture)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        return sprite
    }
}
