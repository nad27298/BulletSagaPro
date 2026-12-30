import CoreGraphics

/// Vị trí và va chạm của người chơi trong tọa độ phòng, gốc dưới trái, trục y hướng lên.
struct PlayerBody {
    static let size = CGSize(width: 16, height: 26)
    /// 7 ô/s với 16 đơn vị/ô.
    static let runSpeed: CGFloat = 7 * 16

    /// Điểm giữa hai bàn chân.
    private(set) var position: CGPoint
    /// -1 nhìn trái, 1 nhìn phải. Giữ hướng cuối khi dừng.
    private(set) var facing = 1

    init(position: CGPoint) {
        self.position = position
    }

    private var frame: CGRect {
        CGRect(
            x: position.x - Self.size.width / 2,
            y: position.y,
            width: Self.size.width,
            height: Self.size.height
        )
    }

    /// `direction` là -1, 0 hoặc 1.
    mutating func step(direction: Int, walls: [CGRect], deltaTime: CGFloat) {
        guard direction != 0 else {
            return
        }

        facing = direction
        moveHorizontally(by: CGFloat(direction) * Self.runSpeed * deltaTime, walls: walls)
    }

    // Xét mọi mặt tường nằm giữa vị trí cũ và mới rồi chặn ở mặt gần nhất.
    private mutating func moveHorizontally(by distance: CGFloat, walls: [CGRect]) {
        let current = frame
        var allowed = distance

        for wall in walls where wall.minY < current.maxY && wall.maxY > current.minY {
            if distance > 0, wall.minX >= current.maxX {
                allowed = min(allowed, wall.minX - current.maxX)
            } else if distance < 0, wall.maxX <= current.minX {
                allowed = max(allowed, wall.maxX - current.minX)
            }
        }

        position.x += allowed
    }
}
