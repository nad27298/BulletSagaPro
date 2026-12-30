//
//  GameScene.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit

final class GameScene: SKScene {
    private static let tileSize: CGFloat = 16
    static let roomSize = CGSize(width: 64 * tileSize, height: 14 * tileSize)
    /// Số ô camera thấy theo chiều dọc, chiều ngang theo tỉ lệ khung.
    private static let visibleHeight = 12 * tileSize
    private static let groundHeight = 2 * tileSize
    /// Khoảng từ chân tới đáy khung để nút và ngón tay không che chân: ít nhất 2 ô và 124 pt.
    private static let minFeetClearance = 2 * tileSize
    private static let minFeetClearancePoints: CGFloat = 124
    /// Phần sàn và tường vẽ thêm ngoài phòng, chỉ để nhìn khi camera lùi qua mép.
    private static let outerExtension = 12 * tileSize
    // Sàn, hai tường và các bục của phòng thử camera.
    private static let solids = [
        CGRect(x: 0, y: 0, width: roomSize.width, height: groundHeight),
        CGRect(x: 0, y: groundHeight, width: tileSize, height: roomSize.height - groundHeight),
        CGRect(
            x: roomSize.width - tileSize,
            y: groundHeight,
            width: tileSize,
            height: roomSize.height - groundHeight
        ),
        block(x: 10, y: 2, width: 5, height: 2),
        block(x: 28, y: 2, width: 5, height: 2),
        block(x: 36, y: 2, width: 6, height: 2),
        block(x: 48, y: 2, width: 5, height: 2),
        block(x: 55, y: 2, width: 5, height: 4)
    ]
    // Ngang đường đạn khi đứng trên bục x = 36…42, đứng dưới đất bắn không tới. Không cản đường.
    private static let switchRect = block(x: 46, y: 4.5, width: 1, height: 1)
    // Cửa đứng trên khối x = 48…53 và cao tới trần, chỉ cản khi đang đóng.
    private static let doorRect = block(x: 51, y: 4, width: 1, height: 10)
    // Đứng ở x = 6 thì cửa ngoài khung nhìn, đèn báo này vẫn nằm trong khung ở cửa sổ gần vuông.
    private static let doorSignPoint = CGPoint(x: 12 * tileSize, y: 8 * tileSize)
    /// Gồm cả hố bên phải khối cuối vì rơi xuống đó không nhảy lên lại được.
    private static let goalRect = block(x: 59, y: 2, width: 4, height: 12)
    /// Chân cột đèn đích, đứng trên khối x = 55…60.
    private static let goalLampBase = CGPoint(x: 59.5 * tileSize, y: 6 * tileSize)
    private static let goalLampHeight: CGFloat = 24

    /// Hình chữ nhật tính theo ô.
    private static func block(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: x * tileSize, y: y * tileSize, width: width * tileSize, height: height * tileSize)
    }

    static let fixedStep: TimeInterval = 1.0 / 60
    private static let maxStepsPerFrame = 4
    private static let snapTolerance: TimeInterval = 0.001
    /// Khoảng cách ngang từ tâm thân tới nòng, dùng tạm khi chưa có hình súng.
    private static let muzzleDistance: CGFloat = 13
    /// Độ cao nòng trên chân, chỉ dùng cho hình.
    private static let muzzleHeight: CGFloat = 13
    private static let tracerDuration: TimeInterval = 0.05
    private static let spawnPoint = CGPoint(x: 3 * tileSize, y: groundHeight)

    private let world = SKNode()
    private let roomCamera = SKCameraNode()
    private let playerNode = SKNode()
    // Nhóm thân, đầu và mắt để nhấp nháy mà không làm mờ chớp nòng.
    private let playerBodyNode = SKNode()
    private let playerHitFlash = HitFlash(size: PlayerBody.size)
    private var playerBody = PlayerBody(position: GameScene.spawnPoint)
    private var playerHealth = PlayerHealth()
    private lazy var cameraFollow = CameraFollow(position: playerBody.position)
    /// `nil` khi đã bị loại.
    private var crawler: Crawler? = GameScene.makeCrawler()
    private let crawlerNode = CrawlerNode()
    private let defeatBurst = DefeatBurst()
    private var gun = BasicGun()
    private var switchDoor = SwitchDoor()
    private let switchDoorNode = SwitchDoorNode(
        switchRect: GameScene.switchRect,
        doorRect: GameScene.doorRect,
        floorY: GameScene.groundHeight,
        signPoint: GameScene.doorSignPoint
    )
    private var isFinished = false
    // Vòng rỗng khi chưa tới, đĩa đặc khi tới.
    private let goalLamp = SKShapeNode(circleOfRadius: 5)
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

    /// Gọi đúng một lần khi tới đích, sau khi scene đã tự dừng. Tham số là số bước của lượt.
    var onFinish: ((Int) -> Void)?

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

        if isFinished {
            isRunning = false
            onFinish?(stepCount)
        }
    }

    /// Chơi lại từ đầu sau khi tới đích. Phòng vẫn dừng tới khi `isRunning` được bật.
    func restart() {
        resetRoom()
        // Cập nhật node ngay, không chờ `update(_:)` kế tiếp mới bỏ hình của lượt cũ.
        renderRoom()
    }

    private func renderRoom() {
        updatePlayerNode()
        updateCrawlerNode()
        switchDoorNode.render(switchDoor)
        updateGoalLamp()
        muzzleFlash.render()
        playerHitFlash.render()
        crawlerNode.hitFlash.render()
        defeatBurst.render()
        updateCamera()
    }

    private func advanceSimulation(by delta: TimeInterval) {
        // Frame 60 Hz dao động quanh một bước, làm tròn để không xen kẽ 0 và 2 bước.
        let isNearStep = abs(delta - Self.fixedStep) < Self.snapTolerance
        accumulatedTime += isNearStep ? Self.fixedStep : delta

        var stepsThisFrame = 0
        while accumulatedTime >= Self.fixedStep,
              stepsThisFrame < Self.maxStepsPerFrame,
              !playerHealth.isDepleted,
              !isFinished {
            step()
            accumulatedTime -= Self.fixedStep
            stepsThisFrame += 1
        }

        // Bỏ các bước còn lại của frame để phòng mới bắt đầu từ đúng trạng thái đầu.
        if playerHealth.isDepleted {
            resetRoom()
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
        playerBody = PlayerBody(position: Self.spawnPoint)
        playerHealth = PlayerHealth()
        crawler = Self.makeCrawler()
        gun = BasicGun()
        cameraFollow = CameraFollow(position: Self.spawnPoint)
        stepCount = 0
        isFinished = false
        switchDoor = SwitchDoor()
        clearInputAndEffects()
        // Chỉ reset mới xóa, pause giữ nguyên hiệu ứng trúng đòn.
        playerHitFlash.stop()
        crawlerNode.hitFlash.stop()
        defeatBurst.stop()
    }

    private func clearInputAndEffects() {
        input.reset()
        hideTracer()
        muzzleFlash.stop()
    }

    private static func makeCrawler() -> Crawler {
        Crawler(
            patrolMinX: 19 * tileSize,
            patrolMaxX: 25 * tileSize,
            floorY: groundHeight
        )
    }

    /// Vật cản hiện tại cho người, quái và đạn.
    private var activeSolids: [CGRect] {
        switchDoor.isOpen ? Self.solids : Self.solids + [Self.doorRect]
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
        crawlerNode.hitFlash.step()
        defeatBurst.step()
        switchDoor.step()
        if gun.step(isFiring: command.isFiring, firePressed: command.firePressed) {
            fire()
        }
        // Sau khi bắn để quái bị hạ ở bước này không kịp gây hại.
        if let crawler, crawler.isHarmful, Self.overlaps(crawler.frame, playerBody.frame) {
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
        if playerBody.isGrounded, Self.overlaps(playerBody.frame, Self.goalRect) {
            isFinished = true
        }
    }

    /// Chỉ chạm mép không tính là chồng nhau.
    private static func overlaps(_ first: CGRect, _ second: CGRect) -> Bool {
        first.minX < second.maxX && first.maxX > second.minX
            && first.minY < second.maxY && first.maxY > second.minY
    }

    private func fire() {
        // Công tắc đứng đầu nên chỉ số 0 là công tắc, còn lại là quái.
        let targets = [Self.switchRect] + [crawler?.frame].compactMap { $0 }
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
        crawlerNode.hitFlash.play()
        guard let frame = crawler?.frame, crawler?.takeDamage(BasicGun.damage) == true else {
            return
        }

        crawler = nil
        defeatBurst.play(at: CGPoint(x: frame.midX, y: frame.midY))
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

    private func updateCrawlerNode() {
        crawlerNode.isHidden = crawler == nil
        if let crawler {
            crawlerNode.render(crawler)
        }
    }

    private func updateGoalLamp() {
        goalLamp.fillColor = isFinished ? goalLamp.strokeColor : backgroundColor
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
                to: Self.roomSize.width + Self.wallOverscan(safeInset: safeAreaInsets.right * scale)
            ),
            y: Self.cameraCenter(
                cameraFollow.focus.y + Self.visibleHeight / 2 - clearance,
                visible: Self.visibleHeight,
                from: Self.groundHeight - clearance,
                to: Self.roomSize.height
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
        hud.render(input: input, health: playerHealth.current, stepCount: stepCount)
    }

    private func buildControls() {
        hud.zPosition = 10
        roomCamera.addChild(hud)
        updateInputDisplay()
    }

    private func buildRoom() {
        backgroundColor = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
        addChild(world)

        for rect in Self.solids {
            world.addChild(Self.makeBlock(Self.drawnRect(for: rect)))
        }

        // Trên địa hình vì cửa đứng trên khối, dưới người chơi.
        switchDoorNode.zPosition = 0.25
        switchDoorNode.render(switchDoor)
        world.addChild(switchDoorNode)

        buildGoalLamp()

        // Dưới tường để dáng lùi lấy đà và lao không vẽ đè lên bục.
        crawlerNode.zPosition = -0.5
        updateCrawlerNode()
        world.addChild(crawlerNode)

        defeatBurst.zPosition = 2
        world.addChild(defeatBurst)

        buildPlayer()

        for node in [tracerNode, hitNode] {
            node.zPosition = 2
            world.addChild(node)
        }
        hideTracer()
    }

    /// Đèn đích bằng hình khối tạm, không cản đường.
    private func buildGoalLamp() {
        let post = SKSpriteNode(
            color: SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1),
            size: CGSize(width: 3, height: Self.goalLampHeight)
        )
        post.position = CGPoint(x: Self.goalLampBase.x, y: Self.goalLampBase.y + Self.goalLampHeight / 2)
        post.zPosition = 0.25
        world.addChild(post)

        goalLamp.position = CGPoint(x: Self.goalLampBase.x, y: Self.goalLampBase.y + Self.goalLampHeight)
        goalLamp.strokeColor = SKColor(red: 1, green: 0.72, blue: 0.25, alpha: 1)
        goalLamp.lineWidth = 1.5
        goalLamp.zPosition = 0.35
        world.addChild(goalLamp)
        updateGoalLamp()
    }

    /// Kéo dài khối chạm mép trái, phải hoặc đáy phòng ra ngoài. Va chạm vẫn dùng khối gốc.
    private static func drawnRect(for rect: CGRect) -> CGRect {
        let left = rect.minX <= 0 ? outerExtension : 0
        let right = rect.maxX >= roomSize.width ? outerExtension : 0
        let bottom = rect.minY <= 0 ? outerExtension : 0
        return CGRect(
            x: rect.minX - left,
            y: rect.minY - bottom,
            width: rect.width + left + right,
            height: rect.height + bottom
        )
    }

    private static func makeBlock(_ rect: CGRect) -> SKNode {
        let block = SKShapeNode(rect: rect)
        block.fillColor = SKColor(red: 0.17, green: 0.23, blue: 0.29, alpha: 1)
        block.strokeColor = SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1)
        block.lineWidth = 1
        return block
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
