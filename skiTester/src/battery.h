#ifndef BATTERY_H
#define BATTERY_H

#include <stdint.h>

// Muuntaa yhden LiPo-kennon jännitteen (mV) arvioiduksi varaukseksi (0-100 %).
uint8_t batteryPercent(uint32_t mv);

// Mittaa akun ja päivittää tason BLE:hen enintään kerran BATTERY_INTERVAL_MS:ssä.
// Kutsu loop():sta vain, kun ajo ei ole käynnissä.
void updateBattery();

#endif
