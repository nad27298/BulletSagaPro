//
//  ContentView.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SpriteKit
import SwiftUI

struct ContentView: View {
    private enum SessionState {
        case waitingToStart
        case playing
        case paused
    }

    @Environment(\.scenePhase) private var scenePhase
    @State private var gameScene: GameScene?
    @State private var sessionState = SessionState.waitingToStart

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

    /// Vùng an toàn cho HUD. Từ iOS 26, hạ hàng trên xuống dưới nút điều khiển cửa sổ iPad.
    private func makeHUDInsets(container: GeometryProxy, viewport: GeometryProxy) -> EdgeInsets {
        var insets = container.safeAreaInsets
        if #available(iOS 26.0, *) {
            // Đo ở khung tràn viền để cùng gốc với mép trên cửa sổ.
            insets.top = max(insets.top, viewport.containerCornerInsets.topLeading.height)
        }
        return insets
    }

    private func updateSession(canPlay: Bool, safeAreaInsets: EdgeInsets) {
        let scene = gameScene ?? makeScene()
        if gameScene == nil {
            scene.safeAreaInsets = uiEdgeInsets(safeAreaInsets)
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

    private func makeScene() -> GameScene {
        let scene = GameScene(size: GameScene.roomSize)
        scene.scaleMode = .resizeFill
        return scene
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

    private func run(_ scene: GameScene) {
        scene.isRunning = true
        sessionState = .playing
    }
}

#Preview {
    ContentView()
}
