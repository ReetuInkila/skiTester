# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository scope

This directory (`swiftApp/SkiTesterApp`) is the iOS SwiftUI client, one part of a larger `skiTester` monorepo (`/Users/reetu/Dev/skiTester`) that also contains:
- `skiTester/` — PlatformIO/Arduino firmware for the ESP32 measurement device (the BLE peripheral this app talks to)
- `circuit/` — KiCad PCB design files
- `3d_models/` — enclosure/mount models
- `reactNativeApp/` — an inactive alternate client (per the repo README, only the SwiftUI app is under active development)

The purpose of the whole project: a DIY ski glide tester. Two magnet gates measure elapsed time and average acceleration for a ski run; this app configures test runs, receives results from the ESP32 device over BLE, and exports them.

## Build, run, test

This is a standard Xcode project (`SkiTesterApp.xcodeproj`, not SPM) — the `.xcodeproj` itself is gitignored, so it exists only locally.

```bash
# Build for simulator
xcodebuild -project SkiTesterApp.xcodeproj -scheme SkiTesterApp \
  -destination 'platform=iOS Simulator,name=Any iOS Simulator Device' build

# Run all tests
xcodebuild -project SkiTesterApp.xcodeproj -scheme SkiTesterApp \
  -destination 'platform=iOS Simulator,name=Any iOS Simulator Device' test

# Run a single test
xcodebuild -project SkiTesterApp.xcodeproj -scheme SkiTesterApp \
  -destination 'platform=iOS Simulator,name=Any iOS Simulator Device' \
  -only-testing:SkiTesterAppTests/SkiTesterAppTests/testExample test
```

There is one scheme (`SkiTesterApp`) and two test targets: `SkiTesterAppTests` (unit) and `SkiTesterAppUITests` (UI). Unit tests cover result recording and resume after relaunch; the UI tests are only scaffolding.

BLE features (device discovery, connect) require a physical device or a Mac target with Bluetooth; the iOS Simulator cannot exercise CoreBluetooth peripheral scanning.

## Architecture

**Single-store, enum-driven navigation.** There is no `NavigationLink`/multi-screen push stack. `AppStore` (`AppStore.swift`) is one `@MainActor ObservableObject` holding a single `AppState` (`AppState.swift`), injected app-wide via `.environmentObject`. `SkiTesterAppApp.swift` switches on `store.state.navigation: Route` (`.start`, `.settings`, `.measure`, `.results`) to pick the root view. Screens change flow by mutating `store.state.navigation` directly — there's no router/coordinator object.

**Persistence is UserDefaults.** `Storage.swift` JSON-encodes the whole `AppState` into `UserDefaults` under key `"app_state"`; `AppStore.init()` loads it synchronously at launch, resuming in `.measure` if a run was in progress and otherwise at `.start`. Every `store.state` change is saved automatically (`didSet`).

**BLE transport layer (`BLEManager.swift`)** wraps CoreBluetooth as a UART-style link to the ESP32 firmware (NimBLE), matching `skiTester/src/ble_server.cpp`:
- Service `6E400001-...`, RX characteristic `6E400002-...` (phone→device writes), TX `6E400003-...` (device→phone notify).
- Scans for the UART service and auto-connects to the device named exactly `SkiTester-1` (case-insensitive); there is no device-selection UI.
- One app-wide `BLEManager` is created in `SkiTesterAppApp`, started at launch, and kept connected across screens; `MeasurementSession` sets `onTextMessage` to receive traffic.
- **Background operation:** `MeasurementSession` records results without any view, and `SkiTesterAppApp.init()` creates store/BLE/session eagerly, because iOS can relaunch the app in the background with no UI. Don't move message handling into a view. After a disconnect the app issues a pending `connect` (not a scan), which completes while the phone is locked.
- Uses `CBCentralManagerOptionRestoreIdentifierKey` for state restoration; `willRestoreState` re-attaches the delegate, and `resume(_:)` rediscovers characteristics once Bluetooth is powered on.
- Every inbound JSON message that carries an `id` gets an ACK written back on RX (`sendAck`) — the firmware expects this per-packet handshake.

**Message protocol** (JSON over the TX/RX characteristics, matched by `StatusCode` in `AppState.swift` and handled in `MeasurementSession.handleMessage`): `status` field drives a switch — `idle`(0)/`start`(1)/`result`(2, carries `mag_avg` + `time`)/`error`(3, carries `message`)/`imuStatus`(4, carries `imu_cal`). A `result` message appends a `ResultModel` for the next `OrderItem` (the measurement position is `results.count`, so "Jatka edellistä" resumes where it left off), and auto-navigates to `.results` once the order is exhausted. Results are ignored unless navigation is `.measure`.

**Resent results:** the firmware resends each result until it is ACKed, so `handleMessage` ACKs only after the result is saved. `AppStore.recordResult` skips packets already handled (`boot`-`id`, kept in `handledPackets`) and runs measured before `startedAt` (from `age`). New `AppState` fields must be optional, or state saved by older versions fails to decode.

**Notifications:** `ResultNotification` shows the latest result and next pair when the app isn't active; permission is requested when the measurement screen opens.

**Test run flow**: `SettingsView` builds `store.state.order: [OrderItem]` — a boustrophedon (snake) sequence alternating ski-pair direction each round so consecutive measurements share a pair — then navigates to `.measure`. Ski pairs can be entered manually or via `QRScannerView`, which decodes either a JSON payload (`{"count":Int,"names":[String]}`) or falls back to loose numeric parsing from arbitrary QR text.

**UI language is Finnish** (all user-facing strings, e.g. "Yhdistetään...", "Mittaus valmis") — keep new UI text consistent with this unless told otherwise.

## Conventions to know

- Views read/write `store.state` directly (no reducers/actions) — mutations happen inline in view code and button closures.
- CoreBluetooth delegate callbacks run on the main queue (passed at init), so `BLEManager` and `MeasurementSession` update `@Published` state directly.
- `Info.plist` declares `UIBackgroundModes` for Bluetooth to support background BLE restoration — don't remove without understanding the restore-identifier flow above.
