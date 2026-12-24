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

    @MainActor
    func testExcelExport() throws {
        let settings = SettingsData(
            pairs: 2, rounds: 1, names: ["758", "496"],
            temperature: -7, snowQuality: "Uusi & <tykki>", baseHardness: "Pehmeä"
        )
        let date = try XCTUnwrap(Calendar(identifier: .gregorian).date(
            from: DateComponents(year: 2026, month: 11, day: 13, hour: 11, minute: 30)
        ))
        XCTAssertEqual(
            ResultsView.exportURL(date: date).lastPathComponent,
            "Suksitesti_2026-11-13_11-30.xlsx"
        )

        // Entries are stored uncompressed, so the XML is readable in the archive.
        let data = ResultsWorkbook.data(ranking: [("758", 3.25), ("496", 3.335)], settings: settings, date: date)
        XCTAssertEqual(data.prefix(4), Data([0x50, 0x4b, 0x03, 0x04]))
        for part in [
            #"<c r="A2" s="2"><v>46339.479"#,
            #"<c r="B2" s="3" t="inlineStr"><is><t xml:space="preserve">758</t>"#,
            #"<c r="C2" s="1"><v>0</v>"#,
            #"<c r="C3" s="1"><v>0.085</v>"#,
            #"<c r="D3" s="1"><v>-7</v>"#,
            "Uusi &amp; &lt;tykki&gt;",
            "Pehmeä",
        ] {
            XCTAssertNotNil(data.range(of: Data(part.utf8)), part)
        }
    }

    @MainActor
    func testAverageTimeExclusions() throws {
        let times = [4.0, 1.0, 2.0, 3.5]
        XCTAssertEqual(AppSettings().averageTime(times), 2.625)
        XCTAssertEqual(AppSettings(excludeFastest: true).averageTime(times), 9.5 / 3, accuracy: 1e-9)
        XCTAssertEqual(AppSettings(excludeSlowest: true).averageTime(times), 6.5 / 3, accuracy: 1e-9)

        let both = AppSettings(excludeFastest: true, excludeSlowest: true)
        XCTAssertEqual(both.averageTime(times), 2.75)
        // Only one run is removed when several share the fastest time.
        XCTAssertEqual(both.averageTime([1, 1, 4]), 1)
        // Too few runs: all are used.
        XCTAssertEqual(both.averageTime([1, 2]), 1.5)
        XCTAssertEqual(AppSettings(excludeFastest: true).averageTime([3]), 3)
    }

    @MainActor
    func testSettingsDecoding() throws {
        let settings = AppSettings(excludeFastest: true, excludeSlowest: true)
        XCTAssertEqual(try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings)), settings)
        // Saved before these settings existed.
        XCTAssertEqual(try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8)), AppSettings())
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
