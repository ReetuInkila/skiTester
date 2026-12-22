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

    @State private var serverState: String = "Yhdistetään..."
    @State private var showRetry: Bool = false
    @State private var disconnectedSince: Date? = nil
    @State private var pendingDelete: Int? = nil

    private let generator = UINotificationFeedbackGenerator()

    /// Next measurement position; derived from saved results so "Jatka edellistä" resumes correctly.
    private var index: Int { store.state.results.count }

    private var currentOrder: OrderItem? {
        store.state.order.indices.contains(index) ? store.state.order[index] : nil
    }

    private var totalRounds: Int { store.state.order.count }
    private var currentRoundIndex: Int { min(index + 1, max(totalRounds, 1)) }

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

            List {
                ForEach(Array(store.state.results.enumerated().reversed()), id: \.offset) { i, r in
                    HStack {
                        Text(r.name)
                        Spacer()
                        Text("\(r.round)")
                        Spacer()
                        Text(r.mag_avg.formatted(.number.precision(.fractionLength(3))))
                        Spacer()
                        Text(r.time.formatted(.number.precision(.fractionLength(3))))
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            pendingDelete = i
                        } label: {
                            Label("Poista", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
        .alert(
            "Poistetaanko tulos?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            presenting: pendingDelete
        ) { i in
            Button("Poista", role: .destructive) {
                store.deleteResult(at: i)
                pendingDelete = nil
            }
            Button("Peruuta", role: .cancel) { pendingDelete = nil }
        } message: { i in
            if store.state.results.indices.contains(i) {
                let r = store.state.results[i]
                Text("\(r.name), kierros \(r.round). Myöhemmät tulokset siirtyvät yhden paikan aiemmaksi.")
            }
        }
        .toolbar {
            ToolbarItem(placement: .bottomBar) {
                HStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(ble.isConnected ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        Text(serverState)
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
            // BLE is started at app launch so the connection persists across views.
            UIApplication.shared.isIdleTimerDisabled = true
            generator.prepare()
            ble.onTextMessage = handleMessage
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onReceive(ble.$stateText) { serverState = $0 }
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

    private func handleMessage(_ text: String) {
        guard
            let data = text.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let statusRaw = json["status"] as? Int,
            let status = StatusCode(rawValue: statusRaw)
        else { return }

        // The firmware expects an ACK for every packet carrying an id.
        if let id = json["id"] {
            ble.sendAck(id: id)
        }

        DispatchQueue.main.async {
            switch status {
            case .idle:
                serverState = "Valmiustila"
                generator.notificationOccurred(.warning)

            case .start:
                serverState = "Mittaus käynnissä"
                generator.notificationOccurred(.error)

            case .result:
                generator.notificationOccurred(.error)
                guard let orderItem = currentOrder else { return }

                store.state.results.append(ResultModel(
                    name: orderItem.name,
                    round: orderItem.round,
                    mag_avg: json["mag_avg"] as? Double ?? 0,
                    time: json["time"] as? Double ?? 0
                ))
                Storage.save(store.state)
                serverState = "Mittaus valmis"

                if index == store.state.order.count {
                    store.state.navigation = .results
                }

            case .error:
                let msg = json["message"] as? String ?? "Tuntematon virhe"
                serverState = "Virhe: \(msg)"
                generator.notificationOccurred(.error)

            case .imuStatus:
                let cal = json["imu_cal"] as? Int ?? 0
                serverState = "IMU kalibraatio: \(cal)"
                generator.notificationOccurred(.warning)
            }
        }
    }
}
