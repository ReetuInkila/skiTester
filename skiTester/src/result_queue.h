#ifndef RESULT_QUEUE_H
#define RESULT_QUEUE_H

#include <stddef.h>
#include <stdint.h>

// Yksi mittaustulos, joka odottaa puhelimen kuittausta
struct PendingResult {
  uint32_t id;
  float mag_avg;
  float time;            // Mittausaika sekunteina
  uint32_t finished_at;  // millis() mittauksen päättyessä
};

// FIFO-jono kuittaamattomille tuloksille. Vain jonon ensimmäistä lähetetään,
// kunnes puhelin kuittaa sen, joten tulokset saapuvat aina mittausjärjestyksessä.
// push() ja update() kutsutaan loop()-säikeestä, acknowledge() BLE-säikeestä.
template <size_t CAPACITY>
class ResultQueue {
public:
  // Palauttaa false, jos jono oli täynnä ja vanhin tulos jouduttiin hylkäämään
  bool push(const PendingResult& r) {
    bool dropped = count == CAPACITY;
    if (dropped) pop();
    items[(head + count) % CAPACITY] = r;
    count++;
    return !dropped;
  }

  // Merkitsee lähetetyn tuloksen kuitatuksi; muut id:t ohitetaan
  void acknowledge(uint32_t id) {
    if (id != 0 && id == in_flight) acked = true;
  }

  // Poistaa kuitatun tuloksen ja palauttaa nyt lähetettävän tuloksen tai nullptr
  const PendingResult* update(uint32_t now, bool connected, uint32_t retry_ms) {
    if (acked) pop();
    if (!connected || count == 0) return nullptr;
    if (in_flight != 0 && now - sent_at < retry_ms) return nullptr;
    in_flight = items[head].id;
    sent_at = now;
    return &items[head];
  }

  void clear() {
    while (count) pop();
  }

  size_t size() const { return count; }

private:
  void pop() {
    in_flight = 0;  // Ennen acked-lippua, jotta myöhäinen kuittaus ei osu seuraavaan
    acked = false;
    head = (head + 1) % CAPACITY;
    count--;
  }

  PendingResult items[CAPACITY];
  size_t head = 0;
  size_t count = 0;
  uint32_t sent_at = 0;
  volatile uint32_t in_flight = 0;  // Lähetetyn, kuittaamattoman tuloksen id (0 = ei mitään)
  volatile bool acked = false;
};

#endif
