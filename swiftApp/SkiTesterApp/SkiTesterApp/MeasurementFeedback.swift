//
//  MeasurementFeedback.swift
//  SkiTesterApp
//
//  Tells the user about measurement events: haptics while the app is on screen,
//  local notifications while the phone is locked (haptics do not play then).
//

import UIKit
import UserNotifications

enum MeasurementFeedback {
    private static let generator = UINotificationFeedbackGenerator()

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { @Sendable _, _ in }
    }

    static func haptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        generator.notificationOccurred(type)
    }

    static func signal(title: String, body: String = "") {
        guard UIApplication.shared.applicationState == .background else {
            haptic(.error)
            return
        }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        )
    }
}
