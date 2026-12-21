//
//  MeasurementSession.swift
//  SkiTesterApp
//
//  Records results from the tester independently of any view, so measuring keeps
//  working while the phone is locked or iOS has relaunched the app in the background.
//

import Combine
import UIKit

@MainActor
final class MeasurementSession: ObservableObject {
    @Published private(set) var statusText = "Yhdistetään..."

    private let store: AppStore
    private let ble: BLEManager
    private let haptics = UINotificationFeedbackGenerator()

    init(store: AppStore, ble: BLEManager) {
        self.store = store
        self.ble = ble
        ble.$stateText.assign(to: &$statusText)
        ble.onTextMessage = { [weak self] in self?.handleMessage($0) }
    }

    func handleMessage(_ text: String) {
        guard
            let json = try? JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any],
            let statusRaw = json["status"] as? Int,
            let status = StatusCode(rawValue: statusRaw)
        else { return }

        // ACK every packet carrying an id, but only after it has been handled: the tester
        // discards a result once it is acknowledged.
        defer {
            if let id = json["id"] { ble.sendAck(id: id) }
        }

        switch status {
        case .idle:
            statusText = "Valmiustila"
            haptics.notificationOccurred(.warning)

        case .start:
            statusText = "Mittaus käynnissä"
            haptics.notificationOccurred(.error)

        case .result:
            handleResult(json)

        case .error:
            statusText = "Virhe: \(json["message"] as? String ?? "Tuntematon virhe")"
            haptics.notificationOccurred(.error)

        case .imuStatus:
            statusText = "IMU kalibraatio: \(json["imu_cal"] as? Int ?? 0)"
            haptics.notificationOccurred(.warning)
        }
    }

    private func handleResult(_ json: [String: Any]) {
        var packet: String?
        if let boot = json["boot"] as? Int, let id = json["id"] as? Int {
            packet = "\(boot)-\(id)"
        }
        let age = json["age"] as? Double ?? 0

        let recorded = store.recordResult(
            magAvg: json["mag_avg"] as? Double ?? 0,
            time: json["time"] as? Double ?? 0,
            packet: packet,
            measuredAt: Date(timeIntervalSinceNow: -age)
        )
        guard recorded else { return }

        statusText = "Mittaus valmis"
        haptics.notificationOccurred(.error)
        if UIApplication.shared.applicationState != .active {
            ResultNotification.show(for: store.state)
        }
    }
}
