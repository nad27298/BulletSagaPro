//
//  GameScene.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

final class GameScene: SKScene {
    private static let tileSize = LevelMap.tileSize
    /// Khoảng từ chân tới đáy khung để nút và ngón tay không che chân: ít nhất 2 ô và 124 pt.
    private static let minFeetClearance = 2 * tileSize
    private static let minFeetClearancePoints: CGFloat = 124

    static let fixedStep: TimeInterval = 1.0 / 60
    private static let maxStepsPerFrame = 4
    private static let snapTolerance: TimeInterval = 0.001
    private static let tracerDuration: TimeInterval = 0.05

    /// Trạng thái của lượt đang chơi, thay cả giá trị khi chơi lại hoặc đổi ải.
    private(set) var levelRun: LevelRun
    /// Đích của cổng, `nil` khi đây là ải cuối hiện có.
    private var nextLevelID: String?
    /// Hình của ải hiện tại, thay cả node khi đổi ải.
    private var levelNode: LevelNode
    /// Hiệu ứng vào ải đang chạy. Mô phỏng đứng yên tới khi xong.
    private var transition: LevelTransition?
    /// Tấm đen của hiệu ứng, che phòng nhưng nằm dưới HUD.
    private let transitionCover = SKSpriteNode(color: .black, size: .zero)
    private let world = SKNode()
    private let roomCamera = SKCameraNode()
    private let playerNode = PlayerNode()
    // Tia và dấu trúng tạm, dựng một lần rồi dùng lại.
    private let tracerNode = SKSpriteNode(color: .white, size: CGSize(width: 1, height: 1))
    private let hitNode = SKSpriteNode(color: .orange, size: CGSize(width: 4, height: 4))
    private let partsPopup = PartsPopup()
    private var tracerRemaining: TimeInterval = 0
    private var lastUpdateTime: TimeInterval?
    private(set) var frameDelta: TimeInterval = 0
    private var accumulatedTime: TimeInterval = 0

    // Không `private` để unit test giả được thao tác chạm.
    var input = GameInput()
    private let hud = GameHUD()
    private let soundPlayer = SoundPlayer()
    /// Tiếng của frame gần nhất. Frame chạy nhiều bước thì mỗi loại chỉ phát một lần.
    private(set) var frameSounds: Set<SoundEffect> = []

    /// Gọi một lần mỗi lượt khi tới cổng, trước `onFinish` và `onTravel`.
    /// Tham số là ID ải và mức đầy đủ của các nguồn cần chốt, theo ID nguồn.
    var onComplete: ((String, [String: Int]) -> Void)?
    /// Gọi ở cuối frame vừa nhặt gói khi đã qua cổng mà còn ở lại ải. Tham số như `onComplete`.
    var onCollect: (([String: Int]) -> Void)?
    /// Nguồn có ID này đã chốt vào kho chưa, theo tiến trình mới nhất.
    var isItemCollected: (String) -> Bool = { _ in false }
    /// Gọi khi tới cổng của ải cuối hiện có, sau khi scene đã tự dừng. Tham số là số bước của lượt.
    var onFinish: ((Int) -> Void)?
    /// Gọi một lần khi hết HP, sau khi scene đã tự dừng. Phòng giữ nguyên tới khi `respawn()`, `restart()` hoặc `enter(_:)`.
    var onDeplete: (() -> Void)?
    /// Gọi khi chạm Tương tác ở cổng. Trả về map đã kiểm tra của ải có ID này, `nil` thì ở lại ải cũ.
    var onTravel: ((String) -> LevelMap?)?
    /// Gọi ở cuối frame vừa chạm mốc hoặc vừa bắn công tắc khi đã có mốc.
    var onSaveRun: ((SavedRun) -> Void)?
    /// HP tối đa theo nâng cấp, áp dụng từ lần vào ải, chơi lại hoặc hồi sinh kế tiếp.
    var maximumHealth = PlayerHealth.baseMaximum

    /// Vùng an toàn của khung chơi, tính theo pt.
    var safeAreaInsets = UIEdgeInsets.zero {
        didSet {
            updateCamera()
            updateControls()
        }
    }

    /// Số pixel màn hình trên một pt, để căn hình theo pixel.
    var displayScale: CGFloat = 1 {
        didSet {
            updateCamera()
        }
    }

    // SpriteView(isPaused:) chỉ có tác dụng lúc tạo SKView, nên scene tự giữ trạng thái dừng.
    var isRunning = false {
        didSet {
            if isRunning {
                soundPlayer.prepare()
            } else {
                soundPlayer.silence()
                finishTransition()
            }
            lastUpdateTime = nil
            frameDelta = 0
            accumulatedTime = 0
            levelRun.playerBody.clearBufferedJump()
            levelRun.gun.clearBufferedPress()
            clearInputAndEffects()
            updateInputDisplay()
            isPaused = !isRunning
        }
    }

    var levelID: String {
        map.id
    }

    /// Lượt này đã chạm mốc hồi sinh.
    var hasCheckpoint: Bool {
        levelRun.activeCheckpoint != nil
    }

    /// Phần của lượt cần lưu, `nil` khi đã tới cổng. Đang mờ ra thì là lượt sắp vào.
    var savedRun: SavedRun? {
        (transition?.destination ?? levelRun).savedRun
    }

    private var map: LevelMap {
        levelRun.map
    }

    /// `map` phải là map đã kiểm tra từ `LevelCatalog`.
    init(map: LevelMap) {
        levelRun = LevelRun(map: map)
        nextLevelID = LevelCatalog.nextLevelID(after: map.id)
        levelNode = LevelNode(map: map)
        super.init(size: map.size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        view.isMultipleTouchEnabled = true
        if world.parent == nil {
            buildRoom()
            addChild(roomCamera)
            camera = roomCamera
            buildControls()
        }
        updateCamera()
        updateControls()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        updateCamera()
        updateControls()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isRunning else {
            return
        }

        for touch in touches {
            input.began(ObjectIdentifier(touch), at: touch.location(in: roomCamera))
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            input.moved(ObjectIdentifier(touch), to: touch.location(in: roomCamera))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            input.ended(ObjectIdentifier(touch))
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            input.cancelled(ObjectIdentifier(touch))
        }
    }

    override func update(_ currentTime: TimeInterval) {
        guard isRunning else {
            // SpriteKit có thể tự bỏ pause khi gắn scene hoặc khi app active lại.
            isPaused = true
            return
        }

        // Frame đầu sau khi bắt đầu hoặc tiếp tục chỉ đặt mốc.
        frameDelta = lastUpdateTime.map { currentTime - $0 } ?? 0
        lastUpdateTime = currentTime
        frameSounds = []
        if transition != nil {
            advanceTransition()
            return
        }

        // Trừ trước khi mô phỏng để tia của phát mới luôn hiện ít nhất một frame.
        updateTracer(by: frameDelta)
        advanceSimulation(by: frameDelta)
        bankPartsAfterGate()
        renderRoom()
        updateInputDisplay()

        // Trước khi xét hết HP để mốc vừa chạm không bị bỏ sót.
        if levelRun.needsSave {
            levelRun.needsSave = false
            if let savedRun {
                onSaveRun?(savedRun)
            }
        }

        if levelRun.playerHealth.isDepleted {
            isRunning = false
            // Sau khi dừng, vì dừng cắt mọi tiếng mà đòn cuối vẫn phải nghe được.
            soundPlayer.play(frameSounds)
            onDeplete?()
            return
        }

        soundPlayer.play(frameSounds)
        handleGateEvent()
    }

    /// Đưa ải hiện tại về đầu lượt và bỏ mốc. Phòng vẫn dừng tới khi `isRunning` được bật.
    func restart() {
        levelRun = LevelRun(map: map, maximumHealth: maximumHealth)
        clearPreviousRun()
        // Cập nhật node ngay, không chờ `update(_:)` kế tiếp mới bỏ hình của lượt cũ.
        renderRoom()
    }

    /// Hồi sinh tại mốc của lượt này, chưa có mốc thì như `restart()`. Phòng vẫn dừng tới khi `isRunning` được bật.
    func respawn() {
        levelRun.respawn(maximumHealth: maximumHealth)
        clearPreviousRun()
        renderRoom()
    }

    /// Chốt gói vừa nhặt khi đã qua cổng, trước khi xét hết HP vì gói đó là của người chơi ngay.
    /// Trước khi vẽ HUD để bộ đếm không nháy số. Bước vừa tới cổng thì `onComplete` chốt.
    private func bankPartsAfterGate() {
        guard levelRun.hasReachedGate, levelRun.gateEvent != .reached else {
            return
        }

        let items = levelRun.takeUnbankedParts()
        if !items.isEmpty {
            onCollect?(items)
        }
    }

    private func handleGateEvent() {
        guard let event = levelRun.gateEvent else {
            return
        }

        levelRun.gateEvent = nil
        switch event {
        case .reached:
            onComplete?(map.id, levelRun.takeUnbankedParts())
            // Phần tạm vừa về 0, vẽ lại ngay để bộ đếm không nháy tổng cũ một frame.
            updateInputDisplay()
            if nextLevelID == nil {
                isRunning = false
                onFinish?(levelRun.stepCount)
            }
        case .travel:
            travel()
        }
    }

    /// Bắt đầu sang ải kế. Đích lỗi thì giữ nguyên ải cũ và lượt đang chơi.
    private func travel() {
        guard let nextLevelID, let nextMap = onTravel?(nextLevelID) else {
            levelRun.hasTravelFailed = true
            updateInputDisplay()
            return
        }

        enter(nextMap)
    }

    /// Mờ sang ải mới trong cùng scene, không đổi `isRunning`. `newMap` phải là map đã kiểm tra.
    /// Bắt đầu từ `checkpoint` đã lưu, `nil` thì từ đầu ải. Ải chỉ đổi khi màn đen hẳn hoặc khi scene dừng.
    func enter(_ newMap: LevelMap, checkpoint: SavedRun.Checkpoint? = nil) {
        let destination: LevelRun
        if let checkpoint {
            destination = LevelRun(map: newMap, maximumHealth: maximumHealth, restoring: checkpoint)
        } else {
            destination = LevelRun(map: newMap, maximumHealth: maximumHealth)
        }
        transition = LevelTransition(destination: destination)
        clearInputAndEffects()
        renderTransition()
        updateInputDisplay()
    }

    private func advanceTransition() {
        // Giới hạn như mô phỏng để giật hình không nuốt mất hiệu ứng.
        let delta = min(frameDelta, Double(Self.maxStepsPerFrame) * Self.fixedStep)
        if let destination = transition?.advance(by: delta) {
            install(destination)
        }
        if transition?.isFinished == true {
            transition = nil
        }
        renderTransition()
        updateInputDisplay()
    }

    /// Dừng giữa chừng thì vào hẳn ải mới, vì lượt đã lưu là của ải đó.
    private func finishTransition() {
        guard let transition else {
            return
        }

        self.transition = nil
        if let destination = transition.destination {
            install(destination)
        }
        renderTransition()
    }

    private func renderTransition() {
        transitionCover.alpha = transition?.opacity ?? 0
        transitionCover.isHidden = transition == nil
    }

    private func install(_ newRun: LevelRun) {
        levelNode.removeFromParent()
        levelRun = newRun
        nextLevelID = LevelCatalog.nextLevelID(after: map.id)
        levelNode = LevelNode(map: map)
        addLevelNode()

        // Không xóa input: `enter` đã bỏ ngón của ải cũ, ngón đặt xuống lúc mờ ra dùng cho ải mới.
        playerNode.resetAnimation()
        playerNode.hitFlash.stop()
        partsPopup.stop()
        // Frame kế chỉ đặt mốc để thời gian dựng ải không tính vào lượt mới.
        lastUpdateTime = nil
        accumulatedTime = 0
        renderRoom()
        updateInputDisplay()
    }

    private func renderRoom() {
        updatePlayerNode()
        renderLevel()
        playerNode.muzzleFlash.render()
        playerNode.hitFlash.render()
        partsPopup.render(warnings: levelRun.crawlers.compactMap { CrawlerNode.warningFrame(of: $0) })
        updateCamera()
    }

    private func renderLevel() {
        levelNode.render(
            switchDoor: levelRun.switchDoor,
            crawlers: levelRun.crawlers,
            drops: levelRun.drops,
            playerCenter: CGPoint(x: levelRun.playerBody.frame.midX, y: levelRun.playerBody.frame.midY),
            isGoalLit: levelRun.hasReachedGate,
            isCheckpointLit: hasCheckpoint
        )
    }

    private func advanceSimulation(by delta: TimeInterval) {
        // Frame 60 Hz dao động quanh một bước, làm tròn để không xen kẽ 0 và 2 bước.
        let isNearStep = abs(delta - Self.fixedStep) < Self.snapTolerance
        accumulatedTime += isNearStep ? Self.fixedStep : delta

        var stepsThisFrame = 0
        while accumulatedTime >= Self.fixedStep,
              stepsThisFrame < Self.maxStepsPerFrame,
              !levelRun.playerHealth.isDepleted,
              levelRun.gateEvent == nil {
            step()
            accumulatedTime -= Self.fixedStep
            stepsThisFrame += 1
        }

        // Bỏ các bước còn lại của frame. Hết HP được ưu tiên khi chạm cổng ở cùng bước.
        if levelRun.playerHealth.isDepleted {
            levelRun.gateEvent = nil
            // Khung dừng không kẹt ở hình chớp trắng.
            playerNode.hitFlash.stop()
            accumulatedTime = 0
            return
        }

        // Giật dài: bỏ các bước quá hạn, chỉ giữ phần lẻ chưa đủ một bước.
        if accumulatedTime >= Self.fixedStep {
            accumulatedTime.formTruncatingRemainder(dividingBy: Self.fixedStep)
        }
    }

    /// Xóa thao tác và hiệu ứng của lượt cũ. Ngón đang giữ phải chạm lại.
    private func clearPreviousRun() {
        clearInputAndEffects()
        playerNode.resetAnimation()
        // Chỉ reset mới xóa, pause giữ nguyên hiệu ứng trúng đòn.
        playerNode.hitFlash.stop()
        partsPopup.stop()
        levelNode.stopEffects()
    }

    private func clearInputAndEffects() {
        input.reset()
        hideTracer()
        playerNode.muzzleFlash.stop()
    }

    /// Đã tới cổng, còn ải kế, đang đứng trong vùng cổng và chưa bắt đầu sang ải.
    private var canTravel: Bool {
        transition == nil && levelRun.hasReachedGate && nextLevelID != nil && levelRun.isInGate
    }

    private func step() {
        levelRun.stepCount += 1
        levelRun.playerHealth.step()
        let command = input.consumeStep()
        // Lấy trước, vì đọc `levelRun` trong lúc đang sửa quái của nó là truy cập chồng nhau.
        let solids = levelRun.activeSolids
        levelRun.playerBody.step(
            direction: command.direction,
            jumpPressed: command.jumpPressed,
            solids: solids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Trước khi bắn để tia và chớp ra từ nòng của dáng ở bước này.
        playerNode.step(
            position: levelRun.playerBody.position,
            isGrounded: levelRun.playerBody.isGrounded
        )
        // Trước khi bắn để súng luôn thấy vị trí mới nhất của quái.
        let playerFrame = levelRun.playerBody.frame
        for index in levelRun.crawlers.indices {
            levelRun.crawlers[index].step(
                playerFrame: playerFrame,
                solids: solids,
                deltaTime: CGFloat(Self.fixedStep)
            )
        }
        // Tăng tuổi trước khi bắn để phát mới bắt đầu ở tuổi 0.
        playerNode.muzzleFlash.step()
        playerNode.hitFlash.step()
        partsPopup.step()
        levelNode.stepEffects()
        if levelRun.stepSwitchDoor() {
            frameSounds.insert(.doorOpen)
        }
        if levelRun.gun.step(isFiring: command.isFiring, firePressed: command.firePressed) {
            fire()
        }
        // Sau khi bắn để quái bị hạ ở bước này không kịp gây hại. Nhiều con chạm cùng lúc chỉ tính một đòn.
        let isTouched = levelRun.crawlers.contains { $0.isHarmful && $0.frame.overlaps(playerFrame) }
        if isTouched, levelRun.playerHealth.takeHit() {
            playerNode.hitFlash.play()
            frameSounds.insert(.playerHit)
        }
        var collectedParts = levelRun.collectDrops(isCollected: isItemCollected)
        levelRun.cameraFollow.step(
            position: levelRun.playerBody.position,
            isGrounded: levelRun.playerBody.isGrounded,
            deltaTime: CGFloat(Self.fixedStep)
        )
        levelRun.updateObjectives()
        if levelRun.gateEvent == .reached {
            // Ải cuối dừng ngay ở cổng nên không có lúc để gói bay.
            if nextLevelID != nil, !UIAccessibility.isReduceMotionEnabled {
                levelNode.playPull(levelRun.drops)
            }
            collectedParts += levelRun.collectAllDrops(isCollected: isItemCollected)
        }
        if collectedParts > 0 {
            partsPopup.play(amount: collectedParts, above: levelRun.playerBody.position)
        }
        if levelRun.gateEvent == nil, command.interactPressed, canTravel {
            levelRun.gateEvent = .travel
        }
    }

    private func fire() {
        // Công tắc đứng đầu nên chỉ số 0 là công tắc, còn lại là quái theo thứ tự trong `crawlers`.
        let targets = [map.exitSwitch.rect] + levelRun.crawlers.map(\.frame)
        let shot = BasicGun.shoot(
            from: levelRun.playerBody.position,
            facing: levelRun.playerBody.facing,
            solids: levelRun.activeSolids,
            targets: targets
        )
        if case .target(let index) = shot.hit {
            if index == 0 {
                if levelRun.activateSwitch() {
                    frameSounds.insert(.switchOn)
                }
            } else {
                hitCrawler(at: index - 1)
            }
        }
        showTracer(for: shot)
        playerNode.muzzleFlash.play()
        frameSounds.insert(.shoot)
    }

    private func hitCrawler(at index: Int) {
        let crawler = levelRun.crawlers[index]
        levelNode.playCrawlerHit(id: crawler.id)
        frameSounds.insert(.enemyHit)
        guard levelRun.crawlers[index].takeDamage(BasicGun.damage) else {
            return
        }

        levelRun.crawlers.remove(at: index)
        levelRun.dropParts(sourceID: crawler.id, at: crawler.position)
        levelNode.playCrawlerDefeat(id: crawler.id, at: CGPoint(x: crawler.frame.midX, y: crawler.frame.midY))
    }

    private func showTracer(for shot: Shot) {
        // Điểm trúng không xa hơn nòng thì bỏ tia để không vẽ ngược, chỉ còn dấu trúng.
        let muzzleX = playerNode.muzzleOffset.x
        let length = shot.distance - muzzleX
        tracerNode.isHidden = length <= 0
        if length > 0 {
            tracerNode.size.width = length
            tracerNode.position = shot.point(at: muzzleX + length / 2)
        }

        hitNode.isHidden = shot.hit == .nothing
        hitNode.position = shot.end
        tracerRemaining = Self.tracerDuration
    }

    private func updateTracer(by delta: TimeInterval) {
        guard tracerRemaining > 0 else {
            return
        }

        tracerRemaining -= delta
        if tracerRemaining <= 0 {
            hideTracer()
        }
    }

    private func hideTracer() {
        tracerRemaining = 0
        tracerNode.isHidden = true
        hitNode.isHidden = true
    }

    /// Vị trí do `updateCamera()` đặt vì phải căn theo pixel màn hình.
    private func updatePlayerNode() {
        playerNode.render(
            facing: levelRun.playerBody.facing,
            isDimmed: levelRun.playerHealth.isBlinkDimmed
        )
    }

    private func updateCamera() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        // Giới hạn tại đây để đổi kích thước lúc đang dừng vẫn không lộ ra ngoài phòng.
        let grid = PixelGrid(viewHeight: size.height, displayScale: displayScale)
        let visibleHeight = grid.visibleHeight
        let scale = visibleHeight / size.height
        roomCamera.setScale(scale)
        let clearance = max(Self.minFeetClearance, Self.minFeetClearancePoints * scale)
        let center = CGPoint(
            x: Self.cameraCenter(
                levelRun.cameraFollow.focus.x,
                visible: size.width * scale,
                from: -Self.wallOverscan(safeInset: safeAreaInsets.left * scale),
                to: map.size.width + Self.wallOverscan(safeInset: safeAreaInsets.right * scale)
            ),
            y: Self.cameraCenter(
                levelRun.cameraFollow.focus.y + visibleHeight / 2 - clearance,
                visible: visibleHeight,
                from: map.groundY - clearance,
                to: map.size.height
            )
        )
        roomCamera.position = grid.snappedCenter(
            center,
            visibleSize: CGSize(width: size.width * scale, height: visibleHeight)
        )
        // Ở đây để đổi kích thước lúc đang dừng thì người vẫn khớp lưới mới.
        playerNode.position = grid.snapped(levelRun.playerBody.position)
    }

    /// Phần lùi qua mép phòng để mặt trong của tường nằm trong vùng an toàn, Dynamic Island không che người.
    private static func wallOverscan(safeInset: CGFloat) -> CGFloat {
        max(0, safeInset - tileSize)
    }

    /// Khoảng được nhìn nhỏ hơn khung thì căn giữa.
    private static func cameraCenter(
        _ focus: CGFloat,
        visible: CGFloat,
        from lower: CGFloat,
        to upper: CGFloat
    ) -> CGFloat {
        guard upper - lower > visible else {
            return (lower + upper) / 2
        }

        return min(max(focus, lower + visible / 2), upper - visible / 2)
    }

    // Con của camera không chịu scale của camera, nên HUD dùng thẳng đơn vị pt với gốc ở giữa khung.
    private func updateControls() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        transitionCover.size = size
        input.setLayout(hud.layout(size: size, safeAreaInsets: safeAreaInsets))
    }

    private func updateInputDisplay() {
        // Lúc dừng, cột menu nằm trên chỗ của HP và cụm hướng.
        hud.isHidden = !isRunning
        input.isInteractEnabled = canTravel
        if !canTravel {
            levelRun.hasTravelFailed = false
        }
        hud.render(
            input: input,
            health: levelRun.playerHealth.current,
            maximumHealth: levelRun.playerHealth.maximum,
            parts: levelRun.parts,
            stepCount: levelRun.stepCount,
            showsTravelError: levelRun.hasTravelFailed
        )
    }

    private func buildControls() {
        transitionCover.zPosition = 5
        roomCamera.addChild(transitionCover)
        renderTransition()
        hud.zPosition = 10
        roomCamera.addChild(hud)
        updateInputDisplay()
    }

    private func buildRoom() {
        // Màu tạm tới khi có tranh nền, đủ sáng để thấy chân và viền tối của người.
        backgroundColor = SKColor(red: 24 / 255, green: 58 / 255, blue: 70 / 255, alpha: 1)
        addChild(world)

        addLevelNode()
        renderLevel()
        playerNode.zPosition = 1
        world.addChild(playerNode)
        updatePlayerNode()

        for node in [tracerNode, hitNode] {
            node.zPosition = 2
            world.addChild(node)
        }
        hideTracer()
        partsPopup.zPosition = 3
        world.addChild(partsPopup)
    }

    /// Luôn là con đầu tiên để người và tia bắn cùng lớp vẽ đè lên.
    private func addLevelNode() {
        world.insertChild(levelNode, at: 0)
    }
}
