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

    /// Stores a result for the next run in the order. Ignored unless a measurement is open.
    @discardableResult
    func recordResult(magAvg: Double, time: Double) -> Bool {
        guard state.navigation == .measure, let run = state.currentOrder else { return false }

        var next = state
        next.results.append(ResultModel(name: run.name, round: run.round, mag_avg: magAvg, time: time))
        if next.currentOrder == nil { next.navigation = .results }
        state = next
        return true
    }
}
