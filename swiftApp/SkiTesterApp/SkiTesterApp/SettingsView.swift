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
                Toggle("Poista nopein tulos", isOn: $store.appSettings.excludeFastest)
                Toggle("Poista hitain tulos", isOn: $store.appSettings.excludeSlowest)
            } header: {
                Text("Tulosten keskiarvo")
            } footer: {
                Text("Kunkin parin nopein tai hitain aika jätetään pois keskiarvon laskennasta. Jos tuloksia on liian vähän, keskiarvo lasketaan kaikista ajoista.")
            }
        }
        .navigationTitle("Asetukset")
        .navigationBarTitleDisplayMode(.inline)
    }
}
