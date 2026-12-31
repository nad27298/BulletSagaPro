//
//  SwitchDoor.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Công tắc nối với cửa: trúng một lần thì điện chạy theo dây rồi cửa mở, không đóng lại.
/// Đếm giờ theo bước mô phỏng nên pause thì tiến độ đứng yên.
struct SwitchDoor {
    /// 0,5 giây ở 60 bước/giây.
    private static let openSteps = 30

    /// `nil` khi công tắc chưa trúng.
    private var age: Int?

    /// `isOpen` để dựng lại cửa đã mở từ save, bỏ qua lúc điện chạy.
    init(isOpen: Bool = false) {
        age = isOpen ? Self.openSteps : nil
    }

    var isActivated: Bool {
        age != nil
    }

    var isOpen: Bool {
        age == Self.openSteps
    }

    /// Phần dây đã sáng, từ 0 tới 1.
    var progress: CGFloat {
        CGFloat(age ?? 0) / CGFloat(Self.openSteps)
    }

    /// Bỏ qua khi đã kích hoạt, để bắn lại không chạy lại dây. Trả về `true` khi vừa bật.
    @discardableResult
    mutating func activate() -> Bool {
        guard !isActivated else {
            return false
        }

        age = 0
        return true
    }

    /// Gọi đúng một lần mỗi bước, trước khi có thể `activate()` ở bước đó. Trả về `true` ở bước cửa vừa mở.
    @discardableResult
    mutating func step() -> Bool {
        guard let age, age < Self.openSteps else {
            return false
        }

        self.age = age + 1
        return isOpen
    }
}
