// NotificationService.swift
import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    // MARK: - Authorization

    /// Solicita permissão para notificações (callback opcional)
    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let err = error {
                print("Erro ao pedir permissão de notificação: \(err)")
            }
            DispatchQueue.main.async {
                completion?(granted)
            }
        }
    }

    // MARK: - Categories and Actions

    /// Registra as categorias e ações usadas pelo app (ex: "Marcar feito", "Adiar 1 dia")
    func registerCategories() {
        let markDone = UNNotificationAction(
            identifier: "POOL_MARK_DONE",
            title: "Marcar feito",
            options: [.authenticationRequired]) // require unlock to act (optional)

        let snooze = UNNotificationAction(
            identifier: "POOL_SNOOZE_1D",
            title: "Adiar 1 dia",
            options: [])

        let category = UNNotificationCategory(
            identifier: "POOL_TASK_CATEGORY",
            actions: [markDone, snooze],
            intentIdentifiers: [],
            options: [])

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    // MARK: - Scheduling

    /// Agenda notificação local simples para uma task no horário especificado (hora/minuto).
    /// - Parameters:
    ///   - identifier: identificador da notificação (use task.id.uuidString)
    ///   - title: título
    ///   - body: corpo
    ///   - date: data (apenas dia/mês/ano usados; hora/minuto usados de hour/minute)
    ///   - userInfo: dicionário personalizado (ex.: poolId, taskTitle, taskId, recommendedAction)
    func scheduleNotification(identifier: String,
                              title: String,
                              body: String,
                              date: Date,
                              userInfo: [String: Any] = [:],
                              hour: Int = 9,
                              minute: Int = 0) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = userInfo
        // set category so actions appear
        content.categoryIdentifier = "POOL_TASK_CATEGORY"

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        comps.hour = hour
        comps.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(req) { error in
            if let err = error { print("Erro agendar notificação: \(err)") }
        }
    }

    /// Cancela uma notificação local por identifier
    func cancelNotification(identifier: String) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
    }

    /// Reagenda (ex: snooze) a notificação para +dias dias
    func snoozeNotification(identifier: String, originalRequest: UNNotificationRequest, days: Int = 1) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        guard let trigger = originalRequest.trigger as? UNCalendarNotificationTrigger,
              let nextDate = Calendar.current.date(byAdding: .day, value: days, to: Date()) else {
            return
        }

        // copy content
        let newContent = originalRequest.content.mutableCopy() as! UNMutableNotificationContent
        // schedule at same hour/minute on nextDate
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: nextDate)
        let origComps = Calendar.current.dateComponents([.hour, .minute], from: Date())
        comps.hour = origComps.hour
        comps.minute = origComps.minute

        let newTrigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let newReq = UNNotificationRequest(identifier: identifier, content: newContent, trigger: newTrigger)
        center.add(newReq) { error in
            if let err = error { print("Erro ao snooze notificação: \(err)") }
        }
    }
}
