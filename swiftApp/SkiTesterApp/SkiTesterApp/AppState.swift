import Foundation

//
//  AppState.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 12.1.2026.
//

enum Route: Codable {
    case start
    case settings
    case measure
    case results
}

enum StatusCode: Int {
    case idle       = 0
    case start      = 1
    case result     = 2
    case error      = 3
    case imuStatus  = 4
}

struct AppState: Codable {
    var navigation: Route = .start
    var order: [OrderItem] = []
    var results: [ResultModel] = []
    var settings: SettingsData? = nil
    var currentRound: Int = 0
    var currentPair: Int = 0

    // Optional so that states saved by older versions still decode.
    /// When the current measurement was set up; older results from the tester are ignored.
    var startedAt: Date? = nil
    /// Recently handled result packets ("boot-id"), to recognise resent ones.
    var handledPackets: [String]? = nil

    /// Next run to measure, or nil when every run has a result.
    var currentOrder: OrderItem? {
        order.indices.contains(results.count) ? order[results.count] : nil
    }
}

struct OrderItem: Codable {
    let name: String
    let round: Int
}

struct ResultModel: Codable {
    let name: String
    let round: Int
    let mag_avg: Double
    let time: Double
}

struct SettingsData: Codable {
    let pairs: Int
    let rounds: Int
    let names: [String]
    let temperature: Int
    let snowQuality: String
    let baseHardness: String
}


