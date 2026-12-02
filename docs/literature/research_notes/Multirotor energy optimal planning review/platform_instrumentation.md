# Low-cost multirotor platforms and electrical-power instrumentation for energy measurement

Research date / access date for every URL below: **2026-12-01** (unless a different date is stated).
Scope: one undergraduate at Olin College; measure *electrical* energy of a small multirotor on repeatable programmed trajectories; purchases < $400 if lab equipment can be borrowed; MATLAB analysis.
Convention: anything not confirmed on an official page during this session is marked **UNVERIFIED**. Inferences are separated from cited facts.

---

## Q1. Platform specs and prices (Crazyflie 2.1+, Crazyflie 2.1 Brushless, small custom ArduPilot/PX4 quad, Holybro X500 V2)

### Takeaway
The Crazyflie 2.1+ ($240, 29 g, 15 g payload, 7 min) is the only candidate whose aircraft *plus* positioning *plus* current sensor fits under $400. The Crazyflie 2.1 Brushless ($480, 32–37 g, 40 g payload, 10 min, Bluejay ESCs) is the best technical fit but costs more than the budget on its own and was listed as temporarily out of stock. The Holybro X500 V2 PX4 dev kit is $609 (Pixhawk 6C) or $769 (Pixhawk 6X). Treat it as borrow-only. Its 6C kit ships with the *analog* PM02 V3, not the digital PM02D.

### Cited Findings
**Crazyflie 2.1+ (Bitcraze)**
- Price $240.00 USD. Package includes a 250 mAh LiPo battery and 5 × 7 mm DC coreless motors (one spare). Store copy says it "only weighs 29g". — [Bitcraze store: Crazyflie 2.1+](https://store.bitcraze.io/products/crazyflie-2-1-plus)
- Takeoff weight 29 g; size 92×92×29 mm; flight time with stock battery 7 min; charge time 40 min; max recommended payload 15 g; STM32F405 main MCU + nRF51822 radio/power MCU; BMI088 IMU; BMP388 barometer; 2.4 GHz radio + BLE; expansion connector gives VCC 3.0 V (max 100 mA), VCOM (unregulated VBAT or VUSB, max 1 A), I2C (400 kHz), SPI, 2 × UART, 4 × GPIO. No current/power measurement is listed. — [Bitcraze product page: Crazyflie 2.1+](https://www.bitcraze.io/products/crazyflie-2-1-plus/)
- Battery voltage/cell count is not stated on either page. 1S is implied by the platform but **UNVERIFIED** here.
- Informal power figure (Bitcraze staff, undated forum post): "~100mA when not flying… ~7W without any decks" in flight. — [Bitcraze forum: power consumption](https://forum.bitcraze.io/viewtopic.php?p=23436)

**Crazyflie 2.1 Brushless (Bitcraze)**
- Price $480.00. Flight time with stock battery 10 min. Max recommended stock payload 40 g. Battery 350 mAh LiPo. Motors 4 × 08028-10000KV ("up to 30 grams thrust each"). ESCs 4 × integrated 1-cell 5 A running BLHeli_S/Bluejay. Custom 55 mm props with 35 mm pitch. 5 propeller guards included. — [Bitcraze store: Crazyflie 2.1 Brushless](https://store.bitcraze.io/products/crazyflie-2-1-brushless)
- Listed "temporarily out of stock" on the kits collection page at access. — [Bitcraze store: kits](https://store.bitcraze.io/collections/kits)
- Takeoff weight with legs 34 g and with guards 37 g. The intro copy says 32 g. Frame 100 mm diagonal. Same STM32F405/nRF51822/BMI088/BMP388 electronics. "Fully compatible with the Crazyflie 2.X ecosystem (except LED-ring)". No current measurement is listed. — [Bitcraze product page: Crazyflie 2.1 Brushless](https://www.bitcraze.io/products/crazyflie-2-1-brushless/)

**Holybro X500 V2**
- ARF kit $329.00 (frame, preinstalled 2216 KV920 motors, BLHeli S 20 A ESCs, 1045 props, PDB). Frame kit $135.00. No FC, power module, GPS or radio. Wheelbase 500 mm. "Weight: 610g" (the page doesn't say whether the battery is included). Recommended battery 4S 3000–5000 mAh. About 18 min hover with no payload (5000 mAh). Payload 1500 g (no battery, 70 % throttle). — [Holybro: X500 V2 kits](https://holybro.com/products/x500-v2-kits)
- PX4 Development Kit X500 V2: $609.00 with Pixhawk 6C + M10 GPS, or $769.00 with Pixhawk 6X. The **6C kit ships the PM02 V3 (analog)** and the 6X kit ships the PM02D-HV (digital). The kit includes a SiK Telemetry Radio V3 but no RC receiver. — [Holybro: PX4 Development Kit X500 V2](https://holybro.com/products/px4-development-kit-x500-v2)

**Small custom ArduPilot quad (3–3.5" ducted)**
- Example FC: Holybro Kakute H7 Mini v1.5 is $82.00 on the Holybro store (STM32H743 480 MHz, 5.5 g, 20×20 mm, 128 Mbit flash, 6 UARTs, one I2C pad). — [Holybro: Kakute H7 Mini](https://holybro.com/products/kakute-h7-mini)
- ArduPilot docs: firmware target "KakuteH7Mini". M1–M4 are "bi-directional capable". BATT_CURR_PIN 11 for an external ESC current sensor. 128 MB dataflash (v1.3/v1.5). **"v1.1 & v1.3 are discontinued"** and v1.5 has been unavailable since mid 2025. This conflicts with the Holybro store listing a price. — [ArduPilot: Kakute H7 Mini](https://ardupilot.org/copter/docs/common-holybro-kakuteh7mini.html)
- Example stack SpeedyBee F405 Mini BLS 35A: $64.99, marked **Discontinued**, BLHeli_S, Betaflight default, ESC telemetry "Not supported". — [SpeedyBee F405 Mini stack](https://www.speedybee.com/speedybee-f405-mini-bls-35a-20x20-stack/)
- Mass, flight time, payload and price of a complete small build depend on the build. No official spec exists, so all of these are **UNVERIFIED**.

### Inferences
- The Crazyflie 2.1+ hover current is about 7 W / ~3.7 V ≈ 1.9 A uninstrumented. This derives from an undated forum figure for the Crazyflie 2.x, so it is only indicative.
- Small-quad parts churn quickly: two FCs checked today are discontinued or unavailable. A custom build carries supply-chain risk for a Feb 2027 deadline.
- The X500 dev kit costs more than the whole purchase budget, so it is viable only if Olin already owns one (or a similar Pixhawk quad).

### Gaps
- Crazyflie 2.1+ motor KV/size and battery voltage are not stated on the official pages.
- Crazyflie 2.1 Brushless restock date: unknown.
- Shipping and import costs from Bitcraze (Sweden) to the US: not found (**UNVERIFIED**).
- X500 all-up weight with Pixhawk + 4S 5000 mAh battery and hover power: not stated on Holybro pages.

---

## Q2. Telemetry, logging rates, on-board current and RPM, control and safety per platform

### Takeaway
None of the four platforms measures battery current on board out of the box, except through a power module (X500) or ESC/FC current sensor (custom quad). Neither Crazyflie logs battery current (`pm` group = voltage only). Crazyflie radio logging is about 100 Hz per ≤26-byte block. The SD deck logs up to 1 kHz. ArduPilot logs BAT at about 10 Hz. PX4 logs battery_status at 5 Hz by default, configurable up to full rate. RPM is available on the Brushless Crazyflie (bidirectional DShot, firmware 2026.08) and on ArduPilot/PX4 with bdshot-capable ESCs.

### Cited Findings
**Crazyflie (both variants)**
- `pm` log group: `pm.vbat` (V), `pm.vbatMV`, `pm.extVbat`/`pm.extCurr` ("BigQuad external … measurement"), `pm.chargeCurrent` ("Battery charge current [A]"), `pm.state`, `pm.batteryLevel`. There is no flight battery-current variable. `motor.m1..m4` (PWM, uint16) and `motor.m1req..` ("including battery compensation"). `stateEstimate.x/y/z`, `vx/vy/vz`, `roll/pitch/yaw`. An `rpm` group `rpm.m1..m4` (uint16). An `asc37800` group (v, i, i_avg, p_avg, p_mW…). A `flapper` group (vbat, i_raw, current, power). — [Bitcraze firmware docs: log groups](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/api/logs/)
- Log data packet: timestamp "in ms since copter startup (uint24…)". Payload "0 to 26 bytes". START_BLOCK_V2 period in ms (uint16). No minimum period is stated. — [Bitcraze: CRTP log port](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/crtp/crtp_log/)
- Practical radio ceiling: Bitcraze forum staff describe 10 ms period steps and that logging "more than one packet at 100Hz" approaches the radio bandwidth limit. About 27 bytes per packet are usable. — [Bitcraze forum p=21551](https://forum.bitcraze.io/viewtopic.php?p=21551); [Bitcraze forum p=7203](https://forum.bitcraze.io/viewtopic.php?p=7203)
- Micro SD card deck: "high speed logging (up to 1 kHz)". 10 variables at 1 kHz work with a 512-byte buffer. 1.7 g. Uses SPI with GS4/IO4 CS by default. FAT32 only. config.txt is read at startup. Logging is controlled with `usd.logging`. Store price $11.00 ("SD-card deck"). — [Bitcraze: Micro SD card deck](https://www.bitcraze.io/products/micro-sd-card-deck/); [Bitcraze store: decks](https://store.bitcraze.io/collections/decks)
- Bidirectional DShot RPM telemetry shipped in crazyflie-firmware **2026.08** (with cflib 0.1.33). It is enabled by default in main for the Brushless/Bluejay ESCs. Log variables are motor.m1_rpm…m4_rpm. Motors have 12 poles. All motors share TIM2, so TX/RX phases cannot overlap. — [Bitcraze: Release 2026.08](https://www.bitcraze.io/?p=15092); [Bitcraze blog post on bidirectional DShot](https://www.bitcraze.io/?p=14862). Note: the auto-generated log docs show an `rpm` group (`rpm.m1..m4`). Check the variable names against the firmware version actually flashed.
- Control: setpoints in position or velocity (modeAbs / modeVelocity). The high-level commander runs takeoff/go_to/land and 7th-order polynomial trajectories. Python `HighLevelCommander`, `PositionHlCommander`, `MotionCommander`. Commander watchdog stabilizes, then shuts down motors when setpoints stop (not with the high-level commander). — [Bitcraze: commanders & setpoints](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/sensor-to-control/commanders_setpoints/)
- Safety: the supervisor has an "immediate emergency stop command" that latches into a locked state. An emergency-stop watchdog requires a keepalive at least every 1000 ms once activated. Tumble/crash detection stops the motors. Motors stay off when not armed. — [Bitcraze: supervisor](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/supervisor/)

**ArduPilot (custom small quad, or X500 if flashed with ArduPilot)**
- Copter scheduler: `SCHED_TASK(update_batt_compass, 10, …)` (battery read at 10 Hz), `ten_hz_logging_loop` 10 Hz, `twentyfive_hz_logging` 25 Hz, `AP_Logger periodic_tasks 400`, `loop_rate_logging` at LOOP_RATE (attitude/rate/PID/IMU when fast-logging bits set). — [ArduPilot source: ArduCopter/Copter.cpp](https://github.com/ArduPilot/ardupilot/blob/master/ArduCopter/Copter.cpp)
- BATT_MONITOR = 21 selects "INA2XX (INA226 INA228 INA238 INA231 INA260)". BATT_MONITOR needs a reboot. I2C bus/address parameters appear after reboot (address 0 = probe). BATT_MAX_AMPS and a shunt parameter exist for INA2xx. Up to 16 battery monitors. — [ArduPilot Copter parameter list](https://ardupilot.org/copter/docs/parameters.html); [ArduPilot Discourse: Pixhawk to INA226](https://discuss.ardupilot.org/t/pixhawk-to-ina226/68577)
- LOG_FILE_RATEMAX limits log rates. The battery log bit is in LOG_BITMASK. — [ArduPilot: log messages](https://ardupilot.org/copter/docs/logmessages.html); [ArduPilot Discourse: lowering telemetry datarates](https://discuss.ardupilot.org/t/lowering-telemetry-datarates-in-ardupilot/82830)
- ESC telemetry is serial (SERIALx_PROTOCOL=16) and/or bidirectional DShot (BLHeli32 32.7+, BLHeli_S 16.73+ (Bluejay/JESC), AM32). Fields RPM, voltage, current, temperature, total current go to ESCn log messages. Extended DShot Telemetry is logged as EDT2. SERVO_BLH_TRATE defaults to 10 (Hz), up to 100 with harmonic notch. SERVO_BLH_BDMASK enables bdshot. SERVO_BLH_POLES defaults to 14. A battery monitor can aggregate ESC telemetry (example BATT2_MONITOR=9). "It is common for 4 in 1 escs to provide voltage and current sensors but not transmit the data via telemetry". — [ArduPilot: ESC telemetry](https://ardupilot.org/copter/docs/common-esc-telemetry.html)
- Bidirectional DShot needs dedicated DMA. On IOMCU boards (e.g., Pixhawk 6C main outputs) it only works on AUX outputs. Use the "-bdshot" firmware builds. — [ArduPilot: DShot ESCs](https://ardupilot.org/copter/docs/common-dshot-escs.html); [ArduPilot Discourse: bdshot on Pixhawk 6C + Holybro BLHeli_S/Bluejay](https://discuss.ardupilot.org/t/esc-telemetry-rpm-bidirectional-dshot-issues-holybro-blheli-s-bluejay-v0-21-pixhawk-6c-ardupilot/131982/7)
- Kill: RC aux option 165 "Arm/Emergency Motor Stop" (3-position: high = arm, low = stop motors, middle = clear stop) and option 31 "Motor Emergency Stop". — [ArduPilot: auxiliary functions](https://ardupilot.org/copter/docs/common-auxiliary-functions.html); [ArduPilot Sub: arming](https://ardupilot.org/sub/docs/arming-the-motors.html)

**PX4 (X500 dev kit default)**
- Default logger intervals: `battery_status` 200 ms (5 Hz, up to 3 instances), `esc_status` 100 ms, `vehicle_local_position` 100 ms, `vehicle_attitude` 50 ms, `vehicle_angular_velocity` 20 ms, `actuator_motors` 100 ms, `trajectory_setpoint` 200 ms. The high-rate profile logs `esc_status` at 5 ms. — [PX4 source: logged_topics.cpp](https://github.com/PX4/PX4-Autopilot/blob/main/src/modules/logger/logged_topics.cpp)
- Custom topics/rates: SD file `etc/logging/logger_topics.txt` with lines `<topic_name> <interval> <instance>`. Interval 0 = full rate. SDLOG_PROFILE=0 logs only that file. SDLOG_MODE options. Dropouts come from SD write pauses, and default logging is about 50 KB/s. Format is ULog. — [PX4: logging](https://docs.px4.io/main/en/dev_log/logging)

### Inferences
- With ArduPilot, the 10 Hz BAT log is adequate for trajectory-level energy (tens of seconds). It is too coarse to resolve sub-100 ms power transients, for which a separate high-rate path is needed.
- With PX4, setting `battery_status 0` in logger_topics.txt logs at the battery driver's publish rate. That rate is **UNVERIFIED** for the analog and INA228 drivers.
- On the Crazyflie, a custom INA driver can integrate energy on board at the sensor rate and expose a cumulative-energy log variable. Radio packet loss then cannot corrupt the energy total.

### Gaps
- PX4 kill-switch documentation and PX4 bidirectional-DShot parameter names were not fetched this session (**UNVERIFIED**).
- The exact field names of ArduPilot's BAT message (e.g., CurrTot, EnrgTot) were not re-verified this session.
- Whether the BAT log is written inside the 10 Hz battery read (rather than at a separate rate) is inferred from the scheduler. Confirm from a real log.
- The Crazyflie radio's hard minimum log period is stated only in forum posts, not the official CRTP page.

---

## Q3. Current-sensing options and specs (INA219/226/228/260, Hall ACS7xx, Holybro PM02/PM02D/PM06, Bitcraze decks)

### Takeaway
For a 1S Crazyflie, a TI INA260 (integrated 2 mΩ, 15 A, 2.0 g Adafruit board, ≤0.15 % gain error) or INA228 (20-bit, ±1 µV offset, 0.05 % gain error, hardware 40-bit energy/charge accumulators; Adafruit board has a 15 mΩ shunt, ≤10 A, 3.3 g) is the right choice. Hall sensors (ACS723: 4.5–5.5 V supply, "not for new design") are a poor fit at 1–5 A on a 3.0 V rail. Bitcraze sells **no** power-measurement deck. The firmware contains an ACS37800 driver from their thrust-stand system-ID deck, and a published community build used an INA260 on a Brushless Crazyflie.

### Cited Findings
- **INA228 (TI):** 20-bit ΔΣ ADC. Shunt full-scale ±163.84 mV / ±40.96 mV. Offset ±1 µV max, offset drift ±0.01 µV/°C. Gain error ±0.05 % max, ±20 ppm/°C. Bus 0–85 V. Conversion time 50 µs–4.12 ms (8 settings: 50, 84, 150, 280, 540, 1052, 2074, 4120 µs). Averaging 1×–1024×. 2.94 MHz I2C, 16 addresses. 2.7–5.5 V supply. Power TME ±0.5 % FS. Energy and charge TME ±1 % (at full-scale power). Integrated ±0.5 % oscillator. LSB 312.5 nV (ADCRANGE=0) / 78.125 nV (ADCRANGE=1), bus 195.3125 µV. ENERGY register 40-bit unsigned in J, Energy = 16 × 3.2 × CURRENT_LSB × ENERGY. CHARGE 40-bit two's complement. CURRENT_LSB = Imax / 2^19. Accumulators reset with the RSTACC bit and are valid only in continuous mode. — [TI INA228 product page](https://www.ti.com/product/INA228); [TI INA228 datasheet (SLYS021A, rev. May 2022)](https://www.ti.com/lit/ds/symlink/ina228.pdf)
- **Adafruit INA228 board (#5832):** $14.95. 15 mΩ precision shunt. "up to 10A (~10uA per LSB) or 2.75A (~2.5uA per LSB)". 85 V bus. 3.3 g. 25.8×20.2×10.1 mm. STEMMA QT/I2C. — [Adafruit #5832](https://www.adafruit.com/product/5832)
- **INA260 (TI):** integrated 2 mΩ shunt (0.1 % equivalent). 15 A continuous (−40 to 85 °C). 16-bit. 0.15 % max system gain error. 5 mA max offset. Bus 0–36 V. 2.7–5.5 V supply, 310 µA. I2C/SMBus, 16 addresses. — [TI INA260 product page](https://www.ti.com/product/INA260)
- **Adafruit INA260 board (#4226):** $9.95. 2 mΩ 0.1 % integrated shunt. +36 V, 15 A continuous. 16-bit, "resolution of 1.5 mA", "better than 1% accuracy". 2.0 g. 22.9×22.8×2.7 mm. — [Adafruit #4226](https://www.adafruit.com/product/4226)
- **INA226 (TI):** 16-bit. Offset 10 µV max. Gain error 0.1 % max. Bus 0–36 V. I2C/SMBus. Conversion times/averaging are configurable, but values are not on the product page. — [TI INA226 product page](https://www.ti.com/product/INA226)
- **INA219:** Adafruit breakout ±3.2 A (26 V). "A" grade ±1 % total max current error (±0.5 % at 25 °C), "B" grade ±0.5 % (±0.3 % at 25 °C). Quiescent 0.7 mA typ. — [Adafruit INA219 guide](https://learn.adafruit.com/adafruit-ina219-current-sensor-breakout.md?view=all); [TI INA219 datasheet specs](https://ti.com/document-viewer/INA219/datasheet/specifications)
- **Hall: Allegro ACS723:** "NOT FOR NEW DESIGN" (ACS724/ACS37002 suggested). 80/20 kHz bandwidth. Conductor resistance 0.65 mΩ (LLC) / 0.85 mΩ (KMA). **4.5–5.5 V supply**. Isolated. — [Allegro ACS723](https://www.allegromicro.com/en/products/sense/current-sensor-ics/zero-to-fifty-amp-integrated-conductor-sensor-ics/acs723)
- **Holybro PM02 V3 (analog):** $18.99. 2–12S. PCB 60 A continuous / 100 A burst. Max current sensing 120 A. Voltage divider 18.182. "Amperes per Volt: 36.364". 20 g. Not compatible with Pixhawk 5X/6X. Accuracy not stated. — [Holybro PM02 V3](https://holybro.com/products/pm02-v3-12s-power-module)
- **Holybro PM02D (digital I2C):** $24.99. 20 g. PCB 60 A continuous (XT60/14 AWG leads 30 A). 5.2 V/3 A BEC. Pixhawk 5X/6X only, "not compatible with analog power module flight controllers such as the Pixhawk 6C". The setup note mentions `SENS_EN_INA228` (HV version), so the IC is likely INA228 but not stated. ArduPilot support from 4.4. — [Holybro PM02D](https://holybro.com/products/pm02d-power-module). The comparison table gives PM02D max sensing LV 164 A, HV 327 A. PM06 V2 (analog) 120 A, 24 g. PM06D 327 A. No IC, shunt or accuracy listed. — [Holybro power module comparison](https://docs.holybro.com/power-module-and-pdb/power-module-comparison)
- **Holybro PM06 V2 (analog):** $20.99 on product page ("from $16.00" in listings). 2–14S. 70 A PCB continuous. Not for 5X/6X. — [Holybro PM06 V2](https://holybro.com/products/micro-power-module-pm06-v2)
- **Bitcraze decks:** the decks store lists no power or current-measurement deck. — [Bitcraze store: decks](https://store.bitcraze.io/collections/decks). The 2021 thrust-stand "system-id deck" used an Allegro **ACS37800** ("can handle up to 30A") plus a NAU7802 load-cell ADC and QRD1114 optical RPM sensors. The ACS37800 needs about 3.3 V, so a buck/boost from 2–5 V was used. Firmware is on branch `dev-systemId` and tools are in `tools/system_id`. — [Bitcraze: building a Crazyflie thrust stand](https://www.bitcraze.io/2021/08/building-a-crazyflie-thrust-stand/)
- **Community INA260 on Crazyflie:** Spencer Folk (Bitcraze guest blog, 2026-06-01) flew a modded Crazyflie Brushless with a "custom INA260 power monitor". All-up 57 g. "average power consumption of 10.56 Watts in hover… around 0.188 W/g". Measurable power dip in steady forward flight. Firmware was modified for the INA260. Mocap was used. No driver repo is linked. The thesis is arXiv:2604.00343. — [Bitcraze blog: Crazyflies for subscale UAM research](https://www.bitcraze.io/?p=14895); [arXiv:2604.00343](https://arxiv.org/abs/2604.00343)
- The Crazyflie app layer / out-of-tree build allows custom C code (`appMain`) and internal log/param registration (`log.h`, `param.h`). The deck API and "first deck driver" guides are separate docs. — [Bitcraze: app layer](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/userguides/app_layer/)

### Inferences
- Adafruit INA228 (15 mΩ) at ADCRANGE=0 has full scale 163.84 mV / 15 mΩ ≈ **10.9 A**. Shunt LSB 312.5 nV / 15 mΩ ≈ 21 µA. Offset ≤1 µV / 15 mΩ ≈ 67 µA. At ADCRANGE=1 the full scale is ≈ 2.73 A. These numbers are derived from the TI datasheet and the Adafruit shunt value.
- Example INA228 timing: VSHCT = VBUSCT = 1052 µs, AVG = 4, temperature channel off gives a full update ≈ 2 × 1.052 × 4 ≈ 8.4 ms (≈119 Hz). This matches 100 Hz radio logging. (Derived from the datasheet conversion table; the temperature-disable mode setting should be checked in the datasheet.)
- INA228 energy LSB with CURRENT_LSB = 10 A/2^19 ≈ 19.07 µA: 51.2 × 19.07 µA ≈ **0.98 mJ/count** (derived).
- PM02D HV 327 A sensing range ÷ 163.84 mV implies a shunt ≈ 0.5 mΩ (inference, assuming INA228). At 0.5 mΩ, 1 µV offset ≈ 2 mA.
- PM02 V3 resolution on a 12-bit 3.3 V ADC would be ≈ 36.364 A/V × 0.81 mV ≈ 29 mA/count. The Pixhawk 6C ADC resolution is **UNVERIFIED**.
- The INA260 is the better *flight* sensor for a Crazyflie: lightest (2.0 g), lowest insertion loss (2 mΩ), 15 A headroom (also covers the Brushless and a small 4S quad), and supported by ArduPilot's INA2XX driver. The INA228 is the better *reference/bench* sensor because of its accuracy and hardware accumulator.
- Hall sensors are unattractive here: they need a 5 V supply that the Crazyflie expansion port lacks (3.0 V/100 mA rail), and they are not optimized for low-amp DC accuracy. Hall low-current accuracy was not quantified this session.

### Gaps
- INA260 and INA226 conversion-time tables were not extracted (datasheet PDFs not parsed). **UNVERIFIED**.
- Adafruit INA228 shunt tolerance and tempco are not stated.
- The Holybro PM02 V3 / PM06 V2 sensing method (shunt + amplifier vs Hall) and accuracy are not published on the pages checked.
- No mainline Crazyflie INA2xx deck driver was found in the log-group docs reviewed (the last ~14 kB of that page was not read).

---

## Q4. Does instrumentation materially alter aircraft performance? (mass fraction, voltage drop)

### Takeaway
On a 29 g Crazyflie 2.1+, yes. A current-sensing add-on (proto deck + INA260 + harness ≈ 4.5 g) is about 15 % of takeoff mass. With Flow and SD decks the total add-on is about 7.8 g (≈ 27 %, about half the 15 g payload). Momentum-theory scaling (P_hover ∝ m^1.5) then predicts roughly +23 % to +43 % hover power versus the bare aircraft. Shunt insertion loss is small: INA260 ≈ 0.15 %, INA228-15 mΩ ≈ 1 % of hover power. On the Brushless (40 g payload) and larger quads the mass effect is much smaller. The conclusion: calibrate the energy model on the *as-flown* mass, not the catalog mass.

### Cited Findings
- Crazyflie 2.1+ takeoff weight 29 g, max recommended payload 15 g. — [Bitcraze: Crazyflie 2.1+](https://www.bitcraze.io/products/crazyflie-2-1-plus/)
- Crazyflie 2.1 Brushless takeoff weight 34 g (legs) / 37 g (guards), max payload 40 g. — [Bitcraze: Crazyflie 2.1 Brushless](https://www.bitcraze.io/products/crazyflie-2-1-brushless/)
- Deck masses: Flow deck v2 1.6 g, Micro SD deck 1.7 g, Prototyping deck 1.5 g. — [Bitcraze: Flow deck v2](https://www.bitcraze.io/products/flow-deck-v2/); [Bitcraze: Micro SD deck](https://www.bitcraze.io/products/micro-sd-card-deck/); [Bitcraze: Prototyping deck](https://www.bitcraze.io/products/prototyping-deck/)
- Sensor boards: Adafruit INA260 2.0 g; Adafruit INA228 3.3 g. — [Adafruit #4226](https://www.adafruit.com/product/4226); [Adafruit #5832](https://www.adafruit.com/product/5832)
- Empirical anchor: modded Brushless Crazyflie at 57 g all-up hovered at 10.56 W (≈0.188 W/g) with a 350 mAh battery giving "about 3 to 5 minutes of flight". — [Bitcraze blog (Folk)](https://www.bitcraze.io/?p=14895)
- Bitcraze uses battery-voltage compensation because thrust falls as the battery drains. Thrust is "modeled well by a third-order polynomial in motor voltage". — [Bitcraze blog: keeping thrust consistent](https://www.bitcraze.io/?p=14335)
- Holybro power modules weigh 20 g (PM02 V3, PM02D) or 24 g (PM06 V2). — [Holybro comparison](https://docs.holybro.com/power-module-and-pdb/power-module-comparison)

### Inferences (all derived; harness mass ≈1.0 g is an UNVERIFIED estimate)
| Configuration | Added mass (g) | Mass vs bare | m^1.5 hover-power factor | Share of max payload |
|---|---|---|---|---|
| CF 2.1+ + proto + INA260 + harness | 4.5 | +15.5 % | ×1.24 | 30 % of 15 g |
| CF 2.1+ + proto + INA228 + harness | 5.8 | +20.0 % | ×1.31 | 39 % |
| CF 2.1+ + Flow + SD + proto + INA260 + harness | 7.8 | +26.9 % | ×1.43 | 52 % |
| CF 2.1 Brushless (34 g) + Flow + SD + proto + INA260 + harness | 7.8 | +22.9 % | ×1.36 | 20 % of 40 g |
| Small 4S quad (~300 g AUW, UNVERIFIED) + INA260 + harness | ~3 | ~+1 % | ~×1.015 | n/a |
| X500 (+PM02 V3 20 g is part of the kit) | 0 extra | — | — | — |
- Shunt insertion loss at the expected instrumented Crazyflie hover current (~10 W / 3.7 V ≈ 2.7 A): INA260 2 mΩ gives 5.4 mV drop and 15 mW (≈0.15 %). INA228-15 mΩ gives 41 mV drop (≈1.1 % of 3.7 V) and 0.11 W (≈1.1 %). The JST connector and extra harness add unknown contact resistance. Measure it with 4-wire resistance or voltage-drop tests.
- The m^1.5 scaling is ideal momentum theory and ignores efficiency changes with disk loading, so the factors are indicative only. They show why mass must be measured on a 0.01 g scale and used in the model.
- With a 15 g payload limit, 7.8 g of instrumentation leaves about 7 g thrust margin above Bitcraze's recommendation. That margin limits aggressive trajectories and shortens flight time (from 7 min to roughly 4–5 min; rough inference).

### Gaps
- The actual added mass of the inline battery harness and solder was not measured.
- Crazyflie 2.1+ hover power was not measured with an instrumented frame. The 7 W figure is an undated forum estimate for earlier Crazyflie 2.x hardware.

---

## Q5. Bench characterization equipment (thrust stands, DIY load cell, bench supply, reference DMM/shunt)

### Takeaway
Tyto Robotics stands are oversized for a Crazyflie. The 1580/1585 has a 5 kgf max and up to 80 Hz, and no stand prices are shown on the store (1585 bundle out of stock; 1520 discontinued). A DIY rig fits better and is cheap: a 24-bit NAU7802 Qwiic Scale ($5.95) plus a 500 g TAL221 load cell (~$15.50), as Bitcraze themselves did. Pair it with the same INA260/INA228 and a bench supply. The bench supply, 6.5-digit DMM and precision shunt should be borrowed.

### Cited Findings
- Tyto Series 1580/1585: max thrust 5 kgf, max torque 2 Nm, max voltage 50 V, max continuous current 55 A, measurement rate "up to 80 Hz". Optical RPM 10–30,000 RPM and electrical RPM up to 190,000 eRPM. Derived efficiency metrics. CSV export. No price is shown. — [Tyto: Series 1580/1585](https://www.tytorobotics.com/pages/series-1580-1585)
- Tyto store: Series 1585 Thrust Stand Bundle out of stock with no price. Accessory prices are listed (e.g., optical RPM probe for 1585 $34.00, replacement PCB $545.00). Flight Stand 15/50/150 have no prices. — [Tyto: all products](https://www.tytorobotics.com/collections/all)
- Series 1520 support ended Oct 31, 2024 (discontinued). — [Tyto: terms of service](https://www.tytorobotics.com/pages/terms-of-service); [Tyto: Series 1520](https://www.tytorobotics.com/pages/series-1520)
- SparkFun Qwiic Scale NAU7802 (SEN-15242): $5.95 retail. 24-bit dual-channel ADC. I2C 0x2A. The page shows both "In stock" and "Backorder". — [SparkFun Qwiic Scale](https://www.sparkfun.com/sparkfun-qwiic-scale-nau7802.html). A cached listing showed $16.50, so the price conflicts.
- SparkFun Mini Load Cell 500 g straight bar (TAL221) $15.50 on the weight category listing. — [SparkFun weight sensors](https://www.sparkfun.com/sensors/weight.html) (product page not fetched)
- Bitcraze's own Crazyflie thrust stand: load cell + NAU7802 ("high accuracy and sample rate"), ACS37800 power monitor, QRD1114 optical RPM. The PWM ramp was 0–100–0 %. They estimated ~4 g/W and noted wire/connector resistance was not accounted for. FreeCAD design is in bitcraze-mechanics/system-id. — [Bitcraze: building a Crazyflie thrust stand](https://www.bitcraze.io/2021/08/building-a-crazyflie-thrust-stand/)
- Tyto calibration weight 200 g $21.00. Lower support plate $48.00. — [Tyto search results](https://www.tytorobotics.com/products/calibration-weight-200g)

### Inferences
- For Crazyflie-class thrust (≤120 g total on the Brushless, from 4 × 30 g), a 100–500 g load cell gives far better resolution than a 5 kgf Tyto cell. A DIY rig (≈ $25 parts + borrowed MCU/fixture) is the appropriate bench tool. Tyto is useful only for the X500/5" class.
- The bench rig can share the flight INA board and firmware path. One calibration then covers both bench and flight measurements.

### Gaps
- Tyto list prices could not be verified (not displayed on the official store). **UNVERIFIED**.
- The SparkFun 500 g load cell product page was not fetched. A 100 g cell price was not checked.

---

## Q6. Equipment a university lab might lend (to ask Olin)

### Takeaway
Borrowing positioning (mocap or SteamVR base stations), a netted flight volume, a bench supply, a 6.5-digit DMM and a precision shunt turns a $380–$430 purchase into a full validated setup. A borrowed X500/Pixhawk quad would enable the representative fallback at almost zero cost.

### Cited Findings
- Lighthouse positioning needs "at least two Lighthouse V2 Base Stations" (SteamVR base stations). Accuracy "better than 10 cm" absolute and "better than 1 mm" relative precision in a 5×5 m space. Indoor only. Estimation is onboard. Bitcraze sells the base station at $240.00 and the deck at $95.00. — [Bitcraze: Lighthouse positioning system](https://www.bitcraze.io/documentation/system/positioning/ligthouse-positioning-system/); [Bitcraze store: accessories](https://store.bitcraze.io/collections/accessories); [Bitcraze store: decks](https://store.bitcraze.io/collections/decks)
- Mocap with the Crazyflie: motion capture marker deck $6.50, Active marker deck $150.00. — [Bitcraze store: decks](https://store.bitcraze.io/collections/decks)
- Flow deck v2: VL53L1x ToF up to 4 m and PMW3901 flow ("works best on matt surfaces"). — [Bitcraze: Flow deck v2](https://www.bitcraze.io/products/flow-deck-v2/)
- Crazyradio 2.0 $43.00, temporarily out of stock at access. — [Bitcraze store: accessories](https://store.bitcraze.io/collections/accessories)

### Inferences (list to ask Olin; availability unknown)
1. Motion-capture system (OptiTrack/Vicon/Qualisys) with streaming (NatNet/VRPN/ROS) and a host PC, plus a netted flight cage.
2. SteamVR/Valve Base Station 2.0 units (often owned by VR/HCI labs). Two would enable Lighthouse ($95 deck instead of $480 for stations).
3. Any existing Crazyflies, Crazyradio PA/2.0, Flow/Lighthouse/Loco decks (robotics courses).
4. Bench DC power supply with current readout (≥5 V, ≥5 A for Crazyflie; ≥17 V, ≥20 A for 4S tests).
5. 6.5-digit bench DMM (current range ≥3 A) and/or a precision 4-terminal shunt (e.g., 10 mΩ, 0.1 %).
6. Electronic DC load or power resistor bank for calibration sweeps.
7. Oscilloscope with current probe (to check ripple and aliasing).
8. Thrust stand (Tyto 1520/1580/1585 or RCbenchmark) or a load cell + DAQ, plus a non-contact optical tachometer.
9. Precision scale (0.01 g).
10. LiPo charger(s), LiPo safety bags or fireproof storage.
11. Pixhawk-class quad (X500 or similar) with RC transmitter, telemetry radio, 4S batteries.
12. Soldering station, fine-pitch rework, JST-PH crimp tool.
13. MATLAB with UAV Toolbox (campus license status **UNVERIFIED**).

### Gaps
- Olin's actual inventory is unknown. None of the above has been confirmed.

---

## Q7. MATLAB/Simulink integration

### Takeaway
PX4 ULog and ArduPilot BIN/TLOG logs import directly into MATLAB UAV Toolbox (`ulogreader`, `ardupilotreader` since R2024a, `mavlinktlog`, `flightLogSignalMapping`, Flight Log Analyzer app). Crazyflie data goes through Python (cflib) to CSV/MAT and is read with `readtable`/`load`.

### Cited Findings
- Load logs with `mavlinktlog`, `ardupilotreader` or `ulogreader`. Then use `flightLogSignalMapping("ulog")` (PX4) or `flightLogSignalMapping("bin")` (ArduPilot). Custom signals via `mapSignal`. The Flight Log Analyzer app imports ULOG, TLOG, BIN (`flightLogAnalyzer`). The 3D map view needs Mapping Toolbox. — [MathWorks: flightLogSignalMapping](https://www.mathworks.com/help/uav/ref/flightlogsignalmapping.html); [MathWorks: Flight Log Analysis](https://www.mathworks.com/help/uav/flight-log-analysis.html); [MathWorks: mapSignal](https://www.mathworks.com/help/uav/ref/flightlogsignalmapping.mapsignal.html)
- `ardupilotreader` exists "Since R2024a". R2026a improved ardupilotreader performance. R2026b added EKF signal presets to flightLogSignalMapping. — [MathWorks: Flight Log Analysis](https://www.mathworks.com/help/uav/flight-log-analysis.html); [UAV Toolbox release notes](https://ch.mathworks.com/help/uav/release-notes-content.html)
- UAV Toolbox Support Package for PX4 Autopilots: deploy Simulink to PX4, monitor and tune, read/write uORB topics, log to SD. Listed hardware: Pixhawk 6x, Cube Orange, UVify IFO-S, Pixhawk 4, Pixhawk Cube, Pixracer, Pixhawk 1. **Pixhawk 6C is not listed.** Requires MATLAB, Simulink, Embedded Coder, MATLAB Coder, Simulink Coder, UAV Toolbox. — [MathWorks: PX4 Autopilots support](https://www.mathworks.com/hardware-support/px4-autopilots.html)
- Crazyflie: cflib connects, downloads the log TOC, and streams log blocks with ms timestamps. The SD-deck binary logs are decoded with Bitcraze's Python tooling. — [Bitcraze: logging/param](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/userguides/logparam/); [Bitcraze: CRTP log](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/functional-areas/crtp/crtp_log/)

### Inferences
- Recommended Crazyflie pipeline: a cflib script launches the trajectory (high-level commander) and logs blocks to a timestamped CSV. Save as .mat via `scipy.io.savemat`, or read the CSV with MATLAB `readtable` into a `timetable`. Firmware timestamps (ms since boot) give a single clock for current, voltage, state and setpoints, so no cross-device synchronization is needed.
- The Simulink PX4 support package is not needed for this project (logging and offline analysis suffice). It also does not list the 6C.

### Gaps
- The exact SD-log decoder script name/path (`cfusdlog.py` under the firmware `tools/usdlog`) was seen only in search snippets. **UNVERIFIED**.
- The exact `ulogreader` method names (e.g., `readTopicMsgs`) were not re-verified this session.

---

## Q8. Measurement uncertainty and calibration considerations

### Takeaway
The dominant error sources are not the INA ADC. They are (a) shunt gain/tolerance, which is removed by DMM calibration, (b) battery state-of-charge/temperature effects on trial-to-trial energy, (c) avionics baseline power mixed into the total, and (d) as-flown mass. Design the experiment for paired, counterbalanced comparisons.

### Cited Findings
- INA228 gain error ±0.05 % max, offset ±1 µV max, energy/charge TME ±1 % at full-scale power, oscillator ±0.5 %. Accumulators are invalid in triggered mode. — [TI INA228 datasheet](https://www.ti.com/lit/ds/symlink/ina228.pdf)
- INA260 gain error 0.15 % max, offset 5 mA max. — [TI INA260](https://www.ti.com/product/INA260)
- Battery voltage sag changes thrust per command. Bitcraze compensates with a low-pass-filtered vbat. — [Bitcraze blog: keeping thrust consistent](https://www.bitcraze.io/?p=14335)
- Idle (not flying) Crazyflie draw is ~100 mA. — [Bitcraze forum](https://forum.bitcraze.io/viewtopic.php?p=23436)
- Bitcraze's thrust-stand efficiency estimate did not account for wire/connector resistance. — [Bitcraze: thrust stand](https://www.bitcraze.io/2021/08/building-a-crazyflie-thrust-stand/)

### Inferences (procedure)
1. **Static calibration:** bench supply → reference DMM (or 4-terminal precision shunt + DMM) in series → INA under test → electronic load or resistor bank. Sweep 0, 0.1, 0.5, 1, 2, 3, 4, 5 A (Crazyflie) at 3.5–4.2 V. Least-squares fit of gain and offset. Report residuals and linearity. Repeat after warm-up (self-heating).
2. **Bus-voltage calibration** against the DMM at 3.3–4.2 V.
3. **Dynamic check:** step load (or motor step on the thrust stand), comparing INA output with a scope + current probe, to choose conversion time and averaging that do not alias motor PWM.
4. **Energy cross-check:** host-side ∫V·I dt from logged samples versus the on-board accumulated energy (INA228 ENERGY register, or a firmware integrator for the INA260) versus the bench supply's own Ah/Wh over a fixed run.
5. **Baseline subtraction:** log armed-not-flying power (radio + decks + MCU) for each configuration. Report total and propulsive (total − baseline) energy.
6. **Trial design:** fixed start-voltage window (e.g., start each trial at ≥4.0 V resting) or fresh battery per pair. Alternate optimal/baseline (ABBA). N ≥ 5–10 pairs per condition. Report mean ± 95 % CI of paired differences. Log battery ID, ambient temperature and mass.
7. **Timebase:** use the Crazyflie firmware timestamp for everything logged on board. If the INA228 accumulator is used, correct for its ±0.5 % oscillator or rely on host integration.

### Gaps
- Brushed-motor PWM frequency on the Crazyflie 2.1+ and the resulting current ripple spectrum were not found (affects choice of conversion time). **UNVERIFIED**.

---

## Q9. Ranking and recommendation (synthesis)

### Takeaway
Rank for this project: **1. Crazyflie 2.1+ with an INA260 inline current deck (MVP, ≈$381 required purchases)**. **2. Crazyflie 2.1 Brushless with the same deck** (best technical fit; ≈$637 complete; out of stock at access). **3. Small ArduPilot 3–3.5" ducted quad with an INA260 on I2C (BATT_MONITOR=21) + bdshot RPM** (most representative cheap option, but high setup effort and safety burden). **4. Holybro X500 V2 + Pixhawk** (most representative; $609+; only if borrowed together with a flight cage + mocap). Fallback: the ArduPilot small quad if Crazyflie representativeness is rejected; a borrowed Olin Pixhawk quad if one exists.

### Cited Findings
- See Q1–Q8 for all cited facts behind the ranking.

### Inferences
- The scores are judgment-based (1–5): validity 25 %, representativeness 20 %, repeatability 15 %, indoor safety 15 %, cost 15 %, setup effort 10 %.
  - CF 2.1+: 4 / 1.5 / 3 (Flow) or 5 (mocap/Lighthouse) / 5 / 5 / 4.5 → **3.70**
  - CF Brushless: 4.5 / 2.5 / 3 / 4 / 2 / 4 → **3.38**
  - ArduPilot 3.5" (with Olin mocap): 4 / 4 / 3.5 / 2.5 / 3 / 2 → **3.35**
  - X500 purchased: 3.5 / 5 / 3 / 1 / 1 / 2.5 → **2.88** (**3.48** if borrowed, cost = 5)
- The Crazyflie 2.1 Brushless becomes #1 if about $250 extra funding is available and stock returns. It is a drop-in swap with the same decks and code, and it adds brushless motors, RPM telemetry and payload margin.

### Gaps
- Olin inventory (mocap, cage, Pixhawk quads, base stations) decides between the scenarios. It is unknown.
