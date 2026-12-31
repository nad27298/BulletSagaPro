//
//  PlayerHealth.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

/// Máu và thời gian miễn thương của người chơi. Đếm giờ theo bước mô phỏng nên pause thì giữ nguyên.
struct PlayerHealth {
    /// HP tối đa khi chưa có nâng cấp.
    static let baseMaximum = 5
    /// 0,8 giây ở 60 bước/giây.
    private static let invulnerabilitySteps = 48
    /// Nửa nhịp nhấp nháy, 48 bước đủ 3 nhịp.
    private static let blinkSteps = 8

    let maximum: Int
    private(set) var current: Int
    private var invulnerabilityRemaining = 0

    init(maximum: Int = baseMaximum) {
        self.maximum = maximum
        current = maximum
    }

    var isInvulnerable: Bool {
        invulnerabilityRemaining > 0
    }

    /// Pha mờ khi nhấp nháy lúc miễn thương. Bắt đầu mờ và kết thúc ở pha rõ. Hết máu thì luôn rõ.
    var isBlinkDimmed: Bool {
        let elapsed = Self.invulnerabilitySteps - invulnerabilityRemaining
        return isInvulnerable && !isDepleted && (elapsed / Self.blinkSteps).isMultiple(of: 2)
    }

    var isDepleted: Bool {
        current == 0
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `takeHit()` ở bước đó.
    mutating func step() {
        invulnerabilityRemaining = max(0, invulnerabilityRemaining - 1)
    }

    /// Mất 1 HP, bỏ qua khi đang miễn thương hoặc đã hết máu. Trả về `true` khi thật sự mất máu.
    mutating func takeHit() -> Bool {
        guard !isInvulnerable, !isDepleted else {
            return false
        }

        current -= 1
        invulnerabilityRemaining = Self.invulnerabilitySteps
        return true
    }
}
