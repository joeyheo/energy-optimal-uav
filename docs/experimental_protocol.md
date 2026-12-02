# Experimental protocol (draft v0.1, 2026-12-01)

**Status: DRAFT, NOT APPROVED.** No flight may be commanded from this repository until a human
operator has reviewed the setup, the Olin lab responsible for the flight space has approved
it, and the pre-flight checklist (Section 7) has been signed. Provisional platform:
Crazyflie 2.1+ with an inline INA260 sensor (`hardware/platform_comparison.md`). All
thresholds marked ⟨TBD⟩ are frozen, with a date, after the pilot study and **before** Stage E.

## 0. Principles

- Randomized order, blocking by battery pack, and a pre-specified analysis plan.
- Raw data are immutable (`data/raw/`, read-only after ingest, SHA-256 recorded). Every
  processing step is a script in `src/` with its commit hash stored in `data/metadata/`.
- Every attempted flight is logged, including aborts and failures. Exclusions follow only the
  pre-registered rules in Section 6 and are listed with reasons.
- Simulation outputs are never stored in `data/`.

## 1. Stage A — bench characterization

| Test | Equipment | Output |
|---|---|---|
| A1 Current/voltage calibration | Bench supply, electronic load or resistor bank, reference DMM (or precision shunt) | gain and offset ± uncertainty at ≥ 5 currents from 0 to the maximum flight current; zero drift over 10 min |
| A2 V–I timing and ripple | Oscilloscope + current probe (if available) | V–I skew; aliasing check against the logged average |
| A3 Battery OCV–SOC and ECM | Supply/load, reference DMM | pulse–rest discharge per pack: OCV(SOC), R_0, R_1, C_1, capacity. ≥ 3 packs; each pack gets an ID and cycle count |
| A4 Propulsion map (if a thrust stand or load cell is available) | Load cell or scale, tachometer | thrust and electrical power vs command; C_T and motor parameters |
| A5 Instrument insertion | Scale (0.01 g), A1 data | added mass; shunt I²R loss as a fraction of hover power |

## 2. Stage B — flight characterization (identification and validation data)

Each condition has ≥ 3 repeats, in randomized order within a session, with ≥ 2 sessions on
different days.

| Block | Conditions |
|---|---|
| B1 Hover | 3 payload masses × 3 SOC bands, 30 s each |
| B2 Level constant speed | speed grid within the arena (straight passes; acceleration segments are logged but analysed separately) |
| B3 Acceleration/braking | rest-to-rest hops at 3 distances × 4 durations, **excluding** flagged vortex-ring / windmill regimes unless explicitly testing them (B5) |
| B4 Climb/descent | climb rates within thrust margin; descent rates kept outside the flagged regime |
| B5 Validity-boundary probe | a few hops that enter the flagged regime, to measure the actual model error there (supports H5) |
| B6 Turns | constant-speed circles at 2 radii |

## 3. Stage C — environmental (optional, only if Stages A–B finish by ⟨date⟩)

A fan-generated airflow with the airflow field **measured** by an anemometer on a grid. Fan
setting is never used as a stand-in for wind speed.

## 4. Stage D — identification

Fit Models A–D on designated Stage B flights, with tuning by grouped cross-validation (leave-one-
session-out or leave-one-pack-out). The test set is the flights of one session that is held out
completely and never used for fitting or tuning (formulation, Section 8).

## 5. Stage E — paired trajectory evaluation (primary experiment)

**Missions** (indoor arena, fixed endpoints): M1 short hop, M2 longer hop with climb,
M3 multi-waypoint. Sizes ⟨TBD⟩ by arena size.

**Methods** (same endpoints, constraints, reserve, tracking controller, arrival-time limit):
straight line at constant speed; best constant speed; minimum snap; minimum time; energy-optimal
with Model A, B, D; (P3) uncertainty-aware D.

**Design.** Randomized complete blocks. One block = one battery pack charged to a standard
starting rest voltage ⟨TBD⟩, flying every method once for one mission in randomized order.
Order is counterbalanced across blocks (Latin-square rotation). Covariates logged: starting rest
voltage, pack ID, cycle count, battery and motor temperature (if measurable), ambient
temperature, take-off mass.

**Sample size.** Pilot = 5 blocks. From the pilot, estimate σ_d of the paired differences for the
key contrast (energy-optimal-D vs minimum snap). Then
`n = pairedSampleSize(δ_min, σ_d, 0.05, 0.8)` with δ_min ⟨TBD⟩, the smallest saving of
practical interest. If n exceeds the feasible number of blocks, report the minimum detectable
effect instead of claiming detection.

**Analysis.** Linear mixed model: `E_bus ~ method + start_voltage + (1|pack) + (1|session)`.
Paired contrasts get 95% CIs (bootstrap over blocks as a check) and Holm correction across the
pre-specified contrasts. Effect sizes are reported as the mean paired relative saving with CI.
Every comparison also reports the sim-to-real decomposition (formulation, Section 10).

## 6. Abort and exclusion rules (pre-registered)

Abort a flight immediately (emergency stop) on: loss of position estimate; position error
> ⟨TBD⟩ m; battery terminal voltage below ⟨TBD⟩ V; any contact with an obstacle or net; operator
judgement. Aborted flights are kept in `data/raw/` with an abort code and are not repeated more
than once per block. Exclude a completed flight from the primary analysis only if: logger gap
> ⟨TBD⟩ s, or calibration zero check out of tolerance. A sensitivity analysis including all
flights is always reported.

## 7. Pre-flight checklist (to be signed per session)

- [ ] Flight-space approval and supervisor present (as required by Olin)
- [ ] Net/cage intact; spectators outside the area
- [ ] Emergency stop tested (keyboard and keepalive watchdog) before the first flight
- [ ] Sensor zero check recorded (motors disarmed)
- [ ] Pack ID, rest voltage, mass, and temperature recorded
- [ ] Trajectory file hash matches the planned file; dry run in simulation completed
- [ ] LiPo charging/storage per lab rules

## 8. Per-flight metadata (`data/metadata/<flight_id>.json`)

`flight_id, session_id, datetime, operator, mission, method, block, order_in_block, pack_id,
pack_cycle_count, start_rest_voltage, takeoff_mass_kg, payload_kg, ambient_temp_C, firmware_hash,
code_commit, trajectory_file_sha256, calibration_id, abort_code, notes`
