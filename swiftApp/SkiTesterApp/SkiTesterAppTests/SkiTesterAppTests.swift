//
//  SkiTesterAppTests.swift
//  SkiTesterAppTests
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import XCTest
@testable import SkiTesterApp

/// Results must be recorded without any view, as happens while the phone is locked.
@MainActor
final class SkiTesterAppTests: XCTestCase {
    private let order = [OrderItem(name: "12", round: 1), OrderItem(name: "7", round: 1)]
    private let result = #"{"status":2,"id":5,"time":3.25,"mag_avg":1.5}"#

    override func setUp() async throws {
        UserDefaults.standard.removeObject(forKey: "app_state")
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: "app_state")
    }

    private func measuringStore() -> AppStore {
        let store = AppStore()
        store.state.order = order
        store.state.navigation = .measure
        return store
    }

    func testResultMessagesAreRecordedWithoutAView() {
        let store = measuringStore()
        let ble = BLEManager()
        let session = MeasurementSession(store: store, ble: ble)

        ble.onTextMessage?(result)
        XCTAssertEqual(store.state.results.map(\.name), ["12"])
        XCTAssertEqual(store.state.results.first?.time, 3.25)
        XCTAssertEqual(store.state.navigation, .measure)
        XCTAssertEqual(session.statusText, "Mittaus valmis")

        ble.onTextMessage?(result)
        XCTAssertEqual(store.state.results.map(\.name), ["12", "7"])
        XCTAssertEqual(store.state.navigation, .results)

        ble.onTextMessage?(result)
        XCTAssertEqual(store.state.results.count, 2, "extra runs after the last one are ignored")
    }

    func testOngoingMeasurementResumesAfterRelaunch() {
        measuringStore().recordResult(magAvg: 1, time: 2)

        let relaunched = AppStore()
        XCTAssertEqual(relaunched.state.navigation, .measure)
        XCTAssertEqual(relaunched.state.currentOrder?.name, "7")
        XCTAssertTrue(relaunched.recordResult(magAvg: 1, time: 2))
    }

    func testMeasurementResumesEvenBeforeFirstResult() {
        _ = measuringStore()
        XCTAssertEqual(AppStore().state.currentOrder?.name, "12")
        XCTAssertEqual(AppStore().state.navigation, .measure)
    }

    func testFinishedMeasurementRelaunchesToStart() {
        let store = measuringStore()
        store.recordResult(magAvg: 1, time: 2)
        store.recordResult(magAvg: 1, time: 2)
        XCTAssertEqual(AppStore().state.navigation, .start)
        XCTAssertEqual(AppStore().state.results.count, 2)
    }

    func testResultsAreIgnoredOutsideMeasurement() {
        let store = measuringStore()
        store.state.navigation = .start
        XCTAssertFalse(store.recordResult(magAvg: 1, time: 2))
        XCTAssertTrue(store.state.results.isEmpty)
    }

    func testResentResultIsRecordedOnlyOnce() {
        let store = measuringStore()
        let ble = BLEManager()
        let session = MeasurementSession(store: store, ble: ble)
        let first = #"{"status":2,"id":5,"boot":4294967295,"age":3,"time":3.25,"mag_avg":1.5}"#
        let afterReboot = #"{"status":2,"id":5,"boot":77,"age":0,"time":4,"mag_avg":1.5}"#

        ble.onTextMessage?(first)
        ble.onTextMessage?(first)
        XCTAssertEqual(store.state.results.count, 1)

        // Also recognised after the app has been relaunched.
        let relaunched = AppStore()
        let ble2 = BLEManager()
        let session2 = MeasurementSession(store: relaunched, ble: ble2)
        ble2.onTextMessage?(first)
        XCTAssertEqual(relaunched.state.results.count, 1)

        // The same id from a restarted tester is a new result.
        ble2.onTextMessage?(afterReboot)
        XCTAssertEqual(relaunched.state.results.map(\.time), [3.25, 4])
        withExtendedLifetime((session, session2)) {}
    }

    func testResultMeasuredBeforeThisMeasurementIsIgnored() {
        let store = measuringStore()
        store.state.startedAt = Date(timeIntervalSinceNow: -60)
        let ble = BLEManager()
        let session = MeasurementSession(store: store, ble: ble)

        ble.onTextMessage?(#"{"status":2,"id":1,"boot":1,"age":600,"time":9,"mag_avg":1}"#)
        XCTAssertTrue(store.state.results.isEmpty)

        ble.onTextMessage?(#"{"status":2,"id":2,"boot":1,"age":30,"time":3,"mag_avg":1}"#)
        XCTAssertEqual(store.state.results.map(\.time), [3])
        withExtendedLifetime(session) {}
    }

    func testStateSavedByOlderVersionStillLoads() throws {
        let old = #"{"navigation":{"measure":{}},"order":[{"name":"12","round":1}],"results":[],"currentRound":0,"currentPair":0}"#
        let state = try JSONDecoder().decode(AppState.self, from: Data(old.utf8))
        XCTAssertEqual(state.currentOrder?.name, "12")
    }

    func testNotificationText() {
        let store = measuringStore()
        XCTAssertNil(ResultNotification.text(for: store.state))

        store.recordResult(magAvg: 1, time: 3.2141)
        XCTAssertEqual(ResultNotification.text(for: store.state)?.title, "Pari 12: 3,214 s")
        XCTAssertEqual(ResultNotification.text(for: store.state)?.body, "Seuraavaksi: pari 7, kierros 1 (2 / 2)")

        store.recordResult(magAvg: 1, time: 3)
        XCTAssertEqual(ResultNotification.text(for: store.state)?.body, "Kaikki mittaukset valmiit")
    }
}
