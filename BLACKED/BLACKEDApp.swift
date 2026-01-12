//
//  BLACKEDApp.swift
//  BLACKED
//
//  Created by zakaria bentalba on 12/1/2026.
//

import SwiftUI
import CoreData

@main
struct BLACKEDApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
