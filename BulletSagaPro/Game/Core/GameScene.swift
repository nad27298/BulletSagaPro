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

    /// Việc ở cổng xử lý sau khi mô phỏng xong frame.
    private enum GateEvent {
        case reached
        case travel
    }

    private var map: LevelMap
    /// Đích của cổng, `nil` khi đây là ải cuối hiện có.
    private var nextLevelID: String?
    /// Hình của ải hiện tại, thay cả node khi đổi ải.
    private var levelNode: LevelNode
    private let world = SKNode()
    private let roomCamera = SKCameraNode()
    private let playerNode = SKNode()
    // Nhóm thân, đầu và mắt để nhấp nháy mà không làm mờ chớp nòng.
    private let playerBodyNode = SKNode()
    private let playerHitFlash = HitFlash(size: PlayerBody.size)
    private var playerBody: PlayerBody
    private var playerHealth = PlayerHealth()
    private lazy var cameraFollow = CameraFollow(position: playerBody.position)
    /// `nil` khi đã bị loại.
    private var crawler: Crawler?
    private var gun = BasicGun()
    private var switchDoor = SwitchDoor()
    /// Đã chạm đất trong vùng cổng ở lượt này, giữ nguyên khi rời cổng.
    private var hasReachedGate = false
    private var gateEvent: GateEvent?
    /// Lần sang ải gần nhất bị lỗi, bỏ khi rời vùng cổng.
    private var hasTravelFailed = false
    // Tia và dấu trúng tạm, dựng một lần rồi dùng lại.
    private let tracerNode = SKSpriteNode(color: .white, size: CGSize(width: 1, height: 1))
    private let hitNode = SKSpriteNode(color: .orange, size: CGSize(width: 4, height: 4))
    private var tracerRemaining: TimeInterval = 0
    private let muzzleFlash = MuzzleFlash()
    private var lastUpdateTime: TimeInterval?
    private(set) var frameDelta: TimeInterval = 0
    private var accumulatedTime: TimeInterval = 0
    /// Số bước của lượt hiện tại, cũng là thời gian chơi. Về 0 khi chơi lại, đứng yên khi pause.
    private var stepCount = 0

    private var input = GameInput()
    private let hud = GameHUD()

    /// Gọi một lần mỗi lượt khi tới cổng, trước `onFinish` và `onTravel`. Tham số là ID ải.
    var onComplete: ((String) -> Void)?
    /// Gọi khi tới cổng của ải cuối hiện có, sau khi scene đã tự dừng. Tham số là số bước của lượt.
    var onFinish: ((Int) -> Void)?
    /// Gọi một lần khi hết HP, sau khi scene đã tự dừng. Phòng giữ nguyên tới khi `restart()` hoặc `enter(_:)`.
    var onDeplete: (() -> Void)?
    /// Gọi khi chạm Tương tác ở cổng. Trả về map đã kiểm tra của ải có ID này, `nil` thì ở lại ải cũ.
    var onTravel: ((String) -> LevelMap?)?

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
            lastUpdateTime = nil
            frameDelta = 0
            accumulatedTime = 0
            playerBody.clearBufferedJump()
            gun.clearBufferedPress()
            clearInputAndEffects()
            updateInputDisplay()
            isPaused = !isRunning
        }
    }

    var levelID: String {
        map.id
    }

    /// `map` phải là map đã kiểm tra từ `LevelCatalog`.
    init(map: LevelMap) {
        self.map = map
        nextLevelID = LevelCatalog.nextLevelID(after: map.id)
        levelNode = LevelNode(map: map)
        playerBody = PlayerBody(position: map.spawnPoint)
        crawler = Self.makeCrawler(in: map)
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
        // Trừ trước khi mô phỏng để tia của phát mới luôn hiện ít nhất một frame.
        updateTracer(by: frameDelta)
        advanceSimulation(by: frameDelta)
        renderRoom()
        updateInputDisplay()

        if playerHealth.isDepleted {
            isRunning = false
            onDeplete?()
            return
        }

        handleGateEvent()
    }

    /// Đưa ải hiện tại về đầu lượt. Phòng vẫn dừng tới khi `isRunning` được bật.
    func restart() {
        resetRoom()
        // Cập nhật node ngay, không chờ `update(_:)` kế tiếp mới bỏ hình của lượt cũ.
        renderRoom()
    }

    private func handleGateEvent() {
        guard let event = gateEvent else {
            return
        }

        gateEvent = nil
        switch event {
        case .reached:
            onComplete?(map.id)
            if nextLevelID == nil {
                isRunning = false
                onFinish?(stepCount)
            }
        case .travel:
            travel()
        }
    }

    /// Sang ải kế ngay trong frame này. Đích lỗi thì giữ nguyên ải cũ và lượt đang chơi.
    private func travel() {
        guard let nextLevelID, let nextMap = onTravel?(nextLevelID) else {
            hasTravelFailed = true
            updateInputDisplay()
            return
        }

        enter(nextMap)
    }

    /// Thay ải trong cùng scene và đặt về đầu lượt, không đổi `isRunning`. `newMap` phải là map đã kiểm tra.
    func enter(_ newMap: LevelMap) {
        levelNode.removeFromParent()
        map = newMap
        nextLevelID = LevelCatalog.nextLevelID(after: newMap.id)
        levelNode = LevelNode(map: newMap)
        addLevelNode()

        resetRoom()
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
        levelNode.render(switchDoor: switchDoor, crawler: crawler, isGoalLit: hasReachedGate)
    }

    private func advanceSimulation(by delta: TimeInterval) {
        // Frame 60 Hz dao động quanh một bước, làm tròn để không xen kẽ 0 và 2 bước.
        let isNearStep = abs(delta - Self.fixedStep) < Self.snapTolerance
        accumulatedTime += isNearStep ? Self.fixedStep : delta

        var stepsThisFrame = 0
        while accumulatedTime >= Self.fixedStep,
              stepsThisFrame < Self.maxStepsPerFrame,
              !playerHealth.isDepleted,
              gateEvent == nil {
            step()
            accumulatedTime -= Self.fixedStep
            stepsThisFrame += 1
        }

        // Bỏ các bước còn lại của frame. Hết HP được ưu tiên khi chạm cổng ở cùng bước.
        if playerHealth.isDepleted {
            gateEvent = nil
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

    /// Đưa phòng về trạng thái lúc mở app. Ngón đang giữ phải chạm lại.
    private func resetRoom() {
        playerBody = PlayerBody(position: map.spawnPoint)
        playerHealth = PlayerHealth()
        crawler = Self.makeCrawler(in: map)
        gun = BasicGun()
        cameraFollow = CameraFollow(position: map.spawnPoint)
        stepCount = 0
        hasReachedGate = false
        gateEvent = nil
        hasTravelFailed = false
        switchDoor = SwitchDoor()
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

    private static func makeCrawler(in map: LevelMap) -> Crawler {
        Crawler(
            patrolMinX: map.crawler.patrolMinX,
            patrolMaxX: map.crawler.patrolMaxX,
            floorY: map.groundY
        )
    }

    /// Vật cản hiện tại cho người, quái và đạn.
    private var activeSolids: [CGRect] {
        switchDoor.isOpen ? map.solids : map.solids + [map.door.rect]
    }

    /// Đã tới cổng, còn ải kế và đang đứng trong vùng cổng.
    private var canTravel: Bool {
        hasReachedGate && nextLevelID != nil && playerBody.frame.overlaps(map.gate.rect)
    }

    private func step() {
        stepCount += 1
        playerHealth.step()
        let command = input.consumeStep()
        playerBody.step(
            direction: command.direction,
            jumpPressed: command.jumpPressed,
            solids: activeSolids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Trước khi bắn để súng luôn thấy vị trí mới nhất của quái.
        crawler?.step(
            playerFrame: playerBody.frame,
            solids: activeSolids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Tăng tuổi trước khi bắn để phát mới bắt đầu ở tuổi 0.
        muzzleFlash.step()
        playerHitFlash.step()
        levelNode.stepEffects()
        switchDoor.step()
        if gun.step(isFiring: command.isFiring, firePressed: command.firePressed) {
            fire()
        }
        // Sau khi bắn để quái bị hạ ở bước này không kịp gây hại.
        if let crawler, crawler.isHarmful, crawler.frame.overlaps(playerBody.frame) {
            if playerHealth.takeHit() {
                playerHitFlash.play()
            }
        }
        cameraFollow.step(
            position: playerBody.position,
            isGrounded: playerBody.isGrounded,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Chờ chạm đất để lượt không kết thúc khi người đang lơ lửng.
        if !hasReachedGate, playerBody.isGrounded, playerBody.frame.overlaps(map.gate.rect) {
            hasReachedGate = true
            gateEvent = .reached
        } else if command.interactPressed, canTravel {
            gateEvent = .travel
        }
    }

    private func fire() {
        // Công tắc đứng đầu nên chỉ số 0 là công tắc, còn lại là quái.
        let targets = [map.exitSwitch.rect] + [crawler?.frame].compactMap { $0 }
        let shot = BasicGun.shoot(
            from: playerBody.position,
            facing: playerBody.facing,
            solids: activeSolids,
            targets: targets
        )
        if case .target(let index) = shot.hit {
            if index == 0 {
                switchDoor.activate()
            } else {
                hitCrawler()
            }
        }
        showTracer(for: shot)
        muzzleFlash.play()
    }

    private func hitCrawler() {
        levelNode.playCrawlerHit()
        guard let frame = crawler?.frame, crawler?.takeDamage(BasicGun.damage) == true else {
            return
        }

        crawler = nil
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
        playerNode.position = playerBody.position
        playerNode.xScale = CGFloat(playerBody.facing)
        playerBodyNode.alpha = playerHealth.isBlinkDimmed ? 0.35 : 1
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
                cameraFollow.focus.x,
                visible: size.width * scale,
                from: -Self.wallOverscan(safeInset: safeAreaInsets.left * scale),
                to: map.size.width + Self.wallOverscan(safeInset: safeAreaInsets.right * scale)
            ),
            y: Self.cameraCenter(
                cameraFollow.focus.y + Self.visibleHeight / 2 - clearance,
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

        input.setLayout(hud.layout(size: size, safeAreaInsets: safeAreaInsets))
    }

    private func updateInputDisplay() {
        // Lúc dừng, cột menu nằm trên chỗ của HP và cụm hướng.
        hud.isHidden = !isRunning
        input.isInteractEnabled = canTravel
        if !canTravel {
            hasTravelFailed = false
        }
        hud.render(
            input: input,
            health: playerHealth.current,
            stepCount: stepCount,
            showsTravelError: hasTravelFailed
        )
    }

    private func buildControls() {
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
