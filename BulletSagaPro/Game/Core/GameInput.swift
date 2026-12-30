//
//  GameInput.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import CoreGraphics

/// Trạng thái chạm của màn chơi. Tọa độ dùng chung hệ với `Layout`.
struct GameInput {
    typealias TouchID = ObjectIdentifier

    struct Layout: Equatable {
        var moveZone = CGRect.zero
        var jumpZone = CGRect.zero
        var fireZone = CGRect.zero
        /// Chỉ nhận chạm khi `isInteractEnabled`.
        var interactZone = CGRect.zero
    }

    /// Lệnh dành cho đúng một bước mô phỏng.
    struct Command: Equatable {
        /// -1 là trái, 1 là phải, 0 là trung tính.
        var direction = 0
        var jumpPressed = false
        var isFiring = false
        /// Có lần chạm Bắn mới, khác với đang giữ.
        var firePressed = false
        /// Có lần chạm Tương tác mới, nhiều lần đang chờ gộp thành một.
        var interactPressed = false
    }

    private enum Role {
        case move
        case jump
        case fire
        case interact
    }

    private struct ActiveTouch {
        let id: TouchID
        let role: Role
        var direction = 0
        var isOnJump = false
        // Chỉ dùng cho ngón bắn: phải quay về nút bắn mới được trượt nhảy lần nữa.
        var canSlideToJump = true
    }

    private(set) var layout = Layout()
    private var touches: [ActiveTouch] = []
    // Lần nhấn chưa có bước nào xử lý, giữ ID để bỏ đúng lần nhấn khi ngón bị hủy.
    private var pendingJumps: [TouchID] = []
    private var pendingShots: [TouchID] = []
    private var pendingInteracts: [TouchID] = []

    /// Bật khi đứng trong vùng cổng. Không nằm trong `Layout` để đổi giá trị không xóa ngón đang giữ.
    var isInteractEnabled = false {
        didSet {
            guard !isInteractEnabled else {
                return
            }

            touches.removeAll { $0.role == .interact }
            pendingInteracts.removeAll()
        }
    }

    var direction: Int {
        touches.last { $0.role == .move }?.direction ?? 0
    }

    var isJumpHeld: Bool {
        touches.contains { $0.isOnJump }
    }

    var isFireHeld: Bool {
        touches.contains { $0.role == .fire }
    }

    var isInteractHeld: Bool {
        touches.contains { $0.role == .interact }
    }

    mutating func setLayout(_ newLayout: Layout) {
        guard newLayout != layout else {
            return
        }

        layout = newLayout
        reset()
    }

    mutating func began(_ id: TouchID, at point: CGPoint) {
        if layout.jumpZone.contains(point) {
            touches.append(ActiveTouch(id: id, role: .jump, isOnJump: true))
            pendingJumps.append(id)
        } else if layout.fireZone.contains(point) {
            touches.append(ActiveTouch(id: id, role: .fire))
            pendingShots.append(id)
        } else if isInteractEnabled, layout.interactZone.contains(point) {
            touches.append(ActiveTouch(id: id, role: .interact))
            pendingInteracts.append(id)
        } else if layout.moveZone.contains(point) {
            touches.append(ActiveTouch(id: id, role: .move, direction: moveDirection(at: point)))
        }
    }

    mutating func moved(_ id: TouchID, to point: CGPoint) {
        guard let index = touches.firstIndex(where: { $0.id == id }) else {
            return
        }

        switch touches[index].role {
        case .move:
            touches[index].direction = moveDirection(at: point)
        case .jump, .interact:
            break
        case .fire:
            slideFireTouch(at: index, to: point)
        }
    }

    /// Giữ lần nhấn đang chờ để chạm nhanh giữa hai bước không bị mất.
    mutating func ended(_ id: TouchID) {
        touches.removeAll { $0.id == id }
    }

    mutating func cancelled(_ id: TouchID) {
        touches.removeAll { $0.id == id }
        pendingJumps.removeAll { $0 == id }
        pendingShots.removeAll { $0 == id }
        pendingInteracts.removeAll { $0 == id }
    }

    mutating func reset() {
        touches.removeAll()
        pendingJumps.removeAll()
        pendingShots.removeAll()
        pendingInteracts.removeAll()
    }

    /// Mỗi bước dùng tối đa một lần nhấn nhảy.
    mutating func consumeStep() -> Command {
        let command = Command(
            direction: direction,
            jumpPressed: !pendingJumps.isEmpty,
            isFiring: isFireHeld || !pendingShots.isEmpty,
            firePressed: !pendingShots.isEmpty,
            interactPressed: !pendingInteracts.isEmpty
        )
        if command.jumpPressed {
            pendingJumps.removeFirst()
        }
        pendingShots.removeAll()
        pendingInteracts.removeAll()
        return command
    }

    private mutating func slideFireTouch(at index: Int, to point: CGPoint) {
        let isOnJump = layout.jumpZone.contains(point)
        touches[index].isOnJump = isOnJump

        if isOnJump && touches[index].canSlideToJump {
            touches[index].canSlideToJump = false
            pendingJumps.append(touches[index].id)
        } else if layout.fireZone.contains(point) {
            touches[index].canSlideToJump = true
        }
    }

    private func moveDirection(at point: CGPoint) -> Int {
        point.x < layout.moveZone.midX ? -1 : 1
    }
}
