//
//  Storage.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 19.1.2026.
//

import Foundation

enum Storage {
    private static let key = "app_state"
    private static let settingsKey = "app_settings"

    static func save(_ state: AppState) {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    static func load() -> AppState? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AppState.self, from: data)
    }

    static func saveSettings(_ settings: AppSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    static func loadSettings() -> AppSettings? {
        guard let data = UserDefaults.standard.data(forKey: settingsKey) else { return nil }
        return try? JSONDecoder().decode(AppSettings.self, from: data)
    }
}

