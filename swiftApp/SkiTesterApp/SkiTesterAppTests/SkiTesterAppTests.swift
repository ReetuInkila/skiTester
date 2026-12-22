//
//  SkiTesterAppTests.swift
//  SkiTesterAppTests
//
//  Created by Reetu Inkilä on 12.1.2026.
//

import XCTest
@testable import SkiTesterApp

final class SkiTesterAppTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    private func makeStore(navigation: Route) -> AppStore {
        var state = AppState()
        state.navigation = navigation
        state.order = [OrderItem(name: "12", round: 1), OrderItem(name: "34", round: 1)]
        Storage.save(state)
        return AppStore()
    }

    @MainActor
    func testResultsAreRecordedAndSavedWithoutAView() throws {
        let saved = Storage.load()
        defer { Storage.save(saved ?? AppState()) }

        // Launching with a measurement in progress resumes it.
        let store = makeStore(navigation: .measure)
        XCTAssertEqual(store.state.navigation, .measure)

        store.handleMessage(#"{"status":2,"id":1,"time":3.25,"mag_avg":1.5}"#)
        XCTAssertEqual(Storage.load()?.results.map(\.name), ["12"])
        XCTAssertEqual(Storage.load()?.results.first?.time, 3.25)

        store.handleMessage(#"{"status":2,"id":2,"time":3.5,"mag_avg":1.5}"#)
        XCTAssertEqual(store.state.navigation, .results)
        XCTAssertEqual(Storage.load()?.navigation, .results)
        XCTAssertEqual(Storage.load()?.results.count, 2)
    }

    @MainActor
    func testResultsAreIgnoredOutsideMeasurement() throws {
        let saved = Storage.load()
        defer { Storage.save(saved ?? AppState()) }

        let store = makeStore(navigation: .results)
        XCTAssertEqual(store.state.navigation, .start)
        store.handleMessage(#"{"status":2,"id":1,"time":3.25,"mag_avg":1.5}"#)
        XCTAssertTrue(store.state.results.isEmpty)
    }

    @MainActor
    func testBatterySymbolsExist() throws {
        for level in 0...100 {
            XCTAssertNotNil(UIImage(systemName: BatteryLabel.symbolName(for: level)), "\(level)")
        }
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}
