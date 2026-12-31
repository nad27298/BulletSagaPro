//
//  LevelRun.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics

/// Trạng thái của một lượt chơi trong một ải. Chơi lại, đổi ải hoặc rời lượt thì thay bằng giá trị mới.
/// Thứ tự mô phỏng nằm ở `GameScene`.
struct LevelRun {
    /// Việc ở cổng xử lý sau khi mô phỏng xong frame.
    enum GateEvent {
        case reached
        case travel
    }

    let map: LevelMap
    var playerBody: PlayerBody
    var playerHealth = PlayerHealth()
    /// `nil` khi đã bị loại.
    var crawler: Crawler?
    var gun = BasicGun()
    var switchDoor = SwitchDoor()
    var cameraFollow: CameraFollow
    /// Số bước của lượt, cũng là thời gian chơi. Hồi sinh thì đếm tiếp, đứng yên khi pause.
    var stepCount = 0
    /// Đã chạm đất trong vùng cổng ở lượt này, giữ nguyên khi rời cổng.
    private(set) var hasReachedGate = false
    var gateEvent: GateEvent?
    /// Lần sang ải gần nhất bị lỗi, bỏ khi rời vùng cổng.
    var hasTravelFailed = false
    /// Mốc đã chạm ở lượt này, `nil` thì hết HP về đầu ải.
    private(set) var activeCheckpoint: LevelMap.Checkpoint?

    init(map: LevelMap) {
        self.init(map: map, position: map.spawnPoint)
    }

    private init(map: LevelMap, position: CGPoint) {
        self.map = map
        playerBody = PlayerBody(position: position)
        cameraFollow = CameraFollow(position: position)
        crawler = Crawler(
            patrolMinX: map.crawler.patrolMinX,
            patrolMaxX: map.crawler.patrolMaxX,
            floorY: map.groundY
        )
    }

    /// Vật cản hiện tại cho người, quái và đạn.
    var activeSolids: [CGRect] {
        switchDoor.isOpen ? map.solids : map.solids + [map.door.rect]
    }

    var isInGate: Bool {
        playerBody.frame.overlaps(map.gate.rect)
    }

    /// Về mốc với đầy HP và quái mới, chưa có mốc thì về đầu lượt mới.
    /// Chỉ giữ những gì ghi rõ ở đây, còn lại như lúc vào ải.
    mutating func respawn() {
        guard let activeCheckpoint else {
            self = LevelRun(map: map)
            return
        }

        var next = LevelRun(map: map, position: activeCheckpoint.respawnPoint)
        next.activeCheckpoint = activeCheckpoint
        next.switchDoor = switchDoor
        next.hasReachedGate = hasReachedGate
        next.stepCount = stepCount
        self = next
    }

    /// Gọi ở cuối mỗi bước, sau khi đã xét mất máu.
    /// Hết HP thì không ghi nhận, nếu không lượt sau khi hồi sinh sẽ mất sự kiện tới cổng.
    mutating func updateObjectives() {
        guard !playerHealth.isDepleted else {
            return
        }

        if activeCheckpoint == nil,
           let checkpoint = map.checkpoint,
           playerBody.frame.overlaps(checkpoint.rect) {
            activeCheckpoint = checkpoint
        }
        // Chờ chạm đất để lượt không kết thúc khi người đang lơ lửng.
        if !hasReachedGate, playerBody.isGrounded, isInGate {
            hasReachedGate = true
            gateEvent = .reached
        }
    }
}
