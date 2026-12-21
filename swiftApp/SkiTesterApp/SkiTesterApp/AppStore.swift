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
    /// Saved on every change: iOS may terminate the app at any time in the background.
    @Published var state: AppState {
        didSet { Storage.save(state) }
    }
    
    init() {
        var loaded = Storage.load() ?? AppState()
        // Resume an ongoing measurement after a (background) relaunch; otherwise begin at the start screen.
        if loaded.navigation != .measure || loaded.currentOrder == nil {
            loaded.navigation = .start
        }
        state = loaded
    }

    /// Stores a result for the next run in the order.
    /// Ignored when no measurement is open, when the run was measured before the current
    /// measurement was set up, or when the tester resends a packet that was already handled.
    @discardableResult
    func recordResult(magAvg: Double, time: Double, packet: String? = nil, measuredAt: Date = Date()) -> Bool {
        var next = state
        if let packet {
            var handled = next.handledPackets ?? []
            guard !handled.contains(packet) else { return false }
            handled.append(packet)
            next.handledPackets = handled.suffix(50)
        }
        defer { state = next }

        guard next.navigation == .measure, let run = next.currentOrder,
              measuredAt >= next.startedAt ?? .distantPast
        else { return false }

        next.results.append(ResultModel(name: run.name, round: run.round, mag_avg: magAvg, time: time))
        if next.currentOrder == nil { next.navigation = .results }
        return true
    }
}
