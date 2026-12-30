//
//  BulletSagaProApp.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SwiftUI

@main
struct BulletSagaProApp: App {
    /// Giữ ở App để các cửa sổ trên iPad dùng chung một tiến trình.
    @State private var progress = PlayerProgress()

    var body: some Scene {
        WindowGroup {
            ContentView(progress: $progress)
        }
    }
}
