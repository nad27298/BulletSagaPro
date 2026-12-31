//
//  PlayerAnimation.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics

/// Các dáng của người chơi, tên theo bảng neo `ArtSource/Area01/source/sockets.csv`.
enum PlayerPose: String, CaseIterable {
    case run0 = "run_00"
    case run1 = "run_01"
    case run2 = "run_02"
    case run3 = "run_03"
    case run4 = "run_04"
    case run5 = "run_05"
    case run6 = "run_06"
    case run7 = "run_07"
    case run8 = "run_08"
    case run9 = "run_09"
    case run10 = "run_10"
    case run11 = "run_11"
    case run12 = "run_12"
    case run13 = "run_13"
    case run14 = "run_14"
    case run15 = "run_15"
    case idleHigh = "idle_00"
    case idleLow = "idle_02"
    case rise = "rise_00"
    case fall = "fall_00"
    case land = "land_00"

    var imageName: String {
        "runner_" + rawValue
    }

    /// Độ dịch súng so với dáng đứng, theo đơn vị phòng với trục y hướng lên. Bảng neo tính bằng nửa đơn vị, y hướng xuống.
    var weaponOffset: CGPoint {
        switch self {
        case .run0, .run1, .run4, .run5, .run8, .run9, .run12, .run13:
            CGPoint(x: 0.5, y: 0)
        case .run2, .run3, .run10, .run11:
            CGPoint(x: 0.5, y: -0.5)
        case .run6, .run7, .run14, .run15:
            CGPoint(x: 0.5, y: 0.5)
        case .idleHigh, .rise, .fall:
            .zero
        case .idleLow:
            CGPoint(x: 0, y: -0.5)
        case .land:
            CGPoint(x: 0.5, y: -2.5)
        }
    }

    /// Nòng so với chân khi quay phải. Nòng dáng đứng là điểm (58, 37) trên khung 64 × 64 px có chân ở (32, 64).
    var muzzleOffset: CGPoint {
        CGPoint(x: 13 + weaponOffset.x, y: 13.5 + weaponOffset.y)
    }
}

/// Chọn dáng từ chuyển động thật sau mỗi bước mô phỏng, không tác động ngược lại mô phỏng.
struct PlayerAnimation {
    private enum State {
        case idle(age: Int)
        case run(distance: CGFloat)
        case air(isRising: Bool)
        case land(age: Int)
    }

    /// Chân trụ lùi 4 px mỗi hình, nên đổi hình sau mỗi 2 đơn vị (0,125 ô) thì chân bám sàn.
    private static let runFrameDistance: CGFloat = 2
    private static let runPoses: [PlayerPose] = [
        .run0, .run1, .run2, .run3, .run4, .run5, .run6, .run7,
        .run8, .run9, .run10, .run11, .run12, .run13, .run14, .run15
    ]
    private static let idlePoses: [PlayerPose] = [.idleHigh, .idleLow]
    private static let idleFrameSteps = 24
    /// 100 ms ở 60 bước/giây.
    private static let landSteps = 6

    private var state = State.idle(age: 0)
    private var previousPosition: CGPoint?

    var pose: PlayerPose {
        switch state {
        case .idle(let age):
            Self.idlePoses[age / Self.idleFrameSteps % Self.idlePoses.count]
        case .run(let distance):
            Self.runPoses[Int(distance / Self.runFrameDistance) % Self.runPoses.count]
        case .air(let isRising):
            isRising ? .rise : .fall
        case .land:
            .land
        }
    }

    /// Gọi đúng một lần mỗi bước, sau khi người đã di chuyển.
    mutating func step(position: CGPoint, isGrounded: Bool) {
        let previous = previousPosition ?? position
        previousPosition = position

        guard isGrounded else {
            state = .air(isRising: position.y > previous.y)
            return
        }

        // Theo quãng đường thật nên đẩy vào tường thì đứng yên.
        let distance = abs(position.x - previous.x)
        guard distance == 0 else {
            // Đáp khi đang chạy thì chạy tiếp ngay, vì khuỵu lúc còn trôi ngang sẽ trượt chân.
            if case .run(let travelled) = state {
                state = .run(distance: travelled + distance)
            } else {
                state = .run(distance: 0)
            }
            return
        }

        switch state {
        case .idle(let age):
            state = .idle(age: age + 1)
        case .run:
            state = .idle(age: 0)
        case .air:
            state = .land(age: 1)
        case .land(let age):
            state = age < Self.landSteps ? .land(age: age + 1) : .idle(age: 0)
        }
    }
}
