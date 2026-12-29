//
//  AppSettings.swift
//  SkiTesterApp
//

import Foundation

/// App-wide settings, stored separately from `AppState` so a new measurement never resets them.
///
/// Decode every property with `decodeIfPresent` and a default value: otherwise adding
/// a setting makes previously saved settings unreadable and resets them all.
struct AppSettings: Codable, Equatable {
    /// Leave each pair's fastest or slowest run out of its average time.
    var excludeFastest = false
    var excludeSlowest = false

    /// Average of one pair's times without the excluded runs. If the exclusions
    /// would leave nothing, all times are used.
    func averageTime(_ times: [Double]) -> Double {
        var kept = times.sorted()
        if kept.count > (excludeFastest ? 1 : 0) + (excludeSlowest ? 1 : 0) {
            if excludeFastest { kept.removeFirst() }
            if excludeSlowest { kept.removeLast() }
        }
        return kept.reduce(0, +) / Double(kept.count)
    }
}

extension AppSettings {
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        excludeFastest = try values.decodeIfPresent(Bool.self, forKey: .excludeFastest) ?? false
        excludeSlowest = try values.decodeIfPresent(Bool.self, forKey: .excludeSlowest) ?? false
    }
}
