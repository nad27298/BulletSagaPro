//
//  PixelGrid.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SpriteKit

/// Khớp lưới hình 32 px/ô với pixel màn hình: chọn số ô camera thấy theo chiều dọc và căn vị trí lúc vẽ.
/// Không dùng cho tọa độ mô phỏng.
struct PixelGrid {
    private static let artPixelsPerTile: CGFloat = 32
    private static let defaultVisibleTiles: CGFloat = 12
    /// 13,75 để iPhone Pro Max vẫn có mức khớp.
    private static let allowedVisibleTiles: ClosedRange<CGFloat> = 11.5...13.75

    /// Chiều cao camera thấy, theo đơn vị phòng.
    let visibleHeight: CGFloat
    /// Cỡ một pixel màn hình, theo đơn vị phòng.
    private let pixelSize: CGFloat

    /// `viewHeight` tính theo pt và phải lớn hơn 0.
    init(viewHeight: CGFloat, displayScale: CGFloat) {
        let screenPixels = viewHeight * max(1, displayScale)
        let multiple = max(1, (screenPixels / (Self.artPixelsPerTile * Self.defaultVisibleTiles)).rounded())
        let fittingTiles = screenPixels / (Self.artPixelsPerTile * multiple)
        // Cửa sổ iPad cỡ lạ có thể không có mức nào khớp, khi đó pixel hình không đều.
        let tiles = Self.allowedVisibleTiles.contains(fittingTiles) ? fittingTiles : Self.defaultVisibleTiles
        visibleHeight = tiles * LevelMap.tileSize
        pixelSize = visibleHeight / screenPixels
    }

    func snapped(_ point: CGPoint) -> CGPoint {
        CGPoint(x: snapped(point.x), y: snapped(point.y))
    }

    /// Căn theo mép khung vì tâm khung rơi giữa hai pixel khi số pixel lẻ.
    func snappedCenter(_ center: CGPoint, visibleSize: CGSize) -> CGPoint {
        CGPoint(
            x: snapped(center.x - visibleSize.width / 2) + visibleSize.width / 2,
            y: snapped(center.y - visibleSize.height / 2) + visibleSize.height / 2
        )
    }

    private func snapped(_ value: CGFloat) -> CGFloat {
        (value / pixelSize).rounded() * pixelSize
    }
}

extension SKTexture {
    /// Hình pixel trong atlas, phóng nguyên khối.
    static func pixelArt(_ name: String) -> SKTexture {
        let texture = SKTexture(imageNamed: name)
        texture.filteringMode = .nearest
        return texture
    }
}

extension SKSpriteNode {
    /// Lưới 32 px/ô với 16 đơn vị/ô nên node bằng nửa số pixel.
    convenience init(pixelArt texture: SKTexture) {
        let size = texture.size()
        self.init(texture: texture, size: CGSize(width: size.width / 2, height: size.height / 2))
    }
}
