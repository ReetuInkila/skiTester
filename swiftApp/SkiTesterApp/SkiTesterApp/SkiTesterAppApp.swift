//
//  SkiTesterAppApp.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import Combine
import SwiftUI

@main
struct SkiTesterAppApp: App {
    @StateObject private var store: AppStore
    @StateObject private var ble: BLEManager
    @State private var isInfoVisible = false
    @State private var splashVisible = true

    init() {
        // Created eagerly, not on first render: when iOS relaunches the app in the
        // background for a Bluetooth event there may be no UI at all.
        let store = AppStore()
        let ble = BLEManager()
        ble.onTextMessage = { store.handleMessage($0) }
        ble.$stateText.assign(to: &store.$statusText)
        _store = StateObject(wrappedValue: store)
        _ble = StateObject(wrappedValue: ble)
    }

    @ViewBuilder
    private var rootView: some View {
        switch store.state.navigation {
        case .start:
            StartView(isInfoVisible: $isInfoVisible)
        case .newMeasurement:
            NewMeasurementView()
        case .settings:
            SettingsView()
        case .measure:
            MeasurementView()
        case .results:
            ResultsView()
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if splashVisible {
                    SplashView()
                        .preferredColorScheme(.light)
                } else {
                    NavigationStack {
                        rootView
                            .toolbar {
                                if store.state.navigation != .start {
                                    ToolbarItem(placement: .navigationBarLeading) {
                                        Button("Alkuun") {
                                            store.state.navigation = .start
                                        }
                                    }
                                }
                            }
                    }
                    .environmentObject(store)
                    .environmentObject(ble)
                    .preferredColorScheme(.light)
                    .sheet(isPresented: $isInfoVisible) {
                        InfoView(isPresented: $isInfoVisible)
                    }
                }
            }
            .onAppear {
                if splashVisible {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        splashVisible = false
                    }
                }
            }
        }
    }
}
