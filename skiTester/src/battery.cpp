#include <Arduino.h>
#include "config.h"
#include "battery.h"
#include "ble_server.h"

// Alle tämän jännitteen lukema ei voi tulla kytketystä akusta (esim. jakaja puuttuu).
static const uint32_t BATTERY_MIN_VALID_MV = 2500;

struct CurvePoint { uint16_t mv; uint8_t percent; };

// LiPo-kennon tyypillinen purkauskäyrä, suurimmasta pienimpään.
static const CurvePoint CURVE[] = {
  {4150, 100}, {4050, 90}, {3970, 80}, {3910, 70}, {3850, 60}, {3810, 50},
  {3780, 40}, {3750, 30}, {3700, 20}, {3600, 10}, {3300, 0},
};
static const size_t CURVE_LEN = sizeof(CURVE) / sizeof(CURVE[0]);

uint8_t batteryPercent(uint32_t mv)
{
  if (mv >= CURVE[0].mv) return 100;
  for (size_t i = 1; i < CURVE_LEN; i++)
  {
    const CurvePoint &hi = CURVE[i - 1];
    const CurvePoint &lo = CURVE[i];
    if (mv >= lo.mv)
      return lo.percent + (mv - lo.mv) * (hi.percent - lo.percent) / (hi.mv - lo.mv);
  }
  return 0;
}

static uint32_t readBatteryMv()
{
  uint32_t sum = 0;
  for (int i = 0; i < 16; i++) sum += analogReadMilliVolts(BATTERY_PIN);
  return sum / 16 * 2; // Jännitteenjakaja 1M + 1M puolittaa akun jännitteen
}

void updateBattery()
{
  static bool measured = false;
  static unsigned long last_ms = 0;
  if (measured && millis() - last_ms < BATTERY_INTERVAL_MS) return;
  measured = true;
  last_ms = millis();

  uint32_t mv = readBatteryMv();
  Serial.print("Battery mV: ");
  Serial.println(mv);

  if (mv >= BATTERY_MIN_VALID_MV) setBatteryLevel(batteryPercent(mv));
}
