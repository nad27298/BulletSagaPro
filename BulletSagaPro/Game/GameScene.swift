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
    // Bia thử súng, không cản đường.
    private static let targets = [
        block(x: 34, y: 2, width: 1, height: 1.5),
        block(x: 41, y: 4, width: 1, height: 1.5)
    ]

    /// Hình chữ nhật tính theo ô.
    private static func block(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: x * tileSize, y: y * tileSize, width: width * tileSize, height: height * tileSize)
    }

    static let fixedStep: TimeInterval = 1.0 / 60
    private static let maxStepsPerFrame = 4
    private static let snapTolerance: TimeInterval = 0.001
    private static let buttonSize: CGFloat = 60
    private static let buttonSpacing: CGFloat = 16
    private static let touchPadding: CGFloat = 4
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
    private var shotCount = 0
    private var targetHits = Array(repeating: 0, count: targets.count)
    // Tia và dấu trúng tạm, dựng một lần rồi dùng lại.
    private let tracerNode = SKSpriteNode(color: .white, size: CGSize(width: 1, height: 1))
    private let hitNode = SKSpriteNode(color: .orange, size: CGSize(width: 4, height: 4))
    private var tracerRemaining: TimeInterval = 0
    private let muzzleFlash = MuzzleFlash()
    private var lastUpdateTime: TimeInterval?
    private(set) var frameDelta: TimeInterval = 0
    private var accumulatedTime: TimeInterval = 0
    private(set) var stepCount = 0

    private var input = GameInput()
    private var lastCommand = GameInput.Command()
    private var jumpCount = 0
    private let leftButton = GameScene.makeButton(title: "◀")
    private let rightButton = GameScene.makeButton(title: "▶")
    private let jumpButton = GameScene.makeButton(title: "Nhảy")
    private let fireButton = GameScene.makeButton(title: "Bắn")
    // Dòng trạng thái tạm để kiểm tra input.
    private let inputLabel = SKLabelNode()

    /// Vùng an toàn của khung chơi, tính theo pt.
    var safeAreaInsets = UIEdgeInsets.zero {
        didSet {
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
        updatePlayerNode()
        updateCrawlerNode()
        muzzleFlash.render()
        playerHitFlash.render()
        crawlerNode.hitFlash.render()
        defeatBurst.render()
        updateCamera()
        updateInputDisplay()
    }

    private func advanceSimulation(by delta: TimeInterval) {
        // Frame 60 Hz dao động quanh một bước, làm tròn để không xen kẽ 0 và 2 bước.
        let isNearStep = abs(delta - Self.fixedStep) < Self.snapTolerance
        accumulatedTime += isNearStep ? Self.fixedStep : delta

        var stepsThisFrame = 0
        while accumulatedTime >= Self.fixedStep,
              stepsThisFrame < Self.maxStepsPerFrame,
              !playerHealth.isDepleted {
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
        shotCount = 0
        jumpCount = 0
        targetHits = Array(repeating: 0, count: Self.targets.count)
        clearInputAndEffects()
        // Chỉ reset mới xóa, pause giữ nguyên hiệu ứng trúng đòn.
        playerHitFlash.stop()
        crawlerNode.hitFlash.stop()
        defeatBurst.stop()
    }

    private func clearInputAndEffects() {
        input.reset()
        lastCommand = GameInput.Command()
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

    private func step() {
        stepCount += 1
        playerHealth.step()
        lastCommand = input.consumeStep()
        if lastCommand.jumpPressed {
            jumpCount += 1
        }
        playerBody.step(
            direction: lastCommand.direction,
            jumpPressed: lastCommand.jumpPressed,
            solids: Self.solids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Trước khi bắn để súng luôn thấy vị trí mới nhất của quái.
        crawler?.step(
            playerFrame: playerBody.frame,
            solids: Self.solids,
            deltaTime: CGFloat(Self.fixedStep)
        )
        // Tăng tuổi trước khi bắn để phát mới bắt đầu ở tuổi 0.
        muzzleFlash.step()
        playerHitFlash.step()
        crawlerNode.hitFlash.step()
        defeatBurst.step()
        if gun.step(isFiring: lastCommand.isFiring, firePressed: lastCommand.firePressed) {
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
    }

    /// Chỉ chạm mép không tính là chồng nhau.
    private static func overlaps(_ first: CGRect, _ second: CGRect) -> Bool {
        first.minX < second.maxX && first.maxX > second.minX
            && first.minY < second.maxY && first.maxY > second.minY
    }

    private func fire() {
        // Quái nối sau bia nên chỉ số từ `Self.targets.count` là quái.
        let targets = Self.targets + [crawler?.frame].compactMap { $0 }
        let shot = BasicGun.shoot(
            from: playerBody.position,
            facing: playerBody.facing,
            solids: Self.solids,
            targets: targets
        )
        shotCount += 1
        if case .target(let index) = shot.hit {
            if index < Self.targets.count {
                targetHits[index] += 1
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

    private func updateCamera() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        // Giới hạn tại đây để đổi kích thước lúc đang dừng vẫn không lộ ra ngoài phòng.
        let scale = Self.visibleHeight / size.height
        roomCamera.setScale(scale)
        roomCamera.position = CGPoint(
            x: Self.cameraCenter(
                cameraFollow.focus.x,
                visible: size.width * scale,
                room: Self.roomSize.width
            ),
            y: Self.cameraCenter(
                cameraFollow.focus.y,
                visible: Self.visibleHeight,
                room: Self.roomSize.height
            )
        )
    }

    /// Phòng nhỏ hơn khung nhìn thì căn giữa.
    private static func cameraCenter(_ focus: CGFloat, visible: CGFloat, room: CGFloat) -> CGFloat {
        guard room > visible else {
            return room / 2
        }

        return min(max(focus, visible / 2), room - visible / 2)
    }

    // Con của camera không chịu scale của camera, nên HUD dùng thẳng đơn vị pt với gốc ở giữa khung.
    private func updateControls() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        let half = Self.buttonSize / 2
        let step = Self.buttonSize + Self.buttonSpacing
        let left = -size.width / 2 + safeAreaInsets.left + Self.buttonSpacing + half
        let right = size.width / 2 - safeAreaInsets.right - Self.buttonSpacing - half
        let bottom = -size.height / 2 + safeAreaInsets.bottom + Self.buttonSpacing + half
        let top = size.height / 2 - safeAreaInsets.top - Self.buttonSpacing

        leftButton.position = CGPoint(x: left, y: bottom)
        rightButton.position = CGPoint(x: left + step, y: bottom)
        fireButton.position = CGPoint(x: right, y: bottom)
        jumpButton.position = CGPoint(x: right, y: bottom + step)
        inputLabel.position = CGPoint(x: left - half, y: top)

        input.setLayout(GameInput.Layout(
            moveZone: touchZone(of: leftButton).union(touchZone(of: rightButton)),
            jumpZone: touchZone(of: jumpButton),
            fireZone: touchZone(of: fireButton)
        ))
    }

    private func touchZone(of button: SKNode) -> CGRect {
        let side = Self.buttonSize + 2 * Self.touchPadding
        return CGRect(
            x: button.position.x - side / 2,
            y: button.position.y - side / 2,
            width: side,
            height: side
        )
    }

    private func updateInputDisplay() {
        leftButton.alpha = buttonAlpha(isHeld: input.direction < 0)
        rightButton.alpha = buttonAlpha(isHeld: input.direction > 0)
        jumpButton.alpha = buttonAlpha(isHeld: input.isJumpHeld)
        fireButton.alpha = buttonAlpha(isHeld: input.isFireHeld)

        let direction = ["Trái", "Đứng", "Phải"][lastCommand.direction + 1]
        let fire = lastCommand.isFiring ? "Bắn" : "Không bắn"
        let hits = targetHits.map(String.init).joined(separator: "/")
        let crawlerHealth = crawler?.health ?? 0
        let health = "HP \(playerHealth.current)" + (playerHealth.isInvulnerable ? " miễn" : "")
        let text = "\(health) · \(direction) · \(fire) · Nhảy \(jumpCount) · Phát \(shotCount) · Trúng \(hits) · Quái \(crawlerHealth)"
        if inputLabel.attributedText?.string != text {
            inputLabel.attributedText = Self.makeTitle(text)
        }
    }

    private func buttonAlpha(isHeld: Bool) -> CGFloat {
        isHeld ? 1 : 0.4
    }

    private func buildControls() {
        inputLabel.horizontalAlignmentMode = .left
        inputLabel.verticalAlignmentMode = .top
        for node in [leftButton, rightButton, jumpButton, fireButton, inputLabel] {
            node.zPosition = 10
            roomCamera.addChild(node)
        }
        updateInputDisplay()
    }

    private static func makeButton(title: String) -> SKNode {
        let button = SKShapeNode(
            rectOf: CGSize(width: buttonSize, height: buttonSize),
            cornerRadius: 12
        )
        button.fillColor = SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1)
        button.strokeColor = .white

        let label = SKLabelNode(attributedText: makeTitle(title))
        label.verticalAlignmentMode = .center
        label.zPosition = 1
        button.addChild(label)
        return button
    }

    private static func makeTitle(_ text: String) -> NSAttributedString {
        NSAttributedString(string: text, attributes: [
            .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: UIColor.white
        ])
    }

    private func buildRoom() {
        backgroundColor = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
        addChild(world)

        for rect in Self.solids {
            world.addChild(Self.makeBlock(rect))
        }

        for (index, rect) in Self.targets.enumerated() {
            world.addChild(Self.makeTarget(rect, number: index + 1))
        }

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

    private static func makeTarget(_ rect: CGRect, number: Int) -> SKNode {
        let target = SKShapeNode(rect: rect)
        target.fillColor = SKColor(red: 0.62, green: 0.25, blue: 0.22, alpha: 1)
        target.strokeColor = .white
        target.lineWidth = 1
        target.zPosition = 0.25

        let label = SKLabelNode(attributedText: makeTitle("\(number)"))
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: rect.midX, y: rect.midY)
        label.zPosition = 0.25
        label.setScale(0.6)
        target.addChild(label)
        return target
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
