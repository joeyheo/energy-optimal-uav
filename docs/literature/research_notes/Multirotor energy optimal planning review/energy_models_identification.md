# Multirotor electrical power/energy models, experimental identification, hybrid residual models, and open measured-energy datasets

Scope: competitors to C1 (physics-informed electrical-power model calibrated on measured battery current, validated on held-out flights, with residual learning and uncertainty) and C4 (open benchmark dataset). C2 is covered only where the modeling papers touch it. Searches were run on 2026-12-01 through OpenAlex, Crossref, Semantic Scholar, DataCite, arXiv and general web search. Every DOI listed as verified was resolved through Crossref, or through DataCite for datasets, theses and arXiv items.

Evidence tags: [full text] means I read the paper text (arXiv or OA PDF, extracted with pdftotext). [abstract] means the abstract from OpenAlex, Semantic Scholar or the publisher. [publisher page] means a repository or landing page. NOT VERIFIED means I did not confirm the item in this session.

Companion files: `energy_models_identification_db.yaml` (structured, 38 entries; Leishman is the only one without a verified DOI) and `energy_models_identification.bib` (verified entries only).

---

## Q0. Foundational rotor-power physics and standard references

### Takeaway
Most "conventional" multirotor power models build on momentum theory: induced power from actuator-disk theory (Glauert's forward-flight inflow), blade-profile power with an advance-ratio correction, fuselage parasitic power growing as V³, and a climb term. They mainly differ in the profile-power factor, the inflow model, whether they treat a multirotor as N independent single rotors, and whether they include acceleration. Vortex ring state (VRS) breaks momentum theory in steep descent, and recent experiments show multirotors are more susceptible to it than single rotors.

### Cited Findings
- Zeng, Xu & Zhang (2019) give the closed-form rotary-wing propulsion power used across the UAV-communications literature: P(V) = P0(1 + 3V²/U_tip²) + Pi(√(1 + V⁴/4v0⁴) − V²/2v0²)^½ + ½ d0 ρ s A V³. It has three parts (blade profile, induced, parasite) and explicitly ignores acceleration. The derivation uses a single-rotor torque coefficient with a (1 + 3μ²) profile factor, cited to helicopter textbooks. The default simulation parameters are W = 100 N, R = 0.5 m, U_tip = 200 m/s, s = 0.05, δ = 0.012 — a single large rotor, not a small quadrotor [full text] — [Zeng et al. 2019](https://doi.org/10.1109/TWC.2019.2902559)
- Gong, Huang, Jia & Dai (2023) say most prior multirotor models are "heuristic … without rigorous mathematical derivations". They derive closed-form multirotor power for forward flight, vertical ascent and vertical descent from the single-rotor relationship, then combine them into a generic 3-D model [abstract] — [Gong et al. 2023](https://doi.org/10.1109/TAES.2023.3288846)
- Bauersfeld & Scaramuzza (2022) report that the common quadratic thrust/torque propeller model "holds very well … in hover" but becomes inaccurate as speed rises because it neglects induced propeller drag. They use blade-element-momentum (BEM) theory, including a VRS treatment, for the full envelope, and momentum theory alone for hover [full text] — [Bauersfeld & Scaramuzza 2022](https://doi.org/10.1109/LRA.2022.3145063)
- The GARTEUR AG28 wind-tunnel/PIV study tested single-rotor, dual-rotor and quadrotor configurations at descent angles of 40–90°. Multirotor configurations were "more susceptible to VRS", with mean thrust reductions of up to roughly 25–30% and thrust fluctuations in the quadrotor about 2× those of the single rotor [abstract] — [Longobardo et al. 2026/27](https://doi.org/10.1016/j.ast.2026.114126)
- NASA Ames tested five commercial multicopters (3DR Solo, DJI Phantom 3 Advanced, 3DR Iris+, Drone America x8, SUI Endurance) in the Army 7×10-ft wind tunnel. They measured forces, moments and electrical power against wind speed, rotor speed and attitude, with power supplied by a 3 kW DC supply rather than flight batteries [full text] — [Russell et al. 2016](https://doi.org/10.4050/F-0072-2016-11580)
- Bramwell's Helicopter Dynamics, chapter "Basic mechanics of rotor systems and helicopter flight" (chapter DOI verified), is a standard source for rotor momentum and forward-flight power [publisher metadata only; content NOT VERIFIED this session] — [Bramwell, Done & Balmford](https://doi.org/10.1016/B978-075065075-5/50004-X)
- Leishman, *Principles of Helicopter Aerodynamics* (Cambridge University Press, 2nd ed., 2006) is the other standard reference: momentum theory, Glauert inflow, profile-power correction (commonly quoted K ≈ 4.65 vs 3 in simpler texts), and VRS. NOT VERIFIED: no DOI found via Crossref and the text was not consulted this session.

### Inferences
- The Zeng (2019) default parameters describe a 0.5 m single rotor. Reusing them, or the K = 3 profile factor, for small quadrotors is a known source of error (see Barzegaran & Jafarkhani in Q1). A calibrated model should fit, or at least sensitivity-test, P0, Pi, v0 and the drag term on the target vehicle.
- Steep descents in energy-optimal trajectories may enter VRS-prone regions. Any trajectory optimizer that rewards fast descent should constrain the descent rate or flag it, because physics models without VRS handling will be optimistic there.

### Gaps
- I did not obtain full texts of Leishman, Bramwell or Liu et al. (2017), so their exact equations (profile factor K, inflow approximations) are NOT VERIFIED here.
- I did not find a multirotor-specific closed-form model that includes acceleration and is validated on time-resolved measured current, apart from the heuristic and physics-light models in Q2 (Gao 2021, Fossøy 2025).

---

## Q1. Widely used multirotor power models: how large are the disagreements, and in which regimes?

### Takeaway
On the same measured dataset (DJI M100), the widely cited "fundamental" models differ by a factor of about 5–7 in RMSE, and a learned model beats all of them. Disagreement is worst for models built for other vehicle classes (single-rotor or fixed-wing assumptions) and in non-cruise phases: takeoff/climb, descent and acceleration. Hover-only models (Dorling) cannot represent forward flight at all.

### Cited Findings
- Muli, Park & Liu (2022) evaluated five "fundamental" steady-level-flight models on the DJI M100 dataset. Averaged RMSE / MAE: D'Andrea 745.95 / 21.77; D'Andrea with headwind 919.20 / 23.75; Dorling 365.17 / 18.34; Stolaroff 291.66 / 16.24; Kirchstein 275.82 / 13.87; Tseng 131.38 / 9.53; their LSTM 36.28 / 4.91 [full text]. Note: units are not stated in my extraction, and MAE being far below RMSE is unusual, so treat the absolute values cautiously — [Muli et al. 2022](https://doi.org/10.1007/978-3-031-20936-9_16) ([arXiv](https://arxiv.org/abs/2206.01609))
- Zhang, Campbell, Sweeney & Hupman (2021) document "very wide variations in the modeled energy consumption rates". They attribute these to (1) model scope and features, (2) drone design and (3) assumed operations, and call for more empirical research [abstract]. Their specific numeric spreads are NOT VERIFIED (paywalled; a 2023 corrigendum exists, DOI 10.1016/j.trd.2023.103609) — [Zhang et al. 2021](https://doi.org/10.1016/j.trd.2020.102668)
- On a DJI M210, Gong et al. fitted both their closed-form model and the Liu et al. (2017) model to speed–power data. Forward-flight MAE was 2.73 W (proposed) vs 13.44 W (Liu-form); vertical-flight MAE 7.86 vs 12.16 W; RMSE 4.92 vs 16.44 W forward and 14.24 vs 15.48 W vertical. These errors are against binned medians from the same data used for fitting, i.e., in-sample curve-fit quality, not held-out prediction [full text] — [Gong et al. 2023](https://doi.org/10.1109/TAES.2023.3288846)
- Gong et al. also found the M210's forward-flight power is below hover power (~317 W) for most speeds and rises sharply above about 11 m/s [full text] — [Gong et al. 2023](https://doi.org/10.1109/TAES.2023.3288846)
- Barzegaran & Jafarkhani (2026; accepted to IEEE Communications Magazine) list common misuses:
  - Using single-rotor cruise models for multirotors, and the reverse.
  - Approximating ascent/descent as piecewise level flight, which "introduces large errors".
  - Altitude-independent takeoff models that underestimate energy (their example: a 4 kg multirotor with a 100 Wh battery, where slower ascent raises takeoff battery use to about 36%).

  They deliberately exclude data-driven models [full text] — [Barzegaran & Jafarkhani 2026](https://doi.org/10.48550/arXiv.2605.14116)
- Dorling et al. derived and experimentally validated a model in which energy varies approximately linearly with payload and battery weight; Muli et al. describe it as hover-only [abstract; Muli full text] — [Dorling et al. 2017](https://doi.org/10.1109/TSMC.2016.2582745)
- Stolaroff et al. used momentum-theory power with induced, parasitic and profile components. They calibrated and validated it with measurements from several quadcopter flight campaigns, 1073 measured flight segments in total, and found about 4 km practical range for small multicopters [full text] — [Stolaroff et al. 2018](https://doi.org/10.1038/s41467-017-02411-5)
- Fossøy et al. note that existing physics-based models "assume the drone hovers or moves with constant speed" and that acceleration is usually ignored even though ML studies find it important [abstract] — [Fossøy et al. 2025](https://doi.org/10.1109/IV64158.2025.11097689)
- Gao, Zeng et al. (2021) validated the Zeng closed-form model on a custom quadrotor with about 12,000 valid power–speed points, using model-based curve fitting plus a model-free DNN cross-check. They state that no rigorous closed-form model exists for arbitrary 2-D flight with acceleration, so they propose a heuristic model validated only on circular level flight. Acceleration/deceleration segments were treated separately in preprocessing [full text] — [Gao et al. 2021](https://doi.org/10.23919/JCC.2021.07.020) ([arXiv](https://arxiv.org/abs/2005.01305))
- Jacewicz et al. state that, even on a common dataset, different models "could provide very significant differences in the amount of predicted energy" [full text] — [Jacewicz et al. 2022](https://doi.org/10.3390/en15197136)
- Beigi, Rajabi & Aghakhani (2023 handbook chapter; arXiv 2022) survey the factors (drone design, environment, dynamics, delivery operations) and classify energy models [full text of arXiv version] — [Beigi et al. 2023](https://doi.org/10.1007/978-3-030-97940-9_200)

### Inferences
- The regime ranking from these sources (my synthesis, not a single paper's claim): steady cruise is best modeled; hover is fine with momentum theory plus a figure of merit; climb, descent and takeoff are poorly covered; acceleration and aggressive maneuvers are the least covered by closed-form models.
- For C2 ("does model fidelity change the optimum?"): the disagreements are large enough to move the optimal cruise speed (Gong's U-shaped curve; Bauersfeld's optimal-speed match in Q2). That supports testing C2, but the planner-level consequences are not quantified in the papers I read.

### Gaps
- I found no paper that runs all conventional models through the same trajectory optimizer and measures the realized energy in flight. This is C2's niche; adjacent planning work belongs to other researchers' scope.
- Zhang et al. (2021) quantitative spreads are NOT VERIFIED (no full text).

---

## Q2. Which papers already calibrate a physics-based ELECTRICAL power model against MEASURED current and validate on held-out data? What errors, which platforms?

### Takeaway
Several do, and one is a direct threat. Bauersfeld & Scaramuzza (2022) identify a BEM + motor-efficiency + graybox-battery model purely from bench tests, then predict measured onboard power and battery voltage in real indoor flights on a 752 g quadrotor: 2.5% RMSE in power on circle trajectories, 60.8 mV battery-voltage RMSE including an agile trajectory. Outdoor calibrated physics models exist on DJI M210 (Gong), a 4.7 kg custom quadrotor (Jacewicz, about 2.4% total-energy error on one long flight), a custom quadrotor (Gao) and DJI M100 (Choudhry's Liu baseline; Pang). None of these adds a learned residual with calibrated uncertainty.

### Cited Findings
- **Bauersfeld & Scaramuzza (2022), IEEE RA-L** [full text] — [paper](https://doi.org/10.1109/LRA.2022.3145063) ([arXiv](https://arxiv.org/abs/2109.04741))
  - **Model:** BEM aerodynamics plus body drag, a lumped motor-efficiency model η_M(Ω) identified on 44 motor–propeller combinations, and a one-time-constant Thevenin battery with a SoC-dependent open-circuit voltage polynomial and power/capacity-dependent R0. The battery was identified on 10 packs (4S1P 1.55 Ah to 6S4P 5.2 Ah) with about 5000 s of discharge data.
  - **Battery accuracy:** 43.1 mV per cell RMSE (1.3%). They argue Peukert models are inaccurate at multicopter discharge rates.
  - **BEM on aggressive flights:** in the NeuroBEM data (≤65 km/h), thrust RMSE was 0.91 N and mean power error 33 W (2.7% of peak power).
  - **Flight validation:** a custom 752 g 6-inch quadrotor in a 25×25×8 m motion-capture arena, with power logged onboard. Simulation parameters were "not tuned using the real-world flight data" (bench-only identification). Circle trajectories (r = 5 m) at several speeds gave 2.5% RMSE in power, and the minimum of specific energy matched the measurements. Battery-voltage RMSE was 60.8 mV across an agile trajectory and a 6 m/s circle.
- **Gong et al. (2023), IEEE TAES** [full text] — [paper](https://doi.org/10.1109/TAES.2023.3288846) ([arXiv](https://arxiv.org/abs/2209.04128))
  - DJI M210; battery current and voltage logged through the DJI Mobile SDK at 10 Hz (speed at 1 Hz).
  - Three experiments: uniform forward flight, ascent, descent. Model constants were fitted by least squares.
  - MAE/RMSE as in Q1. The errors are in-sample fits to binned medians, not held-out flights.
- **Jacewicz, Żugaj, Głębocki & Bibik (2022), Energies** [full text] — [paper](https://doi.org/10.3390/en15197136)
  - 4.689 kg ArduPilot quadrotor. Rotor-thrust corrections came from FLIGHTLAB; the battery was modeled with Simscape Electrical in Simulink. Model parameter uncertainty was studied with Monte-Carlo simulation.
  - Long-duration outdoor flight (Case 2): measured energy 537.063 kJ vs simulated 549.711 kJ (≈ +2.4%). Table 6 gives state RMSE/TIC.
  - The two flight logs (TLOG/BIN) are supplementary material.
  - Companion paper: [Głębocki et al. 2022](https://doi.org/10.24425/ame.2022.144075) (Monte-Carlo validation) [metadata only].
- **Gao, Zeng et al. (2021)** fitted the Zeng physics model to about 12,000 measured power–speed points on a custom quadrotor with battery current and voltage logged; the fitted curve matched the theoretical shape [full text] — [paper](https://doi.org/10.23919/JCC.2021.07.020)
- **Liu, Sengupta & Kurzhanskiy (2017)** built a helicopter-derived model, estimated its parameters and validated it by flying an IRIS+ and measuring energy [abstract]. Choudhry et al. later used it as a regression-based baseline on DJI M100 test flights [full text of Choudhry]:
  - Power MAPE 12.70%, flight-energy RE 7.41% on 37 held-out flights.
  - 14.05% / 9.16% on 10 "random-path" flights.
  - [Liu et al. 2017](https://doi.org/10.1109/ICUAS.2017.7991310); [Choudhry et al. 2021](https://doi.org/10.1109/ICRA48506.2021.9561658)
- **Michel, Wei, Kong, Sinha & Lin (2022), eTransportation** built a system-level model coupling rotor aerodynamics, motor/ESC electro-mechanics, battery electrical dynamics and rigid-body dynamics, "parameterized and validated by both component and vehicle experiments". They use it to show battery dynamics affect propulsion and that rotor inflow aerodynamics shift the optimal cruise velocity [abstract]. Error numbers are NOT VERIFIED (ScienceDirect blocked) — [Michel et al. 2022](https://doi.org/10.1016/j.etran.2022.100173)
- The ICUAS 2019 precursor reports that battery voltage can drop 16% over a flight, causing a 14% rotor-speed decrease and a 24% thrust/torque decline under the same command [abstract] — [Michel et al. 2019](https://doi.org/10.1109/ICUAS.2019.8797747)
- **Pang, Liang & Liang (2026), Drones** [full text] — [paper](https://doi.org/10.3390/drones10050337)
  - Physics-informed regression: body-frame axial wind term (cubic, parasitic-like) and lateral term (quadratic, attitude correction) on top of an induced-power baseline.
  - M100 dataset, 188 of 209 flights retained, phase-segmented.
  - Flight-level repeated holdout: 200 repetitions, stratified by payload and wind, about 149 training flights per split.
  - Cruise-phase RMSE −15.9% and MSE −29.7% vs the induced-power baseline, with larger gains above 6 m/s wind.
- **Rodrigues et al. (2022), Patterns** combined 188 flights with first-principles analysis and an ML algorithm across takeoff, cruise and landing. A 0.5 kg package costs about 0.08 MJ/km. They release an "open model and coefficients" [abstract] — [Rodrigues et al. 2022](https://doi.org/10.1016/j.patter.2022.100569)
- **Fossøy et al. (2025), IEEE IV** [full text] — [paper](https://doi.org/10.1109/IV64158.2025.11097689)
  - Lightweight physics model with an acceleration term and quadratic air-relative drag, parameters identified from measured power.
  - A synthetic wind estimate from a 5-minute history window (3000 points) is used to predict future power.
  - Outdoor "Flamingo" quadcopter with PX4/MAVLink logging.
  - Only qualitative plots: I found no aggregate error metric in the extracted text.
- **Alyassi et al. (2023), IEEE T-ASE** (journal version of Tseng et al.'s arXiv 1703.10049): a nine-term regression energy model built from experiments on 3DR Solo, DJI M100 and DJI M600 Pro, reported "within 5% deviation error, as validated on three different drones" [full text] — [Alyassi et al. 2023](https://doi.org/10.1109/TASE.2022.3175565)
- **Prasetia et al. (2019)** built a black-box Elastic-Net model on a custom ArduPilot hexarotor, with acceleration and deceleration segments separated. Tested on two flight patterns, it gave "98.773% mean of energy accuracy" [abstract] — [Prasetia et al. 2019](https://doi.org/10.1109/ACCESS.2019.2903644)
- **Abeywickrama et al. (2018)** built an energy model from empirical battery-usage studies across UAV activities (hover, climb, horizontal, communication) [abstract]. The platform is NOT VERIFIED in this session — [Abeywickrama et al. 2018](https://doi.org/10.1109/ACCESS.2018.2875040)
- **Honcharenko & Yesilevskyi (2026)** propose an analytical quadrotor electrical model: second-order Thevenin battery plus ESC plus first-order motor, with inputs limited to rotor speed and torque and parameters from manufacturer datasheets. It is verified only against public bench motor-current curves and simulation (up to 21% difference vs a constant-voltage baseline), not flights [abstract] — [Honcharenko & Yesilevskyi 2026](https://doi.org/10.48084/etasr.15062)

### Inferences
- C1's physics-calibration part on its own is not novel. Bench-identified BEM + motor + battery models already predict measured flight power within a few percent on a small indoor quadrotor (Bauersfeld), and outdoor calibrated models exist on several DJI and custom platforms.
- C1 has to rest on what those papers lack:
  1. a learned residual on top of the physics model,
  2. calibrated predictive uncertainty (coverage, CRPS or NLL on held-out flights),
  3. evaluation on trajectory-level, time-resolved power for the trajectories a planner actually produces, with a per-flight leakage-free protocol.
- Error levels C1 should beat or match:
  - Steady flight: about 2.5% power RMSE (Bauersfeld, bench-identified).
  - Total-energy error: about 2.4% on one long flight (Jacewicz); 5–7% flight-energy relative error on held-out M100 flights (Choudhry: Liu baseline 7.41%, b-TCN 5.12%).
  - Per-sample power MAPE: about 9–13% on M100 (Choudhry).
  - Cruise-phase error reductions of about 16% from physics-informed wind features (Pang).

### Gaps
- Michel et al. (2022) quantitative validation errors are NOT VERIFIED; they matter because this is the most complete multiphysics competitor.
- Whether Bauersfeld's in-flight power log came from ESC telemetry or a dedicated current sensor is NOT VERIFIED (the extracted text says only "logged aboard the vehicle").
- Liu et al. (2017) held-out protocol and error values on IRIS+ are NOT VERIFIED (no full text).

---

## Q3. Hybrid physics + learned residual (especially GP) and data-driven energy models: has it been done, with uncertainty? How were train/test splits done?

### Takeaway
Purely data-driven multirotor power models are common: TCN/LSTM, MLP, tree ensembles and Elastic Net. Physics-informed feature or regression models exist (Pang 2026; Rodrigues 2022), and a hybrid physics + GRU probabilistic model exists for battery voltage (Baldo 2026). NeuroBEM is a physics + NN-residual hybrid for forces and torques, not electrical power. I found no paper that fits a Gaussian-process (or other calibrated-uncertainty) residual on top of a physics electrical-power model for multirotors and reports uncertainty calibration on held-out flights. One 2026 paper, "A physics-informed causal learning framework for power consumption of logistics drones" (Applied Energy), could not be read and must be checked by hand before claiming novelty. Split protocols vary: several papers use random sample-level splits, which leak information through temporal autocorrelation.

### Cited Findings
- **Choudhry, Moon, Patrikar, Samaras & Scherer (2021), ICRA** [full text] — [paper](https://doi.org/10.1109/ICRA48506.2021.9561658) ([arXiv](https://arxiv.org/abs/2105.15189); code https://git.io/cvar-risk)
  - TCN deep energy model on the M100 dataset, with time-varying features in a TCN and time-invariant features concatenated after it.
  - Per-flight 60:20:20 split: 114 train flights (4 h 4 min), 38 validation (1 h 24 min), 37 test (1 h 23 min); the 10 "random-path" flights appear only in test.
  - Test-flight power MAPE 9.06% and energy RE 5.12% for b-TCN, vs 12.70% / 7.41% for the Liu baseline; random-path flights 10.38% / 7.38%.
  - Uncertainty comes from Monte-Carlo forward simulation over wind (constant wind plus Dryden turbulence), turned into an energy distribution and then a CVaR risk metric. No physics residual, and no reported calibration of predictive intervals against measured flights.
  - Also threatens C3 (CVaR battery risk).
- **Dai, Zhang & Low (2023/2024), Aerospace Science and Technology** [full text of arXiv version] — [paper](https://doi.org/10.1016/j.ast.2023.108791) ([arXiv](https://arxiv.org/abs/2205.10997))
  - Stacking ensemble (random forest + XGBoost base models, linear meta-model) on DJI Mavic Pro and Inspire (onboard battery V/I at 1 Hz) plus the M100 dataset (5 Hz).
  - **Leakage risk:** model selection used 3000 random samples per aircraft with a random 70/30 sample-level split. They observed a large train→test drop for XGBoost.
  - The comparison with MLP (Hong) and TCN (Choudhry) used 233 train / 56 test M100 flights (they state the dataset has 279 flights, which conflicts with the 209 in the dataset paper).
  - Error σ = 56.7 W; about 80% of errors within ±σ. 82.8% of flights fall within ±2000 J (<0.5% of the 467,856 J M100 battery).
- **Hong et al. (2021), IEEE TVT** built a power model from three-axis velocity and acceleration, height, wind, and payload weight/volume "without depending on aerodynamics". They report ">90% accuracy" and up to 24.01% energy saving through path changes [abstract]. Dai et al. describe the model as a fully connected MLP with 35 hidden layers of 44 neurons [full text of Dai]. Whether the savings were flight-validated is NOT VERIFIED — [Hong et al. 2021](https://doi.org/10.1109/TVT.2020.3040537)
- **Muli et al. (2022)** used an LSTM on M100 data (RMSE 36.28, MAE 4.91), tuned with 5-fold cross-validation. Whether folds were per-flight or per-sample is NOT VERIFIED in my extraction [full text] — [Muli et al. 2022](https://doi.org/10.1007/978-3-031-20936-9_16)
- **Góra et al. (2022), Energies** compared eight ML regressors on a drone with Mauch HS-200 current/voltage at 10 Hz, averaged to 1 Hz. Data were split by flight logs into train/test "divisions". A decision tree reached "energy prediction accuracy of at least 97.5%" [full text/abstract] — [Góra et al. 2022](https://doi.org/10.3390/en15186810)
- **Baldo et al. (2026), Aerospace Science and Technology**: a hybrid physics-based/data-driven GRU trained on up to 200 flights forecasts the full battery-voltage trajectory along a planned route. Offline route matching is followed by CRPS-triggered in-flight updates. On a publicly available dataset, MAE fell from 0.181 V to 0.087 V [abstract]. This is the closest probabilistic-hybrid competitor, but it targets voltage rather than power, and the dataset identity is NOT VERIFIED (likely M100) — [Baldo et al. 2026](https://doi.org/10.1016/j.ast.2026.112217)
- **Ma, Zhong, Lu, Zhu, Pei & Cai (2026 online; vol. 427, Jan 2027), Applied Energy**, "A physics-informed causal learning framework for power consumption of logistics drones". Metadata verified via Crossref; abstract and methods NOT VERIFIED (no abstract in OpenAlex/Semantic Scholar, publisher blocked). This is a potential direct C1 competitor — [Ma et al. 2026](https://doi.org/10.1016/j.apenergy.2026.129014)
- **Bauersfeld, Kaufmann, Foehn, Sun & Scaramuzza (2021), RSS, NeuroBEM** [full text] — [paper](https://doi.org/10.15607/RSS.2021.XVII.042) ([arXiv](https://arxiv.org/abs/2106.08015))
  - BEM plus a neural network (TCN/MLP) that learns residual forces and torques from state history and motor speeds.
  - Dataset: 96 flights, 1.8 million data points, 1 h 15 min, speeds up to 65 km/h, motion capture plus motor speeds.
  - Over 50% lower positional RMSE than prior models when reproducing trajectories in simulation; force RMSE about 0.35 N on a held-out test set.
  - The paper text does not mention battery voltage or current, so it is not an electrical-power model.
- Pang et al. (2026) and Rodrigues et al. (2022) are physics-informed regression or ML models on M100 data, with flight-level evaluation (details in Q2) [full text/abstract].
- **Abd El-Latif & El-dosuky (2025), Journal of Supercomputing** compare seven models (two new analytical models; D'Andrea, Dorling, Stolaroff, Kirchstein, Tseng) and a random-forest regressor tuned with a Fick's-law optimizer [abstract]. Low relevance — [Abd El-Latif & El-dosuky 2025](https://doi.org/10.1007/s11227-025-07105-0)
- **Searches for GP residuals:** OpenAlex queries ("gaussian process regression drone energy consumption", "Bayesian neural network drone power consumption", "residual learning quadrotor power model") and web searches returned no multirotor GP electrical-power model. The nearest GP work is on residual *dynamics*, such as a 2026 arXiv hybrid PEM-GP system-identification preprint (arXiv 2608.30433; content NOT VERIFIED) — see the [OpenAlex API](https://api.openalex.org) and the search notes in this file.

### Inferences
- C1's "hybrid physics + GP residual with uncertainty" is, to the best of these searches, not yet published for multirotor electrical power. That is a real but narrow gap, and it depends on what Ma et al. (2026) actually do.
- Reviewers will ask how a GP residual compares with Choudhry's TCN (data-driven plus CVaR), Dai's stacking ensemble, and Baldo's probabilistic hybrid. Run them on the same per-flight split, ideally on the M100 dataset as an external benchmark as well as your own platform.
- The leakage issue is a legitimate methodological contribution:
  - Dai's model selection used random sample-level splits; Muli's CV protocol is unclear.
  - Choudhry, Pang and Góra used flight- or log-level splits.
  - A leave-flights-out (or leave-trajectory-type-out) protocol with uncertainty-calibration metrics would set C1 apart.

### Gaps
- Ma et al. (2026) content: must be checked manually through institutional access.
- Jastrzębska, Lerke & Kwiatkowski (2026), "Prediction of energy consumption in unmanned aerial vehicles", Electric Power Systems Research 257:113008 (DOI 10.1016/j.epsr.2026.113008, Crossref-verified): content NOT VERIFIED.
- Luo et al. (2025), "Phase-based power prediction for quadrotor UAVs with RF-TLATT", Energy (DOI 10.1016/j.energy.2025.138208, from OpenAlex): content NOT VERIFIED beyond a search snippet describing a Transformer-LSTM with flight-phase segmentation and SHAP.
- He & Long (2026), "Altitude-Adaptive Explicit 3D Propulsion Energy Consumption Model for Multirotor UAVs in Maneuvering Flight", IEEE ICUS, pp. 1628–1633 (DOI 10.1109/ICUS70319.2026.11801318, Crossref-verified): content NOT VERIFIED. It may be relevant to the acceleration and maneuvering regime.

---

## Q4. Battery models used with UAV energy, and how electrical power is connected to battery terminal power

### Takeaway
Three battery-model families appear: ideal energy reservoirs (most planning and communications papers), Peukert-type capacity corrections, and Thevenin equivalent circuits (zero to two RC branches) with SoC-dependent open-circuit voltage and internal resistance. Bauersfeld shows Peukert is poor at multicopter C-rates. Michel shows voltage sag feeds back on thrust capability.

### Cited Findings
- Chen & Rincón-Mora (2006) proposed an equivalent-circuit model with nonlinear OCV(SoC), current-, temperature-, cycle- and storage-dependent capacity, and RC transient response. Validated on NiMH and Li-ion polymer cells: <0.4% runtime error, 30 mV maximum voltage error [abstract] — [Chen & Rincón-Mora 2006](https://doi.org/10.1109/TEC.2006.874229)
- Tremblay & Dessaint (2009), "Experimental validation of a battery dynamic model for EV applications" [metadata verified; content NOT VERIFIED this session]. It is commonly cited as the generic battery model behind MATLAB/Simscape battery blocks; that link is NOT VERIFIED here (the MathWorks page fetched did not show it) — [Tremblay & Dessaint 2009](https://doi.org/10.3390/wevj3020289)
- Bauersfeld & Scaramuzza: OTC Thevenin model with third-order OCV(E) and R0 depending on mean cell power and capacity, 43.1 mV/cell RMSE. They argue Peukert and generalized-Peukert models suit low-to-medium rates but not multicopter rates [full text] — [Bauersfeld & Scaramuzza 2022](https://doi.org/10.1109/LRA.2022.3145063)
- Michel et al. (2019): voltage drops 16% over a flight, reducing rotor speed by 14% and thrust/torque by 24% at the same command [abstract] — [Michel et al. 2019](https://doi.org/10.1109/ICUAS.2019.8797747)
- Jacewicz et al.: Simscape Electrical battery block plus coulomb-counting SoC; they observed voltage/current disparities attributed to time-varying internal resistance [full text] — [Jacewicz et al. 2022](https://doi.org/10.3390/en15197136)
- In the M100 dataset, `battery_voltage` and `battery_current` are measured "immediately after the battery" with a Mauch PL-200 Hall sensor (≤200 A, ≤33 V), so P = V·I is battery terminal power [full text] — [Rodrigues et al. 2021](https://doi.org/10.1038/s41597-021-00930-x)
- Honcharenko & Yesilevskyi (2026): second-order Thevenin battery, ESC and first-order motor chain from datasheet parameters [abstract] — [Honcharenko & Yesilevskyi 2026](https://doi.org/10.48084/etasr.15062)
- Baldo et al. (2026): hybrid physics/data-driven voltage forecast (GRU) with probabilistic CRPS-triggered updates [abstract] — [Baldo et al. 2026](https://doi.org/10.1016/j.ast.2026.112217)

### Inferences
- For C1 and C3, define the target clearly as terminal electrical power P_bat = V_term·I_bat, which is what is measured. Keep the battery model (OCV, R0, RC) separate from the propulsion power model. Otherwise a residual model will absorb SoC-dependent voltage sag and fail to transfer across battery states. Include SoC or consumed energy as a residual feature, or model the battery explicitly as Bauersfeld does.
- A CVaR reserve (C3) on *energy* alone ignores voltage-cutoff limits under sag. Battery-voltage constraints (Bauersfeld/Baldo-style) are a stronger formulation.

### Gaps
- Temperature effects on small-UAV LiPo performance in flight: no verified quantitative source collected in this session.

---

## Q5. Open measured-energy datasets for multirotors

### Takeaway
One mature, widely used open dataset with measured battery current exists: CMU's DJI M100 package-delivery set (209 flights, about 5 Hz, CC BY 4.0). A second, less documented open set exists for a DJI M300 (KIOS, CC BY 4.0). Indoor agile-flight datasets such as NeuroBEM have motor speeds but, per their paper, no electrical measurements. I found no open dataset pairing energy-optimized and baseline trajectories flown closed-loop with high-rate measured current. That is the defensible niche for C4.

### Cited Findings
- **Rodrigues et al. (2021), Scientific Data — CMU DJI M100** [full text + DataCite] — [paper](https://doi.org/10.1038/s41597-021-00930-x); [data](https://doi.org/10.1184/R1/12683453)
  - 209 flights: 195 on a triangular route covering altitudes {25, 50, 75, 100} m, speeds {4, 6, 8, 10, 12} m/s and payloads {0, 250, 500} g, each combination repeated at least 3 times; plus 14 hover/idle recordings. Total 10 h 45 min.
  - Take-off masses 3680/3930/4180 g; TB48D 4500 mAh battery.
  - Sensors: FT205 ultrasonic anemometer (10 Hz, ±0.1 m/s); Mauch PL-200 current/voltage; GNSS/IMU. Synchronized at about 5 Hz with the ROS ApproximateTime filter.
  - Penn Hills, PA. Files: per-flight CSVs plus `parameters.csv`.
  - Data DOI on KiltHub (figshare), licensed CC BY 4.0 per DataCite. Code is under a BSD license.
  - Note: Choudhry et al. describe 10 "random" flights while the dataset paper describes 14 hover/idle recordings; Dai et al. cite 279 flights. Check the current repository version.
- **Palamas & Kolios (2023), Zenodo — KIOS "Drone onboard multi-modal sensor dataset"** [publisher page + DataCite] — [data](https://doi.org/10.5281/zenodo.7643456)
  - DJI Matrice 300; position, quaternion, velocity, acceleration, battery voltage and current, Trisonica wind speed and angle, IMU, payload info, state annotations (IDLE_HOVER, ASCEND, TURN, HMSL, DESCEND).
  - Triangular, square, polygonal and random patterns at fixed altitude; one CSV of about 15.6 MB.
  - CC BY 4.0. Number of flights and sampling rate are not stated on the record.
- **NeuroBEM dataset**: 96 flights, 1.8 million points, 1 h 15 min, up to 65 km/h, motion capture plus motor speeds, from http://rpg.ifi.uzh.ch/NeuroBEM.html. The paper text has no battery voltage or current fields [full text]. License NOT VERIFIED — [Bauersfeld et al. 2021](https://doi.org/10.15607/RSS.2021.XVII.042)
- **Jacewicz et al. (2022)**: two ArduPilot flight logs (TLOG/BIN) as supplementary material [full text] — [Jacewicz et al. 2022](https://doi.org/10.3390/en15197136)
- **Russell et al. (2016)** NASA Ames wind-tunnel data for five multicopters, giving electrical power against wind speed, RPM and attitude. Released as a paper and NASA report, not a machine-readable dataset (format NOT VERIFIED) [full text] — [Russell et al. 2016](https://doi.org/10.4050/F-0072-2016-11580); [NTRS PDF](https://ntrs.nasa.gov/api/citations/20160007399/downloads/20160007399.pdf)
- A Crazyflie 2.0 flight dataset of 155 flights used for battery-discharge ML was mentioned in a search snippet (Bouguettaya group; see [Janszen et al. arXiv 2111.00339](https://arxiv.org/abs/2111.00339) and [Ren et al. 2025](https://doi.org/10.1016/j.eswa.2025.129251), which uses "a real-world drone flight dataset" [abstract]). Its contents, signals and license are NOT VERIFIED.
- Olejnik et al. (arXiv 2202.06723) logged CrazyFlie battery voltage and current in an open-source multi-fan wind system (0.5–3.4 m/s wind, gusts at 0.125–0.5 Hz). They found CrazyFlie power "fairly constant across wind speeds" [arXiv abstract page] — [Olejnik et al. 2022](https://arxiv.org/abs/2202.06723). Dataset release NOT VERIFIED.

### Inferences
- **C4 is partly threatened**: "an open measured-energy multirotor dataset" already exists (M100) and is the de facto benchmark used by Choudhry, Muli, Dai, Pang, Rodrigues 2022 and probably Baldo.
- C4 stays defensible only if the benchmark covers what M100 lacks:
  1. indoor small-platform flights with high-rate (≥50–100 Hz) current, voltage, motor RPM and mocap state;
  2. aggressive or accelerating trajectories;
  3. paired planner outputs (energy-optimal vs time-optimal vs baseline) flown closed-loop, with predicted vs realized energy;
  4. a fixed per-flight train/test split and evaluation scripts;
  5. battery SoC and temperature metadata.

### Gaps
- NeuroBEM dataset files were not inspected directly. If raw logs include battery voltage, that would partly cover the "indoor agile + electrical" niche; check before claiming C4.
- I found no released data for Bauersfeld & Scaramuzza 2022 (RA-L), Gong 2023 or Gao 2021 (status NOT VERIFIED).

---

## Q6. Quantified sim-to-real discrepancies for multirotor energy prediction

### Takeaway
Reported model-vs-measured errors range from about 2–3% (bench-identified BEM + motor + battery on steady circles; one long outdoor flight with a tuned Simulink model) to about 7–14% (regression baselines on held-out delivery flights). Learned models reach about 5% flight-energy error and about 9% power MAPE on held-out M100 flights. Errors grow with wind, acceleration and non-cruise phases.

### Cited Findings
- 2.5% power RMSE on circle flights; 60.8 mV battery-voltage RMSE on agile and circle flights; 33 W (2.7% of peak) BEM power error on aggressive mocap data [full text] — [Bauersfeld & Scaramuzza 2022](https://doi.org/10.1109/LRA.2022.3145063)
- Total energy on a long outdoor flight: 549.7 kJ simulated vs 537.1 kJ measured (+2.4%) [full text] — [Jacewicz et al. 2022](https://doi.org/10.3390/en15197136)
- Held-out M100 flights: Liu-form regression 12.70% power MAPE and 7.41% energy RE; b-TCN 9.06% / 5.12%; worse on unseen random-path routes (Liu 14.05% / 9.16%) [full text] — [Choudhry et al. 2021](https://doi.org/10.1109/ICRA48506.2021.9561658)
- Stacking ensemble: power error σ = 56.7 W; 82.8% of held-out flights within ±2 kJ [full text] — [Dai et al. 2023/24](https://doi.org/10.1016/j.ast.2023.108791)
- Hexarotor Elastic-Net: 98.773% mean energy accuracy (about 1.2% error) on two test missions [abstract] — [Prasetia et al. 2019](https://doi.org/10.1109/ACCESS.2019.2903644)
- Nine-term regression: within 5% across three drones [full text] — [Alyassi et al. 2023](https://doi.org/10.1109/TASE.2022.3175565)
- Wind: baseline cruise residuals grow roughly quadratically with axial and lateral wind; physics-informed wind terms cut RMSE by 15.9% [full text] — [Pang et al. 2026](https://doi.org/10.3390/drones10050337)
- Battery sag: a 16% voltage drop gives 24% thrust decline at constant command [abstract] — [Michel et al. 2019](https://doi.org/10.1109/ICUAS.2019.8797747)

### Inferences
- A C1 model on a well-instrumented small platform should target ≤3% held-out power RMSE on steady segments, with the main differentiator being *calibrated uncertainty* and *trajectory-level energy error on aggressive or accelerating segments*.
- C2's "do predicted savings survive closed-loop flight" question needs savings larger than the model's error band. If the planner claims 3–5% savings and model error is 2–7%, the claim is not resolvable without repeated flights and per-flight confidence intervals. This is a strong motivation for C1's uncertainty.

### Gaps
- No paper found that reports predicted-vs-realized *savings* (the difference between two planned trajectories) in flight, as opposed to absolute energy error. Planning papers outside my scope may cover it.

---

## Q7. Which findings weaken C1, C4 (and C2), and which gaps remain defensible?

### Takeaway
C1 as "physics-informed electrical model calibrated on measured current, validated on held-out flights" is already done. The strongest prior is Bauersfeld & Scaramuzza 2022 (indoor, small, aggressive), with Gong 2023, Jacewicz 2022, Michel 2022, Pang 2026 and Choudhry 2021 (deep model plus CVaR) behind it. Novelty survives only for: (a) a physics + GP (or similarly calibrated) residual with *evaluated* uncertainty calibration under leakage-free per-flight splits, (b) aimed at the time-resolved power of planner-generated, accelerating trajectories, and (c) linked to C2/C3 decisions. C4 is weakened by the M100 dataset but defensible as an indoor, high-rate, planner-paired closed-loop benchmark.

### Cited Findings
- Bauersfeld & Scaramuzza 2022: bench-identified physics model, flight-validated on a small indoor quadrotor including agile trajectories, power and voltage errors of a few percent, optimal-speed minimum matched. This is the direct prior for C1's physics part [full text] — [link](https://doi.org/10.1109/LRA.2022.3145063)
- Choudhry et al. 2021: measured-current deep energy model, per-flight held-out test, energy distributions and CVaR risk. Overlaps C1 (data-driven part), C3 (CVaR) and C4 (uses an open dataset) [full text] — [link](https://doi.org/10.1109/ICRA48506.2021.9561658)
- Rodrigues et al. 2021: an open measured-current multirotor energy dataset (CC BY 4.0) already exists and is widely benchmarked [full text] — [link](https://doi.org/10.1038/s41597-021-00930-x)
- Ma et al. 2026 Applied Energy, "physics-informed … learning … power consumption of logistics drones" — unverified content, potential direct C1 overlap [metadata] — [link](https://doi.org/10.1016/j.apenergy.2026.129014)
- Baldo et al. 2026: hybrid physics/data GRU with probabilistic (CRPS) online updates, for voltage — overlaps C1's "uncertainty" angle [abstract] — [link](https://doi.org/10.1016/j.ast.2026.112217)
- Pang et al. 2026: physics-informed wind regression, flight-level held-out evaluation on M100 [full text] — [link](https://doi.org/10.3390/drones10050337)
- NeuroBEM 2021: physics + NN residual hybrid for forces, with no electrical target in the paper [full text] — [link](https://doi.org/10.15607/RSS.2021.XVII.042)

### Inferences
- **Defensible gaps** (my judgment based on the above):
  1. A GP or Bayesian residual on a physics electrical-power model with reported calibration (coverage of 90/95% intervals, NLL or CRPS) on leave-flights-out and leave-trajectory-class-out splits. I found no instance of this.
  2. Accelerating, planner-generated trajectories. Most calibrated models are steady-state (Gong, Gao, Pang) or validated on circles (Bauersfeld). Fossøy is physics-light and only qualitative.
  3. Closing the loop to C2: whether the model-predicted *difference* in energy between planner outputs is realized in flight, within the model's uncertainty.
  4. A sub-100 g class (Crazyflie-like) platform. Electrical-energy modeling with held-out validation looked thin in these searches, but this is NOT VERIFIED as absent, and the Bauersfeld 752 g platform weakens "small indoor" as a headline.
- **Not defensible as headline claims**:
  - "first experimentally calibrated physics multirotor power model";
  - "first open measured multirotor energy dataset";
  - "first CVaR energy-risk assessment for multirotors" (Choudhry 2021; C3 should be framed as *optimization with* chance or CVaR constraints using calibrated model uncertainty, not risk assessment).

### Gaps
- Manual checks needed before finalizing novelty claims: Ma et al. 2026 (Applied Energy) full text; Michel et al. 2022 validation numbers; NeuroBEM raw data fields; Jastrzębska et al. 2026; Luo et al. 2025 (RF-TLATT); He & Long 2026 (ICUS).
- Google Scholar was not queried directly. Recall relies on OpenAlex, Semantic Scholar and general web search, so a 2025–2026 GP-residual paper in a lower-indexed venue cannot be ruled out.
