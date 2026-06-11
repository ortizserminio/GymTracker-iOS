import UserNotifications
import Foundation

class NotificationService {
    static let shared = NotificationService()
    private let timerNotificationId = "restTimer"

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleRestTimer(seconds: Int) {
        cancelRestTimer()
        let content = UNMutableNotificationContent()
        content.title = "⏱ Descanso completado"
        content.body = "¡Es hora de tu próxima serie!"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: timerNotificationId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancelRestTimer() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [timerNotificationId])
    }

    func scheduleStreakReminder(diasSinEntrenar: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["streak"])
        guard diasSinEntrenar >= 3 else { return }
        let content = UNMutableNotificationContent()
        content.title = "💪 ¡Te echamos de menos!"
        content.body = "Llevas \(diasSinEntrenar) días sin entrenar. ¿Volvemos hoy?"
        content.sound = .default
        var comps = DateComponents()
        comps.hour = 10
        comps.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: "streak", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }
}
