//
//  BulletSagaProApp.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

import SwiftUI
import CoreData

@main
struct BulletSagaProApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
