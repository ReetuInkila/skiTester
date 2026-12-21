# SkiTester-piirilevy

Emolevy FireBeetle 2 ESP32-E:lle, BNO085-kiihtyvyysanturille ja magneettianturille.
Versio 3, koko 42 × 66 mm, 2 kerrosta.

## Osalista

### Piirilevylle juotettavat osat

| Merkintä | Kpl | Osa | Tyyppi / koko | Huomioitavaa |
|---|---|---|---|---|
| U1 | 1 + 1 | Naaraspinnikanta 1×18 ja 1×14 | 2,54 mm | FireBeetlelle, levyn etupuolelle |
| U2 | 2 | Naaraspinnikanta 1×6 | 2,54 mm | BNO085:lle, levyn **takapuolelle** |
| U3 **tai** U4 | 1 | Magneettianturi TMR1302S | SOT-23 | Juota vain toiseen paikkaan, ei koskaan molempiin |
| C1 | 1 | Kondensaattori 100 nF, keraaminen | 0805 | Vähintään 10 V, X7R |
| R1 | 1 | Vastus 1 kΩ | 0805 | LEDin etuvastus. 470 Ω, jos LED on liian himmeä |
| D1 | 1 | LED, punainen, keltainen tai perinteinen vihreä | 3 mm, jalallinen | Pitkä jalka +-merkin puolelle |
| J1 | 1 | Liitin JST B2B-XH-A | XH, 2 pinniä, 2,5 mm | Virtakatkaisimelle |
| J2 | 1 | Piikkirima 1×2 | 2,54 mm | Summerille |

### Moduulit

| Merkintä | Kpl | Osa | Huomioitavaa |
|---|---|---|---|
| U1 | 1 | DFRobot FireBeetle 2 ESP32-E | Piikkirimat alapuolelle |
| U2 | 1 | Adafruit BNO085 (tuotenumero 4754) | Piikkirimat alapuolelle. VIN-pinni levyn VIN-merkinnän kohdalle |

### Levyn ulkopuoliset osat

| Kpl | Osa | Huomioitavaa |
|---|---|---|
| 1 | Virtakatkaisin, 2-asentoinen (päälle/pois) | Kytkin kiinni = laite pois päältä |
| 1 | JST XHP-2 -kotelo ja 2 XH-puristusliitintä | Katkaisimen johtoihin. Myös valmis 2-pinninen XH-johto käy |
| 1 | Passiivinen pietsosummeri | J2: neliön muotoinen pinni = signaali, toinen = GND |
| 1 | LiPo-akku, 1 kenno, 3,7 V | FireBeetlen akkuliittimeen. Tarkista napaisuus ennen kytkemistä |
| 4 | M3-ruuvi ja korotusholkki | Levyn alle jätettävä tilaa BNO085:lle, arviolta 14 mm |

## Anturin paikka

U3 ja U4 ovat saman anturin vaihtoehtoiset paikat. Levyn nuoli näyttää suunnan,
jossa anturi tunnistaa magneettikentän:

- **U3:** levyn pitkän sivun suuntaan
- **U4:** levyn lyhyen sivun suuntaan

Vaihtoehtoinen anturi samoihin juotospisteisiin on Allegro CT8132DM-HS3 tai -IS3.
Sen kanssa C1:n arvoksi vaihdetaan 1 µF.

## Tiedostot

- `pcb.kicad_pro`: KiCad-projekti (kytkentäkaavio ja piirilevy)
- `SkiTester-gerbers.zip`: valmistustiedostot piirilevytehtaalle
- `SkiTester.kicad_sym`, `SkiTester.pretty/`: projektin omat symbolit ja jalanjäljet
