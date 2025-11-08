//
//  NotificationDelegate.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


// NotificationDelegate.swift
import Foundation
import UserNotifications
import UIKit
import CoreData

/// Delegate central para lidar com ações das notificações (MARK_DONE, SNOOZE)
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    private override init() { super.init() }

    // Called when a notification action is selected
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let id = response.notification.request.identifier
        let content = response.notification.request.content
        let userInfo = content.userInfo

        switch response.actionIdentifier {
        case "POOL_MARK_DONE":
            handleMarkDone(notificationId: id, userInfo: userInfo)
        case "POOL_SNOOZE_1D":
            handleSnooze(notificationId: id, request: response.notification.request)
        default:
            // Tapped the notification body — you may open app UI if desired
            break
        }

        completionHandler()
    }

    // Handle marking done: create MaintenanceEntry and cancel pending notification
    private func handleMarkDone(notificationId: String, userInfo: [AnyHashable: Any]) {
        // Try to extract poolId and taskTitle from userInfo
        guard let poolIdStr = userInfo["poolId"] as? String,
              let poolUUID = UUID(uuidString: poolIdStr),
              let taskTitle = userInfo["taskTitle"] as? String else {
            print("NotificationDelegate: dados insuficientes em userInfo para MARK_DONE")
            return
        }

        // Use PersistenceController (shared in app) to save MaintenanceEntry
        let context = PersistenceController.shared.container.newBackgroundContext()
        context.perform {
            do {
                // Save a simple maintenance entry — you can enhance to detect product deduction
                let entry = MaintenanceEntry(context: context)
                entry.id = UUID()
                entry.poolId = poolUUID
                entry.date = Date()
                entry.task = taskTitle
                entry.notes = "Marcada como feita via Notificação"
                entry.cost = 0.0
                // If your model has productUsed/unitsConsumed/gramsConsumed, you can also set them here when userInfo includes those keys

                try context.save()

                // Cancel pending notification(s)
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationId])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [notificationId])

                // Optionally: post notification (NotificationCenter) so UI updates
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .poolTaskMarkedDoneViaNotification, object: nil, userInfo: ["poolId": poolUUID.uuidString, "taskTitle": taskTitle])
                }
            } catch {
                print("Erro ao salvar MaintenanceEntry via NotificationDelegate: \(error)")
            }
        }
    }

    // Handle snooze: re-schedule for +1 day (keeps same identifier)
    private func handleSnooze(notificationId: String, request: UNNotificationRequest) {
        // re-add the same request but scheduled +1 day
        // Here we compute nextDate = now + 1 day and keep same hour/minute as original trigger if possible
        let center = UNUserNotificationCenter.current()
        // Try to compute next date using current date + 1 day at same hour/minute from original content (fallback to 9am)
        let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date().addingTimeInterval(60*60*24)
        // Reuse content.userInfo
        let content = request.content.mutableCopy() as! UNMutableNotificationContent
        content.userInfo = request.content.userInfo
        content.categoryIdentifier = "POOL_TASK_CATEGORY"

        // schedule at same hour/minute as original trigger if possible, else default to 09:00
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: nextDate)
        if let origTrigger = request.trigger as? UNCalendarNotificationTrigger,
           let origComponents = origTrigger.dateComponents as DateComponents? {
            comps.hour = origComponents.hour ?? 9
            comps.minute = origComponents.minute ?? 0
        } else {
            comps.hour = 9
            comps.minute = 0
        }

        let newTrigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let newRequest = UNNotificationRequest(identifier: notificationId, content: content, trigger: newTrigger)
        center.add(newRequest) { error in
            if let err = error { print("Erro ao agendar snooze: \(err)") }
        }
    }
}

// Notification name for UI updates
extension Notification.Name {
    static let poolTaskMarkedDoneViaNotification = Notification.Name("poolTaskMarkedDoneViaNotification")
}