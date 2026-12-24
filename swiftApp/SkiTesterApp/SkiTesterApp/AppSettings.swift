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
}
