//
//  ResultNotification.swift
//  SkiTesterApp
//
//  Lock-screen notification telling the latest result and which pair to test next.
//

import UserNotifications

enum ResultNotification {
    /// One fixed id: a new result replaces the previous notification.
    private static let id = "latestResult"

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func show(for state: AppState) {
        guard let text = text(for: state) else { return }
        let content = UNMutableNotificationContent()
        content.title = text.title
        content.body = text.body
        content.sound = .default
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: id, content: content, trigger: nil)
        )
    }

    static func clear() {
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
    }

    static func text(for state: AppState, locale: Locale = Locale(identifier: "fi_FI")) -> (title: String, body: String)? {
        guard let last = state.results.last else { return nil }
        let time = last.time.formatted(.number.precision(.fractionLength(3)).locale(locale))
        let title = "Pari \(last.name): \(time) s"

        guard let next = state.currentOrder else {
            return (title, "Kaikki mittaukset valmiit")
        }
        let position = "\(state.results.count + 1) / \(state.order.count)"
        return (title, "Seuraavaksi: pari \(next.name), kierros \(next.round) (\(position))")
    }
}
