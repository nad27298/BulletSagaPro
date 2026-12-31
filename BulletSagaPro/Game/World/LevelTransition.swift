//
//  LevelTransition.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Foundation

/// Mờ ra đen, đổi ải lúc đen hẳn rồi mờ vào. Tính theo thời gian thật vì mô phỏng đứng yên suốt hiệu ứng.
struct LevelTransition {
    static let fadeOutDuration: TimeInterval = 0.15
    static let fadeInDuration: TimeInterval = 0.2

    /// Lượt sẽ vào, `nil` khi đã đổi ải và đang mờ vào.
    private(set) var destination: LevelRun?
    private var elapsed: TimeInterval = 0

    init(destination: LevelRun) {
        self.destination = destination
    }

    var isFadingOut: Bool {
        destination != nil
    }

    var isFinished: Bool {
        !isFadingOut && elapsed >= Self.fadeInDuration
    }

    /// Độ đậm của tấm đen, từ 0 tới 1.
    var opacity: CGFloat {
        if isFadingOut {
            return min(1, elapsed / Self.fadeOutDuration)
        }
        return max(0, 1 - elapsed / Self.fadeInDuration)
    }

    /// Trả về lượt cần vào đúng một lần, lúc màn vừa đen hẳn.
    mutating func advance(by delta: TimeInterval) -> LevelRun? {
        elapsed += delta
        guard let destination, elapsed >= Self.fadeOutDuration else {
            return nil
        }

        self.destination = nil
        // Bỏ phần dư để frame đổi ải luôn đen hẳn.
        elapsed = 0
        return destination
    }
}
