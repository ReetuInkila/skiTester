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
    @Published var state: AppState
    
    init() {
        state = Storage.load() ?? AppState()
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
