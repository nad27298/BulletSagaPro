//
//  PlayerHealth.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

/// Máu và thời gian miễn thương của người chơi. Đếm giờ theo bước mô phỏng nên pause thì giữ nguyên.
struct PlayerHealth {
    private static let maximum = 5
    /// 0,8 giây ở 60 bước/giây.
    private static let invulnerabilitySteps = 48

    private(set) var current = maximum
    private var invulnerabilityRemaining = 0

    var isInvulnerable: Bool {
        invulnerabilityRemaining > 0
    }

    var isDepleted: Bool {
        current == 0
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `takeHit()` ở bước đó.
    mutating func step() {
        invulnerabilityRemaining = max(0, invulnerabilityRemaining - 1)
    }

    /// Mất 1 HP, bỏ qua khi đang miễn thương hoặc đã hết máu.
    mutating func takeHit() {
        guard !isInvulnerable, !isDepleted else {
            return
        }

        current -= 1
        invulnerabilityRemaining = Self.invulnerabilitySteps
    }
}
