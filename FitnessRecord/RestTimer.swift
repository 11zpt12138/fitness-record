import Foundation
import UserNotifications

/// 组间休息倒计时：每记录一组自动从 90 秒开始，可 ±15 秒或跳过；倒计时结束时发本地通知。
final class RestTimer: ObservableObject {
    @Published var remaining: Int = 0
    @Published var isRunning: Bool = false
    @Published var isFinished: Bool = false

    private var timer: Timer?
    private let defaultSeconds = 90
    private let notificationID = "fitness-rest-timer"

    func start(seconds: Int? = nil) {
        let total = seconds ?? defaultSeconds
        remaining = total
        isRunning = true
        isFinished = false
        scheduleNotification(after: total)
        timer?.invalidate()
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        guard isRunning else { return }
        if remaining > 1 {
            remaining -= 1
        } else {
            remaining = 0
            isRunning = false
            isFinished = true
            timer?.invalidate()
            timer = nil
        }
    }

    func add(_ delta: Int) {
        guard isRunning else { return }
        remaining = max(5, remaining + delta)
        scheduleNotification(after: remaining)
    }

    /// 跳过 / 关闭提示
    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isFinished = false
        remaining = 0
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }

    var timeText: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    private func scheduleNotification(after seconds: Int) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            center.removePendingNotificationRequests(withIdentifiers: [self.notificationID])
            let content = UNMutableNotificationContent()
            content.title = "休息结束"
            content.body = "开始下一组吧"
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
            let request = UNNotificationRequest(identifier: self.notificationID, content: content, trigger: trigger)
            center.add(request)
        }
    }
}
