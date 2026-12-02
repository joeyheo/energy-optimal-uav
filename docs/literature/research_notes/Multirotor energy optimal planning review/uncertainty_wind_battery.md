# Uncertainty-, Wind-, and Battery-Aware Multirotor Trajectory/Mission Planning (threat assessment for C3)

Scope: probabilistic and risk-aware UAV energy and battery-reserve planning, learning-based uncertainty in planning and MPC, wind-aware energy-optimal planning with forecast error, and battery-aware optimal control. Compiled 2026-12-01. Companion files: `uncertainty_wind_battery_db.yaml` (50 entries) and `uncertainty_wind_battery.bib` (46 Crossref-verified entries, which add Hakobyan & Yang ICRA 2020 to the DB set, plus 5 arXiv preprints verified on arxiv.org).

Evidence tags: **[full text]** means I read it in the PDF. **[abstract]** means the publisher, OpenAlex, Semantic Scholar or arXiv abstract. **[publisher page]** means Crossref or publisher metadata only. **NOT VERIFIED** means a search snippet or my own memory, not confirmed. Every DOI cited below resolved via the Crossref API on 2026-12-01, apart from the arXiv items, which are marked.

## Q1. Has anyone built an uncertainty-aware (chance, CVaR, robust or scenario) multirotor trajectory optimizer whose uncertainty comes from a calibrated energy model and checked reserve reliability in physical flight?

### Takeaway
I found no verified paper that does all three: (i) a multirotor trajectory optimizer with a chance, CVaR, robust or scenario constraint on energy or SOC, (ii) uncertainty taken from a calibrated energy model's prediction error, such as GP residual variance, and (iii) a physical check of reserve reliability. The closest work covers each piece separately. Choudhry et al. 2021 computes CVaR of battery-depletion risk with a real-data-trained deep energy model, but only to assess paths after planning, and none of its risk predictions are checked in flight. Hewing et al. 2020 and Torrente et al. 2021 put GP residuals into MPC, but they model dynamics, not power. Quann et al. feed GP energy-map uncertainty into chance constraints, but for ground robots. The NASA papers check remaining-flying-time predictions physically, but they do no planning. The 2026 battery-aware multirotor planners are all deterministic.

### Cited Findings
**Closest competitor: CVaR energy risk for multirotors**
- Choudhry et al. (ICRA 2021) train a Temporal Convolutional Network power model on a real Matrice 100 dataset. They report a 29% improvement in power prediction on test flights over an analytical model, and they propose CVaR as a pre-flight battery-depletion risk metric computed from Monte Carlo forward simulations [abstract] — [Choudhry et al. 2021](https://doi.org/10.1109/ICRA48506.2021.9561658)
- In that paper the Monte Carlo samples cover only wind inlet conditions κ ~ N(μ, Σ), which the authors call epistemic (case 1: μ = {−2.53°, 3.14 m/s}, Σ = diag(28.47°, 1.55 m/s)), plus Dryden turbulence and dynamics noise d ~ N(0, Σd), which they call aleatoric. The energy model Q is deterministic, so its own prediction error is not sampled [full text] — [arXiv 2105.15189](https://arxiv.org/abs/2105.15189)
- The energy distribution is mapped to "risk space" through an exponential risk profile G(e, b) of the remaining capacity b − e, and CVaR is taken at ν = 0.95. Paths come from a BIT* planner and are then evaluated, so risk is not optimized [full text] — [arXiv 2105.15189](https://arxiv.org/abs/2105.15189)
- The authors list their own limitations: results cover only a quadrotor and only delivery-style missions, with no aggressive maneuvers. The case studies run in simulation over CFD urban wind, and I found no physical check of the predicted risk [full text] — [arXiv 2105.15189](https://arxiv.org/abs/2105.15189)
- The training data is the open Matrice 100 dataset: 209 flights, 10 h 45 min, about 65 km, with onboard voltage and current sensors and an ultrasonic anemometer [abstract] — [Rodrigues et al. 2021](https://doi.org/10.1038/s41597-021-00930-x)

**GP and learning-based uncertainty in planning or MPC (dynamics, not energy)**
- Cautious MPC adds a GP-modeled part of the dynamics to a nominal model and propagates the residual GP uncertainty into chance-constrained MPC. Hardware results are on RC race cars at 20 ms sampling, not on aerial vehicles [abstract] — [Hewing et al. 2020](https://doi.org/10.1109/TCST.2019.2949757)
- Data-Driven MPC for quadrotors models aerodynamic effects with GPs inside real-time MPC, cutting tracking error by up to 70% at speeds up to 14 m/s. The abstract does not say whether the GP variance is used [abstract] — [Torrente et al. 2021](https://doi.org/10.1109/LRA.2021.3061307)
- Takemura & Ishigami's "Perception-and-Energy-aware ... Heteroscedastic Uncertainty" uses a heteroscedastic GP only for LiDAR uncertainty. Its energy model is a deterministic set of interpolated curves fit to Gazebo-simulated thrust power at 1–10 m/s, and the work is simulation-only. The title suggests energy uncertainty, but the paper has none [full text] — [Takemura & Ishigami 2024](https://doi.org/10.1109/ICRA57147.2024.10610390)

**GP applied to energy or power (prediction, not trajectory optimization)**
- Muñoz, López & Moreno claim the first use of GPs to model UAV (quadrotor) energy consumption. They use two flight datasets, outperform ANNs and get uncertainty estimates, but there is no planning [abstract] — [Muñoz et al. 2023](https://doi.org/10.1109/ICECCME57830.2023.10252348)
- Quann et al. predict ground-robot path energy with GP regression plus vehicle-model information. They explicitly keep the correlations between predictions along a path "to avoid overconfidence" [abstract] — [Quann et al. JFR](https://doi.org/10.1002/rob.21927)
- Quann et al. then use the learned spatial energy map to compute a chance-constrained reachable set at a user-defined confidence level. This is shown in simulation only [abstract via Semantic Scholar] — [Quann et al. 2019 RAS](https://doi.org/10.1016/j.robot.2019.05.009)
- A heteroscedastic GP power model for a ground robot gives 3.3% power error and 6.6% energy error, and improves variance prediction by 84.3% over a benchmark, on 30 km of data [abstract] — [Bartlett et al. 2016](https://doi.org/10.1109/IROS.2016.7759348)

**Probabilistic battery-depletion constraints at the routing or mission level (not trajectory level)**
- UAV–UGV recharging: Asghar et al. require that the probability that no UAV runs out of charge exceed a user tolerance, using a bicriteria approximation algorithm, in simulation [abstract] — [Asghar et al. 2023](https://doi.org/10.1109/ICRA48891.2023.10161446)
- Shi et al. bound the probability of running out of charge with a chance-constrained MDP that is reformulated as a constrained MDP and solved by LP. Their energy consumption distribution is assumed, not calibrated in flight [abstract] — [Shi et al. 2022](https://doi.org/10.1109/CDC51059.2022.9993358)
- PRO-SPECT (accepted to IROS 2026, per arXiv) bounds the mission-wide probability of energy depletion, models travel times as random variables, and uses a MIP plus a polynomial-time algorithm. It reports simulations only [abstract, arXiv] — [Fowler et al. 2026](https://arxiv.org/abs/2604.02142)
- ADAPT estimates power consumption online with a Bayesian method and reports a 100% mission success rate in simulation [abstract] — [Qian et al. 2025](https://doi.org/10.1109/JIOT.2025.3525985)
- In operations research, chance constraints and Wasserstein-DR chance constraints on drone energy are now routine. Chagas et al. use chance constraints in dynamic routing [abstract] — [Chagas et al. 2025](https://doi.org/10.1016/j.trb.2025.103335). Gao et al. compare an SAA chance constraint with a CVaR-approximated 1-Wasserstein DRCC and find the DRCC reduces out-of-sample violations [abstract] — [Gao et al. 2025](https://doi.org/10.3390/drones9090633)

**Physically validated probabilistic reserve prediction (no planning)**
- NASA ground tests restrain a small UAV on a platform and repeatedly run it to a battery-charge lower limit. They measure the accuracy of remaining-flying-time predictions against the actual threshold-crossing time and set accuracy requirements for an alarm [abstract] — [Hogge et al. 2015](https://doi.org/10.36001/phmconf.2015.v7i1.2571)
- The flight-test follow-up defines the reserve threshold as the charge needed to "safely support two repeated aborted landing attempts". It injects a powertrain fault with a resistor bank in half the tests [abstract] — [Hogge et al. 2017](https://doi.org/10.36001/phmconf.2017.v9i1.2192)
- Earlier work uses particle-filter (Bayesian) end-of-discharge distributions, with usable charge depending on starting SOC, health and load profile, validated in HIL [abstract] — [Saha et al. 2011](https://doi.org/10.1109/AERO.2011.5747587)
- A hybrid electrochemical model with an MC-dropout CNN predicts end-of-discharge voltage with aleatoric and epistemic uncertainty on real offshore inspection drones. It gives a 14.8% improvement in probabilistic accuracy over quantile-regression baselines [abstract] — [Alcibar et al. 2025](https://doi.org/10.1016/j.engappai.2025.110246)

**Battery-aware optimal control (all deterministic)**
- Kidambi 2026 (arXiv) scores candidate multirotor trajectories by simulating the vehicle, motor and battery in closed loop, with a reduced-order battery model checked against a Simscape ECM. It reports about 7.5% less electrical energy than a disturbance-aware fixed-reference baseline. In ablations, battery terms change the chosen trajectory only when the battery is depleted. There are no flight tests and no uncertainty [abstract, arXiv] — [Kidambi 2026](https://arxiv.org/abs/2609.12188)
- BC-NMPC (arXiv 2026) predicts voltage, current, power and maximum available thrust inside an NMPC. It reports 25% and 88% (with replanning) lower mean position error at the end of battery capacity. Model accuracy was checked in real flights, and replanning only in simulation [abstract, arXiv] — [Gupta et al. 2026](https://arxiv.org/abs/2607.23867)
- Borbolla-Burillo et al. 2026 present a battery-aware auxiliary reference for quadrotor MPC that targets a desired voltage sag. In real-time experiments it extended flight time and avoided unexpected shutdowns (brief note; another researcher covers this paper) [abstract] — [Borbolla-Burillo et al. 2026](https://doi.org/10.1080/21642583.2026.2671488)
- Bauersfeld & Scaramuzza's gray-box battery model predicts cell voltage within 1.3% (43.1 mV) under non-constant discharge, validated on a test bench and in motion-capture flights up to 65 km/h [abstract] — [Bauersfeld & Scaramuzza 2022](https://doi.org/10.1109/LRA.2022.3145063)

### Inferences
- The open combination is a CVaR or chance-constrained trajectory optimizer for multirotors, driven by calibrated model-error uncertainty (a GP residual on electrical power) together with wind-forecast error and battery-parameter and SOC0 uncertainty, with reserve reliability checked in flight. The individual parts all have precedents. The novelty claim has to rest on the integration and the physical check, not on any one component.
- Choudhry 2021 is the paper reviewers will compare C3 against. C3 should reproduce its risk-assessment mode as a baseline: plan deterministically, then compute CVaR. The question is whether optimizing with the risk term changes the trajectory, or only shifts a margin.
- The NASA papers give a ready-made validation protocol (predicted versus actual threshold crossing) and an operational reserve definition. C3 can borrow both instead of inventing its own.
- The Kidambi ablation suggests a hypothesis that C3 can test cheaply: risk-aware or battery-aware terms only change the trajectory shape when the uncertainty depends on the trajectory, such as wind direction relative to heading or speed-dependent GP variance, or when the reserve constraint is active (low SOC, long missions). Otherwise they act as a constant margin. This framing fits the "When does ... actually save energy?" title.

### Gaps
- I did not search Google Scholar or IEEE Xplore directly; I used web search, Crossref, OpenAlex and arXiv. A 2025–2026 paper outside those indexes could still pre-empt C3. Check IEEE Xplore with "chance constrained" or "CVaR" AND "state of charge" AND "quadrotor" before submitting.
- For Torrente et al. 2021 I could not confirm from the abstract whether the GP variance is used.
- For PRO-SPECT I could not confirm the exact risk formulation or whether its uncertainty is calibrated from flight data (abstract only).
- A search snippet said Kidambi 2026 uses a two-RC SOC-dependent Thévenin model with 0.64% power error. This is NOT VERIFIED from the abstract.
- A search result mentioned a "Physics-informed hybrid digital twin for electric aircraft battery state of function: a probabilistic mission success approach" (Keçeci & Oktal, J. Energy Storage 2026, doi 10.1016/j.est.2026.123020; the DOI resolved in Crossref). No abstract was retrievable, so its content (probability of mission success, voltage-collapse failures) is NOT VERIFIED.

## Q2. Which uncertainty method gives the best research value for the implementation risk in an fmincon-based direct-transcription planner?

### Takeaway
Recommendation: a **sample-average (SAA) CVaR constraint on terminal SOC (or energy) shortfall**, in the Rockafellar–Uryasev auxiliary-variable form with a fixed set of N pre-sampled scenarios, evaluated as a scenario-wise power and battery quadrature along a single shared reference trajectory. This keeps the NLP smooth and fmincon-friendly. It handles non-Gaussian, nonlinear effects such as cubic wind sensitivity and voltage-sag cutoffs, and it reports expected energy and tail risk together. An analytical Gaussian chance constraint on cumulative energy should be implemented as a cheap ablation. It should not be the headline method, because its Gaussian and linearization assumptions are weakest exactly where the reserve risk sits (the tails). The scenario approach and Wasserstein DRO are not recommended for a 3-month, one-person project.

### Cited Findings
- CVaR constraints are "coherent, convex, and distinguish between tail events" unlike chance constraints. Hakobyan et al. make CVaR-constrained quadrotor planning tractable through a CVaR reformulation plus sample average approximation [abstract] — [Hakobyan et al. 2019](https://doi.org/10.1109/LRA.2019.2929980)
- The Rockafellar–Uryasev method computes VaR and optimizes CVaR at the same time. Combined with scenario-based methods, it reduces to linear or nonsmooth programming and applies to percentile optimization outside finance [abstract] — [Rockafellar & Uryasev 2000](https://doi.org/10.21314/JOR.2000.038)
- Wasserstein DR-CVaR MPC gives out-of-sample guarantees, but it needs Kantorovich-duality reformulation and spatial branch-and-bound with McCormick relaxations. With small sample sizes, its SAA counterpart failed to keep the risk bound [abstract] — [Hakobyan & Yang 2022](https://doi.org/10.1109/TRO.2021.3106827)
- In UAV task assignment, a CVaR approximation turns a Wasserstein DRCC into a MILP and reduces out-of-sample violation relative to SAA [abstract] — [Gao et al. 2025](https://doi.org/10.3390/drones9090633)
- The scenario approach's sample-size guarantee is stated for problems with "convex constraints parameterized by uncertainty terms" [abstract] — [Calafiore & Campi 2006](https://doi.org/10.1109/TAC.2006.875041). Exact feasibility results are likewise for (fully-supported) convex programs [abstract] — [Campi & Garatti 2008](https://doi.org/10.1137/07069821X)
- Analytical chance constraints inside a UAS optimal-control solver have been done by converting each one to a deterministic counterpart with the inverse CDF, and sweeping the allowed risk to produce a family of solutions [abstract] — [Aggarwal & Kumar 2020](https://doi.org/10.2514/6.2020-0857). Linear-Gaussian chance-constrained planning is the classical basis [abstract] — [Blackmore et al. 2011](https://doi.org/10.1109/TRO.2011.2161160)
- GP residual uncertainty can be propagated into chance-constrained MPC with "additional approximations for efficient computation" [abstract] — [Hewing et al. 2020](https://doi.org/10.1109/TCST.2019.2949757)
- When path energy is a sum of GP predictions, keeping correlations between them avoids overconfidence [abstract] — [Quann et al. JFR](https://doi.org/10.1002/rob.21927)
- Simulated eVTOL energy overheads are strongly right-skewed, with a median below 1.5% but up to about 44% at worst. The authors set the reserve from the empirical 95th percentile (3.84–5.3%) [abstract, arXiv] — [Zongo & Wei 2026](https://arxiv.org/abs/2604.06093)
- A tutorial and survey of tail risk measures for planning, control and verification is a good single reference for justifying CVaR [abstract] — [Akella et al. 2025](https://doi.org/10.1109/MCS.2025.3577050)

### Inferences
These are my own design reasoning, not from a source.
- **Why SAA-CVaR fits fmincon:**
  - Decision vector: z = [x_1..K, u_1..K, T, τ, s_1..N].
  - Fix N scenarios once (common random numbers, fixed seed). Each scenario ξ_i holds a wind-forecast error δw_i, mass m_i, internal resistance R_i, initial SOC SOC0_i, and a GP residual draw. For the residual, either draw ε_i jointly from the GP posterior at the nodes using the reparameterization μ(z) + L(z)·ε_i with fixed ε_i, or use per-node σ(z)·ε_ik.
  - For each scenario, compute electrical power at each node, P_ik = P_phys(x_k, u_k; w_k + δw_i, m_i) + μ_GP + σ_GP·ε_ik. Get battery current by solving the Thévenin relation P = V_oc(SOC)·I − R_i·I², then integrate SOC explicitly (single-shooting the battery only).
  - The loss is L_i = SOC_reserve − SOC_iK, or alternatively the minimum terminal voltage margin.
  - Add τ + (1/((1−α)N))·Σ s_i ≤ 0, s_i ≥ L_i − τ and s_i ≥ 0. This is smooth and adds only N + 1 variables and 2N inequalities. The vehicle states are not duplicated, because the controller tracks the same reference in every scenario.
  - Each scenario also gets the available-power condition V_oc² ≥ 4·R_i·P_ik. This ties C3 to voltage-sag and battery-aware control at no extra cost.
- **Why not the analytical Gaussian chance constraint as the headline:**
  - μ_E + Φ⁻¹(1−ε)·σ_E ≤ E_budget is cheap (one constraint). But σ_E needs first-order propagation through power, which is roughly cubic in airspeed under wind, and through the nonlinear OCV(SOC) and voltage cutoff, so tails will be misestimated.
  - It also needs the cross-node GP covariance (Quann) to avoid underestimating σ_E.
  - Keep it as a one-day ablation baseline.
- **Why not the scenario approach:**
  - The trajectory NLP is nonconvex, so the a-priori guarantees do not transfer.
  - Required N grows with the number of decision variables (hundreds of them), and each scenario becomes a hard constraint that makes the problem harder for fmincon.
  - SAA-CVaR with out-of-sample Monte Carlo checks gives the same practical information.
- **Why not full Wasserstein DRO:**
  - It needs a global solver or heavy reformulation.
  - An optional cheap extension is to inflate the SAA-CVaR by a Lipschitz × radius term, but the Lipschitz constant has to be estimated. Treat it as stretch work.
- **Reporting:** report E[energy], VaR_α and CVaR_α of SOC shortfall, and the empirical P(SOC_T < reserve) from fresh out-of-sample scenarios, and sweep α (Aggarwal-style risk families). The key baselines are (a) deterministic energy-optimal plus a fixed reserve margin, and (b) deterministic plus a post-hoc CVaR assessment (Choudhry-style).
- **What the physical check can and cannot show:** physical flights cannot certify a 5% tail probability with 20–30 flights. With zero observed violations in n flights, the 95% upper bound on violation probability is about 3/n (rule of three), so n ≈ 60 is needed for a 5% bound. Physical validation should instead test calibration: the coverage of predicted SOC or energy quantiles (for example, whether 90% intervals contain about 90% of measured outcomes) and PIT histograms. Reserve tails can be stressed safely by emulating higher R_int (a resistor bank, as in Hogge 2017) or a lower SOC0.
- **Small-sample concern:** the samples behind the wind-error and GP-error distributions come from a few real flights. That is the regime where Hakobyan & Yang show SAA under-protecting. C3 should report sensitivity to the fitted distribution's spread, for example by scaling σ_wind ×1.5.

### Gaps
- I found no paper that reports how fmincon or IPOPT perform on a CVaR-constrained energy OCP specifically. Computation time with N = 100–500 scenarios is unverified and needs a quick prototype.
- I found no published comparison of Gaussian chance constraints versus SAA-CVaR on UAV energy specifically. That comparison could itself be a small contribution under C3.

## Q3. What do prior works say about how large wind-forecast errors really are, and which indoor-airflow setups have measured airflow?

### Takeaway
The verified evidence says forecast-based energy cost can be off by more than 30% (Bird et al. 2019). CFD and meteorological wind is accurate to roughly 10–15% at best in favorable conditions. Most wind-aware energy planners (Ware & Roy, Yacef et al.) assume they know the wind perfectly. Explicit forecast-error handling exists mostly in marine or MDP settings, or in 2026 graph-routing preprints, all in simulation. I found no paper that plans multirotor energy-optimal trajectories on a forecast and then quantifies, in flight, how much of the predicted saving survives a different realized wind. For indoor tests, the most reusable open setup is the TU Delft low-speed multi-fan system, which provides measured wind (0.5–3.4 m/s) and in-flight voltage and current.

### Cited Findings
**Forecast and estimate error magnitudes**
- Flight tests against radiosondes and NWP found cases where the NWP-predicted mission cost (energy per distance) differed from observed by more than 30% [abstract] — [Bird et al. 2019](https://doi.org/10.3390/s19122770)
- CFD coupled with meteorological data was within 12% RMSE (speed) and 8% RMSE (bearing) of station data for 85% of samples, in downtown Toronto [abstract] — [Gianfelice et al. 2022](https://doi.org/10.1016/j.rineng.2022.100534)
- WindSeer predicts low-altitude, time-averaged wind from sparse noisy measurements, validated on weather-station and drone-measured wind [abstract] — [Achermann et al. 2024](https://doi.org/10.1038/s41467-024-47778-4). A search snippet reported a median relative velocity error of 14.5%, falling to 11.5% when scoring only above 46 m (NOT VERIFIED in the abstract).
- Online UAV-based inference of CFD inlet conditions: the 95% CI of the mean estimate versus ground truth was −3.7° to 1.3° in direction and −0.2 to 0.0 m/s in magnitude [abstract] — [Patrikar et al. 2020](https://doi.org/10.1109/IROS45743.2020.9340812)
- A wind-uncertainty parameterization used in a CVaR energy study draws the inlet as N(μ = {−2.53°, 3.14 m/s}, Σ = diag(28.47°, 1.55 m/s)) for the flight window, plus Dryden turbulence [full text] — [Choudhry et al. 2021 (arXiv)](https://arxiv.org/abs/2105.15189)
- An FAA ASSURE report (search snippet, NOT VERIFIED) reportedly found HRRR winds typically within 2 m/s of observations, with gust errors 2–3× larger. [ASSURE report PDF](https://assureuas.com/wp-content/uploads/2026/01/Task-2-Weather-Forecasting-for-Low-Altitude-Operations-Final-Report.pdf)

**Wind-aware energy planning: perfect information versus uncertainty**
- Ware & Roy generate CFD wind fields from an estimate of prevailing wind and find minimum-energy trajectories with an empirical power model. Wind-aware plans reduce flight time, energy and excess-airspeed failures compared with wind-naive plans [abstract] — [Ware & Roy 2016](https://doi.org/10.1109/ICRA.2016.7487287)
- Yacef et al. solve a minimum-energy optimal control problem for a quadrotor under (known) wind with a rotor-speed and acceleration power-loss model, in simulation [abstract] — [Yacef et al. 2020](https://doi.org/10.1109/CoDIT49905.2020.9263968)
- Al-Sabban et al. model each wind cell as Gaussian and plan with an MDP in simulation [abstract] — [Al-Sabban et al. 2013](https://doi.org/10.1109/ICRA.2013.6630662)
- Kularatne et al. compute minimum-expected-energy policies and paths under flow-forecast uncertainty, in marine simulation [abstract] — [Kularatne et al. 2018](https://doi.org/10.1109/ICRA.2018.8460221)
- Kakavitsas & Wolek use GP regression of noisy anemometer-network data to predict wind for a minimum-time quadrotor takeoff OCP, in simulation [abstract] — [Kakavitsas & Wolek 2024](https://doi.org/10.2514/6.2024-0987)
- Li, Wang & Chen 2026 use a Fourier neural operator to predict urban wind and its spatial uncertainty, scale energy cost by that uncertainty, and search with A*. Risk exposure falls from 25.76% to 7.12% for 2.34% more energy than the energy-optimal path (simulation on CFD) [abstract] — [Li et al. 2026](https://doi.org/10.1016/j.clscn.2026.100378)
- Li et al. 2026 (arXiv) argue that static or deterministic energy models fail under time-varying, partially observable wind. Their online return-feasibility checks raise mission success with replayed wind logs (simulation) [abstract, arXiv] — [Li et al. 2026 BER](https://arxiv.org/abs/2604.13441); a follow-up uses "conservative uncertainty margins" [abstract, arXiv] — [Li et al. 2026 EWR](https://arxiv.org/abs/2608.11641)
- Zhang et al. design fixed-wing trajectories by convex stochastic programming offline from wind statistics, with online refinement [abstract] — [Zhang et al. 2022](https://doi.org/10.1109/TWC.2022.3187954)
- Banerjee & Bradner (NASA) use RL on a 7×7 grid in which next states are sampled given local wind. The vehicle is a lumped-mass octocopter with powertrain and electrochemistry-based battery models [full text pp. 1–3 + abstract] — [Banerjee & Bradner 2024](https://doi.org/10.2514/6.2024-4545)

**Indoor and controlled airflow setups with measured airflow**
- The TU Delft low-cost, open-source, open-hardware multi-fan system produced steady wind of 0.5–3.4 m/s and gusts of 1.3–3.4 m/s at 0.125–0.5 Hz, while logging battery voltage and current in flight. Crazyflie power "stays more constant for different wind speeds" [abstract] — [Olejnik et al. 2022](https://doi.org/10.1109/ICRA46639.2022.9811834). A search snippet said the field was mapped with a handheld anemometer at 0.5, 1 and 1.5 m (NOT VERIFIED).
- Neural-Fly was tested in the Caltech Real Weather Wind Tunnel at wind up to 12.1 m/s [abstract] — [O'Connell et al. 2022](https://doi.org/10.1126/scirobotics.abm6597)
- Onboard bio-inspired airflow sensors fused in a UKF estimate relative airflow up to 4 m/s in hardware experiments [abstract] — [Tagliabue et al. 2020](https://doi.org/10.1109/IROS45743.2020.9341797)
- A test bench plus motion-capture flights validated a battery and propulsion model (1.3% voltage error) [abstract] — [Bauersfeld & Scaramuzza 2022](https://doi.org/10.1109/LRA.2022.3145063)

### Inferences
- A realistic forecast-error model for C3 could be a Gaussian on wind speed and direction with σ_speed around 1–1.5 m/s at sUAS altitudes, or about 10–20% of mean speed. The Choudhry parameterization and the Gianfelice and WindSeer error levels support this range. For indoor fan tests, the "forecast" should be the anemometer-mapped fan field, and the forecast error should be the measured spatial and temporal deviation from that map, recorded in the C4 dataset.
- A three-arm comparison would directly fill a gap: (1) a wind-naive plan, (2) a wind-aware plan on the nominal (mapped) field, and (3) a risk-aware plan on the field plus an error model, each flown in the realized fan field.
- Olejnik et al. warn that at 0.5–3.4 m/s a small quadrotor's power changes little with wind. Indoor fan tests may therefore show small wind-induced energy differences, so C3's measurable effects may come mainly from model-error and battery uncertainty unless the fan speed or the vehicle's frontal area is larger. Check this with a pilot flight before committing.

### Gaps
- I found no verified paper that flies multirotor energy-optimal trajectories planned on a forecast or estimated field and then reports the realized-versus-predicted saving under forecast error.
- "Evaluation of Quadrotor Flight and Battery Consumption under Wind Turbulence conditions in an Open-Jet Wind Tunnel" (2021, ResearchGate) is a relevant indoor multi-fan and battery study with anemometer-measured flow per the search snippet. No DOI was found in Crossref, so it is NOT VERIFIED and excluded from the DB.
- I found no verified quantitative study of forecast error specifically for indoor or building-scale flows.

## Q4. Which findings directly weaken C3, and which gap is defensible?

### Takeaway
C3 is weakened component by component but not pre-empted as a whole. "CVaR of multirotor battery-depletion risk" is taken (Choudhry 2021). "GP residual plus chance constraints" is taken (Hewing 2020; Torrente 2021 for quadrotor dynamics). "GP energy uncertainty to chance-constrained feasibility" is taken for ground robots (Quann 2019). Chance and DRO constraints on drone energy are taken at the routing level (Shi 2022; Asghar 2023; Gao 2025; PRO-SPECT 2026). The defensible gap is narrower: a direct-transcription multirotor trajectory optimizer with an SAA-CVaR terminal-SOC reserve constraint, whose uncertainty comes from (a) the calibrated physics-model residual (a GP fit to flights with measured current), (b) measured wind-forecast error, and (c) battery R_int and SOC0 spread. It would be validated by checking, in flight, how well the predicted SOC quantiles are calibrated, and by showing when the risk-aware plan differs from deterministic-plus-margin.

### Cited Findings
- **Strongest single threat:** CVaR on Monte Carlo energy distributions from a real-data multirotor energy model, used for go/no-go and coverage assessment [abstract + full text] — [Choudhry et al. 2021](https://doi.org/10.1109/ICRA48506.2021.9561658). It does not optimize under risk, does not sample model error, and does not check risk in flight [full text] — [arXiv 2105.15189](https://arxiv.org/abs/2105.15189)
- **Methodological pre-emption of "GP residual + chance constraint":** [Hewing et al. 2020](https://doi.org/10.1109/TCST.2019.2949757) [abstract]; for quadrotor dynamics in hardware, [Torrente et al. 2021](https://doi.org/10.1109/LRA.2021.3061307) [abstract]
- **Cross-domain pre-emption of "learned energy uncertainty → chance-constrained energy feasibility":** [Quann et al. 2019](https://doi.org/10.1016/j.robot.2019.05.009) [abstract]; [Quann et al. JFR](https://doi.org/10.1002/rob.21927) [abstract]
- **Pre-emption of "GP energy model for UAV with uncertainty" (C1-adjacent):** [Muñoz et al. 2023](https://doi.org/10.1109/ICECCME57830.2023.10252348) [abstract]
- **Battery-aware multirotor planning exists in 2026 (deterministic):** [Kidambi 2026](https://arxiv.org/abs/2609.12188) [abstract, arXiv; simulation]; [Gupta et al. 2026](https://arxiv.org/abs/2607.23867) [abstract, arXiv; partial flight validation]; [Borbolla-Burillo et al. 2026](https://doi.org/10.1080/21642583.2026.2671488) [abstract; real-time experiments]
- **Wind-uncertainty-aware multirotor energy path planning exists in 2026 (heuristic risk, simulation):** [Li et al. 2026](https://doi.org/10.1016/j.clscn.2026.100378) [abstract]
- **Risk-bounded depletion planning is active in 2026 (routing level, simulation):** [Fowler et al. 2026](https://arxiv.org/abs/2604.02142) [abstract, arXiv]
- **Physical reserve-prediction checks exist (no optimizer):** [Hogge et al. 2015](https://doi.org/10.36001/phmconf.2015.v7i1.2571); [Hogge et al. 2017](https://doi.org/10.36001/phmconf.2017.v9i1.2192) [abstract]
- **C4 is partially pre-empted by an open real-flight energy dataset with anemometer and current** [abstract] — [Rodrigues et al. 2021](https://doi.org/10.1038/s41597-021-00930-x); and by an open fan-array power study [abstract] — [Olejnik et al. 2022](https://doi.org/10.1109/ICRA46639.2022.9811834)

### Inferences
- **Defensible C3 claim (suggested wording):** "To our knowledge, the first multirotor trajectory optimizer that constrains the CVaR of terminal battery-reserve shortfall using uncertainty from a flight-calibrated, physics-plus-GP electrical power model, wind-forecast error and battery-parameter spread, and that checks the predicted reserve distribution against measured flights." The phrase "to our knowledge" is justified only after the IEEE Xplore check listed under Q1 Gaps.
- **Claims to avoid:**
  - "First risk-aware energy planning for UAVs": Choudhry, Shi, Asghar and PRO-SPECT all do versions of this.
  - "First use of GP uncertainty in UAV planning": Hewing and Torrente cover GP in MPC, and Kakavitsas uses GP wind.
  - "First battery-aware multirotor trajectory planning": Kidambi, BC-NMPC and Borbolla cover this.
- **The strongest research angle is diagnostic, matching the title:** report when the risk-aware optimum differs materially from the deterministic optimum plus a fixed margin. I hypothesize this happens only when uncertainty depends on the trajectory (heteroscedastic GP variance growing with speed or acceleration; heading-dependent wind error) or when the reserve constraint is active. A negative result ("a margin suffices in regime X") is still publishable and honest.
- **Fallback if time is short:** keep the GP residual and SOC0/R_int uncertainty, use wind error only as a scalar speed and direction perturbation, and drop DRO entirely.

### Gaps
- I could not rule out unindexed 2026 conference papers (IROS 2026, CDC 2026) that combine these elements; the IROS 2026 proceedings DOIs were only partly indexed in Crossref at search time.
- I did not verify whether Choudhry et al. or follow-ups by the AirLab group (CMU) later added risk-constrained planning. A Crossref title search returned no such follow-up, but a targeted search of later papers by Moon, Patrikar or Scherer is recommended.
