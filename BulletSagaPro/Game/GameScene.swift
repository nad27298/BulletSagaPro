import SpriteKit

final class GameScene: SKScene {
    static let roomSize = CGSize(width: 320, height: 12 * 16)
    static let fixedStep: TimeInterval = 1.0 / 60
    private static let maxStepsPerFrame = 4
    private static let snapTolerance: TimeInterval = 0.001

    private let world = SKNode()
    private let roomCamera = SKCameraNode()
    private var lastUpdateTime: TimeInterval?
    private(set) var frameDelta: TimeInterval = 0
    private var accumulatedTime: TimeInterval = 0
    private(set) var stepCount = 0

    // SpriteView(isPaused:) chỉ có tác dụng lúc tạo SKView, nên scene tự giữ trạng thái dừng.
    var isRunning = false {
        didSet {
            lastUpdateTime = nil
            frameDelta = 0
            accumulatedTime = 0
            isPaused = !isRunning
        }
    }

    override func didMove(to view: SKView) {
        if world.parent == nil {
            buildRoom()
            addChild(roomCamera)
            camera = roomCamera
        }
        updateCamera()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        updateCamera()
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
        advanceSimulation(by: frameDelta)
    }

    private func advanceSimulation(by delta: TimeInterval) {
        // Frame 60 Hz dao động quanh một bước, làm tròn để không xen kẽ 0 và 2 bước.
        let isNearStep = abs(delta - Self.fixedStep) < Self.snapTolerance
        accumulatedTime += isNearStep ? Self.fixedStep : delta

        var stepsThisFrame = 0
        while accumulatedTime >= Self.fixedStep, stepsThisFrame < Self.maxStepsPerFrame {
            step()
            accumulatedTime -= Self.fixedStep
            stepsThisFrame += 1
        }

        // Giật dài: bỏ các bước quá hạn, chỉ giữ phần lẻ chưa đủ một bước.
        if accumulatedTime >= Self.fixedStep {
            accumulatedTime.formTruncatingRemainder(dividingBy: Self.fixedStep)
        }
    }

    private func step() {
        stepCount += 1
    }

    private func updateCamera() {
        guard size.width > 0, size.height > 0 else {
            return
        }

        roomCamera.position = world.position
        roomCamera.setScale(Self.roomSize.height / size.height)
    }

    private func buildRoom() {
        backgroundColor = SKColor(red: 0.08, green: 0.11, blue: 0.15, alpha: 1)
        world.position = CGPoint(x: Self.roomSize.width / 2, y: Self.roomSize.height / 2)
        addChild(world)

        let floor = SKShapeNode(rectOf: CGSize(width: 288, height: 160), cornerRadius: 8)
        floor.fillColor = SKColor(red: 0.17, green: 0.23, blue: 0.29, alpha: 1)
        floor.strokeColor = SKColor(red: 0.36, green: 0.46, blue: 0.54, alpha: 1)
        floor.lineWidth = 2
        world.addChild(floor)

        let player = SKShapeNode(rectOf: CGSize(width: 16, height: 18), cornerRadius: 4)
        player.fillColor = SKColor(red: 0.29, green: 0.76, blue: 0.68, alpha: 1)
        player.strokeColor = .clear
        player.zPosition = 1
        world.addChild(player)

        let head = SKShapeNode(circleOfRadius: 5)
        head.fillColor = SKColor(red: 1, green: 0.84, blue: 0.65, alpha: 1)
        head.strokeColor = .clear
        head.position = CGPoint(x: 0, y: 12)
        head.zPosition = 1
        player.addChild(head)
    }
}
