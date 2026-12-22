//
//  BatteryLabel.swift
//  SkiTesterApp
//
//  Battery charge of the measurement device; turns red when low.
//

import SwiftUI

struct BatteryLabel: View {
    let level: Int

    private var isLow: Bool { level <= 20 }

    static func symbolName(for level: Int) -> String {
        switch level {
        case ..<13: "battery.0percent"
        case ..<38: "battery.25percent"
        case ..<63: "battery.50percent"
        case ..<88: "battery.75percent"
        default: "battery.100percent"
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: Self.symbolName(for: level))
            Text(isLow ? "Akku vähissä \(level) %" : "\(level) %")
        }
        .font(.footnote)
        .foregroundColor(isLow ? .red : .primary)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Laitteen akku \(level) prosenttia")
    }
}
