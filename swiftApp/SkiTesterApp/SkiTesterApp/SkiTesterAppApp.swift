//
//  SkiTesterAppApp.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import SwiftUI

@main
struct SkiTesterAppApp: App {
    @StateObject private var store: AppStore
    @StateObject private var ble: BLEManager
    @StateObject private var session: MeasurementSession
    @Environment(\.scenePhase) private var scenePhase
    @State private var isInfoVisible = false
    @State private var splashVisible = true

    init() {
        // Created here, not lazily by a view: when iOS relaunches the app in the background
        // for a Bluetooth event there may be no UI, but BLE must be restored immediately.
        let store = AppStore()
        let ble = BLEManager()
        let session = MeasurementSession(store: store, ble: ble)
        _store = StateObject(wrappedValue: store)
        _ble = StateObject(wrappedValue: ble)
        _session = StateObject(wrappedValue: session)
    }

    @ViewBuilder
    private var rootView: some View {
        switch store.state.navigation {
        case .start:
            StartView(isInfoVisible: $isInfoVisible)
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
                    .environmentObject(session)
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
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { ResultNotification.clear() }
            }
        }
    }
}
