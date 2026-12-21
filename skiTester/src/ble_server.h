#ifndef BLE_SERVER_H
#define BLE_SERVER_H

// Lähettää tilaviestin kerran, jos puhelin on yhdistetty. Tulokset: queueResult().
void notifyClients(StatusCode status,
                   const String& message = "",
                   int imu_cal = 0);

// Lisää tuloksen jonoon; se lähetetään uudelleen, kunnes puhelin kuittaa sen.
void queueResult(float mag_avg, float total);

// Lähettää jonon ensimmäisen tuloksen tarvittaessa. Kutsu joka loop()-kierroksella.
void sendPendingResults();

// Hylkää kaikki lähettämättömät tulokset.
void clearPendingResults();

// Call this once from setup()
void initBLE();

// Returns true (once) if the phone requested a state reset via {"cmd":"clear"} on RX.
bool consumeClearRequest();

#endif