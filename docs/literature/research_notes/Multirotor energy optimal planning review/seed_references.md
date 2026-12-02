# Seed references: verification, content and novelty threats (multirotor energy-optimal planning)

Project: "When Does Energy-Optimal Trajectory Planning Actually Save Energy? An Experimentally Calibrated Multirotor Optimization Framework" (MathWorks Global Student Challenge 2026). Verified on 2026-12-01.

Evidence tags: **[full text]**, **[abstract]**, **[publisher page]** (Crossref, OpenAlex or a portal record), **[related version]** (a different but closely related version of the work, not the cited article), **NOT VERIFIED**. "Automated extraction" means an automated page reader extracted the value from a table and it was not re-read by hand.

Novelty targets: **C1** physics-informed electrical-energy model calibrated on real telemetry with MEASURED current and validated on held-out flights. **C2** systematic study of how model fidelity affects optimized-trajectory quality, and whether predicted savings survive closed-loop physical flight. **C3** uncertainty-aware optimizer (chance-constrained or CVaR battery reserve) covering energy-model and wind-prediction error. **C4** open experimental benchmark or dataset.

Structured data: `seed_references_db.yaml`. BibTeX (Crossref-verified only): `seed_references.bib`.

## Q1. Do the five DOIs resolve, and do title, authors, venue and year match the claims?

### Takeaway
All five DOIs resolve in Crossref. Four match the claimed title and venue exactly. The EA-TD3 title in the brief is truncated: the full title ends "...for Unmanned Electric Vertical Takeoff and Landing Aircraft", and the paper is about a 620 kg eVTOL, not a small multirotor.

### Cited Findings
- **Seed 1.** 10.1016/j.ast.2025.110348 resolves to "Optimization of three-dimensional waypoint ordering for energy-optimal multirotor operation" by Nicolas Michel, Ayush Patnaik, Peng Wei, Zhaodan Kong and Xinfan Lin. *Aerospace Science and Technology* 164, article 110348, September 2025, Elsevier [publisher page] — [Crossref](https://api.crossref.org/works/10.1016/j.ast.2025.110348). All authors are at UC Davis [publisher page] — [OpenAlex](https://api.openalex.org/works/doi:10.1016/j.ast.2025.110348). OpenAlex gives publication_date 2024-01-01 and lists an SSRN preprint (10.2139/ssrn.4909816), which conflicts with Crossref's 2025 issue date — [OpenAlex](https://api.openalex.org/works/doi:10.1016/j.ast.2025.110348).
- **Seed 2.** 10.1016/j.patcog.2025.112912 resolves to "A reinforcement learning framework for energy-optimal UAV path planning in wind fields" by Fangjia Lian, Bangjie Li, Desong Du, Hongwei Zhu and Qisong Yang. *Pattern Recognition* 173, article 112912, May 2026 issue [publisher page] — [Crossref](https://api.crossref.org/works/10.1016/j.patcog.2025.112912). OpenAlex gives an online date of 2025-12-13. Four authors are at Rocket Force University of Engineering (Xi'an) and Desong Du is at Harbin Institute of Technology [publisher page] — [OpenAlex](https://api.openalex.org/works/doi:10.1016/j.patcog.2025.112912).
- **Seed 3.** 10.3390/s26165250, the DOI behind mdpi.com/1424-8220/26/16/5250, resolves to "Online Wind Mapping for Coupled Path Planning and Contouring Control of Quadrotors" by Mitchell Torok, Man Ching Melvin Chan, Donglin Sui and Mohammad Deghat (UNSW Sydney). *Sensors* 26(16), 5250, published 19 Aug 2026, CC BY [publisher page] — [Crossref](https://api.crossref.org/works/10.3390/s26165250). Semantic Scholar mislabels the venue as "Italian National Conference on Sensors" — [Semantic Scholar](https://api.semanticscholar.org/graph/v1/paper/DOI:10.3390/s26165250?fields=title,venue).
- **Seed 4.** 10.1080/21642583.2026.2671488 resolves to "Dynamic battery-aware auxiliary reference system for improving real-time model predictive control implementation in quadrotors" by Borbolla-Burillo, D. Sotelo, Favela-Contreras, Beltran-Carbajal, Yañez-Badillo and C. Sotelo (Tecnologico de Monterrey, UAM Azcapotzalco, TecNM Tianguistenco). *Systems Science & Control Engineering* 14(1), article 2671488. Received 24 Dec 2025, accepted 05 May 2026, published online 13 May 2026, CC BY [publisher page] — [Crossref](https://api.crossref.org/works/10.1080/21642583.2026.2671488); [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- **Seed 5.** 10.3390/drones10050325 resolves to "EA-TD3: An Energy-Aware Autonomous Trajectory Planning Method **for Unmanned Electric Vertical Takeoff and Landing Aircraft**" by Jinxu Cai, Juanzhang Xie, Lanxin Zhang, Ziyi Wang, Xueshun Li and Yongjun Zhao (Fudan University). *Drones* 10(5), 325, published 26 Apr 2026 [publisher page] — [Crossref](https://api.crossref.org/works/10.3390/drones10050325). **The claimed title is truncated.**

### Inferences
- None of the citations is fabricated. Cite seed 5 by its full title and do not describe it as a multirotor-drone paper: it uses EHang EH216-S parameters (620 kg maximum takeoff weight) — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- Seed 2 should be cited with year 2026 (vol. 173), even though its DOI contains "2025".

### Gaps
- The date conflict between OpenAlex and Crossref for seed 1 was not resolved. It is probably an artefact of the SSRN preprint.

## Q2. Which full texts were accessible?

### Takeaway
Full texts were read for seeds 3, 4 and 5, all open access. Seed 1 was blocked: its accepted manuscript and SSRN preprint returned HTTP 403, and no abstract exists in Crossref, OpenAlex or Semantic Scholar. Its methods are known only from the closely related IROS 2024 arXiv preprint. Seed 2 is closed access, and only an abstract-level summary was found.

### Cited Findings
- Seed 1 is listed as bronze open access, with an accepted manuscript at sciencedirect.com/science/article/am/pii/S1270963825004195 — [OpenAlex](https://api.openalex.org/works/doi:10.1016/j.ast.2025.110348). That URL returned HTTP 403 to both the fetch tool and the in-app browser. The SSRN page also returned 403. A related conference version exists: IROS 2024, pp. 10362–10369, DOI 10.1109/IROS58592.2024.10801888 — [Crossref](https://api.crossref.org/works/10.1109/iros58592.2024.10801888); [arXiv:2410.17585](https://arxiv.org/abs/2410.17585).
- Seed 2 is closed access (`oa_status: closed`) — [OpenAlex](https://api.openalex.org/works/doi:10.1016/j.patcog.2025.112912). ScienceDirect returned 403. An abstract-level summary was taken from the HIT research portal — [HIT portal](https://hit.globalimpact.cn/en/publications/a-reinforcement-learning-framework-for-energy-optimal-uav-path-pl/).
- Seed 3 was read in full on MDPI, and its tables on PMC — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250); [PMC13517523](https://pmc.ncbi.nlm.nih.gov/articles/PMC13517523/).
- Seed 4 was read in full on tandfonline.com through the in-app browser; the fetch tool got 403. Table bodies did not render — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Seed 5 was read in full on MDPI — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).

### Inferences
- Do not cite seed 1 for anything beyond its title and topic until its full text has been read through institutional access.

### Gaps
- The full texts of seeds 1 and 2 were not read.

## Q3. Seed 1: Michel et al. 2025, AST (waypoint ordering)

### Takeaway
The AST article's content is **NOT VERIFIED**. In its IROS 2024 conference version, the UC Davis group uses a validated, system-level model (BEMT propellers, motor/ESC, battery) to plan 3D waypoint order for minimum energy. It flies the result on an S1000+-based octorotor with a battery current transducer, and reports a 3.92% measured saving against 5.09% predicted on one mission. This is the strongest prior work against C1 and C2.

### Cited Findings (all from the related version unless noted; AST article content NOT VERIFIED)
- Dynamics: a planar rigid body (X, Z, pitch) with horizontal quadratic body drag and vertical body drag neglected [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Energy model: blade element and momentum theory for the propellers, motor/ESC electro-mechanical dynamics, and a lumped-parameter electro-thermal battery model, "parameterized, and validated" in the group's eTransportation 2022 paper. No closed-form power equation appears in the preprint [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1); [eTransportation DOI, Crossref](https://api.crossref.org/works/10.1016/j.etran.2022.100173).
- Optimization: mission energy is minimized over the waypoint order, with return to the origin. Segment costs come from a lookup table of energy-optimal hover-to-hover trajectories. The order is solved by exhaustive search and by MILP, which agree. Acceleration, velocity and pitch limits apply [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Uncertainty: wind is not modelled. Flight runs were repeated and averaged [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Platform: a DJI S1000+ airframe and propulsion with Pixhawk 2.1, Piksi Multi GNSS, a **battery current transducer** and a voltage sensor, flown at an outdoor field in Davis, CA [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Validation: one 3-waypoint mission used 16.83 kJ with the energy-optimal order vs 17.52 kJ with the minimum-distance order, a 3.92% measured saving against 5.09% predicted. A diagonal descent used 2.92 kJ vs 3.34 kJ for a vertical one (12.4%). Measured energy was about 13% below simulation [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Simulation: 500 to 5,000 randomized missions with 6 to 10 waypoints. The minimum-energy order differs from the minimum-distance order in up to 95% of cases (95.8% at 10 waypoints). Maximum energy difference 14.9%, mean 1.6–3.3% [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Code and data: no statement in the preprint [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- Group prior work: JDSMC 2023 reports a 10.7% simulated vs 10.2% experimental average energy reduction against a baseline controller, "despite... wind effect" [abstract] — [Crossref](https://api.crossref.org/works/10.1115/1.4056534).

### Inferences
- **C1 threat (moderate to high):** a physics-based electrical-energy model checked against measured battery current on real flights already exists from this group (2022–2025). C1 needs a narrower claim: an explicit held-out-flight protocol, a small commodity quadrotor calibrated from routine PX4 or ArduPilot logs, or quantified model error that feeds into C3.
- **C2 threat (moderate):** the group already compares predicted and measured savings on hardware, but on one mission (IROS) or a few hover-to-hover operations (JDSMC). C2 stays defensible if it varies model fidelity systematically, runs enough repeated flights for confidence intervals, and reports cases where the savings disappear.

### Gaps
- The AST article's text, abstract, added experiments, and the role of new co-author Peng Wei are all unknown.
- The validation protocol in the eTransportation 2022 paper (held-out flights? error metrics?) was not read. It is the top item to read.

## Q4. Seed 2: Lian et al. 2026, Pattern Recognition (PQN)

### Takeaway
A deep-RL planner (PRM graph plus CNN wind encoder plus DQN) with a "physics-based" energy model, which reports 28.1% lower energy than conventional DQN. There is no evidence of hardware flights or measured current. Details beyond the abstract are NOT VERIFIED.

### Cited Findings
- PQN combines a physics-based energy consumption model, a probabilistic roadmap and a CNN wind-field encoder feeding a deep Q-network. Against conventional DQN it reports 28.1% lower energy, 16.0% shorter paths and 74.2% faster planning. Keywords: CNN, DRL, path planning, PRM [abstract] — [HIT portal](https://hit.globalimpact.cn/en/publications/a-reinforcement-learning-framework-for-energy-optimal-uav-path-pl/).
- The portal summary mentions no physical flight experiment, energy-model equations or code link [abstract] — [HIT portal](https://hit.globalimpact.cn/en/publications/a-reinforcement-learning-framework-for-energy-optimal-uav-path-pl/).
- Semantic Scholar lists 15 citing papers. None is by the same group, and none is a hardware energy study — [Semantic Scholar citations](https://api.semanticscholar.org/graph/v1/paper/DOI:10.1016/j.patcog.2025.112912/citations?fields=title,year,authors).

### Inferences
- From what is known, it does not weaken C1–C4. It belongs in related work and baselines as "learning-based wind-aware energy planning, simulation-validated", but only after the full text confirms it is simulation-only.

### Gaps
- Energy model, wind model, platform, whether it was simulation-only, and code are all NOT VERIFIED (closed access).

## Q5. Seed 3: Torok et al. 2026, Sensors (online wind map with A* and MPCC)

### Takeaway
A hardware study (indoor, fans, motion capture) in which a disturbance-observer wind map drives both a tilt-penalizing A* planner and an MPCC with per-stage wind feedforward. Battery current came back as telemetry, and **wind-aware routing increased the measured charge per round trip in all three configurations**. It is not an energy optimizer and has no energy model.

### Cited Findings
- Dynamics: 13 states. Translational dynamics vdot = a_T + g − D(v − w), with linear drag and lateral-only wind. Inputs are throttle and body rates (Betaflight rate mode). There is no propulsion, power or battery model [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Planner: A* edge cost d(1 + k_φφ² + k_w‖ŵ‖²) with steady-state tilt φ = arctan(k_drag‖v_air‖/g). MPCC: a warm-started real-time iteration over inputs and progress speed, with RK4 dynamics, per-stage map feedforward, input and rate bounds, and a soft tilt limit over a 2 s horizon. The solver software is not named [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- "Stochastic gusts are outside the scope." The method is deterministic [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Platform: a 3.5-inch ducted cinewhoop (CineLog35 V2, 2004 1750 KV motors, F7 AIO, Betaflight, ExpressLRS, 6S LiPo) with off-board control in ROS 2, ten OptiTrack PrimeX 13 cameras in a 6×6×5 m arena, and fans rated to 6 m/s. "Battery voltage and current returned as telemetry" [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250). All-up mass is 459 g [full text; automated extraction] — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC13517523/).
- Wind estimator vs anemometer: bias +0.003 m/s, RMSE 0.72 m/s over 3 trials of 6 round trips [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Ablation: 2×2 (planner × map feedforward) in three fan configurations. Configuration 1 has 5 trials per condition (55 legs); Configurations 2 and 3 have 3 each (27 legs). In Configuration 1, Planner+Map cut tilt RMS from 8.7° to 5.4° (−38%) and tilt p95 from 13.7° to 9.8° (−28%) [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Energy per A↔B round trip, Baseline vs Planner+Map: 31.0±3.8 vs 44.9±8.3 mAh (Configuration 1), 47.2±10.4 vs 49.2±9.0 (Configuration 2), 23.0±2.0 vs 30.1±7.1 (Configuration 3) [full text, Table 4] — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC13517523/). The discharge rate was "nearly constant" at 1.8±0.1 mAh/s, and path length grew 25–62% [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Limitations: linear, attitude-independent drag; planar flight; low cruise speed; steady fans; map limited by coverage [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).
- Data: "available on request from the corresponding author". No code statement [full text] — [MDPI](https://www.mdpi.com/1424-8220/26/16/5250).

### Inferences
- C1, C3 and C4: no threat. C2: low threat. It is useful motivation for C2: a hardware data point, with measured current, where a wind-aware planner raised energy use because energy was not its objective. The paper never predicts energy, so it does not test whether predicted savings survive.
- Its energy is reported in mAh from flight-controller telemetry, not in joules from a calibrated sensor. C1 can stand apart by calibrating and validating against the current sensor.

### Gaps
- The current-sensing hardware and how mAh was integrated are not described.

## Q6. Seed 4: Borbolla-Burillo et al. 2026, SSCE (battery-aware MPC reference)

### Takeaway
A real-time Quanser QDrone 2 study. An auxiliary altitude reference, set by an empirical quadratic between a z-error threshold and battery voltage sag, smooths thrust to avoid over-discharge, roughly doubling flight time in a z-step durability test. It has no electrical-energy model, no uncertainty treatment, and no planning. Its flight data are open on Zenodo.

### Cited Findings
- Dynamics: a linearized small-angle model (ẍ = gθ, ÿ = −gφ, z̈ = u₁/m − g, attitude double integrators), decoupled into three LTI models for the cascaded MPC of Borbolla-Burillo et al. 2024 [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488); [Crossref 2024 paper](https://api.crossref.org/works/10.3390/math12050739).
- MPC: a quadratic cost with closed-form solution u = −H⁻¹[...]. "No input or state constraints are imposed." N, Ts, Q and R are in Table 2, which did not render (NOT VERIFIED) [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- DBAR: z_aux = ζz_d + (1−ζ)(z_w + sgn(e_z)δ), with ζ ∈ {0,1}. Voltage-sag fit V_sag = aδ² + bδ + c (a = −0.0006673, b = 0.05227, c = −0.04212), with R² = 0.96, RMSE 0.043 V and MAE 0.031 V. δ is solved online from the desired sag (V_avg minus end-of-discharge voltage) [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Platform: QDrone 2, OptiTrack Flex13, and a Stihl BGA 86 leaf blower for disturbance [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Results: at low battery (14.4 V) the baseline MPC shut down on a 1 m step while MPC-DBAR reached it. In the durability test the baseline flew 144.76 s and MPC-DBAR 283.64 s (+138.88 s). Under disturbance the battery dipped below the 14 V cutoff 12 times vs 2 times. The conclusion claims a 96% flight-time improvement and 38% lower tracking error under disturbance [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Battery voltage and motor voltages are analysed, and "instantaneous power and cumulative energy consumption" are reported. The text does not say how current or power was measured [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Limitations: z-axis only, with x–y effects left to future work [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).
- Open data: Zenodo 10.5281/zenodo.19464105 (CC-BY-4.0), with one xlsx file per figure (voltage sag, step responses, power and cumulative energy) and a README — [Zenodo](https://zenodo.org/records/19464105); [T&F data statement](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488).

### Inferences
- C1 low, C2 low. C3 low: it is a deterministic battery-reserve heuristic, so a chance-constrained or CVaR reserve stays distinct, but cite it as a hardware battery-safety baseline. C4 low: open per-figure flight data exist for this platform, so C4 must not claim to be the first open quadrotor battery flight data.

### Gaps
- Whether current was measured, how many trials were run per scenario, and the MPC parameter values are NOT VERIFIED (the tables did not render).

## Q7. Seed 5: Cai et al. 2026, Drones (EA-TD3)

### Takeaway
Simulation-only TD3 on a point-mass eVTOL at constant ground speed. The "energy model" is a set of phase-wise power ratios taken from laboratory 18650-cell cycling data (CMU eVTOL battery dataset), not from the planning vehicle. It reports 11.6% energy savings and 87.8% success at a 120 J budget. It does not threaten C1–C4.

### Cited Findings
- "The eVTOL UAV is treated as a point mass regarding its inertia and energy consumption calculations." It "is assumed to maintain a constant ground speed" [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- Energy: cells VAH01, VAH17 and VAH27 from the CMU dataset (Bills et al., *Sci. Data* 2023) give phase-averaged power ratios. Energy intensity is κ = P/v with SoC update SoC_{t+1} = SoC_t − κΔd/E_total and a wind-angle factor (1 − α cos θ_rel). Wind magnitude is treated "as a normalized constant" [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- RL: TD3 with reward terms for goal, collision, distance and energy, and a penalty when SoC ≤ 20%. Baselines DDPG, SAC and TD3; 50 Monte Carlo runs [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- Results: 11.6% lower average energy. At 120 J, success is 87.8% for EA-TD3 vs 0% (DDPG) and 6.1% (SAC) [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325). TD3 reached 26.5% at 120 J [full text; automated extraction] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- Inconsistency: the text claims EA-TD3 beats TD3 by "23.3 percentage points" at the hardest ablation level [full text], while the ablation table shows 98% vs 90% [full text; automated extraction] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- No flight or hardware tests appear in the text. Data statement: "The original contributions presented in this study are included in the article" [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).

### Inferences
- No threat to C1–C4. Its energy proxy is the kind of uncalibrated, vehicle-agnostic model that C1 and C2 argue against. The CMU eVTOL battery dataset it uses is prior open data that C4 should acknowledge.

### Gaps
- The exact normalized κ values were extracted automatically and not re-checked.

## Q8. Do the seeds weaken C1–C4?

### Takeaway
The only serious threat comes from the UC Davis Lin and Kong group (seed 1 and its predecessors), against C1 and partly C2. None of the five seeds implements a chance-constrained or CVaR energy reserve (C3). Seed 4's Zenodo release and the CMU eVTOL dataset (used by seed 5) mean C4 should be framed as "the first planning benchmark with measured-current closed-loop flights", not "the first open battery flight data".

### Cited Findings
- C1: a BEMT, motor/ESC and battery model, validated with an onboard current transducer, already underlies UC Davis planning work [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1).
- C2: predicted vs measured savings already reported: 5.09% vs 3.92% on one mission [related version] — [arXiv HTML](https://arxiv.org/html/2410.17585v1); 10.7% vs 10.2% [abstract] — [Crossref JDSMC](https://api.crossref.org/works/10.1115/1.4056534). On hardware, a wind-aware but not energy-optimal planner increased measured charge use [full text] — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC13517523/).
- C3: the nearest seeds are a deterministic voltage-sag reference [full text] — [T&F](https://www.tandfonline.com/doi/full/10.1080/21642583.2026.2671488) — and an SoC ≤ 20% reward penalty [full text] — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).
- C4: open QDrone 2 voltage and power data on Zenodo — [Zenodo](https://zenodo.org/records/19464105); EA-TD3 relies on the CMU eVTOL battery dataset — [MDPI](https://www.mdpi.com/2504-446X/10/5/325).

### Inferences
- The strongest defensible framing: "a held-out-validated, measured-current energy model on a small quadrotor; a systematic model-fidelity ladder with repeated closed-loop flights and statistical tests of whether savings survive; and a risk-aware battery reserve." That combination is not present in any seed.

### Gaps
- C3 and C4 were checked only against these seeds and their groups. Broader searches are still needed: stochastic or chance-constrained energy-aware UAV planning (for example Greiff et al., ACC 2023, cited by seed 3), and existing open multirotor energy datasets (for example a CMU DJI Matrice 100 in-flight energy dataset, Rodrigues et al., *Scientific Data* 2021, recalled from memory and NOT VERIFIED here).

## Q9. 2024–2026 follow-up and competing work by the same groups

### Takeaway
Only the UC Davis group has relevant follow-ups. The key one is "Mass Scaling Laws for Energy-Optimal Horizontal Multirotor Flight" (IEEE RA-L, with Scaramuzza's lab), which reports experiments on two multirotors; a SciTech 2025 payload paper and a SciTech 2026 wind-estimation paper are also relevant. The seed-2 group's follow-ups are simulation-only. The seed 3, 4 and 5 groups have no energy-planning follow-ups.

### Cited Findings
- Patnaik, Michel, Bauersfeld, Scaramuzza and Lin, *IEEE RA-L* 12(1):81–88 (Crossref issue January 2027; arXiv 3 Nov 2026, "Accepted to IEEE RA-L, October 2026"). Closed-form laws: energy-optimal speed scales with √mass, optimal pitch is independent of mass, and optimal energy per metre is proportional to mass, "validated experimentally on two multirotor platforms" [abstract] — [arXiv](https://arxiv.org/abs/2611.04748); [Crossref](https://api.crossref.org/works/10.1109/lra.2026.3751905).
- Patnaik, Michel and Lin, "Enhancing Multirotor Drone Efficiency: Exploring Minimum Energy Consumption of Forward Flight Under Varying Payload", AIAA SciTech 2025 [publisher page] — [Crossref](https://api.crossref.org/works/10.2514/6.2025-2187).
- Chen, Han, Wei, González-Rocha and Kong, "Real-Time, Onboard, Model-based Wind Estimation and Control for Multirotor UAVs Flying in Winds", AIAA SciTech 2026 [publisher page] — [Crossref](https://api.crossref.org/works/10.2514/6.2026-0661).
- Seed-2 group: WA-LPA* (*Drones* 2025, 9(12):850). It is simulation-only, uses momentum theory plus profile, parasite and climb power with "typical" DJI Mavic 3T parameters and no battery model or calibration, and reports 5.9–29.4% energy improvement [full text; automated extraction] — [MDPI](https://www.mdpi.com/2504-446X/9/12/850). Also "Optimal Path Planning of UAV with Wind Field", ITSC 2025, pp. 4195–4200 [publisher page] — [Crossref](https://api.crossref.org/works/10.1109/itsc60802.2025.11423582).
- Seed-3 group (UNSW): their 2024–2026 output includes adaptive MPC and wind-disturbance localization, with no energy planning found [publisher page] — [OpenAlex query by ORCID](https://api.openalex.org/works?filter=author.orcid:0000-0003-4290-0018,from_publication_date:2024-01-01).
- Seed-4 group (Tec de Monterrey): their related prior work is the 2024 cascaded MPC paper (*Mathematics* 12(5):739), whose abstract mentions no energy measurement [abstract] — [Crossref](https://api.crossref.org/works/10.3390/math12050739).
- Seed-5 group (Fudan): no UAV-energy follow-ups. Their other recent work is on PEMFC hybrid propulsion for aircraft [publisher page] — [OpenAlex query by ORCID](https://api.openalex.org/works?filter=author.orcid:0000-0002-6054-6887,from_publication_date:2024-01-01).
- Citing-paper check (Semantic Scholar, 2026-12-01): no same-group citations of any seed. Seed 3 is cited once, by Naveed, Lee, Girard and Panagou (arXiv 2611.18505, "Disturbance-Aware Informative Planning in Spatiotemporal Environments") — [Semantic Scholar](https://api.semanticscholar.org/graph/v1/paper/DOI:10.3390/s26165250/citations?fields=title,year,authors).

### Inferences
- The UC Davis group is active (seven-plus multirotor energy papers 2019–2026) and now collaborates with UZH RPG. Expect further experimental energy-optimal work from them. The project should cite their model papers and position itself on held-out validation, a systematic fidelity study, and risk-aware reserves.

### Gaps
- The RA-L paper's full text (current-measurement method, any dataset release), the SciTech 2025 and 2026 papers, and the eTransportation 2022 validation protocol were not read. Read them before finalizing C1 and C2.
- OpenAlex ORCID queries may miss arXiv-only preprints, and the arXiv API returned HTTP 403, so arXiv-only work by these groups may be under-counted.
