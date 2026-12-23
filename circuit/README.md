# SkiTester-piirilevy

Emolevy FireBeetle 2 ESP32-E:lle, BNO085-kiihtyvyysanturille ja magneettianturille.
Versio 1, koko 34 × 68 mm, 2 kerrosta.

FireBeetlen USB-C-liitin on levyn yläreunan tasalla, jotta latausjohto mahtuu siihen. Liittimen
keskikohta on 13,6 mm levyn vasemmasta reunasta (etupuolelta katsottuna). Pienet osat ovat FireBeetlen
oikealla puolella. Magneettianturit U3 ja U4 ovat oikeassa yläkulmassa, 2–2,5 mm levyn yläreunasta.

Liittimet J1 ja J2 ovat levyn alareunassa alempien ruuvien välissä. Johdot voi kytkeä ja irrottaa
FireBeetlen ollessa paikallaan.

## Osalista

### Piirilevylle juotettavat osat

| Merkintä | Kpl | Osa | Tyyppi / koko | Huomioitavaa | DigiKey |
|---|---|---|---|---|---|
| U1 | 1 + 1 | Naaraspinnikanta 1×18 ja 1×14 | 2,54 mm | FireBeetlelle, levyn etupuolelle | [PPTC181LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC181LFBN-RC/810156) (1×18), [PPTC141LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC141LFBN-RC/810152) (1×14) |
| U2 | 2 | Naaraspinnikanta 1×6 | 2,54 mm | BNO085:lle, levyn **takapuolelle** | [PPTC061LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC061LFBN-RC/810145) |
| U3 | 1 | Magneettianturi TMR1302S | SOT-23 | Käytä vain yhtä anturia: U3, U4 tai J2 | [TMR1302S](https://www.digikey.com/en/products/detail/multidimension/TMR1302S/14301742) |
| U3 | (1) | Magneettianturi CT8132DM-IS3 | SOT-23 | Vaihtoehto TMR1302S:lle. Vaihda C1:n arvoksi 1 µF | [CT8132DM-IS3](https://www.digikey.com/en/products/detail/allegro-microsystems/CT8132DM-IS3/22114149) |
| U4 | (1) | Magneettianturi TMR1302T | TO-92S, jalallinen | Vaihtoehto U3:lle. Viistottu etupuoli levyn viistojen kulmien puolelle | [TMR1302T (Newark)](https://www.newark.com/multi-dimension/tmr1302t/sensor-omnipolar-switch-5-5v-to/dp/56AC2249) |
| C2 | (1) | Kondensaattori 100 nF, keraaminen | 0805 | Vain, jos käytät U4:ää. Sama osa kuin C1 | [C0805C104K5RACTU](https://www.digikey.com/en/products/detail/kemet/C0805C104K5RACTU/411169) |
| C1 | 1 | Kondensaattori 100 nF, keraaminen | 0805 | Vähintään 10 V, X7R | [C0805C104K5RACTU](https://www.digikey.com/en/products/detail/kemet/C0805C104K5RACTU/411169) |
| C1 | (1) | Kondensaattori 1 µF, keraaminen | 0805 | 100 nF:n tilalle, jos U3 on CT8132DM | [CL21B105KBFNNNE](https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL21B105KBFNNNE/3886687) |
| R1 | 1 | Vastus 1 kΩ | 0805 | LEDin etuvastus. 470 Ω, jos LED on liian himmeä | [RC0805FR-071KL](https://www.digikey.com/en/products/detail/yageo/RC0805FR-071KL/727444) (1 kΩ), [RC0805FR-07470RL](https://www.digikey.com/en/products/detail/yageo/RC0805FR-07470RL/730923) (470 Ω) |
| D1 | 1 | LED, punainen, keltainen tai perinteinen vihreä | 3 mm, jalallinen | Pitkä jalka +-merkin puolelle | [WP710A10ID](https://www.digikey.com/en/products/detail/kingbright/WP710A10ID/2769809) (punainen) |
| J1 | 1 | Liitin JST B2B-PH-K-S | PH, 2 pinniä, 2,0 mm | Virtakatkaisimelle. **Älä kytke tähän akkua** | [B2B-PH-K-S](https://www.digikey.com/en/products/detail/jst-sales-america-inc/B2B-PH-K-S/926611) |
| J2 | 1 | Liitin JST B3B-PH-K-S | PH, 3 pinniä, 2,0 mm | Ulkoiselle magneettianturille | [B3B-PH-K-S](https://www.digikey.com/en/products/detail/jst-sales-america-inc/B3B-PH-K-S/926612) |

### Moduulit

| Merkintä | Kpl | Osa | Huomioitavaa | DigiKey |
|---|---|---|---|---|
| U1 | 1 | DFRobot FireBeetle 2 ESP32-E | Piikkirimat alapuolelle | [DFR0654-F](https://www.digikey.com/en/products/detail/dfrobot/DFR0654-F/13978505) (piikkirimat juotettu) tai [DFR0654](https://www.digikey.com/en/products/detail/dfrobot/DFR0654/13978504) (ilman) |
| U2 | 1 | Adafruit BNO085 (tuotenumero 4754) | Piikkirimat alapuolelle. VIN-pinni levyn VIN-merkinnän kohdalle | [4754](https://www.digikey.com/en/products/detail/adafruit-industries-llc/4754/13426653) |
| U1, U2 | 1–2 | Uros-uros-piikkirima 1×40, katkottava, 2,54 mm | Juotetaan moduuleihin. BNO085: 2 × 6 pinniä. FireBeetle ilman valmiita rimoja: lisäksi 18 + 14 pinniä, jolloin rimoja tarvitaan 2 | [PREC040SAAN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PREC040SAAN-RC/2774814) |

### Levyn ulkopuoliset osat

| Kpl | Osa | Huomioitavaa | DigiKey |
|---|---|---|---|
| 1 | Virtakatkaisin, pieni liukukytkin, runko n. 8,6 × 4,3 × 4,7 mm | Johdot **keskimmäiseen** ja toiseen reunimmaiseen pinniin, kolmas jää tyhjäksi. Kytkin kiinni = laite pois päältä | [OS102011MS2QN1](https://www.digikey.com/en/products/detail/c-k/OS102011MS2QN1/411602) |
| 1 | JST PHR-2 -kotelo | Katkaisimen johtoihin (J1) | [PHR-2](https://www.digikey.com/en/products/detail/jst-sales-america-inc/PHR-2/608607) |
| 1 | JST PHR-3 -kotelo | Ulkoisen anturin johtoihin (J2) | [PHR-3](https://www.digikey.com/en/products/detail/jst-sales-america-inc/PHR-3/527357) |
| 3 | Valmis johto PH-liittimillä, 15 cm | Liitin molemmissa päissä: katkaise keskeltä, niin saat 6 johtoa. Tarvitset 2 katkaisimelle ja 3 anturille | [ASPHSPH24K152](https://www.digikey.com/en/products/detail/jst-sales-america-inc/ASPHSPH24K152/6009458) tai [SPH-002T-P0.5S](https://www.digikey.com/en/products/detail/jst-sales-america-inc/SPH-002T-P0-5S/527359) (5 kpl, vaatii puristuspihdit) |
| 1 | LiPo-akku, 1 kenno, 3,7 V | FireBeetlen akkuliittimeen, **ei koskaan J1:een**. Tarkista napaisuus ennen kytkemistä | – |
| 3 | M3-ruuvi ja korotusholkki | Levyn alle jätettävä tilaa BNO085:lle, arviolta 14 mm. Kaikki ruuvit ovat FireBeetlen ulkopuolella, ja niille on tilaa 7 mm aluslevylle. Reiät ovat kolmessa kulmassa, keskiöväli alhaalla 26 mm ja oikealla reunalla 52 mm. USB-pään vasemmassa kulmassa ei ole ruuvia | [970160365](https://www.digikey.com/en/products/detail/w%C3%BCrth-elektronik/970160365/9488716) (holkki 16 mm, muovia) |

DigiKey-linkit on haettu 21.12.2026. Tarkista saatavuus, hinta ja pakkaustapa ennen tilaamista.
Valitse pienille osille pakkaustavaksi "Cut Tape", jotta voit tilata yksittäisiä kappaleita.

## Magneettianturi

Käytä vain **yhtä** anturia kerrallaan: U3, U4 **tai** J2. Anturien lähdöt ovat samassa
johdossa ja häiritsisivät toisiaan.

- **U3:** tunnistaa magneettikentän levyn lyhyen sivun suuntaan eli sivulta (nuoli levyssä).
- **U4:** tunnistaa kentän jalkojensa suuntaan. Pystyssä se tunnistaa kentän kohtisuoraan
  levyä vastaan. Jalat sivulle taivuttamalla suunnan voi kääntää levyn
  lyhyen sivun suuntaiseksi. Juota myös C2.
- **J2:** anturin voi asentaa johdon päähän mihin asentoon tahansa.

| J2:n pinni | Merkintä levyssä | Signaali | TMR1302S (SOT-23) | TMR1302T (TO-92S) |
|---|---|---|---|---|
| 1 (neliö) | + | 3,3 V | 1 (VCC) | 3 (VCC) |
| 2 | S | Lähtö (IO22) | 2 (OUT) | 1 (OUT) |
| 3 | - | GND | 3 (GND) | 2 (GND) |

TO-92S-kotelon pinnit numeroidaan vasemmalta oikealle, kun merkitty puoli on itseen päin ja
jalat alaspäin. Järjestys on **eri kuin SOT-23-kotelossa**. Muiden valmistajien TO-92S-antureissa
järjestys voi olla toinen, joten tarkista se datalehdestä ennen juottamista.

Juota ulkoisen anturin viereen 100 nF:n kondensaattori plussan ja GND:n väliin.

Vaihtoehtoinen anturi U3:n paikalle on Allegro CT8132DM-IS3 (−40…+85 °C) tai CT8132DM-HS3 (−40…+125 °C).
Pinnit, mittaussuunta ja lähtö ovat samat kuin TMR1302S:ssä, joten levyä tai ohjelmaa ei tarvitse muuttaa.
C1:n arvoksi vaihdetaan 1 µF. TMR1302S on DigiKeyssä Marketplace-tuote, josta voi tulla erilliset postikulut.
Tarkista tilatessa kirjaimet DM: esimerkiksi BV-, SK- ja EK-mallit mittaavat vain 2–10 kertaa sekunnissa,
mikä on liian hidasta.

## Tiedostot

- `pcb.kicad_pro`: KiCad-projekti (kytkentäkaavio ja piirilevy)
- `SkiTester-gerbers.zip`: valmistustiedostot piirilevytehtaalle
- `SkiTester.kicad_sym`, `SkiTester.pretty/`: projektin omat symbolit ja jalanjäljet
