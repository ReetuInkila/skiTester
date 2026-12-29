//
//  AppStore.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import Combine
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var state: AppState {
        didSet {
            // Persist screen changes so a background relaunch knows whether a
            // measurement is in progress.
            if oldValue.navigation != state.navigation {
                Storage.save(state)
            }
        }
    }

    /// App-wide settings; every change is saved immediately.
    @Published var appSettings: AppSettings = Storage.loadSettings() ?? AppSettings() {
        didSet { Storage.saveSettings(appSettings) }
    }

    /// Latest connection or measurement status, shown in MeasurementView.
    @Published var statusText: String = "Yhdistetään..."

    init() {
        var loaded = Storage.load() ?? AppState()
        // Resume an interrupted measurement (iOS may have relaunched the app in the
        // background to deliver a result); otherwise begin at the start screen.
        if loaded.navigation != .measure {
            loaded.navigation = .start
        }
        state = loaded
    }

    /// Handles a message from the device. Lives here rather than in a view so that
    /// results are recorded while the phone is locked and no UI is on screen.
    func handleMessage(_ text: String) {
        guard
            state.navigation == .measure,
            let json = try? JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any],
            let statusRaw = json["status"] as? Int,
            let status = StatusCode(rawValue: statusRaw)
        else { return }

        switch status {
        case .idle:
            statusText = "Valmiustila"
            MeasurementFeedback.haptic(.warning)

        case .start:
            statusText = "Mittaus käynnissä"
            MeasurementFeedback.signal(title: "Mittaus käynnissä")

        case .result:
            // The next measurement position equals the number of saved results.
            let index = state.results.count
            guard state.order.indices.contains(index) else { return }
            let item = state.order[index]
            let time = json["time"] as? Double ?? 0

            state.results.append(ResultModel(
                name: item.name,
                round: item.round,
                mag_avg: json["mag_avg"] as? Double ?? 0,
                time: time
            ))
            Storage.save(state)
            statusText = "Mittaus valmis"

            // The next pair goes in the title so it is readable at a glance on the lock screen.
            var title = "Kaikki mittaukset tehty"
            if state.order.indices.contains(index + 1) {
                let next = state.order[index + 1]
                title = "Seuraavaksi pari \(next.name), kierros \(next.round)"
            } else {
                state.navigation = .results
            }
            let body = "Mittaus valmis: pari \(item.name), kierros \(item.round), "
                + time.formatted(.number.precision(.fractionLength(3))) + " s"
            MeasurementFeedback.signal(title: title, body: body)

        case .error:
            let msg = json["message"] as? String ?? "Tuntematon virhe"
            statusText = "Virhe: \(msg)"
            MeasurementFeedback.signal(title: "Virhe", body: msg)

        case .imuStatus:
            let cal = json["imu_cal"] as? Int ?? 0
            statusText = "IMU kalibraatio: \(cal)"
            MeasurementFeedback.haptic(.warning)
        }
    }

    /// Deletes a result. Every later result moves one position earlier and takes
    /// that position's pair name and round from the order, so the freed slot is
    /// measured next.
    func deleteResult(at index: Int) {
        guard state.results.indices.contains(index) else { return }
        state.results.remove(at: index)
        for i in index..<state.results.count where state.order.indices.contains(i) {
            let r = state.results[i]
            let o = state.order[i]
            state.results[i] = ResultModel(name: o.name, round: o.round, mag_avg: r.mag_avg, time: r.time)
        }
        Storage.save(state)
    }
}
