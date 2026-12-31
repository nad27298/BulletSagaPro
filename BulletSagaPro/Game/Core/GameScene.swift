//
//  GameScene.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

final class GameScene: SKScene {
    private static let tileSize = LevelMap.tileSize
    /// Số ô camera thấy theo chiều dọc, chiều ngang theo tỉ lệ khung.
    private static let visibleHeight = 12 * tileSize
    /// Khoảng từ chân tới đáy khung để nút và ngón tay không che chân: ít nhất 2 ô và 124 pt.
    private static let minFeetClearance = 2 * tileSize
    private static let minFeetClearancePoints: CGFloat = 124

    static let fixedStep: TimeInterval = 1.0 / 60
    private static let maxStepsPerFrame = 4
    private static let snapTolerance: TimeInterval = 0.001
    /// Khoảng cách ngang từ tâm thân tới nòng, dùng tạm khi chưa có hình súng.
    private static let muzzleDistance: CGFloat = 13
    /// Độ cao nòng trên chân, chỉ dùng cho hình.
    private static let muzzleHeight: CGFloat = 13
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
    private let playerNode = SKNode()
    // Nhóm thân, đầu và mắt để nhấp nháy mà không làm mờ chớp nòng.
    private let playerBodyNode = SKNode()
    private let playerHitFlash = HitFlash(size: PlayerBody.size)
    // Tia và dấu trúng tạm, dựng một lần rồi dùng lại.
    private let tracerNode = SKSpriteNode(color: .white, size: CGSize(width: 1, height: 1))
    private let hitNode = SKSpriteNode(color: .orange, size: CGSize(width: 4, height: 4))
    private var tracerRemaining: TimeInterval = 0
    private let muzzleFlash = MuzzleFlash()
    private var lastUpdateTime: TimeInterval?
    private(set) var frameDelta: TimeInterval = 0
    private var accumulatedTime: TimeInterval = 0

    // Không `private` để unit test giả được thao tác chạm.
    var input = GameInput()
    private let hud = GameHUD()
    private let soundPlayer = SoundPlayer()
    /// Tiếng của frame gần nhất. Frame chạy nhiều bước thì mỗi loại chỉ phát một lần.
    private(set) var frameSounds: Set<SoundEffect> = []

    /// Gọi một lần mỗi lượt khi tới cổng, trước `onFinish` và `onTravel`. Tham số là ID ải.
    var onComplete: ((String) -> Void)?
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

    private func handleGateEvent() {
        guard let event = levelRun.gateEvent else {
            return
        }

        levelRun.gateEvent = nil
        switch event {
        case .reached:
            onComplete?(map.id)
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
        playerHitFlash.stop()
        // Frame kế chỉ đặt mốc để thời gian dựng ải không tính vào lượt mới.
        lastUpdateTime = nil
        accumulatedTime = 0
        renderRoom()
        updateInputDisplay()
    }

    private func renderRoom() {
        updatePlayerNode()
        renderLevel()
        muzzleFlash.render()
        playerHitFlash.render()
        updateCamera()
    }

    private func renderLevel() {
        levelNode.render(
            switchDoor: levelRun.switchDoor,
            crawler: levelRun.crawler,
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
            playerHitFlash.stop()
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
        // Chỉ reset mới xóa, pause giữ nguyên hiệu ứng trúng đòn.
        playerHitFlash.stop()
        levelNode.stopEffects()
    }

    private func clearInputAndEffects() {
        input.reset()
        hideTracer()
        muzzleFlash.stop()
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
        // Trước khi bắn để súng luôn thấy vị trí mới nhất của quái.
        let playerFrame = levelRun.playerBody.frame
        levelRun.crawler?.step(
            playerFrame: playerFrame,
            solids: solids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Tăng tuổi trước khi bắn để phát mới bắt đầu ở tuổi 0.
        muzzleFlash.step()
        playerHitFlash.step()
        levelNode.stepEffects()
        if levelRun.stepSwitchDoor() {
            frameSounds.insert(.doorOpen)
        }
        if levelRun.gun.step(isFiring: command.isFiring, firePressed: command.firePressed) {
            fire()
        }
        // Sau khi bắn để quái bị hạ ở bước này không kịp gây hại.
        if let crawler = levelRun.crawler, crawler.isHarmful, crawler.frame.overlaps(levelRun.playerBody.frame) {
            if levelRun.playerHealth.takeHit() {
                playerHitFlash.play()
                frameSounds.insert(.playerHit)
            }
        }
        levelRun.cameraFollow.step(
            position: levelRun.playerBody.position,
            isGrounded: levelRun.playerBody.isGrounded,
            deltaTime: CGFloat(Self.fixedStep)
        )
        levelRun.updateObjectives()
        if levelRun.gateEvent == nil, command.interactPressed, canTravel {
            levelRun.gateEvent = .travel
        }
    }

    private func fire() {
        // Công tắc đứng đầu nên chỉ số 0 là công tắc, còn lại là quái.
        let targets = [map.exitSwitch.rect] + [levelRun.crawler?.frame].compactMap { $0 }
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
                hitCrawler()
            }
        }
        showTracer(for: shot)
        muzzleFlash.play()
        frameSounds.insert(.shoot)
    }

    private func hitCrawler() {
        levelNode.playCrawlerHit()
        frameSounds.insert(.enemyHit)
        guard let frame = levelRun.crawler?.frame, levelRun.crawler?.takeDamage(BasicGun.damage) == true else {
            return
        }

        levelRun.crawler = nil
        levelNode.playCrawlerDefeat(at: CGPoint(x: frame.midX, y: frame.midY))
    }

    private func showTracer(for shot: Shot) {
        // Điểm trúng không xa hơn nòng thì bỏ tia để không vẽ ngược, chỉ còn dấu trúng.
        let length = shot.distance - Self.muzzleDistance
        tracerNode.isHidden = length <= 0
        if length > 0 {
            tracerNode.size.width = length
            tracerNode.position = shot.point(at: Self.muzzleDistance + length / 2)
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

    private func updatePlayerNode() {
        playerNode.position = levelRun.playerBody.position
        playerNode.xScale = CGFloat(levelRun.playerBody.facing)
        playerBodyNode.alpha = levelRun.playerHealth.isBlinkDimmed ? 0.35 : 1
    }

    private func updateCamera() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        // Giới hạn tại đây để đổi kích thước lúc đang dừng vẫn không lộ ra ngoài phòng.
        let scale = Self.visibleHeight / size.height
        roomCamera.setScale(scale)
        let clearance = max(Self.minFeetClearance, Self.minFeetClearancePoints * scale)
        roomCamera.position = CGPoint(
            x: Self.cameraCenter(
                levelRun.cameraFollow.focus.x,
                visible: size.width * scale,
                from: -Self.wallOverscan(safeInset: safeAreaInsets.left * scale),
                to: map.size.width + Self.wallOverscan(safeInset: safeAreaInsets.right * scale)
            ),
            y: Self.cameraCenter(
                levelRun.cameraFollow.focus.y + Self.visibleHeight / 2 - clearance,
                visible: Self.visibleHeight,
                from: map.groundY - clearance,
                to: map.size.height
            )
        )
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
        backgroundColor = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
        addChild(world)

        addLevelNode()
        renderLevel()
        buildPlayer()

        for node in [tracerNode, hitNode] {
            node.zPosition = 2
            world.addChild(node)
        }
        hideTracer()
    }

    /// Luôn là con đầu tiên để người và tia bắn cùng lớp vẽ đè lên.
    private func addLevelNode() {
        world.insertChild(levelNode, at: 0)
    }

    // Gốc của playerNode ở giữa hai bàn chân, hình khớp với PlayerBody.size.
    private func buildPlayer() {
        playerNode.zPosition = 1
        world.addChild(playerNode)
        playerNode.addChild(playerBodyNode)

        let torso = SKShapeNode(rectOf: CGSize(width: PlayerBody.size.width, height: 18), cornerRadius: 4)
        torso.fillColor = SKColor(red: 0.29, green: 0.76, blue: 0.68, alpha: 1)
        torso.strokeColor = .clear
        torso.position = CGPoint(x: 0, y: 9)
        playerBodyNode.addChild(torso)

        let head = SKShapeNode(circleOfRadius: 5)
        head.fillColor = SKColor(red: 1, green: 0.84, blue: 0.65, alpha: 1)
        head.strokeColor = .clear
        head.position = CGPoint(x: 0, y: 21)
        head.zPosition = 1
        playerBodyNode.addChild(head)

        // Mắt lệch về trước, lật theo xScale của playerNode.
        let eye = SKShapeNode(circleOfRadius: 1.2)
        eye.fillColor = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
        eye.strokeColor = .clear
        eye.position = CGPoint(x: 2.5, y: 22)
        eye.zPosition = 2
        playerBodyNode.addChild(eye)

        // Ngoài playerBodyNode để chớp trắng không bị mờ theo nhịp nhấp nháy.
        playerHitFlash.zPosition = 2.2
        playerNode.addChild(playerHitFlash)

        // Con của playerNode nên đi theo người và lật theo hướng súng.
        muzzleFlash.position = CGPoint(x: Self.muzzleDistance, y: Self.muzzleHeight)
        muzzleFlash.zPosition = 2
        playerNode.addChild(muzzleFlash)

        updatePlayerNode()
    }
}
