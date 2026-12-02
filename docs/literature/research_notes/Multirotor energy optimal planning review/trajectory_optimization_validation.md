# Energy-optimal multirotor trajectory generation, physical flight validation, and model fidelity (threat analysis for C2)

Scope: energy-optimal / minimum-energy multirotor trajectory generation, the conventional baselines it is compared against, papers that fly optimized trajectories and measure electrical energy, and work on how model fidelity or mismatch changes optimized-trajectory quality. Compiled 2026-12-01. Companion files: `trajectory_optimization_validation_db.yaml` (38 entries) and `trajectory_optimization_validation.bib` (verified entries only).

Evidence tags: **[full text]** means I read the relevant section of the paper, dissertation or preprint myself. **[abstract]** means the abstract only, from OpenAlex, Crossref or arXiv. **[publisher page]** means Crossref or publisher metadata only. **NOT VERIFIED** means I could not confirm the claim from a primary source. All 32 DOIs below resolved on Crossref on 2026-12-01. Six entries have no DOI (an eScholarship dissertation, arXiv preprints, NeurIPS and PMLR papers). I checked those on their primary pages instead.

Search coverage caveat: I used web search, Crossref, OpenAlex and arXiv abstract pages. The arXiv export API and Semantic Scholar were blocked or rate-limited from this environment. IEEE, ASME and Elsevier full texts were not accessible, except where an open-access copy existed. Recent 2026 papers that are not yet indexed may be missing.

---

## Q1. Which papers report MEASURED (not simulated) energy savings from energy-optimal trajectories on physical multirotors? Predicted vs measured, platform, repetitions?

### Takeaway
One line of work runs the closed loop that C2 proposes: Michel, Wei, Kong and Lin at UC Davis (JDSMC 2023 and the 2024 PhD dissertation). They planned energy-optimal hover-to-hover trajectories with a calibrated system-level electrical-energy model, flew them on a ~7–7.6 kg octorotor with a battery current transducer, and compared them against ArduPilot waypoint baselines. They report about 10.7% predicted versus 10.2% measured average savings. Their per-operation agreement is much looser than the averages suggest. Each condition was flown once (n = 3–4 per condition in a later campaign), no hypothesis tests were run, and the baseline is an autopilot waypoint mode rather than a min-snap, time-optimal or optimal-constant-speed trajectory. Every other measured-energy result I found involves speed adaptation, coverage patterns, or a single flight, not a paired trajectory-optimization study.

### Cited Findings

**Closest competitor: Michel et al. (UC Davis)**
- JDSMC 2023 abstract **[abstract]**: a model-based energy-optimal trajectory planner plus PID trajectory following, built on a system-level model that integrates rotor aerodynamics, motor/ESC, battery and rigid body. It showed "an average reduction of 10.7% in energy consumption over a range of typical hover-to-hover operations" in simulation and "an average energy reduction of 10.2% over the baseline controller" in experiments "despite ... significant real-world disturbances including wind" — [Michel et al., JDSMC 2023](https://doi.org/10.1115/1.4056534)
- Dissertation Ch. 3, platform **[full text]**: DJI Spreading Wings S1000+ airframe and propulsion, retrofitted with a Pixhawk 2.1, a Piksi Multi GNSS, "a battery current transducer, and a voltage sensor". The current transducer error is ±0.70% per the datasheet and the voltage-divider tolerance is 0.1% — [Michel, PhD dissertation, UC Davis 2024](https://escholarship.org/uc/item/0sn030x5)
- Dissertation Ch. 5, baselines **[full text]**: the baselines are ArduPilot Mission Planner Auto mode, where target velocity is proportional to remaining distance. There is a "high-velocity baseline" (HVB, 18 m/s limit) and a "low-velocity baseline" (LVB, 12.5 m/s, the model-predicted energy-optimal cruise speed). The optimized trajectories were tracked by a custom two-layer PID, with high-level control running on a ground station — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Dissertation Ch. 5, simulation (Table 5.1) **[full text]**: the optimized-trajectory-following controller (OTF) used 9.2–13.4% less energy than HVB across 9 operations (50–100 m forward, 0–20 m up), with a mean of −10.7%. The text gives the mean versus LVB as 8.8%, while Sec. 5.4 later quotes 9.0% for the same figure, a small internal inconsistency — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Dissertation Ch. 5, flights (Table 5.2) **[full text]**: four operations were flown outdoors at the Woodland-Davis Aeromodelers field. Each was repeated in 3–6 headings relative to the wind, one flight per heading, with wind of about 3.9–6.4 m/s estimated from the hover trim. Energy was integrated until the vehicle entered a 4 m radius of the endpoint. The mean measured OTF reduction versus HVB is 10.2%, and 8.3% versus LVB, against simulated 10.7% and 9.0% — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Per-operation predicted vs measured (OTF vs HVB, simulated Table 5.1 vs measured Table 5.2 means) **[full text]**:

  | Operation | Simulated | Measured |
  |---|---|---|
  | 50 m forward | −13.4% | −11.9% |
  | 70 m forward | −11.9% | −7.3% |
  | 100 m forward | −9.2% | −5.3% |
  | 50 m forward + 20 m up | −9.3% | −19.5% |

  Individual-heading results range from +1.9% (OTF worse) to −23.5% — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Dissertation Ch. 6, second campaign (Table 6.3) **[full text]**: compares polynomial-approximated optimal trajectories (PTF) with OTF and HVB on three operations, single heading, n = 3–4 iterations each, with SDs reported. Measured savings versus HVB:

  | Controller | Measured | Simulated |
  |---|---|---|
  | PTF | 10.5%, 7.2%, 22.4% | 13.2%, 10.0%, 21.6% |
  | OTF | 7.6%, 11.9%, 21.7% | 13.2%, 9.9%, 22.1% |

  Vehicle mass changed from 7.6 kg to 7.0 kg after repairs — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- ACC 2022 (the polynomial-approximation paper) is simulation only: a PID baseline used "11.2%" more energy than feedback control with the optimized trajectories **[abstract]** — [Michel, Kong & Lin, ACC 2022](https://doi.org/10.23919/ACC53348.2022.9867646)

**Other studies that measured energy on hardware**
- Cabreira et al. (RA-L 2018), energy-aware coverage with per-segment optimal speeds **[abstract]**:
  - Simulations over more than 3,500 polygons gave 10.37–16.1% energy improvement for E-Spiral over E-BF.
  - Real quadrotor flights in two areas showed "9% in the time and 7.7% in the energy".
  - The improved energy model raised time and energy estimation precision by 13.24% and 13.41%.
  - Repetition count, sensor and predicted values for the flown areas are NOT VERIFIED.
  - [Cabreira et al., RA-L 2018](https://doi.org/10.1109/LRA.2018.2854967)
- Wu, Zeng, Tagliabue and Mueller (IEEE Access 2022), model-free extremum seeking over speed and sideslip, outdoor experiments **[abstract]**:
  - Optimal range speed and sideslip increased range by 14.3% (no payload) and 19.4% (box payload) versus maximum speed with random sideslip.
  - Optimal endurance settings increased flight time by 7.5% and 14.4% versus hovering.
  - [Wu et al., IEEE Access 2022](https://doi.org/10.1109/ACCESS.2022.3183151)
- Tagliabue, Wu and Mueller (ICRA 2019): extremum seeking "using on-board power measurement". They showed experimentally that "hovering is not the most energy-efficient loitering strategy" **[abstract]** — [Tagliabue et al., ICRA 2019](https://doi.org/10.1109/ICRA.2019.8793708)
- Min et al. (RA-L 2026), model-free spatial iterative learning of the speed profile inside a virtual tube **[full text, arXiv v1]**:
  - Real flights on a quadcopter (Fast-LIO) and on a lifting-wing multicopter (GPS). Energy fell from 23,122.37 J to about 9,700 J, and from 20,787.86 J to about 9,700 J, after 7 iterations (≈53–58% by my calculation).
  - The reference point is the initial iteration, not a planned baseline.
  - The IL update uses measured current and voltage, but the sensor is not specified. The number of repetitions is not stated and there are no statistics.
  - The model-based IPOPT benchmark was compared only in simulation.
  - [Min et al., RA-L 2026](https://doi.org/10.1109/LRA.2026.3711862); [arXiv:2606.31487](https://arxiv.org/abs/2606.31487)
- Poissant et al. ("ARENA", accepted to RA-L Nov 2026 per arXiv) **[full text, arXiv]**:
  - Semi-empirical power model identified from 42 flights at 2 m/s in 42 directions (6 used to fit, 36 to validate).
  - One real-world inspection scenario: the energy-optimized trajectory measured 91.58 kJ (model error 2.26%) versus 131.44 kJ for the safety-oriented trajectory (model error 4.27%), which is about 30% less energy by my calculation.
  - The number of flights per trajectory is not stated, and the conditions were windy.
  - [Poissant et al., arXiv:2502.19401](https://arxiv.org/abs/2502.19401)
- Patnaik et al. (RA-L 2026/27), steady-cruise measurements **[full text, arXiv v1]**:
  - Outdoor flights on the S1000-based octorotor (7–9 kg) and a Hexsoon EDU-650 V2 quadrotor (3.58–5.17 kg), with onboard current and voltage.
  - Reciprocal straight-line legs to average out wind, with 39 and 55 steady legs.
  - Energy-optimal speed and energy-per-metre scaling laws validated with cross-mass CoV of 0.80–4.68% (quadrotor) and 1.53–4.04% (octorotor).
  - These are steady-state cruise measurements, not optimized transient trajectories.
  - [Patnaik et al., RA-L](https://doi.org/10.1109/LRA.2026.3751905); [arXiv:2611.04748](https://arxiv.org/abs/2611.04748)
- Gandolfo et al. (TCST 2017), path-following with a speed profile adapted to path geometry **[abstract]**:
  - "Experimental results using a real quadrotor".
  - Energy percentages "quantified using a model of a lithium polymer battery that was previously identified", so whether energy was directly measured is NOT VERIFIED.
  - [Gandolfo et al., TCST 2017](https://doi.org/10.1109/TCST.2016.2601288)
- Kreciglowa, Karydis and Kumar (ICUAS 2017), min-acceleration, min-jerk and min-snap stop-and-go trajectories for a decimeter-scale quadrotor **[abstract]**:
  - Energy was computed "via aerodynamics-based expressions", tested extensively in simulation, and "several representative cases are also tested and validated experimentally".
  - A secondary source says min-snap used "up to 18.1% and 12.7% less energy" than min-acceleration and min-jerk (NOT VERIFIED against the original).
  - Experimental n, sensor and measured-vs-predicted numbers are NOT VERIFIED.
  - [Kreciglowa et al., ICUAS 2017](https://doi.org/10.1109/ICUAS.2017.7991496); secondary claim in [Karpinski et al., arXiv:2504.01311](https://arxiv.org/abs/2504.01311)
- Hong et al. (TVT 2020), power model from physical inputs (3-axis velocity and acceleration, height, wind, payload) **[abstract]**:
  - "Over 90% accuracy in power modeling" and "up to 24.01% energy saving through path changes considering external forces".
  - Whether the 24.01% was measured in flight or model-predicted is NOT VERIFIED.
  - [Hong et al., TVT 2020](https://doi.org/10.1109/TVT.2020.3040537)

**Simulation-only energy-optimal trajectory papers (no measured energy)**

All tagged [abstract]:
- [Morbidi, Cano & Lara, ICRA 2016](https://doi.org/10.1109/ICRA.2016.7487285): DJI Phantom 2 scenarios.
- [Morbidi et al., IROS 2018](https://doi.org/10.1109/IROS.2018.8594419): FAST-Hex numerical experiments.
- [Morbidi & Pisarski, ICRA 2021](https://doi.org/10.1109/ICRA48506.2021.9561395): "simulation experiments".
- [Yacef et al., CoDIT 2017](https://doi.org/10.1109/CoDIT.2017.8102734)
- [Ware & Roy, ICRA 2016](https://doi.org/10.1109/ICRA.2016.7487287): CFD wind fields over the MIT campus.
- [Bianchi et al., Drones 2024](https://doi.org/10.3390/drones8010029): Simcenter Amesim co-simulation.
- [Mubdir & Prempain, ECC 2024](https://doi.org/10.23919/ECC64448.2024.10591228): "extensively tested in simulation".
- [Blakesley et al., ITSC 2022](https://doi.org/10.1109/ITSC55140.2022.9922101)
- [Michel et al., IROS 2024](https://doi.org/10.1109/IROS58592.2024.10801888)
- [Kidambi, arXiv 2026](https://arxiv.org/abs/2609.12188): simulation with a Simscape battery reference.

### Inferences
- The C2 experiment shape (paired optimized-vs-baseline flights, measured electrical energy, predicted vs measured savings) has already been done once, by Michel et al. It cannot be claimed as "first" without qualification.
- Michel's averages agree within about 0.5 percentage points, but individual operations disagree by up to about 10 points in either direction, with n = 1 per heading in a 4–6 m/s wind. The headline "predicted savings survive" rests on small samples without inferential statistics. A properly powered study could confirm or overturn it.
- Michel's baseline differs from the optimized case in both the reference trajectory and the controller (ArduPilot Auto mode versus custom PID). Their measured savings therefore mix trajectory shape with controller behaviour. A controller-fixed comparison against strong trajectory baselines (min-snap, min-jerk, time-optimal, optimal-constant-speed) has not been reported.
- Measured savings in the literature fall into three groups:
  - about 7–12% for trajectory or speed-profile optimization against reasonable baselines (Michel; Cabreira).
  - about 14–19% range gains for speed optimization against a deliberately poor baseline (Wu et al.).
  - about 30–58% only against weak references: a safety-prioritized trajectory, or the first iteration of a learning loop.

### Gaps
- Kreciglowa 2017 experimental details: full text not accessible, so the number of flights, measurement method and measured numbers are unknown.
- Hong 2020: I could not confirm whether the energy savings were flight-measured.
- Cabreira 2018: predicted energy for the two flown areas, the sensor, and the repetition count were not verified.
- Michel AST 2025 (waypoint ordering): only metadata was available. In the dissertation, the waypoint-ordering chapter (Ch. 7) appears to be simulation only, but I did not verify that the journal version has no flight tests.
- No paper found compares measured energy of an energy-optimal trajectory directly against a min-snap or time-optimal trajectory flown with the same controller.

---

## Q2. Has anyone systematically studied whether a more accurate energy model yields lower MEASURED energy when used in a trajectory optimizer?

### Takeaway
I found no study that optimizes trajectories under a ladder of energy-model fidelities and then flies all of them with measured energy. The closest results are:
- A model-only demonstration that a simplified rotor model picks a much worse optimal cruise speed (Michel, DSCC 2020 and dissertation Ch. 4), evaluated in the full model, not in flight.
- Model-free methods that avoid the model entirely and improve measured energy online (extremum seeking; iterative learning).
- Multi-fidelity or real-flight-in-the-loop optimization for time-optimal, not energy-optimal, trajectories (Ryou et al.).
- General decision-focused and identification-for-control theory outside UAV energy.

### Cited Findings
- Michel, Kong & Lin (DSCC 2020), simulation only **[abstract]**:
  - "Energy-optimal control is shown to reduce the energy required for the operation by 38.5%" compared with time-optimal control, at 25 V.
  - "The optimal velocity predicted without considering rotor aerodynamics uses 35.2% more energy per meter travelled than is required at the true optimal velocity".
  - [Michel et al., DSCC 2020](https://doi.org/10.1115/DSCC2020-3239)
- Dissertation Ch. 4 version **[full text]**:
  - Without inflow dynamics, the predicted optimal velocity is 18.2 m/s versus 12.1 m/s from the full model, giving 106.4 J/m versus 77.9 J/m (36.6% higher).
  - The simplified model also overpredicts the maximum attainable velocity by 57.5%.
  - This comparison is evaluated within the full model, not measured in flight.
  - [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Dissertation future work **[full text]**: notes that "improvement in model fidelity may come with the tradeoff of increased complexity". It proposes that analysis with the full-order model "could be used to identify cases where model complexity can be reduced, as well as to evaluate the performance of the simplified model". The question is explicitly left open — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- Michel et al. (eTransportation 2022) **[abstract]**: the system-level model was "parameterized and validated by both component and vehicle experiments". They argue that battery dynamics and rotor inflow aerodynamics matter for planning, for example in shifting the optimal cruising velocity — [Michel et al., eTransportation 2022](https://doi.org/10.1016/j.etran.2022.100173)
- Min et al. (RA-L 2026) **[full text, arXiv]**:
  - States that model-based approaches "remain sensitive to modeling inaccuracies". Its model-free IL comes within 0.1–5.6% of the energy of a model-based CasADi/IPOPT solution in simulation and runs 50–60× faster.
  - IPOPT was never flown, so there is no hardware model-based versus model-free comparison.
  - [Min et al., RA-L 2026](https://doi.org/10.1109/LRA.2026.3711862)
- Wu et al. (Access 2022) **[abstract]**: the method "does not require a power consumption model of the vehicle". It is positioned as robust to the model uncertainty that model-based planners face — [Wu et al., Access 2022](https://doi.org/10.1109/ACCESS.2022.3183151)
- Ryou, Tal & Karaman (IJRR 2021) **[abstract]**: multi-fidelity Bayesian optimization that "models the feasibility constraints based on analytical approximation, numerical simulation, and real-world flight experiments". The resulting trajectories were "significantly faster than those obtained through minimum-snap". The objective is time or feasibility, not energy — [Ryou et al., IJRR 2021](https://doi.org/10.1177/02783649211033317)
- Zhang et al. (arXiv 2024, drag-aware planning) **[abstract]**: changing the planner while keeping the controller fixed "reduces tracking error by as much as 83%" (simulation and Crazyflie hardware), and avoids "controller saturation and catastrophic outcomes" that the baseline suffered. This shows that planner-side model fidelity changes realized closed-loop behaviour. Energy was not measured — [Zhang et al., arXiv:2401.04960](https://arxiv.org/abs/2401.04960)
- Bauersfeld et al. (NeuroBEM, RSS 2021) **[abstract]**: a hybrid BEM and neural model with "50% reduced prediction errors" over first-principles models, validated at up to 65 km/h. This is model accuracy only, not optimizer outcome — [Bauersfeld et al., RSS 2021](https://doi.org/10.15607/RSS.2021.XVII.042)
- Bauersfeld & Scaramuzza (RA-L 2022) **[abstract]**: BEM, motor and graybox battery model predicts cell voltage with "1.3% relative error (43.1 mV)", validated on a test bench and in flights at up to 65 km/h. It estimates optimal speed but does not fly optimized trajectories — [Bauersfeld & Scaramuzza, RA-L 2022](https://doi.org/10.1109/LRA.2022.3145063)
- Lambert et al. (L4DC 2020) **[abstract]**: "objective mismatch". Likelihood of one-step predictions "is not always correlated with control performance", so globally accurate models may not be the most useful for control — [Lambert et al., PMLR 120, 2020](https://proceedings.mlr.press/v120/lambert20a.html); [arXiv:2002.04523](https://arxiv.org/abs/2002.04523)
- Donti, Amos & Kolter (NeurIPS 2017) **[abstract]**: task-based end-to-end model learning that "directly captures the ultimate task-based objective" can outperform both traditional modeling and black-box policy optimization. This is the decision-focused learning premise — [Donti et al., NeurIPS 2017](https://proceedings.neurips.cc/paper_files/paper/2017/hash/3fc2c60b5782f641f76bcefc39fb2392-Abstract.html); [arXiv:1703.04529](https://arxiv.org/abs/1703.04529)
- Gevers (EJC 2005), identification for control. Metadata only **[publisher page]**; its content is not verified here — [Gevers, EJC 2005](https://doi.org/10.3166/ejc.11.335-352)

### Inferences
- The fidelity question in C2 ("does a better model produce lower measured energy?") is open for multirotor energy-optimal trajectories. The nearest evidence is simulation-internal: a low-fidelity model optimized and then scored in a high-fidelity model. Nobody has flown it.
- The objective-mismatch literature predicts a plausible non-monotonic result: a model fitted for low global power RMSE need not produce the trajectory with the lowest measured energy. A flown fidelity ladder would test this directly for multirotors, which strengthens the case for C2.
- Model-free online methods (Wu; Min) are an alternative answer to the fidelity problem. C2 should include them or discuss them as baselines, because a reviewer could ask "why not skip the model?".

### Gaps
- I found no UAV paper using decision-focused or control-oriented identification of an energy model for trajectory optimization. This was a targeted search, not an exhaustive one.
- Lambert 2020 and Donti 2017 have no DOI. I verified them through arXiv and the PMLR/NeurIPS references in the arXiv metadata, not through Crossref.

---

## Q3. What energy savings do energy-optimal trajectories claim relative to min-snap / min-time / constant speed, and under what conditions?

### Takeaway
Claimed savings depend heavily on the baseline:
- Against autopilot waypoint modes or controller baselines: about 9–13% in simulation and about 7–12% measured on short (≤100 m) outdoor hover-to-hover hops.
- Against time-optimal operation: up to about 38% in simulation.
- Against a mis-specified cruise speed: up to about 35% per metre, model-predicted.
- Waypoint re-ordering: only about 1.6–3.3% on average.

I found no verified measured comparison against min-snap. Polynomial smoothness baselines are themselves fairly energy-efficient: min-snap is reportedly the best of min-acceleration, min-jerk and min-snap, from a secondary and unverified source.

### Cited Findings
- **Stop-and-go hops, octorotor, 50–100 m forward and 0–20 m climb**:
  - Simulated savings versus ArduPilot HVB were 9.2–13.4% (mean 10.7%).
  - Measured savings were 5.3–19.5% per operation (mean 10.2%).
  - In the polynomial campaign, savings reached about 22% for a short 10 m forward, 20 m climb operation (measured 21.7–22.4%).
  - **[full text]** [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5); **[abstract]** [Michel et al., JDSMC 2023](https://doi.org/10.1115/1.4056534)
- **Energy-optimal vs time-optimal**: 38.5% less energy in simulation for a forward-flight operation at 25 V **[abstract]** — [Michel et al., DSCC 2020](https://doi.org/10.1115/DSCC2020-3239)
- **Cruise-speed selection**: picking the optimal velocity from a model without rotor aerodynamics costs 35.2% more energy per metre (model-predicted) **[abstract]** — [Michel et al., DSCC 2020](https://doi.org/10.1115/DSCC2020-3239)
- **Measured range gains from optimal speed and sideslip**: 14.3–19.4% versus maximum speed with random sideslip **[abstract]** — [Wu et al., Access 2022](https://doi.org/10.1109/ACCESS.2022.3183151)
- **Steady cruise scaling (RA-L 2026/27)**: energy-optimal velocity ∝ √m, optimal pitch independent of mass, optimal energy per metre ∝ m. Measured per-unit-mass EPM is about 7.8–8.3 J/m/kg (octorotor and quadrotor) **[full text]** — [Patnaik et al., RA-L](https://doi.org/10.1109/LRA.2026.3751905)
- **Waypoint ordering (3D missions, simulation)**: energy-optimal order differs from minimum-distance order in up to 95% of cases. The energy difference averages 1.6–3.3% (90th percentile 3.7–6.5%, maximum 14.9%) **[abstract]** — [Michel et al., IROS 2024](https://doi.org/10.1109/IROS58592.2024.10801888)
- **Polynomial baselines**: Kreciglowa et al. compared min-acceleration, min-jerk and min-snap for straight, constant-height stop-and-go hops at varying lengths and speed or acceleration limits **[abstract]**. A secondary source reports min-snap at "up to 18.1% and 12.7% less energy" than min-acceleration and min-jerk (NOT VERIFIED) — [Kreciglowa et al., ICUAS 2017](https://doi.org/10.1109/ICUAS.2017.7991496); [arXiv:2504.01311](https://arxiv.org/abs/2504.01311)
- **NMPC with energy-optimal reference (simulation)**: "a 36% of energy saving was achieved in some cases" versus standard NMPC, PID and LQR tracking **[abstract]** — [Mubdir & Prempain, ECC 2024](https://doi.org/10.23919/ECC64448.2024.10591228)
- **Landing-enabled minimum-energy routing (simulation)**: about 80% reduction in travel time and energy versus a literature example. The gain comes from removing a fixed arrival time **[abstract]** — [Blakesley et al., ITSC 2022](https://doi.org/10.1109/ITSC55140.2022.9922101)
- **Battery-aware closed-loop trajectory selection (simulation)**: 7.46% less electrical energy and about 72% lower RMSE versus a disturbance-aware fixed-reference baseline. Battery terms were "nonbinding at nominal SOC" and mattered only when the battery was depleted. Controller choice changed the tracking/energy trade-off **[abstract]** — [Kidambi, arXiv:2609.12188](https://arxiv.org/abs/2609.12188)
- **Coverage**: 10.37–16.1% (simulation) and 7.7% measured (two real areas) for speed-optimized spiral versus back-and-forth **[abstract]** — [Cabreira et al., RA-L 2018](https://doi.org/10.1109/LRA.2018.2854967)
- **Wind exploitation**: wind-aware minimum-energy trajectories reduced flight time, total energy and air-speed failures relative to wind-naive minimum-energy trajectories, in simulation over MIT campus. No percentage appears in the abstract **[abstract]** — [Ware & Roy, ICRA 2016](https://doi.org/10.1109/ICRA.2016.7487287)
- **Conventional baselines** (definitions only, no energy numbers):
  - Min-snap with corridor constraints and a nonlinear tracking controller **[abstract]** — [Mellinger & Kumar, ICRA 2011](https://doi.org/10.1109/ICRA.2011.5980409)
  - Unconstrained-QP polynomial planning **[publisher page]** — [Richter, Bry & Roy, ISRR/STAR 2016](https://doi.org/10.1007/978-3-319-28872-7_37)
  - Closed-form min-jerk-type motion primitives (about 1 M per second) **[abstract]** — [Mueller, Hehn & D'Andrea, T-RO 2015](https://doi.org/10.1109/TRO.2015.2479878)
  - Time-optimal waypoint flight via progress-based complementarity, flown in motion capture **[abstract]** — [Foehn, Romero & Scaramuzza, Sci. Robot. 2021](https://doi.org/10.1126/scirobotics.abh1221)
  - Optimal constant speed / range estimates **[abstract]** — [Bauersfeld & Scaramuzza, RA-L 2022](https://doi.org/10.1109/LRA.2022.3145063)

### Inferences
- Short indoor hops (a few metres, low speed) sit near hover. Hover power dominates there, and energy differences between smooth baselines are likely small relative to run-to-run noise. That is exactly where C2 could show that "energy-optimal" savings vanish. The papers above reached this only implicitly: Michel's 100 m operation showed the smallest measured saving (5.3%) and one heading was +1.0%.
- Savings grow when the baseline is aggressive (time-optimal, high-velocity autopilot limits) or the operation includes a climb. They shrink against already-smooth or speed-tuned baselines.
- Headline percentages are not comparable across papers because the baselines differ. C2 should report savings against several baselines at once, including optimal constant speed and min-snap with optimized time allocation.

### Gaps
- No verified measured savings against min-snap, min-jerk or time-optimal trajectories flown with an identical controller.
- No verified study of how savings scale with hop length and peak speed under measurement noise. Kreciglowa varied these, but only in simulation plus a few unverified experiments.

---

## Q4. Which findings directly weaken C2, and which leave a defensible gap?

### Takeaway
C2 as worded ("whether predicted savings survive closed-loop physical flight, with paired baseline-vs-optimized flights and measured electrical energy") is substantially pre-empted by Michel et al. (JDSMC 2023 and dissertation 2024). C1 is also partly pre-empted, by Michel et al. (eTransportation 2022) and by Patnaik et al. (RA-L) for steady flight. A defensible gap remains if C2 is reframed around four elements:
- (a) a systematic, flown model-fidelity ladder, i.e. which model you optimize with versus measured energy;
- (b) controller-fixed comparison against strong trajectory baselines (min-snap, min-jerk, time-optimal, optimal constant speed);
- (c) adequately repeated paired trials with inferential statistics and per-condition predicted-vs-measured errors;
- (d) the regime boundary (short or indoor hops versus longer transits) where savings fall below measurement noise.

### Cited Findings
- **Direct overlap with C2.** Paired flights of optimized versus baseline trajectories, with measured current, comparing simulated and measured savings (10.7% vs 10.2% mean) on an outdoor octorotor **[full text]** — [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5); [Michel et al., JDSMC 2023](https://doi.org/10.1115/1.4056534)
- **Their limitations, which leave room** (all verified in the dissertation full text):
  - One flight per heading in the main campaign; n = 3–4 in the second.
  - No hypothesis tests or confidence intervals; SDs are reported only in Ch. 6.
  - Wind of 3.9–6.4 m/s.
  - Baseline is ArduPilot Auto mode, a different controller from the optimized case.
  - Only one model fidelity was used in the optimizer.
  - A single 7–7.6 kg octorotor.
  - Endpoint cut-off radius of 4 m.
- **Partial overlap with C1 (calibrated electrical model)**:
  - Component- and vehicle-validated system-level model **[abstract]** — [Michel et al., eTransportation 2022](https://doi.org/10.1016/j.etran.2022.100173)
  - Steady-flight measured power on two platforms **[full text]** — [Patnaik et al., RA-L](https://doi.org/10.1109/LRA.2026.3751905)
  - DJI Mavic 2 Pro model validated on outdoor flights, with Monte Carlo parameter uncertainty under 8% of total energy. Recorded here only as a C1 pointer and not included in the DB **[abstract]** — [Głębocki et al., Arch. Mech. Eng. 2022](https://doi.org/10.24425/ame.2022.144075)
- **Challenges to the premise of C2 (model-free alternatives with measured gains)** — [Wu et al., Access 2022](https://doi.org/10.1109/ACCESS.2022.3183151); [Tagliabue et al., ICRA 2019](https://doi.org/10.1109/ICRA.2019.8793708); [Min et al., RA-L 2026](https://doi.org/10.1109/LRA.2026.3711862)
- **Predicted-vs-measured energy of optimized trajectories in a real mission** (2.26% and 4.27% model error), single scenario **[full text]** — [Poissant et al., arXiv:2502.19401](https://arxiv.org/abs/2502.19401)
- **Fidelity effect shown only in simulation**: 35.2–36.6% energy-per-metre penalty from a no-inflow model's optimum **[abstract / full text]** — [Michel et al., DSCC 2020](https://doi.org/10.1115/DSCC2020-3239); [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- **Closest methodological template for "fidelity versus real outcome"**, though for time-optimality, not energy — [Ryou et al., IJRR 2021](https://doi.org/10.1177/02783649211033317)
- **C3 (uncertainty-aware battery reserve)**: no chance-constrained or CVaR battery-reserve trajectory optimizer appeared in this search.
  - Kidambi (2026, simulation) is battery-aware and closed-loop, but it evaluates candidates deterministically.
  - ARENA uses a risk-aware voting scheme that includes battery state.
  - **[abstract / full text]** [Kidambi, arXiv:2609.12188](https://arxiv.org/abs/2609.12188); [Poissant et al., arXiv:2502.19401](https://arxiv.org/abs/2502.19401)
  - This was not a targeted C3 search.
- **C4 (open dataset)**: none of the trajectory-validation papers above states that the flight energy data are released.
  - Min et al.: no code or data link in the text **[full text]**.
  - ARENA: a project page only **[full text]**.
  - Michel / Patnaik: no release statement found **[full text]**.

### Inferences
- A defensible C2 framing, given what is published:
  1. Optimize the same mission with 3–4 energy models of increasing fidelity (for example hover-power-only, mechanical/momentum-theory, calibrated electrical with motor/ESC losses, plus battery). Fly every resulting trajectory with the same tracking controller, n ≥ 5–10 paired repetitions, randomized order and battery-SOC control.
  2. Include strong trajectory baselines (min-snap with optimized segment times, min-jerk, time-optimal under limits, optimal constant speed). Michel's autopilot-mode baselines are not this.
  3. Report per-condition predicted and measured savings, with CIs and paired tests, and their correlation with tracking error.
  4. Identify the regime (indoor short hops, low speed) where the measured difference is statistically indistinguishable from zero.

  No paper in this set does (1), (2) or (4), and Michel only partially does (3).
- An undergraduate-scale indoor platform such as a Crazyflie or a small PX4 quad in motion capture would be a different regime from Michel's 7 kg outdoor octorotor in wind. That improves the control of disturbances and makes the "when does it actually save energy" question answerable with statistics. The cost is that indoor hop savings may be tiny, which is itself a publishable answer if properly powered.
- The proposal must cite Michel et al. (JDSMC 2023; dissertation 2024) prominently and position C2 as "systematic fidelity × baseline × regime with statistical power", not "first physical validation".

### Gaps
- Michel's JDSMC 2023 paper itself was not read in full. Its experimental details are inferred from the dissertation Ch. 5, whose averages (10.7% and 10.2%) match the JDSMC abstract; it appears to be the expanded version. Any differences between the journal and dissertation versions are NOT VERIFIED.
- I could not rule out an unindexed 2026 preprint doing a flown fidelity ladder. Searches of arXiv, IEEE and web turned up none.

---

## Q5. Landscape: formulations, solvers, and the computation–fidelity trade-off

### Takeaway
Energy-optimal multirotor trajectory generation uses three families of formulation:
- (i) indirect or projected-gradient optimal control on motor angular accelerations, with a BLDC electrical model (Morbidi line);
- (ii) direct NLP on a system-level multiphysics model, then lookup-table or polynomial surrogates for real-time use (Michel line);
- (iii) energy-weighted MPC/NMPC, metaheuristics (NSGA-II on NURBS) or model-free online optimization.

Fidelity costs computation. Michel compresses optimal trajectories into polynomials with similar measured energy, and Min reports IPOPT at 30–40 s versus 0.6–0.7 s for model-free IL at 10,000 points.

### Cited Findings
- **Morbidi line**: minimum-energy paths "by solving an optimal control problem with respect to the angular accelerations of the four propellers", using "the electrical model of a brushless DC motor". There are free and fixed end-time variants and an "indirect projected gradient method" (2021) **[abstract]** — [Morbidi et al., ICRA 2016](https://doi.org/10.1109/ICRA.2016.7487285); [Morbidi & Pisarski, ICRA 2021](https://doi.org/10.1109/ICRA48506.2021.9561395); [Morbidi et al., IROS 2018](https://doi.org/10.1109/IROS.2018.8594419)
- **Michel line**: optimal trajectories approximated by segmented, normalized polynomials for real-time use. In simulation the "energy performance of the polynomial trajectories" was "very close" to the optimal trajectories **[abstract]**. In flight, PTF and OTF energies overlapped within one SD **[full text]**. The dissertation also mentions lookup tables in Ch. 5.1 for computational efficiency **[full text]** — [Michel et al., ACC 2022](https://doi.org/10.23919/ACC53348.2022.9867646); [Michel 2024 dissertation](https://escholarship.org/uc/item/0sn030x5)
- **Model-free IL vs model-based optimization** (10,000 path points): CasADi + IPOPT took "30 to 40 seconds", MATLAB fmincon SQP about 4.1 h (black-box), IL about 0.6–0.7 s **[full text]** — [Min et al., RA-L 2026](https://doi.org/10.1109/LRA.2026.3711862)
- **ARENA**: NSGA-II (Pagmo2) over 4D NURBS, RRT-seeded, mean planning time 0.27–0.31 s on a desktop and "slightly below 1 s" on Jetson-class hardware **[full text]** — [Poissant et al., arXiv:2502.19401](https://arxiv.org/abs/2502.19401)
- **Energy-aware NMPC tracking an energy-optimal reference** **[abstract]** — [Mubdir & Prempain, ECC 2024](https://doi.org/10.23919/ECC64448.2024.10591228)
- **Hierarchical controller tracking energy-optimal references** generated by rules extracted from many optimal-control solutions (lower computational cost) **[abstract]** — [Bianchi et al., Drones 2024](https://doi.org/10.3390/drones8010029)
- **Toolchain references**:
  - Direct collocation tutorial (trapezoidal and Hermite–Simpson) with MATLAB code **[abstract]** — [Kelly, SIAM Review 2017](https://doi.org/10.1137/16M1062569)
  - CasADi (AD plus NLP interface) **[publisher page]** — [Andersson et al., Math. Prog. Comp. 2019](https://doi.org/10.1007/s12532-018-0139-4)
  - IPOPT and acados DOIs were checked on Crossref ([10.1007/s10107-004-0559-y](https://doi.org/10.1007/s10107-004-0559-y); [10.1007/s12532-021-00208-8](https://doi.org/10.1007/s12532-021-00208-8)) but are left out of the DB to keep it focused.
- **Time-optimal planning cost**: Foehn et al. solve a progress-based time-allocation problem that "enables the simultaneous optimization of the time allocation and the trajectory itself" **[abstract]**. Penicka & Scaramuzza (RA-L 2022) and Romero et al. (T-RO 2022, MPCC) extend time-optimal flight. Their DOIs resolved on Crossref but they are not in the DB — [Foehn et al., Sci. Robot. 2021](https://doi.org/10.1126/scirobotics.abh1221)

### Inferences
- For a MathWorks-centred project, a defensible tool choice is fmincon or IPOPT via CasADi on a direct-collocation transcription with AD gradients, plus a surrogate (polynomial or lookup) for onboard use. There is published precedent for checking surrogate energy against the full optimum in flight (Michel Ch. 6).
- Reporting solve time against model fidelity alongside measured energy would make C2's fidelity ladder more useful. No reviewed paper reports all three together.

### Gaps
- No paper found benchmarks solver choice or collocation scheme specifically for energy-optimal multirotor problems.
- Solver details for Michel's NLP were not located in the dissertation text: a grep for GPOPS, IPOPT, fmincon and collocation returned nothing.
