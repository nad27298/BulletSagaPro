//
//  LevelRunTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Foundation
import Testing
import UIKit
@testable import BulletSagaPro

struct LevelRunTests {
    @Test("Chạm mốc khi đang nhảy vẫn kích hoạt")
    func activatesInMidair() {
        var run = LevelRun(map: makeRunMap())
        run.updateObjectives()
        #expect(run.activeCheckpoint == nil)

        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 6))
        run.updateObjectives()
        #expect(!run.playerBody.isGrounded)
        #expect(run.activeCheckpoint?.id == "checkpoint")

        // Rời vùng thì vẫn giữ mốc.
        run.playerBody = PlayerBody(position: run.map.spawnPoint)
        run.updateObjectives()
        #expect(run.activeCheckpoint?.id == "checkpoint")
    }

    @Test("Hồi sinh giữ công tắc, cổng và thời gian, còn lại như lúc vào ải")
    func respawnKeepsOnlyProgress() {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.updateObjectives()
        reachGate(&run)
        #expect(run.hasReachedGate)

        openDoor(&run)
        run.stepCount = 500
        run.crawlers = []
        run.gateEvent = .travel
        run.hasTravelFailed = true
        _ = run.gun.step(isFiring: true, firePressed: false)
        deplete(&run)
        run.respawn(maximumHealth: PlayerHealth.baseMaximum)

        #expect(run.activeCheckpoint?.id == "checkpoint")
        #expect(run.switchDoor.isOpen)
        #expect(run.hasReachedGate)
        #expect(run.stepCount == 500)

        #expect(run.playerBody.position == LevelMap.tilePoint(x: 15, y: 2))
        #expect(run.cameraFollow.focus == CameraFollow(position: LevelMap.tilePoint(x: 15, y: 2)).focus)
        #expect(run.playerHealth.current == PlayerHealth.baseMaximum)
        #expect(!run.playerHealth.isInvulnerable)
        #expect(run.crawlers.map(\.health) == [3])
        #expect(run.gateEvent == nil)
        #expect(!run.hasTravelFailed)
        // Súng mới thì bắn được ngay.
        let canFire = run.gun.step(isFiring: true, firePressed: false)
        #expect(canFire)
    }

    @Test("Chưa có mốc thì hồi sinh là lượt mới từ đầu ải")
    func respawnWithoutCheckpointStartsOver() {
        var run = LevelRun(map: makeRunMap())
        openDoor(&run)
        run.stepCount = 500
        deplete(&run)
        run.respawn(maximumHealth: PlayerHealth.baseMaximum)

        #expect(run.playerBody.position == run.map.spawnPoint)
        #expect(!run.switchDoor.isActivated)
        #expect(run.stepCount == 0)
        #expect(run.playerHealth.current == PlayerHealth.baseMaximum)
    }

    @Test("Hết HP cùng bước chạm mốc thì không tính mốc")
    func depletedDoesNotActivateCheckpoint() {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        deplete(&run)
        run.updateObjectives()
        #expect(run.activeCheckpoint == nil)
    }

    @Test("Hết HP cùng bước chạm cổng thì không tính, hồi sinh rồi tới cổng vẫn được ghi")
    func depletedAtGateCanReachItAgain() {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.updateObjectives()

        deplete(&run)
        reachGate(&run)
        #expect(!run.hasReachedGate)
        #expect(run.gateEvent == nil)

        run.respawn(maximumHealth: PlayerHealth.baseMaximum)
        reachGate(&run)
        #expect(run.hasReachedGate)
        #expect(run.gateEvent == .reached)

        // Chỉ báo một lần mỗi lượt.
        run.gateEvent = nil
        run.updateObjectives()
        #expect(run.gateEvent == nil)
    }

    @Test("Lưu rồi dựng lại tại mốc: giữ công tắc và thời gian, đầy HP theo nâng cấp", arguments: [false, true])
    func restoresAtCheckpoint(isSwitchActivated: Bool) throws {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.updateObjectives()
        if isSwitchActivated {
            // Lưu ngay lúc điện mới chạy, mở lại thì cửa đã mở hẳn.
            run.activateSwitch()
        }
        run.stepCount = 500
        deplete(&run)

        let saved = try #require(run.savedRun)
        #expect(saved.levelID == "test")
        let checkpoint = try #require(saved.checkpoint)
        let restored = LevelRun(map: makeRunMap(), maximumHealth: 6, restoring: checkpoint)

        #expect(restored.playerBody.position == LevelMap.tilePoint(x: 15, y: 2))
        #expect(restored.activeCheckpoint?.id == "checkpoint")
        #expect(restored.switchDoor.isOpen == isSwitchActivated)
        #expect(restored.stepCount == 500)
        #expect(restored.playerHealth.current == 6)
        #expect(restored.crawlers.map(\.health) == [3])
        #expect(restored.savedRun == saved)
    }

    @Test("Mốc đã lưu không còn trong map thì là lượt mới từ đầu ải")
    func restoreWithMissingCheckpointStartsOver() {
        let checkpoint = SavedRun.Checkpoint(id: "cu", isSwitchActivated: true, stepCount: 500)
        let run = LevelRun(map: makeRunMap(), maximumHealth: 5, restoring: checkpoint)

        #expect(run.playerBody.position == run.map.spawnPoint)
        #expect(run.activeCheckpoint == nil)
        #expect(!run.switchDoor.isActivated)
        #expect(run.stepCount == 0)
    }

    @Test("Chưa có mốc thì chỉ lưu ID ải, tới cổng thì không còn lượt để lưu")
    func savedRunFollowsObjectives() {
        var run = LevelRun(map: makeRunMap())
        run.activateSwitch()
        #expect(!run.needsSave)
        #expect(run.savedRun == SavedRun(levelID: "test", checkpoint: nil))

        reachGate(&run)
        #expect(run.savedRun == nil)
    }

    @Test("Hồi sinh dùng HP tối đa mới")
    func respawnUsesNewMaximumHealth() {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.updateObjectives()
        run.respawn(maximumHealth: 6)
        run.respawn(maximumHealth: 6)
        #expect(run.playerHealth.current == 6)
    }

    @Test("Hạ một quái và làm con kia bị thương: hồi sinh trả đủ quái mới", arguments: [false, true])
    func respawnRestoresEveryCrawler(hasCheckpoint: Bool) {
        var run = LevelRun(map: makeRunMap(patrols: [20...23, 4...8]))
        if hasCheckpoint {
            run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
            run.updateObjectives()
        }
        damageCrawlers(&run)
        run.respawn(maximumHealth: PlayerHealth.baseMaximum)

        #expect((run.activeCheckpoint != nil) == hasCheckpoint)
        expectFreshCrawlers(run)
    }

    @Test("Quái bị hạ không vào save, dựng lại tại mốc thì đủ quái mới")
    func restoreBringsBackEveryCrawler() throws {
        var run = LevelRun(map: makeRunMap(patrols: [20...23, 4...8]))
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.updateObjectives()
        let savedBefore = run.savedRun
        damageCrawlers(&run)
        #expect(run.savedRun == savedBefore)

        let checkpoint = try #require(run.savedRun?.checkpoint)
        expectFreshCrawlers(LevelRun(map: run.map, maximumHealth: 5, restoring: checkpoint))
    }

    @Test("Chạm gói nhận một lần, nguồn đã nhặt hoặc đang có gói thì không rơi thêm")
    func collectsEachSourceOnce() {
        var run = LevelRun(map: makeRunMap())
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 21, y: 2))
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 8, y: 2))
        #expect(run.drops.map(\.id) == ["test/crawler-01"])
        #expect(run.collectDrops() == 0)

        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 21, y: 2))
        #expect(run.collectDrops() == 5)
        #expect(run.collectDrops() == 0)
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 21, y: 2))
        #expect(run.drops.isEmpty)
        #expect(run.parts == 5)
        #expect(run.collectedItemIDs == ["test/crawler-01"])
    }

    @Test("Hai gói độc lập, chạm cùng bước thì cộng cả hai")
    func collectsDropsIndependently() {
        var run = LevelRun(map: makeRunMap())
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 8, y: 2))
        run.dropParts(sourceID: "crawler-02", at: LevelMap.tilePoint(x: 21, y: 2))
        run.dropParts(sourceID: "crawler-03", at: LevelMap.tilePoint(x: 21.5, y: 2))

        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 21, y: 2))
        #expect(run.collectDrops() == 10)
        #expect(run.drops.map(\.id) == ["test/crawler-01"])
        #expect(run.parts == 10)
    }

    @Test("Hết HP cùng bước chạm gói thì không nhận")
    func depletedDoesNotCollect() {
        var run = LevelRun(map: makeRunMap())
        run.dropParts(sourceID: "crawler-01", at: run.map.spawnPoint)
        deplete(&run)
        #expect(run.collectDrops() == 0)
        // Ở cổng cũng không hút.
        #expect(run.collectAllDrops() == 0)
        #expect(run.parts == 0)
        #expect(run.drops.count == 1)
    }

    @Test("Hồi sinh giữ phần nhặt trước mốc, chưa có mốc thì về 0", arguments: [false, true])
    func respawnKeepsPartsAtCheckpoint(hasCheckpoint: Bool) {
        var run = LevelRun(map: makeRunMap())
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 14, y: 2))
        run.dropParts(sourceID: "crawler-02", at: LevelMap.tilePoint(x: 21, y: 2))
        #expect(run.collectDrops() == 5)
        if hasCheckpoint {
            run.updateObjectives()
        }
        run.respawn(maximumHealth: PlayerHealth.baseMaximum)

        #expect((run.activeCheckpoint != nil) == hasCheckpoint)
        #expect(run.drops.isEmpty)
        #expect(run.parts == (hasCheckpoint ? 5 : 0))
        // Nguồn đã cho đồ trước mốc không cho lần nữa.
        run.dropParts(sourceID: "crawler-01", at: LevelMap.tilePoint(x: 14, y: 2))
        #expect(run.drops.count == (hasCheckpoint ? 0 : 1))
    }

    @Test("Nhặt trước và sau mốc: hồi sinh hoặc mở lại chỉ còn phần tại mốc", arguments: [false, true])
    func restoresPartsAtCheckpoint(isReopened: Bool) throws {
        var run = LevelRun(map: makeRunMap())
        collect("crawler-01", in: &run)
        run.updateObjectives()
        collect("crawler-02", in: &run)
        #expect(run.parts == 10)
        // Bật công tắc sau mốc cũng lưu, nhưng không kéo theo phần nhặt sau mốc.
        run.activateSwitch()

        let checkpoint = try #require(run.savedRun?.checkpoint)
        #expect(checkpoint.parts == 5)
        #expect(checkpoint.collectedItemIDs == ["test/crawler-01"])

        if isReopened {
            run = LevelRun(map: run.map, maximumHealth: 5, restoring: checkpoint)
        } else {
            run.respawn(maximumHealth: 5)
            // Hồi sinh lần nữa vẫn vậy.
            run.respawn(maximumHealth: 5)
        }
        #expect(run.parts == 5)
        #expect(run.collectedItemIDs == ["test/crawler-01"])
        #expect(run.savedRun?.checkpoint == checkpoint)

        collect("crawler-02", in: &run)
        #expect(run.parts == 10)
        reachGate(&run)
        #expect(run.takeUnbankedParts() == ["test/crawler-01": 5, "test/crawler-02": 5])
    }

    @Test("Nguồn đã chốt chỉ còn 1, vẫn báo mức đầy đủ để kho tự tính")
    func collectedSourceGivesLess() {
        var run = LevelRun(map: makeRunMap())
        run.dropParts(sourceID: "crawler-01", at: run.map.spawnPoint)
        run.dropParts(sourceID: "crawler-02", at: LevelMap.tilePoint(x: 21, y: 2))
        #expect(run.collectDrops { $0 == "test/crawler-01" } == 1)
        #expect(run.collectAllDrops { $0 == "test/crawler-01" } == 5)
        #expect(run.parts == 6)
        #expect(run.drops.isEmpty)
        #expect(run.takeUnbankedParts() == ["test/crawler-01": 5, "test/crawler-02": 5])
    }

    @Test("Mỗi nguồn chốt một lần mỗi lượt, hồi sinh sau cổng không chốt lại")
    func banksEachSourceOnce() {
        var run = LevelRun(map: makeRunMap())
        collect("crawler-01", in: &run)
        run.updateObjectives()
        collect("crawler-02", in: &run)
        reachGate(&run)
        #expect(run.takeUnbankedParts().count == 2)
        #expect(run.parts == 0)
        #expect(run.takeUnbankedParts().isEmpty)

        run.respawn(maximumHealth: 5)
        #expect(run.parts == 0)
        #expect(run.takeUnbankedParts().isEmpty)
        run.dropParts(sourceID: "crawler-01", at: run.map.spawnPoint)
        run.dropParts(sourceID: "crawler-02", at: run.map.spawnPoint)
        #expect(run.drops.isEmpty)

        collect("crawler-03", in: &run)
        #expect(run.takeUnbankedParts() == ["test/crawler-03": 5])
    }

    /// Đứng trong vùng mốc, thả gói tại chỗ rồi nhặt.
    private func collect(_ sourceID: String, in run: inout LevelRun) {
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 14, y: 2))
        run.dropParts(sourceID: sourceID, at: run.playerBody.position)
        #expect(run.collectDrops() == 5)
    }

    /// Hạ con đầu, con thứ hai mất 1 máu và đã rời chỗ xuất phát.
    private func damageCrawlers(_ run: inout LevelRun) {
        run.crawlers.removeFirst()
        _ = run.crawlers[0].takeDamage(1)
        run.crawlers[0].step(playerFrame: .zero, solids: [], deltaTime: 1.0 / 60)
        #expect(run.crawlers.map(\.id) == ["crawler-02"])
        #expect(run.crawlers[0].health == 2)
        #expect(run.crawlers[0].position != LevelMap.tilePoint(x: 6, y: 2))
    }

    private func expectFreshCrawlers(_ run: LevelRun) {
        #expect(run.crawlers.map(\.id) == ["crawler-01", "crawler-02"])
        #expect(run.crawlers.map(\.health) == [3, 3])
        #expect(run.crawlers.map(\.position) == [
            LevelMap.tilePoint(x: 21.5, y: 2),
            LevelMap.tilePoint(x: 6, y: 2)
        ])
    }

    /// Đứng trên đất trong vùng cổng rồi xét mục tiêu.
    private func reachGate(_ run: inout LevelRun) {
        run.playerBody = PlayerBody(position: LevelMap.tilePoint(x: 28, y: 2))
        run.playerBody.step(direction: 0, jumpPressed: false, solids: run.activeSolids, deltaTime: 1.0 / 60)
        #expect(run.playerBody.isGrounded)
        run.updateObjectives()
    }

    private func openDoor(_ run: inout LevelRun) {
        run.activateSwitch()
        for _ in 0..<60 {
            run.stepSwitchDoor()
        }
        #expect(run.switchDoor.isOpen)
    }

    private func deplete(_ run: inout LevelRun) {
        for _ in 0..<1000 where !run.playerHealth.isDepleted {
            run.playerHealth.step()
            _ = run.playerHealth.takeHit()
        }
        #expect(run.playerHealth.isDepleted)
    }
}

/// Gọi thẳng `update(_:)` với thời gian giả, không cần SKView.
struct GameSceneTests {
    @Test("Hết HP thì tự dừng và báo một lần, hồi sinh về mốc")
    func depletesOnceThenRespawns() {
        // Đứng yên trong vùng mốc và vùng tuần tra để quái tự hạ.
        let scene = GameScene(map: makeRunMap(spawnX: 14, patrols: [10...18]))
        var depleteCount = 0
        scene.onDeplete = {
            depleteCount += 1
        }

        var time = runUntilStopped(scene)
        #expect(depleteCount == 1)
        #expect(scene.levelRun.playerHealth.isDepleted)
        #expect(scene.hasCheckpoint)

        for _ in 0..<10 {
            time += GameScene.fixedStep
            scene.update(time)
        }
        #expect(depleteCount == 1)

        let steps = scene.levelRun.stepCount
        scene.respawn()
        #expect(!scene.isRunning)
        #expect(scene.levelRun.playerBody.position == LevelMap.tilePoint(x: 15, y: 2))
        #expect(scene.levelRun.playerHealth.current == PlayerHealth.baseMaximum)
        #expect(scene.levelRun.stepCount == steps)

        // Vẫn hết HP và báo được ở lần sau.
        runUntilStopped(scene)
        #expect(depleteCount == 2)
    }

    @Test("Chơi lại và đổi ải đều xóa mốc")
    func restartAndEnterDropCheckpoint() {
        let map = makeRunMap(spawnX: 14)
        let scene = GameScene(map: map)
        activateCheckpoint(in: scene)
        scene.restart()
        #expect(!scene.hasCheckpoint)
        #expect(scene.levelRun.playerBody.position == map.spawnPoint)
        #expect(scene.levelRun.stepCount == 0)

        activateCheckpoint(in: scene)
        let otherMap = makeRunMap(id: "other", spawnX: 4)
        enterAndStop(otherMap, in: scene)
        #expect(!scene.hasCheckpoint)
        #expect(scene.levelID == "other")
        #expect(scene.levelRun.playerBody.position == otherMap.spawnPoint)
    }

    @Test("Chạm mốc báo lưu một lần, bắn công tắc sau mốc báo thêm một lần")
    func reportsRunToSave() {
        let scene = GameScene(map: makeRunMap(spawnX: 14))
        var runs: [SavedRun] = []
        scene.onSaveRun = { runs.append($0) }

        scene.isRunning = true
        for step in 0..<30 {
            scene.update(100 + Double(step) * GameScene.fixedStep)
        }
        #expect(runs.count == 1)
        #expect(runs.last?.checkpoint?.isSwitchActivated == false)

        var run = scene.levelRun
        #expect(!run.needsSave)
        run.activateSwitch()
        #expect(run.needsSave)
        run.needsSave = false
        run.activateSwitch()
        #expect(!run.needsSave)
    }

    @Test("Vào ải từ mốc đã lưu, vào lại bình thường thì về đầu ải")
    func entersFromSavedCheckpoint() {
        let scene = GameScene(map: makeRunMap(id: "other"))
        scene.maximumHealth = 6
        let map = makeRunMap()
        enterAndStop(
            map,
            checkpoint: .init(id: "checkpoint", isSwitchActivated: true, stepCount: 90),
            in: scene
        )
        #expect(scene.levelID == "test")
        #expect(scene.hasCheckpoint)
        #expect(scene.levelRun.switchDoor.isOpen)
        #expect(scene.levelRun.playerHealth.current == 6)

        enterAndStop(map, in: scene)
        #expect(!scene.hasCheckpoint)
        #expect(scene.levelRun.playerBody.position == map.spawnPoint)
        #expect(scene.levelRun.playerHealth.current == 6)
    }

    @Test("Vào ải: mờ ra vẫn ở ải cũ, mô phỏng đứng yên tới khi mờ vào xong")
    func enterFadesBeforeSimulating() throws {
        let scene = GameScene(map: makeRunMap(id: "old"))
        scene.enter(makeRunMap())
        scene.isRunning = true
        #expect(scene.savedRun == SavedRun(levelID: "test", checkpoint: nil))

        var time: TimeInterval = 100
        scene.update(time)
        #expect(scene.levelID == "old")

        var swapTime: TimeInterval?
        var startTime: TimeInterval?
        for _ in 0..<60 where startTime == nil {
            time += GameScene.fixedStep
            scene.update(time)
            if swapTime == nil, scene.levelID == "test" {
                swapTime = time
            }
            if scene.levelRun.stepCount > 0 {
                startTime = time
            }
        }
        let swap = try #require(swapTime)
        let start = try #require(startTime)
        #expect(swap - 100 >= LevelTransition.fadeOutDuration - 0.001)
        #expect(start - swap >= LevelTransition.fadeInDuration - 0.001)
        #expect(scene.levelID == "test")
        #expect(scene.isRunning)
    }

    @Test("Dừng lúc mờ ra hoặc mờ vào đều ở ải mới, tiếp tục thì chơi ngay", arguments: [3, 15])
    func stoppingFinishesTransition(frames: Int) {
        let scene = GameScene(map: makeRunMap(id: "old"))
        scene.enter(makeRunMap())
        scene.isRunning = true
        for frame in 0..<frames {
            scene.update(100 + Double(frame) * GameScene.fixedStep)
        }
        #expect(scene.levelID == (frames == 3 ? "old" : "test"))
        #expect(scene.levelRun.stepCount == 0)

        scene.isRunning = false
        #expect(scene.levelID == "test")
        #expect(scene.savedRun == SavedRun(levelID: "test", checkpoint: nil))

        scene.isRunning = true
        scene.update(200)
        scene.update(200 + GameScene.fixedStep)
        #expect(scene.levelID == "test")
        #expect(scene.levelRun.stepCount == 1)
    }

    @Test("Tạm dừng rồi tiếp tục giữ mốc và vị trí")
    func pauseKeepsCheckpoint() {
        let scene = GameScene(map: makeRunMap(spawnX: 14))
        activateCheckpoint(in: scene)
        let position = scene.levelRun.playerBody.position
        scene.isRunning = true
        #expect(scene.hasCheckpoint)
        #expect(scene.levelRun.playerBody.position == position)
    }

    @Test("Tới cổng của ải cuối thì báo hoàn thành rồi kết thúc, mỗi việc một lần")
    func finishesOnce() {
        let scene = GameScene(map: makeRunMap(spawnX: 28))
        var events: [String] = []
        scene.onComplete = { levelID, _ in events.append("complete \(levelID)") }
        scene.onFinish = { _ in events.append("finish") }

        var time = runUntilStopped(scene)
        for _ in 0..<10 {
            time += GameScene.fixedStep
            scene.update(time)
        }
        #expect(events == ["complete test", "finish"])
    }

    @Test("Chạm cổng thì hút gói sót, chốt một lần rồi mới kết thúc, bộ đếm về 0")
    func gateCollectsRemainingDrops() {
        // Người đứng giữa cửa và cổng. Cổng bắt đầu ở x = 27, quái bị hạ ở sâu hơn nên người tới cổng trước khi chạm gói.
        let scene = GameScene(map: makeRunMap(spawnX: 26.5, patrols: [28...30]))
        var events: [String] = []
        var items: [String: Int] = [:]
        scene.onComplete = { _, collected in
            events.append("complete")
            items = collected
        }
        scene.onCollect = { _ in events.append("collect") }
        scene.onFinish = { _ in events.append("finish") }

        defeatCrawlers(in: scene)
        #expect(scene.levelRun.drops.count == 1)
        #expect(events.isEmpty)

        runRight(in: scene)
        #expect(events == ["complete", "finish"])
        #expect(items == ["test/crawler-01": 5])
        #expect(scene.levelRun.drops.isEmpty)
        #expect(scene.levelRun.parts == 0)
    }

    @Test("Đã qua cổng thì nhặt gói nào chốt ngay gói đó, không báo tới cổng lần nữa")
    func collectsImmediatelyAfterGate() {
        let scene = GameScene(map: makeRunMap(spawnX: 27.5, patrols: [29.5...30.5]))
        var completed: [[String: Int]] = []
        var collected: [[String: Int]] = []
        scene.onComplete = { completed.append($1) }
        scene.onCollect = { collected.append($0) }

        // Map thử là ải cuối nên scene dừng ở cổng, chạy tiếp để thử lúc ở lại ải.
        runUntilStopped(scene)
        #expect(completed == [[:]])
        defeatCrawlers(in: scene)
        runRight(in: scene)
        #expect(collected == [["test/crawler-01": 5]])
        #expect(completed.count == 1)
        #expect(scene.levelRun.parts == 0)
    }

    /// Giữ Bắn tới khi hết quái, xong thì scene đang dừng.
    private func defeatCrawlers(in scene: GameScene) {
        scene.safeAreaInsets = .zero
        let fireZone = scene.input.layout.fireZone
        hold(CGPoint(x: fireZone.midX, y: fireZone.midY), in: scene) { scene.levelRun.crawlers.isEmpty }
        #expect(scene.levelRun.crawlers.isEmpty)
    }

    private func runRight(in scene: GameScene) {
        let moveZone = scene.input.layout.moveZone
        hold(CGPoint(x: moveZone.maxX - 10, y: moveZone.midY), in: scene) { false }
    }

    /// Giữ một ngón tối đa một giây, xong thì scene đang dừng.
    private func hold(_ point: CGPoint, in scene: GameScene, until isDone: () -> Bool) {
        scene.isRunning = true
        let finger = NSObject()
        scene.input.began(ObjectIdentifier(finger), at: point)
        for frame in 0..<60 where scene.isRunning && !isDone() {
            scene.update(100 + Double(frame) * GameScene.fixedStep)
        }
        scene.isRunning = false
    }

    @Test("Frame đầu chỉ đặt mốc thời gian, giật dài chạy tối đa 4 bước")
    func longFrameIsCapped() {
        let scene = GameScene(map: makeRunMap())
        scene.isRunning = true
        scene.update(100)
        #expect(scene.levelRun.stepCount == 0)
        scene.update(101)
        #expect(scene.levelRun.stepCount == 4)
        scene.update(101 + GameScene.fixedStep)
        #expect(scene.levelRun.stepCount <= 6)
    }

    @Test("Bắn hạ quái rồi mở cửa ra đúng tiếng, công tắc và cửa chỉ kêu một lần")
    func firingEmitsSounds() {
        let scene = GameScene(map: makeRunMap(spawnX: 18))
        // Đặt vùng chạm, bình thường do SKView làm.
        scene.safeAreaInsets = .zero
        scene.isRunning = true
        let finger = NSObject()
        let fireZone = scene.input.layout.fireZone
        scene.input.began(ObjectIdentifier(finger), at: CGPoint(x: fireZone.midX, y: fireZone.midY))

        var counts: [SoundEffect: Int] = [:]
        for frame in 0..<300 where scene.isRunning {
            scene.update(100 + Double(frame) * GameScene.fixedStep)
            for sound in scene.frameSounds {
                counts[sound, default: 0] += 1
            }
        }
        #expect(scene.levelRun.crawlers.isEmpty)
        #expect(scene.levelRun.switchDoor.isOpen)
        #expect(counts[.enemyHit] == 3)
        #expect(counts[.switchOn] == 1)
        #expect(counts[.doorOpen] == 1)
        #expect(counts[.shoot, default: 0] > 4)
    }

    @Test("Chỉ con thấy người mới báo đòn, bắn hạ nó thì con kia vẫn nguyên, chơi lại thì đủ hai con")
    func crawlersRunIndependently() throws {
        let scene = GameScene(map: makeRunMap(spawnX: 18, patrols: [4...8, 20...23]))
        scene.safeAreaInsets = .zero
        scene.isRunning = true
        scene.update(100)
        scene.update(100 + GameScene.fixedStep)
        #expect(scene.levelRun.crawlers.map(isPatrolling) == [true, false])

        let finger = NSObject()
        let fireZone = scene.input.layout.fireZone
        scene.input.began(ObjectIdentifier(finger), at: CGPoint(x: fireZone.midX, y: fireZone.midY))
        for frame in 2..<60 {
            scene.update(100 + Double(frame) * GameScene.fixedStep)
        }

        #expect(scene.levelRun.crawlers.map(\.id) == ["crawler-01"])
        let survivor = try #require(scene.levelRun.crawlers.first)
        #expect(survivor.health == 3)
        #expect(isPatrolling(survivor))
        #expect(survivor.position != LevelMap.tilePoint(x: 6, y: 2))

        scene.isRunning = false
        scene.restart()
        #expect(scene.levelRun.crawlers.map(\.id) == ["crawler-01", "crawler-02"])
        #expect(scene.levelRun.crawlers.map(\.health) == [3, 3])
    }

    @Test("Hai quái chạm người cùng bước chỉ mất 1 HP")
    func simultaneousTouchesHitOnce() {
        let scene = GameScene(map: makeRunMap(spawnX: 14, patrols: [10...18, 10...18]))
        scene.isRunning = true
        scene.update(100)
        scene.update(100 + GameScene.fixedStep)

        let playerFrame = scene.levelRun.playerBody.frame
        #expect(scene.levelRun.crawlers.filter { $0.isHarmful && $0.frame.overlaps(playerFrame) }.count == 2)
        #expect(scene.levelRun.playerHealth.current == PlayerHealth.baseMaximum - 1)
    }

    @Test("Chỉ lần mất HP mới có tiếng trúng đòn, kể cả đòn cuối")
    func playerHitSoundsOncePerHealth() {
        let scene = GameScene(map: makeRunMap(spawnX: 14, patrols: [10...18]))
        var hitCount = 0
        scene.isRunning = true
        for frame in 0..<6000 where scene.isRunning {
            scene.update(100 + Double(frame) * GameScene.fixedStep)
            if scene.frameSounds.contains(.playerHit) {
                hitCount += 1
            }
        }
        #expect(scene.levelRun.playerHealth.isDepleted)
        #expect(scene.frameSounds.contains(.playerHit))
        #expect(hitCount == PlayerHealth.baseMaximum)
    }

    @Test("Bắn hạ quái thì rơi gói, pause giữ nguyên, chạy tới thì nhận, chơi lại hoặc đổi ải thì về 0")
    func dropsAndCollectsParts() throws {
        let scene = GameScene(map: makeRunMap(spawnX: 18))
        scene.safeAreaInsets = .zero
        scene.isRunning = true
        let fireFinger = NSObject()
        let fireZone = scene.input.layout.fireZone
        scene.input.began(ObjectIdentifier(fireFinger), at: CGPoint(x: fireZone.midX, y: fireZone.midY))
        var time: TimeInterval = 100
        for _ in 0..<60 where !scene.levelRun.crawlers.isEmpty {
            scene.update(time)
            time += GameScene.fixedStep
        }
        scene.input.ended(ObjectIdentifier(fireFinger))
        let drop = try #require(scene.levelRun.drops.first)
        #expect(drop.id == "test/crawler-01")
        #expect(scene.levelRun.parts == 0)

        scene.isRunning = false
        scene.isRunning = true
        #expect(scene.levelRun.drops.map(\.position) == [drop.position])

        let moveFinger = NSObject()
        let moveZone = scene.input.layout.moveZone
        scene.input.began(ObjectIdentifier(moveFinger), at: CGPoint(x: moveZone.maxX - 10, y: moveZone.midY))
        for _ in 0..<60 {
            scene.update(time)
            time += GameScene.fixedStep
        }
        #expect(scene.levelRun.drops.isEmpty)
        #expect(scene.levelRun.parts == 5)

        scene.isRunning = false
        #expect(scene.levelRun.parts == 5)
        let collectedRun = scene.levelRun
        scene.restart()
        #expect(scene.levelRun.parts == 0)
        #expect(scene.levelRun.collectedItemIDs.isEmpty)

        enterAndStop(collectedRun.map, in: scene)
        #expect(scene.levelRun.parts == 0)
    }

    private func isPatrolling(_ crawler: Crawler) -> Bool {
        if case .patrolling = crawler.state {
            return true
        }
        return false
    }

    /// Trả về thời điểm của frame cuối.
    @discardableResult
    private func runUntilStopped(_ scene: GameScene) -> TimeInterval {
        var time: TimeInterval = 100
        scene.isRunning = true
        for _ in 0..<6000 where scene.isRunning {
            scene.update(time)
            time += GameScene.fixedStep
        }
        #expect(!scene.isRunning)
        return time
    }

    /// Dừng ngay sau khi vào để đổi ải mà không cần chạy hết hiệu ứng.
    private func enterAndStop(_ map: LevelMap, checkpoint: SavedRun.Checkpoint? = nil, in scene: GameScene) {
        scene.enter(map, checkpoint: checkpoint)
        scene.isRunning = true
        scene.isRunning = false
    }

    /// Dùng với map xuất hiện ngay trong vùng mốc, xong thì scene đang dừng.
    private func activateCheckpoint(in scene: GameScene) {
        scene.isRunning = true
        scene.update(100)
        scene.update(100 + GameScene.fixedStep)
        scene.isRunning = false
        #expect(scene.hasCheckpoint)
    }
}

/// Phòng 32 × 14 ô phẳng, vùng mốc x = 13…17, hồi sinh x = 15, cổng x = 27…31. Đơn vị là ô.
/// Không qua `validate()` để đặt được điểm xuất hiện ngay trong vùng cần thử.
private func makeRunMap(
    id: String = "test",
    spawnX: CGFloat = 3,
    patrols: [ClosedRange<CGFloat>] = [20...23]
) -> LevelMap {
    LevelMap(
        id: id,
        size: CGSize(width: 32 * LevelMap.tileSize, height: 14 * LevelMap.tileSize),
        groundY: 2 * LevelMap.tileSize,
        spawnPoint: LevelMap.tilePoint(x: spawnX, y: 2),
        solids: [
            LevelMap.tileRect(x: 0, y: 0, width: 32, height: 2),
            LevelMap.tileRect(x: 0, y: 2, width: 1, height: 12),
            LevelMap.tileRect(x: 31, y: 2, width: 1, height: 12)
        ],
        exitSwitch: LevelMap.ExitSwitch(
            id: "switch",
            rect: LevelMap.tileRect(x: 24, y: 2.5, width: 1, height: 1),
            opensDoorID: "door"
        ),
        door: LevelMap.Door(
            id: "door",
            rect: LevelMap.tileRect(x: 25, y: 2, width: 1, height: 12),
            signPoint: LevelMap.tilePoint(x: 12, y: 8)
        ),
        crawlers: patrols.enumerated().map { index, patrol in
            LevelMap.CrawlerSpawn(
                id: "crawler-0\(index + 1)",
                patrolMinX: patrol.lowerBound * LevelMap.tileSize,
                patrolMaxX: patrol.upperBound * LevelMap.tileSize
            )
        },
        gate: LevelMap.Gate(
            id: "gate",
            rect: LevelMap.tileRect(x: 27, y: 2, width: 4, height: 12),
            lampBase: LevelMap.tilePoint(x: 27.5, y: 2)
        ),
        checkpoint: LevelMap.Checkpoint(
            id: "checkpoint",
            rect: LevelMap.tileRect(x: 13, y: 2, width: 4, height: 12),
            respawnPoint: LevelMap.tilePoint(x: 15, y: 2)
        )
    )
}
