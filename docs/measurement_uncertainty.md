# Measurement uncertainty of electrical energy

Status: methodology v0.1 (2026-12-01). Sensor-specific numbers are filled in after the platform
is chosen and the bench calibration (Stage A) is done. Tools: `src/analysis/measuredEnergy.m`,
`src/analysis/pairedSavingUncertainty.m`, `src/analysis/pairedSampleSize.m`
(tests in `tests/TestMeasurementAnalysis.m`, all passing).

## 1. Measurand

`E_bus = ∫ V_t(t) I(t) dt`. This is the energy delivered at the battery terminals, measured by a
voltage/current sensor in series with the battery. It is computed as the trapezoidal integral
of synchronized V·I samples after calibration (`measuredEnergy`). Non-increasing timestamps are
rejected and counted, and the largest sampling gap is reported for every flight.

## 2. Error sources and how each is handled

| Source | Type | Effect on E | Mitigation and quantification |
|---|---|---|---|
| Current gain error ε_I | systematic | relative error ε_I | Bench calibration against a reference shunt or DMM at ≥ 5 currents spanning hover to peak; residual gain uncertainty from regression |
| Current offset b_I | systematic | ≈ b_I · V̄ · duration | Zero-current reading before each flight (motors disarmed, avionics on, then subtract a separately measured avionics current), plus bench offset calibration |
| Voltage gain and offset | systematic | relative error ε_V; b_V · Ī · duration | Calibrate against a reference DMM |
| Temperature drift of the shunt or Hall sensor | slowly varying | drift of gain and offset | Bench test at two temperatures, or bound from the datasheet |
| Quantization and white noise | random | negligible after integration (σ_E ≈ Δt·sqrt(Σσ²)) | Computed from logged noise floor |
| Aliasing of ESC PWM current ripple | systematic or random | biased mean if sampled without averaging | Prefer sensors with hardware averaging (e.g. INA2xx conversion averaging) or analog low-pass; compare with a high-rate bench reference |
| Clock-rate error | systematic | relative error in time base | Compare logger clock with motion-capture or host clock over long runs |
| V–I sample skew | systematic | error in V·I under fast transients | Sample V and I from the same device or the same timestamp; estimate skew by cross-correlation |
| Missing samples | random | integration error during gaps | Report max gap; reject flights with gaps > threshold (defined before final experiments) |
| Instrument insertion | systematic, on the aircraft | shunt I²R loss and added mass change the flight itself | Report shunt loss as a fraction of hover power, and added mass as a fraction of take-off mass |

## 3. Propagation

Calibrated energies are computed with a linear model `V_true = g_V V + o_V`,
`I_true = g_I I + o_I`. Uncertainty is propagated by Monte Carlo over the residual calibration
uncertainties (`pairedSavingUncertainty`), using the integral moments ∫VI, ∫V, ∫I and the
duration, so no flight data are re-integrated per draw.

**Paired comparisons.** A baseline and an optimized flight flown back-to-back with the same
sensor share the same calibration error. Then:

- A gain error cancels exactly in the relative saving `s = 1 − E_opt/E_base`
  (`TestMeasurementAnalysis/gainErrorCancelsInPairedSaving`).
- A current offset does not cancel when the two flights differ in duration or mean voltage. Its
  first-order sensitivity is `∂s/∂b_I = −(∫V_opt · E_base − ∫V_base · E_opt)/E_base²`, which is
  checked against Monte Carlo in `offsetErrorDoesNotCancelWhenDurationsDiffer`.

**Implication for design:** the offset calibration and the pre-flight zero check matter more for
the paired-saving result than the absolute gain accuracy. Gain accuracy still matters for absolute
model-prediction errors (RQ1/RQ2).

## 4. Detectability and sample size

A saving is only claimed when its paired confidence interval excludes zero **and** it exceeds
the measurement-uncertainty band of Section 3. Required numbers of pairs come from
`pairedSampleSize(delta, sigmaD, alpha, power)`. This is an exact noncentral-t power calculation,
which reproduces the reference value n = 34 for d = 0.5, α = 0.05, power 0.8. `sigmaD` (the
standard deviation of paired differences) **must come from pilot flights**. It cannot be assumed.

## 5. To be completed after Stage A

- [ ] Sensor model, range, resolution, conversion time, averaging, sampling rate
- [ ] Calibration data (raw files in `data/raw/calibration/`), fitted gains and offsets with uncertainties
- [ ] Zero-drift over a typical flight duration
- [ ] Insertion loss and added mass
- [ ] Resulting σ(E_bus) for a hover flight and for a representative mission; σ(s) for a representative pair
