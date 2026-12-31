//
//  ContentView.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import OSLog
import SpriteKit
import SwiftUI

struct ContentView: View {
    private enum SessionState: Equatable {
        case home
        case playing
        case paused
        case outOfHealth
        case finished(steps: Int)
    }

    /// Lớp nằm trên màn của `SessionState`. Đóng lớp là về đúng nơi đã mở.
    private enum Panel {
        case audio
        case leave
        case restart
        case map
    }

    @Environment(\.scenePhase) private var scenePhase
    @Binding private var progress: PlayerProgress
    @State private var gameScene: GameScene?
    /// Khác `nil` khi map không dựng được, lúc đó không có scene.
    @State private var loadErrorMessage: String?
    @State private var sessionState = SessionState.home
    /// Luôn `nil` khi đang chơi.
    @State private var panel: Panel?
    /// Ải đang xem trên Bản đồ. Giữ ở đây vì xoay dọc sẽ gỡ menu khỏi cây view.
    @State private var mapLevelID: String?
    /// Lỗi của lần vào ải gần nhất, bỏ khi đổi màn hoặc chọn ải khác.
    @State private var startErrorMessage: String?

    init(progress: Binding<PlayerProgress>) {
        _progress = progress
    }

    var body: some View {
        GeometryReader { container in
            GeometryReader { viewport in
                let size = viewport.size
                let isLandscape = size.height > 0 && size.width > size.height
                let canPlay = scenePhase == .active && isLandscape
                let isRunning = canPlay && sessionState == .playing
                let hudInsets = makeHUDInsets(container: container, viewport: viewport)

                ZStack {
                    Color.black
                    if let gameScene {
                        SpriteView(scene: gameScene)
                            .allowsHitTesting(isRunning)
                            // Hết HP thì cảnh mất màu như bị cắt điện.
                            .saturation(sessionState == .outOfHealth ? 0 : 1)
                    }

                    if !isLandscape {
                        Color.black
                        Text("Xoay máy sang ngang hoặc mở rộng cửa sổ để chơi.")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .padding(container.safeAreaInsets)
                    } else if let loadErrorMessage {
                        Text(loadErrorMessage)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .padding(container.safeAreaInsets)
                    } else if isRunning {
                        pauseButton
                            .padding(.top, GameHUD.topMargin(safeInset: hudInsets.top))
                            .padding(.trailing, GameHUD.sideMargin(safeInset: hudInsets.trailing))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    } else if let gameScene, sessionState != .playing {
                        menu(
                            scene: gameScene,
                            layout: MenuLayout(size: size, safeArea: hudInsets),
                            canPlay: canPlay
                        )
                        .transition(
                            .modifier(active: MenuFade(isHidden: true), identity: MenuFade(isHidden: false))
                        )
                        // Giữ lớp phủ trên SpriteView trong lúc mờ dần, nếu không nó bị xếp ra sau.
                        .zIndex(1)
                    }
                }
                .onChange(of: canPlay, initial: true) { _, canPlay in
                    updateSession(canPlay: canPlay, safeAreaInsets: hudInsets)
                }
                .onChange(of: hudInsets) { _, insets in
                    gameScene?.safeAreaInsets = uiEdgeInsets(insets)
                }
            }
            .ignoresSafeArea()
        }
    }

    private var pauseButton: some View {
        Button {
            pause()
        } label: {
            Label("Tạm dừng", systemImage: "pause.fill")
                .labelStyle(.iconOnly)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(.black.opacity(0.55), in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(.white.opacity(0.45), lineWidth: 1.5)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func menu(scene: GameScene, layout: MenuLayout, canPlay: Bool) -> some View {
        let levelLabel = LevelCatalog.label(for: scene.levelID)
        let hasCheckpoint = scene.hasCheckpoint

        if let panel {
            switch panel {
            case .audio:
                AudioPanel(layout: layout) {
                    show(nil)
                }
            case .leave:
                MenuColumn(
                    layout: layout,
                    eyebrow: hasCheckpoint ? "\(levelLabel) · Mốc giữa ải" : levelLabel,
                    title: "Rời lượt?",
                    message: hasCheckpoint ? "Bạn sẽ mất mốc của lượt này." : "Lần sau bạn sẽ chơi từ đầu ải.",
                    actions: [
                        MenuAction(title: "Ở lại", kind: .primary) { show(nil) },
                        MenuAction(title: "Rời lượt", kind: .warning) { returnToMap() }
                    ]
                )
            case .restart:
                MenuColumn(
                    layout: layout,
                    eyebrow: levelLabel,
                    title: "Thử lại?",
                    message: hasCheckpoint ? "Bạn sẽ trở lại mốc giữa ải." : "Bạn sẽ chơi lại từ đầu ải.",
                    actions: [
                        MenuAction(title: "Ở lại", kind: .primary) { show(nil) },
                        MenuAction(title: "Thử lại", kind: .warning) { retry(canPlay: canPlay) }
                    ]
                )
            case .map:
                MapScreen(
                    layout: layout,
                    regions: LevelCatalog.regions,
                    progress: progress,
                    selectedLevelID: mapLevelID,
                    errorMessage: startErrorMessage,
                    onSelect: { levelID in
                        startErrorMessage = nil
                        mapLevelID = levelID
                    },
                    onEnter: { levelID in
                        start(levelID, canPlay: canPlay)
                    },
                    onHome: {
                        show(nil)
                    }
                )
            }
        } else {
            switch sessionState {
            case .home:
                MenuColumn(
                    layout: layout,
                    message: startErrorMessage,
                    actions: homeActions(canPlay: canPlay)
                ) {
                    MenuLogo(leading: layout.leading)
                }
            case .playing:
                EmptyView()
            case .paused:
                MenuColumn(
                    layout: layout,
                    title: "Tạm dừng",
                    message: "Ải \(levelLabel)",
                    actions: [
                        MenuAction(title: "Tiếp tục", kind: .primary) { resume(canPlay: canPlay) },
                        MenuAction(title: "Thử lại") { show(.restart) },
                        MenuAction(title: "Âm thanh") { show(.audio) },
                        MenuAction(title: "Về bản đồ") { show(.leave) }
                    ]
                )
            case .outOfHealth:
                MenuColumn(
                    layout: layout,
                    eyebrow: levelLabel,
                    title: "Hết HP",
                    message: hasCheckpoint ? "Đã đến mốc giữa ải." : nil,
                    actions: [
                        MenuAction(
                            title: hasCheckpoint ? "Hồi sinh tại mốc" : "Thử lại từ đầu ải",
                            kind: .primary
                        ) {
                            retry(canPlay: canPlay)
                        },
                        MenuAction(title: "Về bản đồ") { show(.leave) }
                    ]
                )
            case .finished(let steps):
                MenuColumn(
                    layout: layout,
                    eyebrow: levelLabel,
                    title: "Hoàn thành",
                    message: "Thời gian \(Self.timeText(steps: steps))",
                    actions: [
                        MenuAction(title: "Về bản đồ", kind: .primary) { returnToMap() },
                        MenuAction(title: "Thử lại") { retry(canPlay: canPlay) }
                    ]
                )
            }
        }
    }

    /// Khi đã qua hết nội dung, nút chính là Bản đồ.
    private func homeActions(canPlay: Bool) -> [MenuAction] {
        let audio = MenuAction(title: "Âm thanh") { show(.audio) }
        guard let levelID = progress.nextUncompletedLevelID(in: LevelCatalog.regions) else {
            return [MenuAction(title: "Bản đồ", kind: .primary) { show(.map) }, audio]
        }

        return [
            MenuAction(title: "Bắt đầu \(LevelCatalog.label(for: levelID))", kind: .primary) {
                start(levelID, canPlay: canPlay)
            },
            MenuAction(title: "Bản đồ") { show(.map) },
            audio
        ]
    }

    /// Phút:giây,phần mười giây. Mô phỏng chạy 60 bước/giây.
    private static func timeText(steps: Int) -> String {
        let tenths = steps / 6
        return String(format: "%d:%02d,%d", tenths / 600, tenths / 10 % 60, tenths % 10)
    }

    /// Vùng an toàn cho HUD. Từ iOS 26, hạ hàng trên xuống dưới nút điều khiển cửa sổ iPad.
    private func makeHUDInsets(container: GeometryProxy, viewport: GeometryProxy) -> EdgeInsets {
        var insets = container.safeAreaInsets
        if #available(iOS 26.0, *) {
            // Đo ở khung tràn viền để cùng gốc với mép trên cửa sổ.
            let controlsBottom = viewport.containerCornerInsets.topLeading.height
            if controlsBottom > insets.top {
                insets.top = fullScreenStatusBarHeight(viewportSize: viewport.size) ?? controlsBottom
            }
        }
        return insets
    }

    /// Vừa phóng cửa sổ ra toàn màn hình, iPadOS còn báo vùng an toàn của cửa sổ nhỏ tới khi xoay máy.
    /// Lúc đó nút điều khiển đã ẩn nên chỉ cần chừa thanh trạng thái.
    private func fullScreenStatusBarHeight(viewportSize: CGSize) -> CGFloat? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.screen.bounds.size == viewportSize }?
            .statusBarManager?.statusBarFrame.height
    }

    private func updateSession(canPlay: Bool, safeAreaInsets: EdgeInsets) {
        guard let scene = gameScene ?? makeScene() else {
            return
        }

        if gameScene == nil {
            scene.safeAreaInsets = uiEdgeInsets(safeAreaInsets)
            // Chỉ giữ binding của trạng thái, không giữ State chứa scene để tránh vòng tham chiếu.
            scene.onComplete = { [progress = $progress] levelID in
                progress.wrappedValue.complete(levelID, in: LevelCatalog.regions)
            }
            scene.onFinish = { [sessionState = $sessionState] steps in
                sessionState.wrappedValue = .finished(steps: steps)
            }
            scene.onDeplete = { [sessionState = $sessionState] in
                sessionState.wrappedValue = .outOfHealth
            }
            scene.onTravel = { [progress = $progress] levelID in
                Self.loadDestination(levelID, progress: progress.wrappedValue)
            }
            gameScene = scene
        }

        if !canPlay {
            pause()
        }
    }

    // Khung game đo theo trái/phải của màn hình, app hiện chỉ dùng ngôn ngữ viết từ trái sang phải.
    private func uiEdgeInsets(_ insets: EdgeInsets) -> UIEdgeInsets {
        UIEdgeInsets(
            top: insets.top,
            left: insets.leading,
            bottom: insets.bottom,
            right: insets.trailing
        )
    }

    /// Trả về `nil` và ghi lỗi để hiện khi map sai.
    private func makeScene() -> GameScene? {
        do {
            let scene = GameScene(map: try LevelCatalog.loadMap(id: LevelCatalog.firstLevelID))
            scene.scaleMode = .resizeFill
            return scene
        } catch {
            loadErrorMessage = error.message
            return nil
        }
    }

    /// Map của ải muốn vào, `nil` khi chưa được vào hoặc map sai.
    private static func loadDestination(_ levelID: String, progress: PlayerProgress) -> LevelMap? {
        guard progress.canEnter(levelID, in: LevelCatalog.regions) else {
            Logger().error("Chưa được vào ải \(levelID, privacy: .public).")
            return nil
        }

        do {
            return try LevelCatalog.loadMap(id: levelID)
        } catch {
            Logger().error("\(error.message, privacy: .public)")
            return nil
        }
    }

    private func pause() {
        guard sessionState == .playing else {
            return
        }

        sessionState = .paused
        gameScene?.isRunning = false
    }

    private func resume(canPlay: Bool) {
        guard canPlay, sessionState == .paused, panel == nil, let gameScene else {
            return
        }

        run(gameScene)
    }

    /// Mở một lớp trên màn hiện tại, `nil` để quay về màn đó.
    private func show(_ newPanel: Panel?) {
        guard sessionState != .playing else {
            return
        }

        startErrorMessage = nil
        if newPanel == .map {
            mapLevelID = progress.suggestedLevelID(in: LevelCatalog.regions)
        }
        panel = newPanel
    }

    /// Vào ải từ Trang chính hoặc Bản đồ. Lỗi thì ở lại menu.
    private func start(_ levelID: String, canPlay: Bool) {
        guard canPlay, sessionState == .home, let gameScene else {
            return
        }
        guard let map = Self.loadDestination(levelID, progress: progress) else {
            startErrorMessage = "Không vào được ải \(LevelCatalog.label(for: levelID)). Hãy thử lại."
            return
        }

        gameScene.enter(map)
        runFadingMenu(gameScene)
    }

    /// Bỏ lượt hiện tại cùng mốc, giữ tiến trình.
    private func returnToMap() {
        guard let gameScene else {
            return
        }

        switch sessionState {
        case .home, .playing:
            return
        case .paused, .outOfHealth, .finished:
            gameScene.restart()
            sessionState = .home
            show(.map)
        }
    }

    /// Lượt còn dở thì về mốc nếu có, lượt đã hoàn thành thì luôn về đầu ải.
    private func retry(canPlay: Bool) {
        guard canPlay, let gameScene else {
            return
        }

        switch sessionState {
        case .home, .playing:
            return
        case .paused, .outOfHealth:
            gameScene.respawn()
            runFadingMenu(gameScene)
        case .finished:
            gameScene.restart()
            runFadingMenu(gameScene)
        }
    }

    /// Menu mờ dần để che khung cũ: SpriteKit hiện phòng mới chậm hơn SwiftUI một khung.
    private func runFadingMenu(_ scene: GameScene) {
        withAnimation(.easeOut(duration: 0.15)) {
            run(scene)
        }
    }

    private func run(_ scene: GameScene) {
        scene.isRunning = true
        sessionState = .playing
        panel = nil
        startErrorMessage = nil
    }
}

/// Menu đang mờ dần không nhận chạm, để ngón đặt xuống nút chơi có tác dụng ngay.
private struct MenuFade: ViewModifier {
    let isHidden: Bool

    func body(content: Content) -> some View {
        content
            .opacity(isHidden ? 0 : 1)
            .allowsHitTesting(!isHidden)
    }
}

#Preview {
    ContentView(progress: .constant(PlayerProgress()))
}
