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
                ForEach(groupedResults.keys.sorted(), id: \.self) { name in
                    let results = groupedResults[name] ?? []
                    let (avgTime, avgMag) = averages(results)

                    VStack(spacing: 0) {

                        // Päärivi
                        HStack {
                            Text(name)
                            Spacer()
                            Text(fmt(avgTime))
                            Spacer()
                            Text(fmt(avgMag))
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

                VStack(spacing: 12) {
                    Button("Jaa PDF") {
                        generatePDF()
                    }
                    Button("Jaa CSV") {
                        generateCSV()
                    }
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

    /// Positions in `store.state.results` for each pair name, in measurement order.
    private var resultIndices: [String: [Int]] {
        Dictionary(grouping: store.state.results.indices, by: { store.state.results[$0].name })
    }

    private var settings: SettingsData? { store.state.settings }

    private func averages(_ results: [ResultModel]) -> (time: Double, mag: Double) {
        let n = Double(results.count)
        return (results.map(\.time).reduce(0, +) / n, results.map(\.mag_avg).reduce(0, +) / n)
    }

    /// Locale-aware, for on-screen display.
    private func fmt(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(3)))
    }

    /// Fixed "." decimal separator, for PDF/CSV export.
    private func num(_ value: Double) -> String {
        String(format: "%.3f", value)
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

    private func generatePDF() {
        let html = buildHTML()

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: 595, height: 842)
        )

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let attr = try? NSAttributedString(
                data: Data(html.utf8),
                options: [.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil
            )
            attr?.draw(in: CGRect(x: 20, y: 20, width: 555, height: 800))
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("results.pdf")
        try? data.write(to: url)
        share(url)
    }

    private func buildHTML() -> String {
        let rows = groupedResults.map { name, results -> String in
            let (avgTime, avgMag) = averages(results)
            return """
            <tr>
              <td>\(name)</td>
              <td>\(num(avgTime))</td>
              <td>\(num(avgMag))</td>
            </tr>
            """
        }.joined()

        return """
        <html>
        <body>
        <h1>Testitulokset</h1>
        <p>Päivämäärä: \(dateString)</p>
        <p>Lämpötila: \(settings?.temperature ?? 0)°C</p>
        <p>Lumi: \(settings?.snowQuality ?? "-")</p>
        <p>Pohja: \(settings?.baseHardness ?? "-")</p>
        <table border="1" width="100%">
        <tr><th>Nimi</th><th>Aika</th><th>Kiihtyvyys</th></tr>
        \(rows)
        </table>
        </body>
        </html>
        """
    }

    private func generateCSV() {
        func row(_ fields: [String]) -> String {
            fields.map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"" }
                .joined(separator: ",") + "\n"
        }

        let meta = [
            dateString,
            String(settings?.temperature ?? 0),
            settings?.snowQuality ?? "-",
            settings?.baseHardness ?? "-",
        ]

        var csv = row(["Nimi", "Kierros", "Aika", "Kiihtyvyys", "Päivämäärä", "Lämpötila", "Lumi", "Pohja"])
        for r in store.state.results {
            csv += row([r.name, String(r.round), num(r.time), num(r.mag_avg)] + meta)
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("results.csv")
        guard (try? csv.write(to: url, atomically: true, encoding: .utf8)) != nil else { return }
        share(url)
    }
}
