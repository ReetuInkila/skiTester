//
//  StartView.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//
import SwiftUI

struct StartView: View {
    @Binding var isInfoVisible: Bool
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            AppLogo()
            Spacer()
            Button {
                store.state.navigation = .newMeasurement
            } label: {
                Text("Uusi mittaus")
                    .foregroundColor(.primary)
            }

            if !store.state.order.isEmpty {
                Button {
                    let isFinished = store.state.results.count >= store.state.order.count
                    store.state.navigation = isFinished ? .results : .measure
                } label: {
                    Text("Jatka edellistä")
                        .foregroundColor(.primary)
                }
            }
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    store.state.navigation = .settings
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 22))
                        .foregroundColor(.primary)
                }
                .accessibilityLabel("Asetukset")
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isInfoVisible = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 22))
                        .foregroundColor(.primary)
                }
            }
        }
        .padding()
        .background(Color.white)
    }
}
