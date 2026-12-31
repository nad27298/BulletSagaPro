//
//  ArtTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import SpriteKit
import Testing
@testable import BulletSagaPro

struct PixelGridTests {
    @Test("Mỗi pixel hình là số nguyên pixel màn hình", arguments: [
        // Chiều cao pt, tỉ lệ màn, số pixel màn hình cho một pixel hình.
        (375.0, 2.0, 2.0),
        (390, 3, 3),
        (402, 3, 3),
        (420, 3, 3),
        (440, 3, 3),
        (744, 2, 4),
        (820, 2, 4),
        (834, 2, 4),
        (1024, 2, 5),
        (1032, 2, 5)
    ])
    func fitsWholePixels(height: Double, displayScale: Double, multiple: Double) {
        let grid = PixelGrid(viewHeight: height, displayScale: displayScale)
        let tiles = grid.visibleHeight / LevelMap.tileSize
        #expect(tiles >= 11.5 && tiles <= 13.75)
        #expect(abs(height * displayScale / (tiles * 32) - multiple) < 0.0001)
    }

    @Test("Cửa sổ không có mức khớp thì thấy 12 ô")
    func fallsBackToTwelveTiles() {
        #expect(PixelGrid(viewHeight: 700, displayScale: 2).visibleHeight == 12 * LevelMap.tileSize)
        #expect(PixelGrid(viewHeight: 100, displayScale: 1).visibleHeight == 12 * LevelMap.tileSize)
    }

    @Test("Căn vị trí vào pixel gần nhất, mép khung nằm đúng pixel khi số pixel lẻ")
    func snapsToScreenPixels() {
        let grid = PixelGrid(viewHeight: 402, displayScale: 3)
        // Một pixel hình là 0,5 đơn vị và phủ ba pixel màn hình.
        let pixel = 0.5 / 3
        let point = CGPoint(x: 101.23, y: 64)
        let snapped = grid.snapped(point)
        #expect(abs(snapped.x - point.x) <= pixel / 2 + 0.0001)
        #expect(isWhole(snapped.x / pixel))
        #expect(abs(snapped.y - 64) < 0.0001)

        let visibleSize = CGSize(width: 2621 * pixel, height: grid.visibleHeight)
        let center = grid.snappedCenter(CGPoint(x: 300.07, y: 90.11), visibleSize: visibleSize)
        #expect(isWhole((center.x - visibleSize.width / 2) / pixel))
        #expect(isWhole((center.y - visibleSize.height / 2) / pixel))
    }

    private func isWhole(_ value: CGFloat) -> Bool {
        abs(value - value.rounded()) < 0.001
    }
}

struct ArtAssetTests {
    // Thiếu hình thì SpriteKit chỉ vẽ dấu X đỏ, không báo lỗi.
    @Test("Atlas có đủ hình đúng cỡ", arguments: [
        ("Weapons", ["weapon_gun"], CGSize(width: 64, height: 64)),
        ("Effects", ["muzzle_00", "muzzle_01", "muzzle_02"], CGSize(width: 40, height: 24)),
        ("Area01", ["panel_seam", "panel_plain", "panel_vent"], CGSize(width: 64, height: 64)),
        ("Area01", ["panel_narrow"], CGSize(width: 32, height: 64)),
        ("Area01", ["floor_cap"], CGSize(width: 64, height: 9))
    ])
    func hasEveryImage(atlas: String, names: [String], size: CGSize) {
        expectImages(names, in: atlas, size: size)
    }

    @Test("Mỗi dáng người chơi có đủ thân và bóng trắng")
    func hasEveryPose() {
        let names = PlayerPose.allCases.flatMap { [$0.imageName, $0.imageName + "_flash"] }
        expectImages(names, in: "Runner", size: CGSize(width: 64, height: 64))
    }

    private func expectImages(_ names: [String], in atlas: String, size: CGSize) {
        let available = Set(SKTextureAtlas(named: atlas).textureNames.map { ($0 as NSString).deletingPathExtension })
        for name in names {
            #expect(available.contains(name))
            let texture = SKTexture.pixelArt(name)
            #expect(texture.size() == size)
            #expect(texture.filteringMode == .nearest)
        }
    }

    @Test("Nòng đối xứng qua chân khi quay đầu")
    func mirrorsMuzzle() {
        let world = SKNode()
        let player = PlayerNode()
        player.position = CGPoint(x: 100, y: 32)
        world.addChild(player)

        player.render(facing: 1, isDimmed: false)
        #expect(world.convert(CGPoint.zero, from: player.muzzleFlash) == CGPoint(x: 113, y: 45.5))
        player.render(facing: -1, isDimmed: false)
        #expect(world.convert(CGPoint.zero, from: player.muzzleFlash) == CGPoint(x: 87, y: 45.5))
    }

    @Test("Chớp nòng theo dáng ở cả hai hướng, thay lượt thì về dáng đứng", arguments: [-1, 1])
    func muzzleFollowsPose(facing: Int) {
        let player = PlayerNode()
        player.step(position: CGPoint(x: 0, y: 5), isGrounded: false)
        player.step(position: .zero, isGrounded: true)
        player.render(facing: facing, isDimmed: false)
        let world = SKNode()
        world.addChild(player)
        #expect(world.convert(CGPoint.zero, from: player.muzzleFlash) == CGPoint(x: 13.5 * Double(facing), y: 11))

        player.resetAnimation()
        player.render(facing: facing, isDimmed: false)
        #expect(world.convert(CGPoint.zero, from: player.muzzleFlash) == CGPoint(x: 13 * Double(facing), y: 13.5))
    }
}
