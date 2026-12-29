import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var store: AppStore
    @State private var expandedNames: Set<String> = []
    @State private var pendingDelete: Int? = nil

    private let dateString = DateFormatter.localizedString(
        from: Date(),
        dateStyle: .medium,
        timeStyle: .short
    )

    var body: some View {
        VStack(alignment: .leading) {

            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text(dateString)
                Text("Lämpötila: \(settings?.temperature ?? 0)°C")
                Text("Lumi: \(settings?.snowQuality ?? "-")")
                Text("Pohja: \(settings?.baseHardness ?? "-")")
            }
            .padding()

            // Taulukon otsikko
            HStack {
                Text("Nimi").bold()
                Spacer()
                Text("Aika").bold()
                Spacer()
                Text("Kiihtyvyys").bold()
            }
            .padding(.horizontal)

            ScrollView {
                let ranking = rankedResults
                ForEach(ranking, id: \.name) { pair in
                    let name = pair.name

                    VStack(spacing: 0) {

                        // Päärivi
                        HStack {
                            Text(name)
                            Spacer()
                            // The best pair shows its average time, the others the gap to it.
                            Text(name == ranking.first?.name
                                 ? fmt(pair.time)
                                 : "+" + fmt(pair.time - (ranking.first?.time ?? 0)))
                            Spacer()
                            Text(fmt(pair.mag))
                        }
                        .padding()
                        .background(Color.white)
                        .onTapGesture {
                            toggle(name)
                        }

                        // Kierrokset
                        if expandedNames.contains(name) {
                            ForEach(resultIndices[name] ?? [], id: \.self) { i in
                                let r = store.state.results[i]
                                HStack {
                                    Text("Kierros \(r.round)")
                                    Spacer()
                                    Text(fmt(r.time))
                                    Spacer()
                                    Text(fmt(r.mag_avg))
                                    Button {
                                        pendingDelete = i
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                    .buttonStyle(.borderless)
                                    .padding(.leading, 8)
                                    .accessibilityLabel("Poista kierros \(r.round)")
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.15))
                            }
                        }
                    }
                }

                // A single round has nothing to draw a line between.
                if store.state.results.contains(where: { $0.round > 1 }) {
                    RoundTimesChart(results: store.state.results, names: pairNames)
                        .padding(.top)
                }

                Button("Jaa Excel") {
                    generateExcel()
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .alert(
            "Poistetaanko tulos?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            presenting: pendingDelete
        ) { i in
            Button("Poista", role: .destructive) {
                pendingDelete = nil
                store.deleteResult(at: i)
                // The freed slot is measured next.
                store.state.navigation = .measure
                Storage.save(store.state)
            }
            Button("Peruuta", role: .cancel) { pendingDelete = nil }
        } message: { i in
            if store.state.results.indices.contains(i) {
                let r = store.state.results[i]
                Text("\(r.name), kierros \(r.round). Myöhemmät tulokset siirtyvät yhden paikan aiemmaksi, ja palaat mittaukseen mittaamaan puuttuvan kierroksen.")
            }
        }
    }

    // MARK: - Data

    private var groupedResults: [String: [ResultModel]] {
        Dictionary(grouping: store.state.results, by: \.name)
    }

    /// Pair averages from the shortest average time to the longest; ties by name.
    private var rankedResults: [(name: String, time: Double, mag: Double)] {
        groupedResults
            .map { name, results in
                let (time, mag) = averages(results)
                return (name: name, time: time, mag: mag)
            }
            .sorted { ($0.time, $0.name) < ($1.time, $1.name) }
    }

    /// Positions in `store.state.results` for each pair name, in measurement order.
    private var resultIndices: [String: [Int]] {
        Dictionary(grouping: store.state.results.indices, by: { store.state.results[$0].name })
    }

    /// Unique pair names in measurement order, which on the first round is the entry order.
    private var pairNames: [String] {
        var seen: Set<String> = []
        return store.state.results.map(\.name).filter { seen.insert($0).inserted }
    }

    private var settings: SettingsData? { store.state.settings }

    /// The exclusion settings apply only to the time.
    private func averages(_ results: [ResultModel]) -> (time: Double, mag: Double) {
        let n = Double(results.count)
        return (store.appSettings.averageTime(results.map(\.time)), results.map(\.mag_avg).reduce(0, +) / n)
    }

    /// Locale-aware, for on-screen display.
    private func fmt(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(3)))
    }

    // MARK: - Actions

    private func toggle(_ name: String) {
        if expandedNames.remove(name) == nil {
            expandedNames.insert(name)
        }
    }

    private func share(_ url: URL) {
        let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        scene?.windows.first?.rootViewController?.present(vc, animated: true)
    }

    private func generateExcel() {
        let now = Date()
        let data = ResultsWorkbook.data(
            ranking: rankedResults.map { ($0.name, $0.time) },
            settings: settings,
            date: now
        )
        let url = Self.exportURL(date: now)
        guard (try? data.write(to: url)) != nil else { return }
        share(url)
    }

    /// For example "Suksitesti_2026-11-13_11-30.xlsx"; no spaces or extra dots.
    static func exportURL(date: Date) -> URL {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm"
        return FileManager.default.temporaryDirectory
            .appendingPathComponent("Suksitesti_\(formatter.string(from: date)).xlsx")
    }
}
