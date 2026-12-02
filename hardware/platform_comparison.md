# Platform and instrumentation comparison: electrical-energy measurement on a small multirotor

- **Prepared:** 2026-12-01. All prices and specs were taken from official stores/docs on 2026-12-01 unless marked **UNVERIFIED**.
- **For:** one undergraduate (Olin College) calibrating multirotor energy models and comparing energy-optimal vs baseline trajectories by ~Feb 2027.
- **Budget:** < $400 USD in purchases, assuming lab equipment can be borrowed.
- **Companion files:** `hardware/bill_of_materials.csv` (priced BOM with subtotals) and `docs/literature/research_notes/Multirotor energy optimal planning review/platform_instrumentation.md` (full cited notes).

---

## 1. Bottom line

| | Choice | Purchase cost |
|---|---|---|
| **Recommended MVP** | **Bitcraze Crazyflie 2.1+** + Flow deck v2 + Crazyradio 2.0 + **INA260 inline current sensor on a prototyping deck** (custom firmware app logs I, V, P and on-board integrated energy). Optional SD-card deck. | **$380.95** required (+$45.95 optional); **$337.95** if Olin lends a Crazyradio; shipping extra (**UNVERIFIED**) |
| Upgrade (same code/decks) | Crazyflie 2.1 **Brushless** instead of 2.1+: brushless motors, Bluejay ESCs, RPM telemetry, 40 g payload | $637.45 complete (over budget; out of stock at access) |
| **Fallback** | Small ArduPilot 3–3.5" ducted quad + **the same INA260** on I2C (`BATT_MONITOR=21`) + bidirectional-DShot RPM + Olin mocap. Or, at near-zero cost, a **borrowed** Olin Pixhawk/X500-class quad with its power module plus an INA sensor. | ~$339 (TX/charger borrowed) to ~$469; mostly **UNVERIFIED** estimates |

Why: only the Crazyflie path fits the budget and schedule *and* gives safe, repeatable, programmable indoor flight with a single on-board clock for current, voltage, state and setpoints. The main scientific cost is representativeness: a 29 g brushed-motor vehicle is not a typical multirotor. Address it by (a) moving to the Brushless variant when funded, and (b) keeping the INA260 + logging design portable to ArduPilot so the fallback reuses it.

---

## 2. Comparison table (all candidates × criteria)

| Criterion | Crazyflie 2.1+ | Crazyflie 2.1 Brushless | Small custom ArduPilot quad (3–3.5" ducted, F4/H7 FC) | Holybro X500 V2 (PX4 dev kit) |
|---|---|---|---|---|
| **Price (official store, 2026-12-01)** | $240.00 [S1] | $480.00 [S2]; "temporarily out of stock" [S3] | Build-dependent; example FC Kakute H7 Mini v1.5 $82.00 [S20] (ArduPilot docs: unavailable since mid-2025 [S21]); full build ≈ $339–469 (**UNVERIFIED** estimates) | Dev kit $609.00 (Pixhawk 6C + M10) / $769.00 (6X) [S16]; ARF frame kit $329.00 [S15] |
| **Mass** | 29 g takeoff [S4] | 34 g (legs) / 37 g (guards); intro says 32 g [S5] | Build-dependent (**UNVERIFIED**; ~250–350 g class) | Frame spec "610g" (battery inclusion unstated) [S15]; AUW with 4S 5000 mAh **UNVERIFIED** |
| **Payload** | 15 g max recommended [S4] | 40 g [S5] | Build-dependent (**UNVERIFIED**) | 1500 g (no battery, 70 % throttle) [S15] |
| **Flight time** | 7 min (stock battery) [S4] | 10 min [S5] | **UNVERIFIED** (build-dependent) | ~18 min hover, 5000 mAh [S15] |
| **Battery** | 250 mAh LiPo (included) [S1]; 1S implied, **UNVERIFIED** on page | 350 mAh LiPo [S2]; 1-cell ESCs [S5] | 4S LiPo (650–850 mAh typical, **UNVERIFIED**) | 4S 3000–5000 mAh (not included) [S15] |
| **Motor type** | 7 mm DC coreless (brushed) [S1] | 4 × 08028-10000KV brushless, 30 g thrust each [S5] | Brushless, 1404–2004 class (**UNVERIFIED**) | Holybro 2216 KV920 brushless, 1045 props [S15] |
| **ESC / RPM** | No ESC (brushed MOSFET drive); no RPM | Integrated 5 A BLHeli_S/Bluejay [S5]; **bidirectional DShot RPM** in fw 2026.08, `motor.m*_rpm` [S12] | Bidirectional DShot (BLHeli32 32.7+, BLHeli_S 16.73+/Bluejay, AM32) → ESCn log RPM; serial telem adds V/I/temp [S22] | BLHeli S 20 A [S16]; bdshot needs Bluejay flash + AUX outputs on IOMCU boards [S23]; PX4 bdshot params **UNVERIFIED** |
| **Autopilot / firmware** | Crazyflie firmware (STM32F405 + nRF51822) [S4] | Same [S5] | ArduPilot Copter | PX4 (default) or ArduPilot; Pixhawk 6C [S16] |
| **Battery voltage measured** | Yes, `pm.vbat` [S10] | Yes, `pm.vbat` [S10] | Yes (FC ADC / PM / INA) | Yes (PM02 V3 analog divider 18.182) [S17] |
| **Battery CURRENT measured on board?** | **No** (pm group: no flight current) [S10] → add INA260 | **No** [S5][S10] → add INA260 (precedent: Folk 2026 [S13]) | Only if the 4-in-1 ESC current sensor is wired (BATT_CURR_PIN) [S21], or via ESC telemetry; **add INA260 on I2C** (`BATT_MONITOR=21`) [S24] | **Yes**: PM02 V3 analog, 36.364 A/V, accuracy unpublished [S17]; PM02D digital I2C only for 5X/6X [S18] |
| **Programmable position/velocity** | Yes: position/velocity setpoints, high-level commander go_to + 7th-order polynomial trajectories [S11] | Same [S11] | Yes: GUIDED mode via MAVLink (pymavlink/MAVSDK) (standard ArduPilot feature; not re-verified) | Yes: Offboard via MAVLink/ROS 2 (standard PX4; not re-verified) |
| **Emergency disarm / kill** | Supervisor emergency-stop command (latching); 1000 ms keepalive watchdog; tumble detection [S9]; commander watchdog [S11] | Same [S9] | RC option 165 Arm/Emergency Motor Stop, option 31 Motor E-Stop [S25] | PX4 kill switch (**UNVERIFIED** this session) / ArduPilot as left |
| **Positioning options & cost** | Flow deck v2 $55 (flow + ToF ≤4 m, relative/drift) [S6][S7]; Lighthouse deck $95 + ≥2 base stations at $240 each (<10 cm abs, <1 mm rel) [S8][S6][S14]; mocap + marker deck $6.50 [S6]; Loco deck $95 (out of stock) [S6] | Same as 2.1+ | Olin mocap → MAVLink vision; optical flow + rangefinder (serial ≈$30 **UNVERIFIED**; H-Flow $189 DroneCAN [S19]); GPS outdoors | M10 GPS (outdoor, included) [S16]; indoors needs mocap or flow (H-Flow $189 [S19]) |
| **Attitude telemetry** | `stateEstimate.roll/pitch/yaw` [S10] | Same | ATT (10 Hz default; loop rate with fast-attitude bits) [S26] | `vehicle_attitude` 50 ms default [S27] |
| **Max logging rates** | Radio log blocks: ≤26 B payload, uint24 ms timestamp [S28]; practical ~100 Hz per block, bandwidth-limited [S29]; **SD deck up to 1 kHz** [S30] | Same | BAT ~10 Hz (battery read in 10 Hz task) [S26]; ESC telem default 10 Hz (`SERVO_BLH_TRATE`, up to 100) [S22]; attitude up to loop rate [S26] | `battery_status` 5 Hz default, `esc_status` 10 Hz (200 Hz in high-rate profile) [S27]; any topic up to full rate via `logger_topics.txt` [S31] |
| **Timestamped logging / MATLAB export** | cflib → CSV/MAT → `readtable`; SD binary → Python decoder (**UNVERIFIED** name) | Same | BIN log → `ardupilotreader` (R2024a+), `flightLogSignalMapping("bin")`; TLOG → `mavlinktlog` [S32][S33] | ULog → `ulogreader`, `flightLogSignalMapping("ulog")`, Flight Log Analyzer [S32][S33] |
| **Indoor safety** | Excellent (29 g, small plastic props) | Very good (guards included [S2]; brushless props carry more energy) | Fair: ducted props, but 4S brushless at high RPM; net required | Poor indoors: 1045 props, ~kg-class; large netted cage mandatory |
| **Representativeness of real multirotors** | Low (brushed, 1S, nano-scale Reynolds numbers) | Medium (BLDC + ESC, 1S) | Medium-high (typical FPV/small-UAS powertrain) | High (typical research quad) |
| **Setup effort for one student by Feb 2027** | Low–moderate (flies out of box; custom INA app in C) | Low–moderate (+ stock risk) | High (build, solder, tune, RC, safety reviews; parts churn) | Moderate–high (ARF assembly, PX4 config, big space) |

Source keys [S#] are listed in §11.

---

## 3. Ranking for this research

Weighted scores are judgment-based (1–5 scale) using weights validity 25 %, representativeness 20 %, repeatability 15 %, indoor safety 15 %, cost 15 %, setup effort 10 %.

| Rank | Platform | Valid. | Repr. | Repeat. | Safety | Cost | Effort | **Score** | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Crazyflie 2.1+ + INA260 deck** | 4 | 1.5 | 3 (Flow) / 5 (mocap) | 5 | 5 | 4.5 | **3.70** | **MVP**: only option inside budget and schedule |
| 2 | Crazyflie 2.1 Brushless + INA260 deck | 4.5 | 2.5 | 3 / 5 | 4 | 2 | 4 | 3.38 | Best technical fit; becomes #1 if ~$250 more funding is available and it is back in stock |
| 2* | X500 V2 / Pixhawk quad, **borrowed** | 3.5 | 5 | 3 | 1 | 5 | 2.5 | 3.48 | Only if Olin owns one **and** has a cage + mocap |
| 3 | Small ArduPilot 3–3.5" ducted + INA260 | 4 | 4 | 3.5 (mocap) | 2.5 | 3 | 2 | 3.35 | **Fallback** if Crazyflie representativeness is rejected |
| 4 | X500 V2, **purchased** | 3.5 | 5 | 3 | 1 | 1 | 2.5 | 2.88 | Not recommended to buy |

Key reasoning:
- **Measurement validity** is good on every option once a calibrated INA sensor is placed in series with the battery. The Crazyflie wins on *time alignment* (one firmware clock for I, V, state and setpoint) and *rate* (100 Hz radio / 1 kHz SD). ArduPilot's BAT log is ~10 Hz. PX4's battery_status is 5 Hz by default but configurable.
- **Repeatability** depends mostly on positioning. Flow deck v2 drifts and is surface-dependent. Lighthouse or mocap gives sub-decimeter absolute accuracy [S8]. Ask Olin for mocap or SteamVR base stations first.
- **Representativeness** is the main weakness of the MVP. State it as a limitation, and validate *relative* energy savings (optimal vs baseline) rather than absolute W/kg transfer to larger vehicles.

---

## 4. Minimum viable instrumentation architecture (recommended)

```mermaid
flowchart LR
  subgraph AIR["Crazyflie 2.1+ (or 2.1 Brushless)"]
    BAT["1S LiPo 250/350 mAh"] -- "+ lead" --> SH["INA260 (2 mΩ, 15 A)<br/>on Prototyping deck"]
    SH -- "+ lead (to CF battery connector)" --> PCB["CF main PCB<br/>STM32F405: estimator, controller,<br/>supervisor, INA app (I2C 400 kHz)"]
    BAT -- "− lead (common ground)" --> PCB
    SH <-- "I2C SDA/SCL + 3.0 V" --> PCB
    FLOW["Flow deck v2<br/>(or Lighthouse deck / mocap markers)"] -- SPI/I2C --> PCB
    SD["(opt) SD-card deck<br/>≤1 kHz log"] -- SPI --> PCB
  end
  PCB <-- "2.4 GHz CRTP<br/>setpoints, log blocks ~100 Hz,<br/>e-stop + keepalive" --> RADIO["Crazyradio 2.0"]
  RADIO --> PC["Laptop: Python cflib<br/>trajectory runner + logger → CSV/.mat"]
  MOCAP["(opt) Olin mocap / Lighthouse base stations"] -. "pose" .-> PCB
  PC --> ML["MATLAB: timetable import, energy integration,<br/>model calibration, paired stats"]
  BENCH["Bench: PSU + 6.5-digit DMM / precision shunt<br/>+ DIY load-cell stand"] -. "calibration of INA gain/offset" .-> SH
```

ASCII equivalent:

```
 1S LiPo (+) ──► [INA260 2 mΩ shunt] ──► (+) Crazyflie battery connector
 1S LiPo (−) ─────────────────────────► (−)            │
                    │ I2C + 3.0 V (prototyping deck)   │
                    └──────────────► STM32F405 INA app: read I,V @100–500 Hz,
                                      integrate E=ΣV·I·Δt on board, register log vars
 Flow deck v2 (or Lighthouse/mocap) ─► state estimator (x,y,z,vx,vy,vz,φ,θ,ψ)
 (opt) SD deck ◄── 1 kHz on-board log
           ▲ CRTP radio: setpoints / high-level trajectories / e-stop / log blocks
 Crazyradio 2.0 ─ Laptop (cflib: run trajectory, log CSV) ─► MATLAB (readtable → timetable)
```

Firmware/software tasks for the student:
1. **INA app** (out-of-tree Crazyflie app [S34]): initialize the INA260 (conversion time/averaging chosen from the bench ripple test). Read current and bus voltage, compute P = V·I, and integrate energy E (J) and charge (C) in firmware. Register log variables (e.g., `ina.i`, `ina.v`, `ina.p`, `ina.e`) and parameters (calibration gain/offset).
2. **Log blocks** (cflib), each ≤26 bytes. Block A at 100 Hz: `ina.i`, `ina.v`, `ina.e`, `stateEstimate.z` (16 B). Block B at 100 Hz: `stateEstimate.x,y` + `vx,vy` (16 B). Block C at 20–50 Hz: roll/pitch/yaw, `pm.vbat`, motor PWM (int16 compressed). Use the SD deck at 500 Hz–1 kHz if radio loss is seen. Because E is integrated on board, total energy survives packet loss.
3. **Trajectory runner:** upload polynomial trajectories to the high-level commander, or stream position/velocity setpoints. Keep the supervisor keepalive running and bind a keyboard/joystick key to the emergency-stop command.
4. **MATLAB:** `readtable` → `timetable` → energy per segment, power vs speed/acceleration, model fitting, and paired-difference statistics.

**Fallback architecture (ArduPilot):** INA260 on the FC's I2C pad, `BATT_MONITOR=21` (INA2XX: INA226/228/238/231/260) [S24], logs BAT (~10 Hz) to on-board flash. `SERVO_BLH_BDMASK=15` with a `-bdshot` build gives per-motor RPM (ESCn) [S22]. Olin mocap feeds pose to ArduPilot via MAVLink. GUIDED-mode trajectories run from pymavlink. `RCx_OPTION=165` provides the kill [S25]. Analysis uses `ardupilotreader` + `flightLogSignalMapping("bin")` [S32]. If >10 Hz power is needed, add a tiny external logger (MCU + INA228) synchronized by a GPIO/RC event (**design suggestion, untested**).

---

## 5. Current-sensor selection (specs)

| Sensor (board) | Shunt | Range | Resolution | Key accuracy (max) | Conversion / rate | Mass | Price | Notes |
|---|---|---|---|---|---|---|---|---|
| **TI INA260** (Adafruit #4226) | integrated 2 mΩ, 0.1 % | 15 A cont., 0–36 V bus | 16-bit; Adafruit: 1.5 mA | gain 0.15 %, offset 5 mA [S35] | configurable (table **UNVERIFIED**) | 2.0 g | $9.95 [S36] | **Flight sensor**: lightest, lowest drop, ArduPilot-supported |
| **TI INA228** (Adafruit #5832) | 15 mΩ on board | ≈10.9 A FS (±163.84 mV) or ≈2.73 A (±40.96 mV); 0–85 V bus | 20-bit; 312.5/78.125 nV per LSB | offset ±1 µV, gain ±0.05 %, power TME 0.5 % FS, energy/charge TME ±1 % [S37] | 50 µs–4.12 ms, avg 1–1024; **40-bit ENERGY/CHARGE accumulators** [S37] | 3.3 g | $14.95 [S38] | **Bench reference**; best accuracy; ~1 % insertion loss at CF current |
| TI INA226 | external | 0–36 V bus | 16-bit | offset 10 µV, gain 0.1 % [S39] | configurable (**UNVERIFIED** values) | — | — | ArduPilot INA2XX-supported |
| TI INA219 (Adafruit #904) | 0.1 Ω (board) | ±3.2 A, 26 V | 12-bit | A grade ±1 %, B grade ±0.5 % [S40] | — | — | price **UNVERIFIED** | Too-large shunt drop at CF current |
| Allegro ACS723 (Hall) | 0.65–0.85 mΩ conductor | variants | analog | see datasheet | 20/80 kHz BW | — | — | **Not for new design**; needs 4.5–5.5 V supply [S41] → unsuitable on CF 3.0 V rail |
| Holybro PM02 V3 (analog) | not published | 120 A sensing | 36.364 A/V into FC ADC | not published | FC ADC rate | 20 g | $18.99 [S17] | Pixhawk 6C kit default; calibrate vs DMM |
| Holybro PM02D (digital I2C) | not published (~0.5 mΩ inferred) | 164 A LV / 327 A HV | INA228 implied (`SENS_EN_INA228`) | not published | — | 20 g | $24.99 [S18] | Pixhawk 5X/6X only per Holybro |
| Holybro PM06 V2 (analog) | not published | 120 A | analog | not published | — | 24 g | $20.99 [S42] | Not for 5X/6X |
| Bitcraze decks | — | — | — | — | — | — | — | **No power deck sold** [S6]; firmware has an ACS37800 (system-ID thrust-stand deck, 30 A) driver/log group [S10][S43] |

---

## 6. Measurement uncertainty considerations

| Source | Magnitude (MVP, ~2.7 A hover, instrumented) | Mitigation |
|---|---|---|
| INA260 gain error | ≤0.15 % (spec) [S35] | Calibrate against 6.5-digit DMM / precision shunt; residual ~0.05 % expected (inference) |
| INA260 offset | ≤5 mA ≈ 0.19 % of 2.7 A [S35] | Zero-current offset captured before every flight (battery connected, motors off is *not* zero; use bench) |
| Quantization | ~1.5 mA resolution (Adafruit) [S36] ≈ 0.06 % | Averaging; negligible |
| Current ripple / aliasing (motor PWM) | unknown (**UNVERIFIED** PWM frequency) | Scope + current probe on bench; choose conversion time × averaging so the ADC integrates many PWM periods |
| Time base | Crazyflie ms timestamps (uint24) [S28]; INA228 internal oscillator ±0.5 % if its accumulator is used [S37] | Integrate on board with the MCU clock; cross-check against bench supply Wh |
| Avionics baseline (MCU, radio, decks; ~100 mA idle per forum [S44]) | ~0.4 W of ~10 W (inference) | Log armed-idle segment; report total and propulsive energy |
| Battery SoC / temperature / internal resistance | can exceed sensor error by an order of magnitude (inference) | Fixed start-voltage window; ABBA ordering; battery ID; ≥5–10 pairs; report 95 % CI of paired differences |
| As-flown mass | each +1 g ≈ +5 % hover power on CF 2.1+ (m^1.5 scaling, inference) | Weigh each configuration on a 0.01 g scale; use as-flown mass in the model |
| Positioning error (affects trajectory repeatability) | Flow deck drift (unquantified); Lighthouse <10 cm abs [S8] | Prefer mocap/Lighthouse; repeat and report tracking error alongside energy |
| Harness/connector resistance | unknown | 4-wire drop test; measure V on the battery side of the shunt |

**Calibration procedure (summary):**
1. Bench supply → DMM (A) → INA → resistor bank/e-load. Sweep 0–5 A at 3.5/3.8/4.2 V. Fit gain and offset, and report linearity and residuals.
2. Bus voltage vs DMM (V).
3. Dynamic step on the DIY thrust stand vs scope current probe.
4. Energy closure: on-board ∫V·I vs bench-supply energy over a 5-min constant-load run (target <1 % disagreement).
5. Repeat after warm-up and at the end of the campaign.

---

## 7. Mass / performance impact of instrumentation

Masses come from [S4][S5][S7][S30][S45][S36][S38]. Harness ≈1.0 g is an **UNVERIFIED** estimate. Hover-power factor uses ideal momentum theory (P ∝ m^1.5) and is indicative only.

| Configuration | Added mass | Mass vs bare | Hover-power factor | Payload used |
|---|---|---|---|---|
| CF 2.1+ + proto deck + INA260 + harness | 4.5 g | +15.5 % | ×1.24 | 30 % of 15 g |
| CF 2.1+ + proto + INA228 + harness | 5.8 g | +20.0 % | ×1.31 | 39 % |
| **CF 2.1+ full MVP (Flow + SD + proto + INA260 + harness)** | **7.8 g** | **+26.9 %** | **×1.43** | **52 %** |
| CF 2.1 Brushless (34 g) full MVP | 7.8 g | +22.9 % | ×1.36 | 20 % of 40 g |
| Small 4S quad (~300 g, UNVERIFIED) + INA260 | ~3 g | ~+1 % | ~×1.015 | — |
| X500 V2 (PM already in kit) | 0 | — | — | — |

Shunt insertion loss at ~2.7 A (instrumented CF hover estimate ≈10 W / 3.7 V):
- INA260 (2 mΩ): 5.4 mV drop, ~15 mW (≈0.15 %).
- INA228 board (15 mΩ): 41 mV (≈1.1 % of 3.7 V), ~0.11 W (≈1.1 %).
- Empirical anchor: a modded 57 g Brushless CF with an INA260 hovered at **10.56 W (≈0.188 W/g)** with 3–5 min flights [S13].

Implications: on the Crazyflie the instrumentation is *part of the system being modeled*. Do not compare against catalog mass or flight time. Every configuration change (deck swap) requires re-weighing and a fresh hover-power baseline. Expect a CF 2.1+ MVP flight time of roughly 4–5 min (inference), so keep each trial to ≤60–90 s.

---

## 8. "Ask Olin to borrow" list

1. **Motion-capture system** (OptiTrack/Vicon/Qualisys) + streaming PC + calibration wand, **and a netted flight cage**.
2. **SteamVR / Valve Base Station 2.0 ×2** (VR/HCI labs). This enables Lighthouse ($95 deck) instead of the Flow deck.
3. **Existing Crazyflies, Crazyradio PA/2.0, Flow/Lighthouse/Loco/marker decks** (robotics courses).
4. **Bench DC power supply** with current readout (≥5 V/5 A; ≥17 V/20 A for 4S tests).
5. **6.5-digit bench DMM** (e.g., ≥3 A range) and/or a **precision 4-terminal shunt** (10 mΩ, 0.1 %).
6. **Electronic DC load** or power-resistor bank.
7. **Oscilloscope + current probe.**
8. **Thrust stand** (Tyto 1520/1580/1585, RCbenchmark) and/or load cell + DAQ; **optical tachometer**.
9. **Precision scale (0.01 g).**
10. **LiPo chargers, LiPo safety bags or fire-safe cabinet**, and the lab's battery-safety procedure.
11. **Pixhawk-class quad** (X500 or similar) + RC transmitter + 4S batteries (for the fallback).
12. Soldering/rework station, JST crimp tool, heat-shrink.
13. Confirm **MATLAB + UAV Toolbox** license availability (campus license **UNVERIFIED**).

---

## 9. Cost summary (from `bill_of_materials.csv`)

| Scenario | Purchase total (USD, excl. shipping) |
|---|---|
| MVP required (CF 2.1+, Flow, Crazyradio, proto deck, INA260, 3 batteries, harness) | **$380.95** |
| MVP + optional (SD deck + card, INA228 reference, charger, props) | $426.90 |
| MVP if Olin lends Crazyradio | $337.95 |
| MVP if Olin lends Crazyflie + Crazyradio + Flow deck (buy only proto, INA260, batteries, harness) | $42.95 |
| + DIY thrust/power stand and LiPo bag (bench) | +$31.45 |
| Upgrade: CF 2.1 Brushless complete | $637.45 |
| Fallback ArduPilot quad (TX + charger borrowed / bought) | $338.95 / $468.95 (mostly UNVERIFIED) |
| Borrowed X500 path (add INA260 or PM02D) | $9.95–$24.99 |

Lighthouse alternative (deck $95 + 2 stations $480) and the X500 kit ($609) are *not* in any subtotal; they are borrow-or-substitute items.

---

## 10. Risks and open questions

**Risks**
- **Stock:** Crazyradio 2.0 and the CF 2.1 Brushless were "temporarily out of stock" on 2026-12-01. Order early or borrow. Bitcraze ships from Sweden, so check transit time and duties (**UNVERIFIED**).
- **Firmware work:** no mainline INA2xx Crazyflie driver was found. The student writes an out-of-tree app (C, I2C). Budget 1–2 weeks. Spencer Folk's INA260 mod [S13] shows it is feasible, but no code is linked.
- **Deck stacking:** Flow (bottom) + SD + prototyping (top) stacking, plus SPI sharing between Flow and SD decks, was not verified against Bitcraze's compatibility matrix.
- **Mass margin:** the MVP uses ~52 % of the CF 2.1+ recommended payload, which limits aggressive trajectories and flight time.
- **Representativeness:** brushed 1S nano-quad results may not transfer quantitatively to larger multirotors.
- **Fallback parts churn:** two small FCs checked are discontinued or unavailable [S20][S21][S46].
- **Outdoor flights:** Lighthouse is indoor-only [S8], and the Flow deck needs texture and light. Outdoor work is realistic only on the ArduPilot/PX4 path with GPS.

**Open questions**
1. Does Olin have mocap or SteamVR base stations, a netted cage, and existing Crazyflies/Crazyradios?
2. Will the advisor accept a brushed nano-quad for model calibration, or is brushless (≥$637 Brushless path, or the ArduPilot fallback) required?
3. Is extra funding (~$250) available for the Brushless upgrade, and when will Bitcraze restock?
4. What power-logging rate does the energy model need: 100 Hz radio, or 1 kHz SD?
5. Are outdoor experiments in scope (which pushes toward the ArduPilot/PX4 path)?
6. What is the actual CF 2.1+ battery connector, so the inline harness parts can be ordered correctly?

---

## 11. Sources (all accessed 2026-12-01)

- [S1] Bitcraze store, Crazyflie 2.1+: https://store.bitcraze.io/products/crazyflie-2-1-plus
- [S2] Bitcraze store, Crazyflie 2.1 Brushless: https://store.bitcraze.io/products/crazyflie-2-1-brushless
- [S3] Bitcraze store, kits: https://store.bitcraze.io/collections/kits
- [S4] Bitcraze, Crazyflie 2.1+ product page: https://www.bitcraze.io/products/crazyflie-2-1-plus/
- [S5] Bitcraze, Crazyflie 2.1 Brushless product page: https://www.bitcraze.io/products/crazyflie-2-1-brushless/
- [S6] Bitcraze store, decks: https://store.bitcraze.io/collections/decks
- [S7] Bitcraze, Flow deck v2: https://www.bitcraze.io/products/flow-deck-v2/
- [S8] Bitcraze, Lighthouse positioning system: https://www.bitcraze.io/documentation/system/positioning/ligthouse-positioning-system/
- [S9] Bitcraze, supervisor: https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/supervisor/
- [S10] Bitcraze, log groups/variables: https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/api/logs/
- [S11] Bitcraze, commanders & setpoints: https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/sensor-to-control/commanders_setpoints/
- [S12] Bitcraze, Release 2026.08 and bidirectional DShot post: https://www.bitcraze.io/?p=15092 ; https://www.bitcraze.io/?p=14862
- [S13] Bitcraze blog (S. Folk, 2026-06-01), Crazyflies for subscale UAM research: https://www.bitcraze.io/?p=14895
- [S14] Bitcraze store, accessories: https://store.bitcraze.io/collections/accessories
- [S15] Holybro, X500 V2 kits: https://holybro.com/products/x500-v2-kits
- [S16] Holybro, PX4 Development Kit X500 V2: https://holybro.com/products/px4-development-kit-x500-v2
- [S17] Holybro, PM02 V3: https://holybro.com/products/pm02-v3-12s-power-module
- [S18] Holybro, PM02D: https://holybro.com/products/pm02d-power-module ; comparison: https://docs.holybro.com/power-module-and-pdb/power-module-comparison
- [S19] Holybro, H-Flow: https://holybro.com/products/h-flow
- [S20] Holybro, Kakute H7 Mini: https://holybro.com/products/kakute-h7-mini
- [S21] ArduPilot, Kakute H7 Mini: https://ardupilot.org/copter/docs/common-holybro-kakuteh7mini.html
- [S22] ArduPilot, ESC telemetry: https://ardupilot.org/copter/docs/common-esc-telemetry.html
- [S23] ArduPilot, DShot ESCs: https://ardupilot.org/copter/docs/common-dshot-escs.html ; Discourse (Pixhawk 6C + Bluejay bdshot): https://discuss.ardupilot.org/t/esc-telemetry-rpm-bidirectional-dshot-issues-holybro-blheli-s-bluejay-v0-21-pixhawk-6c-ardupilot/131982/7
- [S24] ArduPilot Copter parameters (BATT_MONITOR 21 = INA2XX): https://ardupilot.org/copter/docs/parameters.html
- [S25] ArduPilot, auxiliary functions: https://ardupilot.org/copter/docs/common-auxiliary-functions.html
- [S26] ArduPilot source, ArduCopter/Copter.cpp (scheduler): https://github.com/ArduPilot/ardupilot/blob/master/ArduCopter/Copter.cpp
- [S27] PX4 source, logged_topics.cpp: https://github.com/PX4/PX4-Autopilot/blob/main/src/modules/logger/logged_topics.cpp
- [S28] Bitcraze, CRTP log port: https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/crtp/crtp_log/
- [S29] Bitcraze forum (log rate/bandwidth): https://forum.bitcraze.io/viewtopic.php?p=21551 ; https://forum.bitcraze.io/viewtopic.php?p=7203
- [S30] Bitcraze, Micro SD card deck: https://www.bitcraze.io/products/micro-sd-card-deck/
- [S31] PX4, logging: https://docs.px4.io/main/en/dev_log/logging
- [S32] MathWorks, Flight Log Analysis / flightLogSignalMapping: https://www.mathworks.com/help/uav/flight-log-analysis.html ; https://www.mathworks.com/help/uav/ref/flightlogsignalmapping.html
- [S33] MathWorks, UAV Toolbox release notes: https://ch.mathworks.com/help/uav/release-notes-content.html ; PX4 support package: https://www.mathworks.com/hardware-support/px4-autopilots.html (lists Pixhawk 6x, not 6C)
- [S34] Bitcraze, app layer: https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/userguides/app_layer/
- [S35] TI INA260: https://www.ti.com/product/INA260
- [S36] Adafruit INA260 #4226: https://www.adafruit.com/product/4226
- [S37] TI INA228 product page and datasheet: https://www.ti.com/product/INA228 ; https://www.ti.com/lit/ds/symlink/ina228.pdf
- [S38] Adafruit INA228 #5832: https://www.adafruit.com/product/5832
- [S39] TI INA226: https://www.ti.com/product/INA226
- [S40] Adafruit INA219 guide: https://learn.adafruit.com/adafruit-ina219-current-sensor-breakout.md?view=all
- [S41] Allegro ACS723: https://www.allegromicro.com/en/products/sense/current-sensor-ics/zero-to-fifty-amp-integrated-conductor-sensor-ics/acs723
- [S42] Holybro, PM06 V2: https://holybro.com/products/micro-power-module-pm06-v2
- [S43] Bitcraze blog, building a Crazyflie thrust stand: https://www.bitcraze.io/2021/08/building-a-crazyflie-thrust-stand/
- [S44] Bitcraze forum, power consumption: https://forum.bitcraze.io/viewtopic.php?p=23436
- [S45] Bitcraze, Prototyping deck: https://www.bitcraze.io/products/prototyping-deck/
- [S46] SpeedyBee F405 Mini stack (discontinued): https://www.speedybee.com/speedybee-f405-mini-bls-35a-20x20-stack/
- Tyto Robotics Series 1580/1585 specs (no price shown): https://www.tytorobotics.com/pages/series-1580-1585 ; SparkFun Qwiic Scale: https://www.sparkfun.com/sparkfun-qwiic-scale-nau7802.html
