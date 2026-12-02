# Test and verification status

Updated 2026-12-02. Every entry states **how** it was verified. Nothing listed as "pending" has
been run.

## Environment actually used

| Item | Value |
|---|---|
| Machine | Apple M1 Pro, macOS 26.6.2 (arm64) |
| MATLAB | R2025b Update 3 (25.2.0.3123386), invoked headless with `matlab -batch` |
| Installed products | MATLAB, Simulink, Aerospace Blockset, Aerospace Toolbox, Statistics and Machine Learning Toolbox, **Optimization Toolbox 25.2** (since 2026-12-02) |
| Licensed but **not installed** | UAV Toolbox, Simscape, System Identification Toolbox, Model Predictive Control Toolbox, Parallel Computing Toolbox, Control System Toolbox (`license('test', …)` returned 1) |
| Optimization Toolbox install | 2026-12-02 with MathWorks' command-line installer `mpm` 2026.9 (Developer ID signature: The MathWorks, Inc., team 94DN422U8R): `mpm install --release=R2025b --destination=/Applications/MATLAB_R2025b.app --products Optimization_Toolbox`. Verified with `ver('optim')` and with an `fmincon` solve of a problem with a known answer (closest point of the unit circle to (1, 2): 0.447213 vs 1/√5 = 0.447214). `license('test')` alone is not evidence: it returned 1 while the toolbox was absent. |
| Python | 3.14.7, numpy 2.4.6, scipy 1.17.1 (independent cross-check only) |

## 1. Executed and passing

| Suite | What it checks | Result | Command |
|---|---|---|---|
| `tests/TestRequiredThrust.m` (6) | hover = weight; drag balance in level flight; Galilean invariance in wind; vectorisation; input validation | 6/6 pass | `matlab -batch "run_tests"` |
| `tests/TestInducedVelocity.m` (7) | hover and axial-climb closed forms; Glauert high-speed limit; residual < 1e-10 over u_n ∈ [−6, 8], u_t ∈ [0, 25] m/s; monotonicity; VRS flag; input validation | 7/7 pass | same |
| `tests/TestModelB.m` (11) | axial-power identity (no double counting); shaft and bus power balances; non-negative losses; energy = ∫P dt; hover vs independent hand calculation; ρ^(−1/2) and m^(3/2) scaling; climb/descent ordering; power bucket; wind Galilean invariance | 11/11 pass | same |
| `tests/TestModelA.m` (3) | hover calibration; steady-climb formula; Model A vs Model B climb slope differs by exactly (1 − κ/2) | 3/3 pass | same |
| `tests/TestBattery.m` (8) | zero-power invariance; delivered power = V_t·I; coulomb counting = SOC drop; E_chem > E_terminal; current rises as voltage sags; max-power-transfer flag; R_0 → 0 limit; OCV monotonicity | 8/8 pass | same |
| `tests/TestParamsAndTrajectories.m` (5) | parameter validation (accept/reject); quintic rest-to-rest boundary conditions and derivative consistency | 5/5 pass | same |
| `tests/TestMeasurementAnalysis.m` (7) | energy integration with calibration; timestamp rejection; gain error cancels exactly in paired saving; current-offset effect matches first-order sensitivity (Monte Carlo, 5%); paired sample size reproduces n = 34 (d = 0.5) and n = 10 (d = 1) | 7/7 pass | same |
| `tests/TestPlannerTranscription.m` (14) | planner physics = `energyModelB`/`energyModelA` to 1e-12; complex-step = central finite differences; objective gradients (4 objectives, free t_f, wind) and the Jacobians of all 12 constraint groups = finite differences (largest relative error 5.7e-10); a global cubic gives zero defects with exact midpoints and dense samples; the default initial guess meets the dynamics and boundary conditions to 1e-12; closed-form discrete min-jerk satisfies first-order optimality, with cost ≥ continuous optimum and monotone convergence (ratio 1.0031 at N = 40); Simpson quadrature vs dense Model B (3e-8); validity constraint is an inner approximation (0 of 13 315 accepted points are VRS-flagged; 16% of valid points rejected); fmincon calling contract via a mock solver; missing-solver error path; limit overrides; **the objective does not depend on the initial guess, and the jerk regularizer is invariant to time scaling** (regression tests added 2026-12-02, written to fail first) | 13/14 pass, 1 not applicable (see below) | same |
| `tests/TestPlannerSolve.m` (5) | min-jerk solve reproduces the closed form from a perturbed start; energy-optimal solve is feasible and not worse than min jerk; free-t_f solve stays in bounds; **free-t_f optimum is not worse than fixed-t_f solves at 3 s and 4 s** (regression test, failed before the fix: 372.5 J vs 248.5 J); **altitude floor holds on dense samples** | 5/5 pass (real `fmincon` solves) | same |
| `tests/TestRepositoryHygiene.m` (4) | output paths inside the repository become relative (`results/exp01`, `.` for the root); paths outside it, including a sibling folder sharing the root's prefix, are unchanged; absolute repository paths are rewritten in a UTF-8 report without altering other text; the output scan flags exactly the files containing the repository root or a user home directory (`/Users/…`, `/home/…`, `C:\Users\…`) and skips binary figures (added 2026-12-02, written to fail first) | 4/4 pass | same |
| **Total** | | **69 passed, 0 failed, 1 incomplete.** The incomplete test, `planTrajectoryReportsMissingSolver`, checks the error raised when `fmincon` is *missing*. It is filtered by an assumption whenever the toolbox is installed, so on this machine it can no longer run. | JUnit report: `results/tests/junit.xml` |
| End-to-end reproduction | `run_all_experiments` (tests → reference export → Python cross-check → demo → planner experiments → absolute-path check of all text outputs) | exit status 0, 349 s wall time (2026-12-02, latest run): 69 passed / 0 failed / 1 not applicable; cross-check ALL PASS; demo; exp01; exp02; no absolute paths in `results/` or `figures/`. Every result value is identical to the previous full run; only the `solveTime_s` columns differ (wall-clock). | `matlab -batch "run_all_experiments"` |

## 2. Numerical results generated in an alternative environment

| Check | Result | Command |
|---|---|---|
| Independent Python re-implementation of Model B (Brent root-finding, polynomial-root battery current, own loop structure), 3 cases / 4 203 samples, compared on v_i, Ω, all power terms, I, V_t, SOC, E_bus | max relative disagreement 4.5e-13; **pass** at tolerance 1e-8 | `matlab -batch "addpath('tests/python_crosscheck'); export_reference_cases"` then `python3 -I tests/python_crosscheck/crosscheck_model_b.py results/crosscheck` |

**Scope of this check.** Both implementations share the same equations and parameters. Agreement
rules out transcription and coding errors, not modelling errors. Modelling errors can only be
found with measured data.

## 3. Executed demonstrations (not tests)

| Script | Output | Notes |
|---|---|---|
| `run_demo.m` | `figures/demo_*.{png,pdf}`, `results/demo/*.csv`, `results/demo/demo_summary.json` | Simulation with illustrative, unmeasured parameters. Figures were rendered and inspected. |

## 4. Executed planner experiments (simulation, illustrative unmeasured parameters)

Run 2026-12-02 on the machine above with `run_all_experiments`. Settings: N = 40, `fmincon`
interior-point with analytic gradients and a BFGS Hessian, ε = 1e-3, 10 m level rest-to-rest
hop at 1.5 m altitude, **altitude floor 1.0 m** enforced at nodes. Every energy is Model B
battery-terminal energy re-evaluated by `evaluatePlan` on 20 samples per interval, never including
the regularizer. Outputs: `results/exp01/`, `results/exp02/`, `figures/exp01_*`,
`figures/exp02_pareto.*`. All figures were rendered and inspected.

### 4.1 Defects found by the first real runs (all fixed; first-run outputs overwritten)

| Symptom | Root cause | Evidence | Fix and regression test |
|---|---|---|---|
| Free-t_f solve stopped at 4.67 s with 372.5 J, while the fixed-t_f grid had 255.8 J at 2.5 s | Jerk regularizer normalized by the initial guess's ∫‖j‖²dt at t_f0 = 11.2 s; a rest-to-rest jerk integral grows as t_f⁻⁵ | Regularizer 1.81 vs energy term 0.28 at 2.5 s; with ε = 1e-6 the same solve went to 2.63 s | Shape-roughness normalization (formulation 9.0); `jerkRegulariserIsTimeScaleInvariant`, `freeTimeOptimumNotWorseThanFixedTimeSolves` (both failed before the fix) |
| Warm-started fixed-t_f solves 5–10% below cold-started ones at the same t_f, with altitude excursions up to 12.6 m and Model B validity flags between samples; one solve hit the iteration limit (exitflag 0, 224 s) with 16 near-singular-KKT warnings | Same normalization: each warm start re-normalized the jerk penalty from the previous, jerkier solution | Penalty weakened 1×, 3×, 19×, 146×, 317× along the chain 6 → 8 s; same warm start with the cold-start normalization restored: 638.71 J vs 638.72 J cold | Same fix; `objectiveIndependentOfInitialGuess` (failed before the fix) |
| Energy-optimal solutions dived up to 1.91 m below the 1.5 m start altitude (z = −0.41 m at 8 s), i.e. through the ground | No altitude floor in the experiment missions; Model B has no ground effect | `dropBelowStart_m` column added to the outputs | Floor z ≥ 1.0 m in exp01/exp02 (`docs/decisions.md`); `altitudeFloorHoldsOnDenseSamples` |

The diagnostics for rows 1–2 used a scratch script outside the repository. The numbers in this
table are copied from its console output.

### 4.2 exp01: fixed duration (`results/exp01/exp01_runs.csv`)

Saving = Model B energy relative to closed-form minimum jerk at the same duration. All 18 solves
returned exitflag 1, and all solutions passed the dense Model B validity check.

| t_f | Min jerk [J] | Min jerk feasible? | Energy-opt. B | Energy-opt. A (scored by B) | B without validity constraint |
|---|---|---|---|---|---|
| 3 s | 259.25 | no (validity, 0.28) | −4.12% | −3.81% | same as B within 0.002% |
| 4 s | 322.05 | no (validity, 0.037) | −1.13% | −0.71% | same within 0.001% |
| 5 s | 398.73 | yes | −0.35% | −0.09% | same within 0.001% |
| 6 s | 479.37 | yes | −0.18% | **+0.05%** | same within 0.001% |
| 8 s | 643.53 | yes | −0.18% | **+0.06%** | same within 0.001% |
| 10 s | 808.26 | yes | −0.18% | **+0.03%** | same within 0.001% |

- Each optimizer is best on its own model. Energy-opt. A has the lowest Model A energy at every
  duration, and energy-opt. B the lowest Model B energy (sanity check).
- The validity constraint is never active for Model B at these durations.
- Every Model B solution dives to the 1.0 m floor. Without the floor (first run), fixed-duration
  savings were 0.29–0.75%, and the 5–8 s solutions reached z = 0.35, 0.24 and −0.41 m.

### 4.3 exp02: energy–time trade-off (`results/exp02/`)

| Quantity | Value |
|---|---|
| Minimum time t_min (minTime objective, all limits) | 2.489 s (exitflag 1) |
| Fixed-t_f sweep: 28 durations, 2.5–12 s, warm-started | exitflags: 27 × 1, 1 × 2 (2.5 s); all feasible; solve time 1.7–13.2 s each in the latest run (wall-clock, varies between runs) |
| Energy minimum on the grid | 2.6 s, 231.88 J |
| Free-t_f energy optimum | 2.631 s, 232.20 J, feasible; 0.14% above the grid point (strict consistency flag `false` at 1e-6) |
| Minimum jerk, shortest feasible duration (bisection, 1 ms) | 4.280 s, 342.81 J |
| **Free-t_f energy optimum vs minimum jerk at its shortest feasible duration** | **−32.3%** |
| Reshaping at fixed t_f where minimum jerk is feasible (4.5–12 s) | −0.09% to −0.61% |
| Pareto front (time vs energy) | 2.5 s and 2.6 s only; energy rises with t_f beyond about 2.6 s |
| Mesh study at 6 s (vs N = 80) | N = 20: +0.0028%, N = 40: +0.0006%; solve time 1.0 / 1.5 / 7.6 s in the latest run |
| Cold vs warm start (exp01 vs exp02 at 3, 4, 5, 6, 8, 10 s) | agree to better than 1e-4 relative |

**How to read the −32.3%.** Almost all of it comes from flying the hop faster (2.63 s instead of
4.28 s) while staying within the limits and the validity region. Reshaping at a fixed duration
contributes under 1%. The comparison depends on the conservative validity criterion that makes
minimum jerk infeasible below 4.28 s (`docs/limitations.md`).

## 5. Static review only

None yet. All code above has been executed. Human review of the derivations in
`docs/mathematical_formulation.md` is **pending**.

## 6. Pending (not implemented)

| Item | Blocker |
|---|---|
| SQP vs interior-point comparison, multi-start statistics (beyond the two-start check), ε sensitivity, altitude-floor sensitivity | Not run yet (toolbox now installed) |
| Constant-speed, minimum-snap and Model D baselines; SOC(t_f) ≥ reserve as an NLP constraint | Not implemented yet |
| Model C / Model D identification | Requires measured flight data |
| Simulink/Simscape 6-DOF validation model | Install Simscape, Simscape Multibody, Simscape Battery (recommended model for project #237 needs them). No `.slx` exists yet; none is claimed to work. |
| Hardware acquisition and calibration code | Platform not yet selected |
| Any physical-flight result | No experiment has been performed |
