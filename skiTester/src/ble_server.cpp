#include "config.h"
#include "ble_server.h"
#include "result_queue.h"
#include <Arduino.h>
#include <NimBLEDevice.h>
#include <algorithm>
#include <vector>
#include <ArduinoJson.h>

static String errorMessage = "";
static volatile bool clearRequested = false;

static const char* BLE_DEVICE_NAME = "SkiTester-1";
static const NimBLEUUID SERVICE_UUID("6E400001-B5A3-F393-E0A9-E50E24DCCA9E"); // Nordic UART style
static const NimBLEUUID TX_UUID     ("6E400003-B5A3-F393-E0A9-E50E24DCCA9E"); // Notify (device -> phone)
static const NimBLEUUID RX_UUID     ("6E400002-B5A3-F393-E0A9-E50E24DCCA9E"); // Write  (phone -> device)

static NimBLEServer* pServer = nullptr;
static NimBLECharacteristic* pTx = nullptr;
static NimBLECharacteristic* pRx = nullptr;

static volatile bool bleClientConnected = false;

// Kuittaamattomat tulokset (RAM-muistissa, joten ne häviävät virran katketessa)
static ResultQueue<RESULT_QUEUE_SIZE> pendingResults;

// Satunnainen käynnistystunniste: id:t alkavat alusta joka käynnistyksellä, joten puhelin
// tunnistaa uudelleen lähetetyn tuloksen parista boot + id.
static uint32_t bootId = 0;

// RX write callback: handles the phone's per-packet ACKs and its {"cmd":"clear"} request.
class RxCallbacks : public NimBLECharacteristicCallbacks {
  void onWrite(NimBLECharacteristic* chr, NimBLEConnInfo& connInfo) override {
    std::string v = chr->getValue();
    if (v.empty()) return;

    String received((const char*)v.data(), v.size());
    Serial.print("Received from client: ");
    Serial.println(received);

    StaticJsonDocument<128> doc;
    if (deserializeJson(doc, received) != DeserializationError::Ok) return;

    if (!doc["cmd"].isNull() && doc["cmd"] == "clear") {
      clearRequested = true;
    } else if (!doc["id"].isNull()) {
      Serial.print("Ack received for id: ");
      Serial.println(doc["id"].as<uint32_t>());
      pendingResults.acknowledge(doc["id"].as<uint32_t>());
    }
  }
};

class ServerCallbacks : public NimBLEServerCallbacks {
  void onConnect(NimBLEServer* s, NimBLEConnInfo& connInfo) override {
    bleClientConnected = true;
    Serial.println("BLE client connected");
    notifyClients(STATUS_IDLE);
  }

  void onDisconnect(NimBLEServer* s, NimBLEConnInfo& connInfo, int reason) override {
    bleClientConnected = false;
    Serial.print("BLE client disconnected, reason: ");
    Serial.println(reason);

    // Keep advertising so the phone can reconnect
    NimBLEDevice::startAdvertising();
  }
};

static uint32_t nextMsgId = 1;

static void sendJson(const JsonDocument& doc) {
  String json;
  serializeJson(doc, json);

  if (bleClientConnected && pTx != nullptr) {
    Serial.print("Sending notification: ");
    Serial.println(json);
    pTx->notify((const uint8_t*)json.c_str(), json.length());
  } else {
    Serial.println("Client not connected, message not sent");
  }
}

// Public API: now stamps every message with a monotonically increasing "id" so the
// phone's per-packet ACK (write of {"id":...} back to RX) has something to ACK.
void notifyClients(StatusCode status,
                   const String& message,
                   int imu_cal) {
  Serial.print("NotifyClients called with status: ");
  Serial.println(status);

  StaticJsonDocument<256> doc;

  doc["status"] = status;
  doc["id"] = nextMsgId++;

  if (status == STATUS_IMU_STATUS) {
    doc["imu_cal"] = imu_cal;
  }

  if (status == STATUS_ERROR || !message.isEmpty()) {
    doc["message"] = message;
  }

  sendJson(doc);
}

void queueResult(float mag_avg, float total) {
  if (!pendingResults.push({nextMsgId++, mag_avg, total, millis()})) {
    Serial.println("Result queue full, oldest result dropped");
  }
}

void sendPendingResults() {
  const PendingResult* r = pendingResults.update(millis(), bleClientConnected, RESULT_RETRY_MS);
  if (r == nullptr) return;

  StaticJsonDocument<256> doc;
  doc["status"] = STATUS_RESULT;
  doc["id"] = r->id;
  doc["boot"] = bootId;
  doc["age"] = (millis() - r->finished_at) / 1000;  // Sekunteja mittauksen päättymisestä
  doc["time"] = r->time;
  doc["mag_avg"] = r->mag_avg;
  sendJson(doc);
}

void clearPendingResults() {
  pendingResults.clear();
}

bool consumeClearRequest() {
  if (!clearRequested) return false;
  clearRequested = false;
  return true;
}

// Call this once from setup()
void initBLE() {
  Serial.println("Starting BLE...");
  NimBLEDevice::init(BLE_DEVICE_NAME);
  bootId = esp_random();
  NimBLEDevice::setPower(ESP_PWR_LVL_P9); // max TX power
  NimBLEDevice::setSecurityAuth(false, false, false);

  pServer = NimBLEDevice::createServer();
  pServer->setCallbacks(new ServerCallbacks());

  NimBLEService* svc = pServer->createService(SERVICE_UUID);

  pTx = svc->createCharacteristic(
      TX_UUID,
      NIMBLE_PROPERTY::NOTIFY
  );

  pRx = svc->createCharacteristic(
      RX_UUID,
      NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::WRITE_NR
  );
  pRx->setCallbacks(new RxCallbacks());

  svc->start();

  NimBLEAdvertising* adv = NimBLEDevice::getAdvertising();

  NimBLEAdvertisementData ad;
  ad.setName(BLE_DEVICE_NAME);
  ad.addServiceUUID(SERVICE_UUID);
  adv->setAdvertisementData(ad);

  adv->setScanResponseData(NimBLEAdvertisementData());
  adv->start();



  Serial.println("BLE started, advertising");
}
