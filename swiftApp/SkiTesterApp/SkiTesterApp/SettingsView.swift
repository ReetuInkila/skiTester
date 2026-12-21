//
//  SettingsView.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 18.1.2026.
//


import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore

    @State private var rounds: Int = 5
    /// Ski numbers as typed; always ends with exactly one empty field for the next ski.
    @State private var names: [String] = [""]
    @State private var temperature: Int = 0
    @State private var snowQuality: String = ""
    @State private var baseHardness: String = ""
    @State private var isShowingScanner = false
    @State private var scanErrorMessage: String? = nil

    /// Filled-in ski numbers; empty fields are ignored.
    private var skis: [String] { names.filter { !$0.isEmpty } }

    private var canStartMeasurement: Bool {
        rounds > 0 && !skis.isEmpty
    }

    var body: some View {
        ScrollView {
            HStack(alignment: .top, spacing: 20) {

                // Vasen sarake
                VStack(alignment: .leading, spacing: 10) {

                    VStack(alignment: .leading) {
                        Text("Kierrosten lukumäärä")
                        TextField("", value: $rounds, format: .number)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading) {
                        Text("Lämpötila (°C)")
                        TextField("", value: $temperature, format: .number)
                            .keyboardType(.numbersAndPunctuation)
                            .textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading) {
                        Text("Lumen laatu")
                        TextField("", text: $snowQuality)
                            .textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading) {
                        Text("Pohjan kovuus")
                        TextField("", text: $baseHardness)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                // Oikea sarake
                VStack(alignment: .leading, spacing: 10) {
                    Text("Sukset")
                        .font(.headline)

                    ForEach(names.indices, id: \.self) { index in
                        TextField("Pari \(index + 1)", text: Binding(
                            get: { names.indices.contains(index) ? names[index] : "" },
                            set: { setName($0, at: index) }
                        ))
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    }
                }
            }
            Button("Aloita mittaus") {
                saveAndContinue()
            }
            .padding(.top, 16)
            .disabled(!canStartMeasurement)
            .opacity(canStartMeasurement ? 1 : 0.5)
            .padding()
        }
        .background(Color.white)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isShowingScanner = true
                } label: {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 22))
                }
                .accessibilityLabel("Skannaa QR-koodi")
            }
        }
        .sheet(isPresented: $isShowingScanner) {
            QRScannerView { result in
                switch result {
                case .success(let payload):
                    handleScannedPayload(payload)
                case .failure(let error):
                    scanErrorMessage = error.localizedDescription
                }
                isShowingScanner = false
            }
        }
        .alert("QR-virhe", isPresented: .constant(scanErrorMessage != nil), actions: {
            Button("OK") { scanErrorMessage = nil }
        }, message: {
            Text(scanErrorMessage ?? "Tuntematon virhe")
        })
    }

    // MARK: - Helpers

    private func setName(_ value: String, at index: Int) {
        guard names.indices.contains(index) else { return }
        names[index] = sanitize(value)
        // Keep exactly one empty field at the end: N filled + 1 for the next ski.
        while names.count > 1, names[names.count - 1].isEmpty, names[names.count - 2].isEmpty {
            names.removeLast()
        }
        if names.last?.isEmpty == false {
            names.append("")
        }
    }

    private func saveAndContinue() {
        store.state.results = []

        store.state.settings = SettingsData(
            pairs: skis.count,
            rounds: rounds,
            names: skis,
            temperature: temperature,
            snowQuality: snowQuality,
            baseHardness: baseHardness
        )

        store.state.order = buildOrder()
        store.state.startedAt = Date()
        store.state.navigation = .measure
    }

    /// Snake order: odd rounds go 1→N, even rounds N→1, so consecutive runs share a pair.
    private func buildOrder() -> [OrderItem] {
        (1...rounds).flatMap { round in
            let sequence = round.isMultiple(of: 2) ? Array(skis.reversed()) : skis
            return sequence.map { OrderItem(name: $0, round: round) }
        }
    }

    /// Digits only, no leading zeros ("" if nothing remains).
    private func sanitize(_ raw: String) -> String {
        String(raw.filter(\.isNumber).drop { $0 == "0" })
    }

    private func applySkis(_ skis: [String]) {
        guard !skis.isEmpty else { return }
        names = skis + [""]
    }

    private func handleScannedPayload(_ payload: String) {
        // Preferred: {"count": Int, "names": [String]}
        struct QRSkis: Decodable { let count: Int; let names: [String] }
        if let decoded = try? JSONDecoder().decode(QRSkis.self, from: Data(payload.utf8)),
           decoded.count > 0 {
            let skis = decoded.names.map(sanitize).filter { !$0.isEmpty }
            applySkis(Array(skis.prefix(decoded.count)))
            return
        }

        // Fallback: any non-digit separates numbers, e.g. "12, 34,56", "[12,34,56]", "12 34 56".
        let skis = payload
            .split { !$0.isNumber }
            .map { sanitize(String($0)) }
            .filter { !$0.isEmpty }
        applySkis(skis)
    }
}
