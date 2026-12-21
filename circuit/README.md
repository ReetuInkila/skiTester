# SkiTester-piirilevy

Emolevy FireBeetle 2 ESP32-E:lle, BNO085-kiihtyvyysanturille ja magneettianturille.
Versio 3.1, koko 42 × 66 mm, 2 kerrosta.

## Osalista

### Piirilevylle juotettavat osat

| Merkintä | Kpl | Osa | Tyyppi / koko | Huomioitavaa | DigiKey |
|---|---|---|---|---|---|
| U1 | 1 + 1 | Naaraspinnikanta 1×18 ja 1×14 | 2,54 mm | FireBeetlelle, levyn etupuolelle | [PPTC181LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC181LFBN-RC/810156) (1×18), [PPTC141LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC141LFBN-RC/810152) (1×14) |
| U2 | 2 | Naaraspinnikanta 1×6 | 2,54 mm | BNO085:lle, levyn **takapuolelle** | [PPTC061LFBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC061LFBN-RC/810145) |
| U3 **tai** U4 | 1 | Magneettianturi TMR1302S | SOT-23 | Juota vain toiseen paikkaan, ei koskaan molempiin | [TMR1302S](https://www.digikey.com/en/products/detail/multidimension/TMR1302S/14301742) |
| C1 | 1 | Kondensaattori 100 nF, keraaminen | 0805 | Vähintään 10 V, X7R | [C0805C104K5RACTU](https://www.digikey.com/en/products/detail/kemet/C0805C104K5RACTU/411169) |
| R1 | 1 | Vastus 1 kΩ | 0805 | LEDin etuvastus. 470 Ω, jos LED on liian himmeä | [RC0805FR-071KL](https://www.digikey.com/en/products/detail/yageo/RC0805FR-071KL/727444) (1 kΩ), [RC0805FR-07470RL](https://www.digikey.com/en/products/detail/yageo/RC0805FR-07470RL/730923) (470 Ω) |
| D1 | 1 | LED, punainen, keltainen tai perinteinen vihreä | 3 mm, jalallinen | Pitkä jalka +-merkin puolelle | [WP710A10ID](https://www.digikey.com/en/products/detail/kingbright/WP710A10ID/2769809) (punainen) |
| J1 | 1 | Liitin JST B2B-XH-A | XH, 2 pinniä, 2,5 mm | Virtakatkaisimelle | [B2B-XH-A](https://www.digikey.com/en/products/detail/jst-sales-america-inc/B2B-XH-A/1651045) |

### Moduulit

| Merkintä | Kpl | Osa | Huomioitavaa | DigiKey |
|---|---|---|---|---|
| U1 | 1 | DFRobot FireBeetle 2 ESP32-E | Piikkirimat alapuolelle | [DFR0654-F](https://www.digikey.com/en/products/detail/dfrobot/DFR0654-F/13978505) (piikkirimat juotettu) tai [DFR0654](https://www.digikey.com/en/products/detail/dfrobot/DFR0654/13978504) (ilman) |
| U2 | 1 | Adafruit BNO085 (tuotenumero 4754) | Piikkirimat alapuolelle. VIN-pinni levyn VIN-merkinnän kohdalle | [4754](https://www.digikey.com/en/products/detail/adafruit-industries-llc/4754/13426653) |

### Levyn ulkopuoliset osat

| Kpl | Osa | Huomioitavaa | DigiKey |
|---|---|---|---|
| 1 | Virtakatkaisin, 2-asentoinen (päälle/pois) | Kytkin kiinni = laite pois päältä | [RA1113112R](https://www.digikey.com/en/products/detail/e-switch/RA1113112R/3778055) (esimerkki, paneeliaukko 19,4 × 13,1 mm) |
| 1 | JST XHP-2 -kotelo ja johdot XH-liittimillä | Valmiissa johdossa on liitin molemmissa päissä: katkaise se keskeltä, niin saat molemmat katkaisimen johdot | [XHP-2](https://www.digikey.com/en/products/detail/jst-sales-america-inc/XHP-2/555485) ja [ASXHSXH22K152](https://www.digikey.com/en/products/detail/jst-sales-america-inc/ASXHSXH22K152/6684931) (valmis johto) tai [SXH-001T-P0.6](https://www.digikey.com/en/products/detail/jst-sales-america-inc/SXH-001T-P0-6/527371) (2 kpl, vaatii puristuspihdit) |
| 1 | LiPo-akku, 1 kenno, 3,7 V | FireBeetlen akkuliittimeen. Tarkista napaisuus ennen kytkemistä | – |
| 4 | M3-ruuvi ja korotusholkki | Levyn alle jätettävä tilaa BNO085:lle, arviolta 14 mm | [970160365](https://www.digikey.com/en/products/detail/w%C3%BCrth-elektronik/970160365/9488716) (holkki 16 mm, muovia) |

DigiKey-linkit on haettu 21.12.2026. Tarkista saatavuus, hinta ja pakkaustapa ennen tilaamista.
Valitse pienille osille pakkaustavaksi "Cut Tape", jotta voit tilata yksittäisiä kappaleita.

## Anturin paikka

U3 ja U4 ovat saman anturin vaihtoehtoiset paikat. Levyn nuoli näyttää suunnan,
jossa anturi tunnistaa magneettikentän:

- **U3:** levyn pitkän sivun suuntaan
- **U4:** levyn lyhyen sivun suuntaan

Vaihtoehtoinen anturi samoihin juotospisteisiin on Allegro
CT8132DM-HS3 tai [CT8132DM-IS3](https://www.digikey.com/en/products/detail/allegro-microsystems/CT8132DM-IS3/22114149).
Sen kanssa C1:n arvoksi vaihdetaan 1 µF, esimerkiksi [CL21B105KBFNNNE](https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL21B105KBFNNNE/3886687).

## Tiedostot

- `pcb.kicad_pro`: KiCad-projekti (kytkentäkaavio ja piirilevy)
- `SkiTester-gerbers.zip`: valmistustiedostot piirilevytehtaalle
- `SkiTester.kicad_sym`, `SkiTester.pretty/`: projektin omat symbolit ja jalanjäljet
