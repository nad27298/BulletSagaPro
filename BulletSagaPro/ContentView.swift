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
                            .padding()
                            .padding(container.safeAreaInsets)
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
                    updateSession(canPlay: canPlay)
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
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .tint(.white)
    }

    private func updateSession(canPlay: Bool) {
        let scene = gameScene ?? makeScene()
        if gameScene == nil {
            gameScene = scene
        }

        if !canPlay {
            pause()
        } else if sessionState == .waitingToStart {
            run(scene)
        }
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
