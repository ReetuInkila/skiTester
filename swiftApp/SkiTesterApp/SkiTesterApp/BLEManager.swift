//
//  BLEManager.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 21.1.2026.
//
//  CoreBluetooth client for your ESP32 NimBLE "UART-style" service.
//  - Subscribes to TX (notify) for JSON messages
//  - Writes ACK JSON {"id":...} to RX (write) after every received packet
//
//  UUIDs must match firmware:
//  SERVICE 6E400001-B5A3-F393-E0A9-E50E24DCCA9E
//  RX      6E400002-B5A3-F393-E0A9-E50E24DCCA9E  (phone -> device write)
//  TX      6E400003-B5A3-F393-E0A9-E50E24DCCA9E  (device -> phone notify)
//
//  Supports background restoration via CBCentralManager restore identifier and willRestoreState.
//  Simplified: Always connects to device named "SkiTester-1" and filters by the Nordic UART service.
//

import Foundation
import CoreBluetooth
import Combine

final class BLEManager: NSObject, ObservableObject {

    // MARK: - Public state

    @Published var stateText: String = "BLE: ei aloitettu"
    @Published var isConnected: Bool = false
    /// Device battery charge in percent; nil until the device has reported it.
    @Published var batteryLevel: Int? = nil

    var onTextMessage: ((String) -> Void)?

    // MARK: - UUIDs

    private let serviceUUID = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
    private let rxUUID      = CBUUID(string: "6E400002-B5A3-F393-E0A9-E50E24DCCA9E")
    private let txUUID      = CBUUID(string: "6E400003-B5A3-F393-E0A9-E50E24DCCA9E")
    // Standard Battery Service / Battery Level
    private let batteryServiceUUID = CBUUID(string: "180F")
    private let batteryLevelUUID   = CBUUID(string: "2A19")
    private let targetDeviceName = "SkiTester-1"

    // MARK: - CoreBluetooth

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var rxChar: CBCharacteristic?
    private var txChar: CBCharacteristic?

    private var isConnecting: Bool = false

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionRestoreIdentifierKey: "BLEManagerRestoreID"])
    }

    // MARK: - Control

    func start() {
        guard central.state == .poweredOn else {
            stateText = "BLE: Bluetooth ei päällä"
            return
        }

        // Drop a pending reconnect so the scan can pick the device up afresh.
        if let p = peripheral {
            central.cancelPeripheralConnection(p)
        }
        isConnecting = false
        resetConnectionState()

        central.stopScan()
        stateText = "BLE: skannataan"
        central.scanForPeripherals(withServices: [serviceUUID],
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    func stop() {
        if central.state == .poweredOn {
            central.stopScan()
            if let p = peripheral {
                central.cancelPeripheralConnection(p)
            }
        }
        resetConnectionState()
        stateText = "BLE: pysäytetty"
    }

    func sendAck(id: Any) {
        write(["id": id])
    }

    func sendClear() {
        write(["cmd": "clear"])
    }

    func connect(to peripheral: CBPeripheral) {
        guard central.state == .poweredOn else { return }
        isConnecting = true
        self.peripheral = peripheral
        self.peripheral?.delegate = self
        stateText = "BLE: yhdistetään \(peripheral.name ?? peripheral.identifier.uuidString)"
        central.stopScan()
        central.connect(peripheral, options: nil)
    }

    // MARK: - Private helpers

    /// Exact case-insensitive match against the fixed device name ("SkiTester-1").
    private func matchesTargetName(_ name: String?) -> Bool {
        guard let name = name else { return false }
        return name.caseInsensitiveCompare(targetDeviceName) == .orderedSame
    }

    private func resetConnectionState() {
        peripheral = nil
        rxChar = nil
        txChar = nil
        isConnected = false
        batteryLevel = nil
    }

    /// Continues with a peripheral handed back by state restoration.
    private func resume(_ peripheral: CBPeripheral) {
        guard peripheral.state == .connected else {
            connect(to: peripheral)
            return
        }
        isConnected = true
        stateText = "BLE: yhdistetty"
        peripheral.discoverServices([serviceUUID, batteryServiceUUID])
    }

    private func write(_ payload: [String: Any]) {
        guard let p = peripheral, let rx = rxChar else { return }
        guard let data = try? JSONSerialization.data(withJSONObject: payload) else { return }

        // Prefer .withResponse if supported; else fallback.
        let type: CBCharacteristicWriteType = rx.properties.contains(.write) ? .withResponse : .withoutResponse
        p.writeValue(data, for: rx, type: type)
    }

    private func log(_ message: String) {
        #if DEBUG
        print("[BLE] \(message)")
        #endif
    }
}

extension BLEManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        log("central state \(central.state.rawValue)")

        switch central.state {
        case .poweredOn:
            stateText = "BLE: valmis"
            if let p = peripheral {
                // Restored by iOS after a background relaunch: resume the link.
                resume(p)
            } else {
                start()
            }

        case .poweredOff:
            stateText = "BLE: Bluetooth pois"
            // Existing peripherals are invalid now; scan again once powered on.
            isConnecting = false
            resetConnectionState()

        case .unauthorized:
            stateText = "BLE: ei oikeuksia"

        case .unsupported:
            stateText = "BLE: ei tuettu"

        case .resetting:
            stateText = "BLE: resetoidaan"
            isConnecting = false
            resetConnectionState()

        case .unknown:
            fallthrough
        @unknown default:
            stateText = "BLE: tuntematon"
        }
    }


    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        let advName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let baseName = advName ?? peripheral.name
        guard matchesTargetName(baseName) else { return }

        guard !isConnecting && !isConnected else { return }
        connect(to: peripheral)
    }


    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        log("connected \(peripheral.identifier.uuidString)")
        isConnecting = false
        isConnected = true
        stateText = "BLE: yhdistetty"
        peripheral.discoverServices([serviceUUID, batteryServiceUUID])
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        log("fail connect \(error?.localizedDescription ?? "nil")")
        guard peripheral === self.peripheral else { return }
        isConnecting = false
        stateText = "BLE: yhteys epäonnistui"
        resetConnectionState()
        start()
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        log("disconnected \(error?.localizedDescription ?? "nil")")
        // Ignore disconnects we asked for ourselves (start/stop).
        guard peripheral === self.peripheral else { return }
        resetConnectionState()
        // A pending connect never times out and completes even while the phone is
        // locked, unlike scanning, which iOS throttles heavily in the background.
        connect(to: peripheral)
    }

    func centralManager(_ central: CBCentralManager, willRestoreState dict: [String : Any]) {
        log("willRestoreState")
        let peripherals = dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral] ?? []
        if let restored = peripherals.last {
            peripheral = restored
            restored.delegate = self
            // The link is resumed in centralManagerDidUpdateState(.poweredOn).
        }
    }
}

extension BLEManager: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        log("services \(peripheral.services?.map{$0.uuid.uuidString} ?? [])")
        guard error == nil else { return }
        guard let services = peripheral.services else { return }

        if let service = services.first(where: { $0.uuid == serviceUUID }) {
            peripheral.discoverCharacteristics([rxUUID, txUUID], for: service)
        }
        // Missing on older firmware; the app then simply shows no battery level.
        if let service = services.first(where: { $0.uuid == batteryServiceUUID }) {
            peripheral.discoverCharacteristics([batteryLevelUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        log("characteristics \(service.characteristics?.map{$0.uuid.uuidString} ?? [])")
        guard error == nil else { return }
        guard let chars = service.characteristics else { return }

        if service.uuid == batteryServiceUUID {
            if let battery = chars.first(where: { $0.uuid == batteryLevelUUID }) {
                peripheral.readValue(for: battery)
                peripheral.setNotifyValue(true, for: battery)
            }
            return
        }

        for c in chars {
            if c.uuid == rxUUID { rxChar = c }
            if c.uuid == txUUID { txChar = c }
        }

        if let tx = txChar {
            stateText = "BLE: kuunnellaan"
            peripheral.setNotifyValue(true, for: tx)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateNotificationStateFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error = error {
            log("notify state error \(error.localizedDescription)")
            return
        }
        log("notify state \(characteristic.uuid.uuidString) isNotifying=\(characteristic.isNotifying)")

        if characteristic.uuid == txUUID {
            stateText = characteristic.isNotifying ? "BLE: kuunnellaan" : "BLE: notify pois"
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if error == nil, characteristic.uuid == batteryLevelUUID {
            // Empty until the device has measured its battery.
            if let percent = characteristic.value?.first, percent <= 100 {
                batteryLevel = Int(percent)
            }
            return
        }

        guard error == nil,
              characteristic.uuid == txUUID,
              let data = characteristic.value,
              let text = String(data: data, encoding: .utf8)
        else { return }

        // The firmware expects an ACK for every packet carrying an id.
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let id = json["id"] {
            sendAck(id: id)
        }

        onTextMessage?(text)
    }
}
