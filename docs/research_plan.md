# Research plan: contributions, questions, hypotheses

Draft v0.1, 2026-12-01. **Recommendations by the AI assistant, pending the student's review.**
Novelty statements depend on `docs/novelty_matrix.md` and on the "verify by hand" items in
`docs/literature_review.md`. Re-read those before quoting any claim.

## 1. What the literature changed

The original contributions C1–C4 were checked against the merged literature database
(`docs/literature/literature_db.yaml`; entry count in its header). Short version:

- **C1 (calibrated physics model) is not new as stated.** Bauersfeld & Scaramuzza (RA-L 2022)
  report ~2.5% power RMSE on a 752 g indoor quad. Michel et al. (eTransportation 2022) report
  component- and vehicle-level experiments for a full motor/controller/battery model (abstract
  only; the validation protocol is still to be read). Choudhry et al. (ICRA 2021) tested a deep
  model on held-out flights of the open DJI M100 dataset.
- **C2 (do predicted savings survive flight) is partly done.** Michel et al. (JDSMC 2023;
  dissertation 2024) flew energy-optimal vs ArduPilot-baseline trajectories with a current
  transducer: 10.7% predicted vs 10.2% measured on average, but per-operation differences reached
  ~10 points, with few repeats and no statistical tests.
- **C3 (uncertainty-aware) is open only in combination.** Choudhry 2021 already computes CVaR of
  battery depletion, but only to score fixed paths, without energy-model error and without flight
  validation of the risk.
- **C4 (open data) is not new as stated.** Open measured-energy data exist (DJI M100, 209 flights,
  CC BY 4.0; KIOS M300). No open dataset of paired optimized-vs-baseline flights was found.

## 2. Three candidate contributions

**K1 — Does energy-model fidelity pay off in flight?** Trajectories are planned with a fidelity
ladder (Model A → B → calibrated D) and with strong baselines (constant speed, best constant
speed, minimum snap, minimum time). All are flown under the same tracking controller, with
measured battery-terminal energy, in a randomized, blocked, power-analysed paired design. The
measured gap is decomposed into model error and tracking-induced error, and the mission envelope
where savings exceed noise is mapped. K1 also tests the hypothesis from our own simulation that
unconstrained optimizers exploit model-invalid regimes (hard braking into vortex-ring/windmill
inflow).

**K2 — Calibrated hybrid power model with checked uncertainty, plus paired-flight dataset.**
Physics model + GP residual with temporally correlated integrated-energy uncertainty. Interval
coverage is evaluated on held-out flights under grouped (leakage-free) splits. The dataset
releases the K1 flights with synchronized high-rate V/I, motion capture, and metadata.

**K3 — Risk-aware battery reserve.** Sample-based CVaR of terminal SOC shortfall
(Rockafellar–Uryasev slack form) inside the direct-transcription optimizer. Scenarios come from
the calibrated GP residual, measured wind error, and battery-parameter spread. Predicted
quantiles are checked against measured outcomes. With 20–30 flights, tail probabilities
cannot be validated, so the check uses quantile calibration.

## 3. Ranking (1–5; judgments with reasons)

| Criterion (weight) | K1 | K2 | K3 |
|---|---|---|---|
| Originality (25%) | **3**: the multi-fidelity flown ladder, strong same-controller baselines, and powered paired repeats are absent from Michel 2023/2024 and Min 2026. But the question itself has been asked and loosely answered, so the novelty is experimental design and rigour, not method. Scoop risk: UC Davis + UZH collaboration (Patnaik 2027) | **2**: physics calibration (Bauersfeld 2022), flight-level splits (Choudhry 2021; Pang 2026), and probabilistic hybrids (Baldo 2026, voltage) exist; tested-coverage power intervals look open, but Ma 2026/27 (Applied Energy) is unread and could reduce this to 1 | **3**: components exist (Choudhry 2021 CVaR as assessment; Hewing 2020 GP chance constraints; Quann 2019 ground robot); only the calibrated, flight-checked trajectory constraint is new |
| Experimental feasibility (20%) | **3.5**: needs a working optimizer, good tracking, and many flights; the Crazyflie makes many safe flights cheap | **4**: same data as K1 | **2.5**: reserve risk near low SOC stresses small LiPos; few flights limit validation; indoor fan wind may barely change power (Olejnik 2022) |
| Technical depth (20%) | **4.5** | **4** | **4** |
| Research value (15%) | **4.5**: answers the question the field assumes ("do savings exist in practice?"); a non-monotonic fidelity result or a vanishing-savings regime would be the strongest outcome | **3.5** | **3.5** |
| Competition value (20%) | **5**: matches #237, real-world applicability, video with flights | **3.5** | **3.5** |
| **Weighted** | **4.03** | **3.33** | **3.28** |

Originality scores follow the independent verdicts in `docs/novelty_matrix.md` (section c). An
earlier draft of this table rated K1 at 4 and K2 at 3; both were lowered to match that evidence.

## 4. Recommendation

**Primary: K1.** **Secondary, built from the same data: K2.** **K3 is a P3 extension**,
implemented in simulation with one small flight check. Drop K3 if the K1 campaign is behind by
Feb 1, 2027.

**Before committing (this week):** read Ma et al. 2026/27 (Applied Energy) and Michel et al.
AST 2025 in full via the Olin library, and run direct IEEE Xplore / Google Scholar searches. These
are the "verify by hand" items 1–3 and 10 in `docs/literature_review.md`. A flown fidelity
comparison in either paper would cut K1 to 2/5 and would require re-planning.

Rationale: K1 is the only candidate whose core novelty survives the literature check without
relying on an unread paper. It uses the cheap-repeat advantage of the chosen platform, and it
answers the project title directly. K2 is needed anyway for K1's "calibrated" rung.

## 5. Research questions

- **Primary (RQ-P).** For short indoor point-to-point missions of a small multirotor, does planning
  with a higher-fidelity, experimentally calibrated energy model produce lower *measured*
  battery-terminal energy than (i) planning with lower-fidelity models and (ii) strong
  conventional baselines at equal arrival-time limits? Under which mission conditions (distance,
  deadline, altitude change) do predicted savings exceed measurement and flight-to-flight
  variability?
- **RQ-S1.** How accurately do Models A, B, and D predict measured energy on held-out flights, and
  are D's prediction intervals calibrated?
- **RQ-S2.** How do optimizer runtime and convergence rate scale with model fidelity?

## 6. Hypotheses, metrics, and falsification

Thresholds marked ⟨TBD⟩ are frozen, with a date stamp in this file, after the pilot and before
Stage E. They are not tuned afterwards.

| ID | Hypothesis | Metric | Supported if | Falsified if |
|---|---|---|---|---|
| H1 | Prediction accuracy improves with fidelity: D < B < A in median \|e_E\| on held-out flights | relative integrated-energy error e_E per flight | each paired difference's 95% bootstrap CI (over flights) excludes 0 in the stated direction | any CI includes 0 or has the opposite sign |
| H2 | D's nominal 90% intervals for flight energy are calibrated | empirical coverage on held-out flights | coverage within ⟨80%, 97%⟩ and the binomial CI overlaps 90% | coverage outside the band |
| H3 (primary) | Energy-optimal-D trajectories use less measured energy than min-snap and best-constant-speed at equal arrival-time limits | paired relative saving s, mixed model (experimental protocol, Section 5) | 95% CI of s excludes 0 and s > δ_min ⟨TBD⟩ for at least one mission class | CI includes 0 for all mission classes (then the minimum detectable effect is reported) |
| H4 | Measured energy follows fidelity: E(D) ≤ E(B) ≤ E(A) | same | ordered contrasts significant after Holm correction | an ordering is reversed with significance, or no contrast is significant |
| H5 | Without validity constraints, optimized trajectories show larger sim-to-real energy error | \|e_s2r\| constrained vs unconstrained (B5 + E flights) | paired difference CI excludes 0 | CI includes 0 |

**Null results are results.** If H3 fails for short hops, the envelope where savings become
detectable is the finding. It is reported with the same prominence.

**Simulation notes affecting H3 and H5 (2026-12-02; illustrative parameters; exp01, exp02).**
- *H5:* on level 10 m hops at fixed durations of 3–10 s, the Model B optima with and without the
  validity constraint coincide (within 0.005%). The H5 flight comparison would be vacuous on those
  missions. A mission where the constraint is active in simulation must be found first. Untested
  candidates: descending hops, braking in a tailwind, and free-time hops near t_min.
- *H3:* energy is lowest close to the minimum time, and reshaping at a fixed duration saves under
  1%. The outcome of H3 therefore depends mainly on how each baseline's duration is chosen. Each
  baseline must be timed at its own best feasible duration under the same deadline, as exp02 does
  for minimum jerk. Otherwise the comparison measures timing, not planning.

## 7. Schedule (13.5 weeks to the deadline; submission target Mar 1, 2027)

| Weeks | Dates | Work |
|---|---|---|
| 1–2 | Dec 1–14 | Install toolboxes; order hardware; deterministic optimizer (Model A/B) in simulation; gradient checks |
| 3–4 | Dec 15–28 | INA260 firmware app and logger; Stage A bench calibration; Simulink validation model (independent structure) |
| 5–6 | Dec 29–Jan 11 | Stage B flights; Model A/B calibration; Model D (GP) |
| 7 | Jan 12–18 | Pilot paired flights → σ_d → sample size; **freeze thresholds** |
| 8–9 | Jan 19–Feb 1 | Stage E main campaign; decision point on K3 |
| 10 | Feb 2–8 | Analysis, sim-to-real decomposition, figures |
| 11–12 | Feb 9–22 | Video, README, documentation, Simulink results |
| 13 | Feb 23–Mar 1 | Buffer; submit early (deadline time zone unverified) |

Risk to watch: lab access over the winter break. Confirm with Olin before planning Stage A/B dates.

## 8. Internal score against the official rubric (evidence only, 2026-12-01)

Points are awarded only for what exists and has been executed, never for plans.

| Criterion (max) | Now | Evidence | Main gap |
|---|---|---|---|
| Depth (20) | 5 | Two tested energy models, independent cross-check, validity analysis | No optimizer, no Simulink model, no data |
| Real-world applicability (15) | 2 | Instrumentation and protocol designed | No hardware or measurements |
| Novelty (15) | 3 | Verified gap analysis | Novelty unproven until flights |
| Code, models, docs (15) | 6 | 47 passing tests, reproducible scripts, documentation | No Simulink/Simscape model |
| Generative AI usage (20) | 6 | Truthful log with AI-found errors | Human verification column empty |
| Video (15) | 0 | none | everything |
| **Total (100)** | **22** | | |
