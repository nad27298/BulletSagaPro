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
    var playerHealth: PlayerHealth
    /// Quái còn sống, theo thứ tự trong map.
    var crawlers: [Crawler]
    /// Gói linh kiện chưa nhặt trong ải.
    private(set) var drops: [PartsDrop] = []
    /// Linh kiện nhặt trong lượt, chưa vào kho.
    private(set) var parts = 0
    /// Nguồn đã nhặt trong lượt, cùng dạng ID với `PartsDrop.id`.
    private(set) var collectedItemIDs: Set<String> = []
    /// Phần của `collectedItemIDs` đã vào kho.
    private var bankedItemIDs: Set<String> = []
    /// `parts` và `collectedItemIDs` tại mốc, dùng khi hồi sinh và khi lưu.
    private var checkpointParts = 0
    private var checkpointItemIDs: Set<String> = []
    var gun = BasicGun()
    private(set) var switchDoor = SwitchDoor()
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
    /// Vừa có thay đổi cần lưu, `GameScene` xóa sau khi báo.
    var needsSave = false

    init(map: LevelMap, maximumHealth: Int = PlayerHealth.baseMaximum) {
        self.init(map: map, position: map.spawnPoint, maximumHealth: maximumHealth)
    }

    /// Dựng lại lượt từ save. Mốc không còn trong map thì là lượt mới từ đầu ải.
    init(map: LevelMap, maximumHealth: Int, restoring saved: SavedRun.Checkpoint) {
        guard let checkpoint = map.checkpoint, checkpoint.id == saved.id else {
            self.init(map: map, maximumHealth: maximumHealth)
            return
        }

        self.init(map: map, position: checkpoint.respawnPoint, maximumHealth: maximumHealth)
        activeCheckpoint = checkpoint
        switchDoor = SwitchDoor(isOpen: saved.isSwitchActivated)
        stepCount = saved.stepCount
        restoreParts(saved.parts, itemIDs: saved.collectedItemIDs)
    }

    private init(map: LevelMap, position: CGPoint, maximumHealth: Int) {
        self.map = map
        playerHealth = PlayerHealth(maximum: maximumHealth)
        playerBody = PlayerBody(position: position)
        cameraFollow = CameraFollow(position: position)
        crawlers = map.crawlers.map { spawn in
            Crawler(
                id: spawn.id,
                patrolMinX: spawn.patrolMinX,
                patrolMaxX: spawn.patrolMaxX,
                floorY: map.groundY
            )
        }
    }

    /// Vật cản hiện tại cho người, quái và đạn.
    var activeSolids: [CGRect] {
        switchDoor.isOpen ? map.solids : map.solids + [map.door.rect]
    }

    var isInGate: Bool {
        playerBody.frame.overlaps(map.gate.rect)
    }

    /// Phần cần lưu để tiếp tục sau khi mở lại app, `nil` khi đã tới cổng vì ải đã xong.
    var savedRun: SavedRun? {
        guard !hasReachedGate else {
            return nil
        }

        let checkpoint = activeCheckpoint.map {
            SavedRun.Checkpoint(
                id: $0.id,
                isSwitchActivated: switchDoor.isActivated,
                stepCount: stepCount,
                parts: checkpointParts,
                collectedItemIDs: checkpointItemIDs
            )
        }
        return SavedRun(levelID: map.id, checkpoint: checkpoint)
    }

    /// Trả về `true` ở bước cửa vừa mở.
    @discardableResult
    mutating func stepSwitchDoor() -> Bool {
        switchDoor.step()
    }

    /// Chưa có mốc thì không cần lưu, vì mở lại app sẽ về đầu ải. Trả về `true` khi công tắc vừa bật.
    @discardableResult
    mutating func activateSwitch() -> Bool {
        guard switchDoor.activate() else {
            return false
        }

        needsSave = activeCheckpoint != nil
        return true
    }

    /// Thả gói của quái vừa bị hạ, `point` là điểm giữa đáy của nó. Mỗi nguồn chỉ cho một gói mỗi lượt.
    mutating func dropParts(sourceID: String, at point: CGPoint) {
        let id = "\(map.id)/\(sourceID)"
        guard !collectedItemIDs.contains(id), !drops.contains(where: { $0.id == id }) else {
            return
        }

        let position = PartsDrop.landingPoint(near: point, solids: activeSolids, roomSize: map.size)
        drops.append(PartsDrop(id: id, amount: PartsDrop.enemyAmount, position: position))
    }

    /// Nhặt mọi gói đang chạm người và trả về số linh kiện vừa cộng.
    /// Gọi sau khi đã xét mất máu, trước `updateObjectives()`. Hết HP thì không nhặt.
    /// `isCollected` cho biết nguồn đã chốt vào kho trước đó, nguồn đó chỉ còn 20%.
    mutating func collectDrops(isCollected: (String) -> Bool = { _ in false }) -> Int {
        let playerFrame = playerBody.frame
        return collect(drops.filter { $0.frame.overlaps(playerFrame) }, isCollected: isCollected)
    }

    /// Như `collectDrops`, nhưng nhặt mọi gói còn trong ải. Dùng ở bước vừa tới cổng.
    mutating func collectAllDrops(isCollected: (String) -> Bool = { _ in false }) -> Int {
        collect(drops, isCollected: isCollected)
    }

    private mutating func collect(_ picked: [PartsDrop], isCollected: (String) -> Bool) -> Int {
        guard !picked.isEmpty, !playerHealth.isDepleted else {
            return 0
        }

        let pickedIDs = Set(picked.map(\.id))
        drops.removeAll { pickedIDs.contains($0.id) }
        collectedItemIDs.formUnion(pickedIDs)
        let amount = picked.reduce(0) {
            $0 + PartsDrop.receivedAmount(of: $1.amount, isCollected: isCollected($1.id))
        }
        parts += amount
        return amount
    }

    /// Lấy phần chưa vào kho để chốt, mỗi nguồn một lần mỗi lượt. Trả về mức đầy đủ theo ID nguồn.
    /// Chỉ gọi khi đã tới cổng. Phần tạm về 0 và hồi sinh sau đó không cho lại các nguồn này.
    mutating func takeUnbankedParts() -> [String: Int] {
        let itemIDs = collectedItemIDs.subtracting(bankedItemIDs)
        bankedItemIDs = collectedItemIDs
        parts = 0
        markPartsAtCheckpoint()
        // Hiện mọi nguồn đều là quái thường.
        return Dictionary(uniqueKeysWithValues: itemIDs.map { ($0, PartsDrop.enemyAmount) })
    }

    private mutating func markPartsAtCheckpoint() {
        checkpointParts = parts
        checkpointItemIDs = collectedItemIDs
    }

    private mutating func restoreParts(_ parts: Int, itemIDs: Set<String>) {
        self.parts = parts
        collectedItemIDs = itemIDs
        markPartsAtCheckpoint()
    }

    /// Về mốc với đầy HP và đủ quái mới, chưa có mốc thì về đầu lượt mới.
    /// Chỉ giữ những gì ghi rõ ở đây, còn lại như lúc vào ải.
    mutating func respawn(maximumHealth: Int) {
        guard let activeCheckpoint else {
            self = LevelRun(map: map, maximumHealth: maximumHealth)
            return
        }

        var next = LevelRun(map: map, position: activeCheckpoint.respawnPoint, maximumHealth: maximumHealth)
        next.activeCheckpoint = activeCheckpoint
        next.switchDoor = switchDoor
        next.hasReachedGate = hasReachedGate
        next.stepCount = stepCount
        next.restoreParts(checkpointParts, itemIDs: checkpointItemIDs)
        next.bankedItemIDs = bankedItemIDs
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
            markPartsAtCheckpoint()
            needsSave = true
        }
        // Chờ chạm đất để lượt không kết thúc khi người đang lơ lửng.
        if !hasReachedGate, playerBody.isGrounded, isInGate {
            hasReachedGate = true
            gateEvent = .reached
        }
    }
}
