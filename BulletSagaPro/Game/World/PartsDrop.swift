//
//  PartsDrop.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics

/// Gói linh kiện nằm yên trên mặt đứng, không tự biến mất.
struct PartsDrop {
    /// Không rộng hơn thân người để người đứng ở `position` luôn chạm được gói.
    static let size = CGSize(width: 16, height: 16)
    /// Số linh kiện của một quái thường.
    static let enemyAmount = 5

    /// ID nguồn kèm ID ải, cùng dạng với `PlayerProgress.collectedItemIDs`.
    let id: String
    /// Mức đầy đủ, dành cho nguồn chưa chốt lần nào.
    let amount: Int
    /// Điểm giữa đáy.
    let position: CGPoint

    var frame: CGRect {
        CGRect(
            x: position.x - Self.size.width / 2,
            y: position.y,
            width: Self.size.width,
            height: Self.size.height
        )
    }

    /// Số linh kiện thực nhận, nguồn đã chốt trước đó chỉ còn 20%.
    static func receivedAmount(of fullAmount: Int, isCollected: Bool) -> Int {
        isCollected ? fullAmount / 5 : fullAmount
    }

    /// Chỗ gần `point` nhất mà người đứng được, cùng độ cao và không bị vật cản ngăn.
    /// Cần xét thân người vì quái thấp hơn, có thể bị hạ trong khe người không vào được.
    /// `point` là điểm giữa đáy của quái. Không có chỗ nào hợp thì trả về chính `point`.
    static func landingPoint(near point: CGPoint, solids: [CGRect], roomSize: CGSize) -> CGPoint {
        let halfWidth = PlayerBody.size.width / 2
        let candidates = [point.x] + solids.flatMap { [$0.minX - halfWidth, $0.maxX + halfWidth] }
        let reachable = candidates.filter { x in
            canStand(at: CGPoint(x: x, y: point.y), solids: solids, roomSize: roomSize)
                && isPathClear(from: point, toX: x, solids: solids)
        }
        // Bằng nhau thì chọn bên trái, phía đường vào ải.
        let nearest = reachable.min { first, second in
            (abs(first - point.x), first) < (abs(second - point.x), second)
        }
        return CGPoint(x: nearest ?? point.x, y: point.y)
    }

    private static func canStand(at point: CGPoint, solids: [CGRect], roomSize: CGSize) -> Bool {
        let body = PlayerBody(position: point).frame
        return CGRect(origin: .zero, size: roomSize).contains(body)
            && !solids.contains { $0.overlaps(body) }
            && solids.contains { $0.maxY == point.y && $0.minX <= point.x && point.x <= $0.maxX }
    }

    /// Không có vật cản ở độ cao của gói trên đoạn từ `point` tới `x`.
    private static func isPathClear(from point: CGPoint, toX x: CGFloat, solids: [CGRect]) -> Bool {
        let path = CGRect(x: min(point.x, x), y: point.y, width: abs(x - point.x), height: size.height)
        return !solids.contains { $0.overlaps(path) }
    }
}
