//
//  SettingsView.swift
//  SkiTesterApp
//

import SwiftUI

/// App-wide settings (`store.appSettings`). Per-measurement choices are in NewMeasurementView.
struct SettingsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Form {
            Section {
                Text("Ei vielä asetuksia")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Asetukset")
        .navigationBarTitleDisplayMode(.inline)
    }
}
