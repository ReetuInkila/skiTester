//
//  MeasurementView.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import SwiftUI
import UIKit
import Combine

struct MeasurementView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject private var ble: BLEManager
    @EnvironmentObject private var session: MeasurementSession

    @State private var showRetry: Bool = false
    @State private var disconnectedSince: Date? = nil

    private var currentOrder: OrderItem? { store.state.currentOrder }
    private var totalRounds: Int { store.state.order.count }
    private var currentRoundIndex: Int { min(store.state.results.count + 1, max(totalRounds, 1)) }

    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Seuraavaksi: \(currentOrder?.name ?? "N/A") kierros: \(currentOrder?.round ?? 0)")
                Text("Kierros \(currentRoundIndex) / \(totalRounds)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .font(.headline)
            .padding()

            HStack {
                Text("Pari").bold()
                Spacer()
                Text("Kierros").bold()
                Spacer()
                Text("Kiihtyvyys").bold()
                Spacer()
                Text("Aika").bold()
            }
            .padding(.horizontal)

            ScrollView {
                ForEach(Array(store.state.results.enumerated().reversed()), id: \.offset) { _, r in
                    HStack {
                        Text(r.name)
                        Spacer()
                        Text("\(r.round)")
                        Spacer()
                        Text(r.mag_avg.formatted(.number.precision(.fractionLength(3))))
                        Spacer()
                        Text(r.time.formatted(.number.precision(.fractionLength(3))))
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 4)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .bottomBar) {
                HStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(ble.isConnected ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        Text(session.statusText)
                            .font(.footnote)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    if showRetry {
                        Button {
                            ble.start()
                            showRetry = false
                            disconnectedSince = Date()
                        } label: {
                            Label("Yritä uudelleen", systemImage: "arrow.clockwise")
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            ResultNotification.requestPermission()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onReceive(ble.$isConnected) { connected in
            showRetry = false
            disconnectedSince = connected ? nil : Date()
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            // Offer a manual retry after 5 s without a connection.
            if let since = disconnectedSince, Date().timeIntervalSince(since) > 5 {
                showRetry = true
            }
        }
    }
}
