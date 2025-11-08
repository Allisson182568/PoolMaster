// PoolMasterApp.swift
import SwiftUI
import CoreData
import UserNotifications

@main
struct PoolMasterApp: App {
    let persistenceController = PersistenceController.shared

    init() {
        // Request notifications and setup delegate/categories
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared

        NotificationService.shared.requestAuthorization { granted in
            if granted {
                NotificationService.shared.registerCategories()
            } else {
                print("Notificações não autorizadas")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
