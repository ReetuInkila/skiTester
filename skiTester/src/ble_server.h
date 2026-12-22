#ifndef BLE_SERVER_H
#define BLE_SERVER_H

// Public API: same signature as before.
void notifyClients(StatusCode status,
                   float mag_avg = 0.0f,
                   float total = 0.0f,
                   const String& message = "",
                   int imu_cal = 0);

// Call this once from setup()
void initBLE();

// Returns true (once) if the phone requested a state reset via {"cmd":"clear"} on RX.
bool consumeClearRequest();

// Päivittää akun varauksen (0-100 %) vakiomuotoiseen Battery Service -palveluun.
void setBatteryLevel(uint8_t percent);

#endif