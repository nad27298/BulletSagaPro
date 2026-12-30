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
        case waitingToStart
        case playing
        case paused
        case finished(steps: Int)
    }

    @Environment(\.scenePhase) private var scenePhase
    @Binding private var progress: PlayerProgress
    @State private var gameScene: GameScene?
    /// Khác `nil` khi map không dựng được, lúc đó không có scene.
    @State private var loadErrorMessage: String?
    @State private var sessionState = SessionState.waitingToStart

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
                    } else if canPlay && sessionState == .paused {
                        Color.black.opacity(0.6)
                        Button("Tiếp tục") {
                            resume(canPlay: canPlay)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else if canPlay, case .finished(let steps) = sessionState {
                        ZStack {
                            // Không nhận chạm để ngón đặt xuống nút chơi lúc đang mờ dần không bị nuốt.
                            Color.black.opacity(0.6)
                                .allowsHitTesting(false)
                            resultPanel(steps: steps, canPlay: canPlay)
                        }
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

    private func resultPanel(steps: Int, canPlay: Bool) -> some View {
        VStack(spacing: 16) {
            Text("Hoàn thành")
                .font(.title.bold())
            Text("Thời gian \(Self.timeText(steps: steps))")
                .font(.title3.monospacedDigit())
            Button("Thử lại") {
                retry(canPlay: canPlay)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .foregroundStyle(.white)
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
            scene.onTravel = { [progress = $progress] levelID in
                Self.loadDestination(levelID, progress: progress.wrappedValue)
            }
            gameScene = scene
        }

        if !canPlay {
            pause()
        } else if sessionState == .waitingToStart {
            run(scene)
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

    /// Map của ải kế, `nil` khi chưa được vào hoặc map sai.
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
        guard canPlay, sessionState == .paused, let gameScene else {
            return
        }

        run(gameScene)
    }

    private func retry(canPlay: Bool) {
        guard canPlay, case .finished = sessionState, let gameScene else {
            return
        }

        gameScene.restart()
        // Lớp phủ mờ dần để che khung cũ: SpriteKit hiện phòng mới chậm hơn SwiftUI một khung.
        withAnimation(.easeOut(duration: 0.15)) {
            run(gameScene)
        }
    }

    private func run(_ scene: GameScene) {
        scene.isRunning = true
        sessionState = .playing
    }
}

#Preview {
    ContentView(progress: .constant(PlayerProgress()))
}
