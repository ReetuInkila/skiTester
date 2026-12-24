import Charts
import SwiftUI

/// Descent time by round, one line per ski pair. Tapping a round shows its times in the legend.
struct RoundTimesChart: View {
    let results: [ResultModel]
    /// Pair names in the order they were entered. Fixes each pair's color, so it
    /// doesn't change with the ranking.
    let names: [String]

    @State private var selectedRound: Int? = nil

    private var lastRound: Int { results.map(\.round).max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Laskuaika kierroksittain (s)").bold()
                Text(selectedRound.map { "Kierros \($0)" } ?? "Napauta kierrosta nähdäksesi ajat")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            chart
            legend
        }
        .padding()
        .background(Color.white)
    }

    private var chart: some View {
        Chart {
            if let selectedRound {
                RuleMark(x: .value("Kierros", selectedRound))
                    .foregroundStyle(Color.gray.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
            ForEach(Array(names.enumerated()), id: \.element) { index, name in
                line(for: name, style: SeriesStyle(index: index))
            }
        }
        // Differences between skis are small compared to the times, so don't start from zero.
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXScale(domain: 1...max(lastRound, 2), range: .plotDimension(padding: 12))
        .chartXAxis {
            AxisMarks(values: Array(stride(from: 1, through: lastRound, by: (lastRound + 9) / 10))) { _ in
                // Centered below the rounds; by default the last label doesn't fit.
                AxisValueLabel(anchor: .top, collisionResolution: .disabled)
            }
        }
        .chartXAxisLabel("Kierros", alignment: .center)
        .chartGesture { proxy in
            SpatialTapGesture().onEnded { tap in
                guard let x = proxy.value(atX: tap.location.x, as: Double.self) else { return }
                let round = min(max(Int(x.rounded()), 1), lastRound)
                selectedRound = selectedRound == round ? nil : round
            }
        }
        .frame(height: 240)
        .accessibilityIdentifier("roundTimesChart")
    }

    private func line(for name: String, style: SeriesStyle) -> some ChartContent {
        let rounds = results.filter { $0.name == name }
        return ForEach(rounds.indices, id: \.self) { i in
            LineMark(
                x: .value("Kierros", rounds[i].round),
                y: .value("Aika", rounds[i].time),
                series: .value("Suksi", name)
            )
            .foregroundStyle(style.color)
            .lineStyle(style.stroke)
            .accessibilityLabel("\(name), kierros \(rounds[i].round)")
            .accessibilityValue("\(fmt(rounds[i].time)) s")
        }
    }

    private var legend: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), alignment: .leading)], alignment: .leading, spacing: 8) {
            ForEach(Array(names.enumerated()), id: \.element) { index, name in
                let style = SeriesStyle(index: index)
                HStack(spacing: 6) {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 5))
                        path.addLine(to: CGPoint(x: 24, y: 5))
                    }
                    .stroke(style.color, style: style.stroke)
                    .frame(width: 24, height: 10)
                    .accessibilityHidden(true)

                    Text(name)
                    if let selectedRound {
                        Text(time(of: name, round: selectedRound).map(fmt) ?? "–")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.subheadline)
            }
        }
    }

    private func time(of name: String, round: Int) -> Double? {
        results.first { $0.name == name && $0.round == round }?.time
    }

    private func fmt(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(3)))
    }
}

/// The colors are ordered so that neighbors stay distinguishable with color blindness.
/// After eight pairs the colors repeat with dashed lines.
private struct SeriesStyle {
    let index: Int

    private static let colors: [Color] = [
        0x257de0, 0xf47230, 0x00b894, 0xf2a600, 0xee7fac, 0x008a17, 0x6a4ce2, 0xec4647,
    ].map { (hex: Int) in
        Color(
            red: Double(hex >> 16 & 0xff) / 255,
            green: Double(hex >> 8 & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }

    var color: Color { Self.colors[index % Self.colors.count] }
    var stroke: StrokeStyle {
        StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: index < Self.colors.count ? [] : [6, 5])
    }
}
