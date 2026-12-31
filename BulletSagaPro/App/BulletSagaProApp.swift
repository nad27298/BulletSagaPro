//
//  BulletSagaProApp.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SwiftUI

@main
struct BulletSagaProApp: App {
    @Environment(\.scenePhase) private var scenePhase
    /// Giữ ở App để các cửa sổ trên iPad dùng chung một tiến trình.
    @State private var store = Self.makeStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                store.flush()
            }
        }
    }

    private static func makeStore() -> SaveStore {
        #if DEBUG
        if SampleLevels.isEnabled {
            return SaveStore(
                fileURL: SaveStore.defaultURL(fileName: SampleLevels.saveFileName),
                initialProgress: SampleLevels.initialProgress
            )
        }
        #endif
        return SaveStore(fileURL: SaveStore.defaultURL(fileName: "save.json"))
    }
}
