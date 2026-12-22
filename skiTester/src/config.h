#ifndef CONFIG_H
#define CONFIG_H

#include <Arduino.h>
#include "config.h"

enum StatusCode : uint8_t {
  STATUS_IDLE       = 0,
  STATUS_START      = 1,
  STATUS_RESULT     = 2,
  STATUS_ERROR      = 3,
  STATUS_IMU_STATUS = 4
};
// Anturin pinni
#define SENSOR_PIN 22

// Akun jännite FireBeetlen omalta jännitteenjakajalta (IO34 / A2, ADC1)
#define BATTERY_PIN 34
#define BATTERY_INTERVAL_MS 60000 // Akun mittausväli millisekunteina

// BNO08X pinnimääritykset
#define BNO08X_CS 25
#define BNO08X_INT 26
#define BNO08X_RESET 14

// Mittaustiheys ja max pituus
#define max_measurement_time 30 // Maksimi mittausaika sekunteina
#define measurement_interval 100 // Mittaustaajuus hertzeinä

// Viesti puskurin maksimi pituus
#define MSG_LIMIT 200

#endif
