//
//  PoolMasterApp.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//

import SwiftUI
import CoreData

@main
struct PoolMasterApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
