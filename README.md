# When Does Energy-Optimal Trajectory Planning Actually Save Energy?

**An experimentally calibrated multirotor optimization framework.** MathWorks Global Student
Challenge 2026, Project #237 *Energy-Optimal Trajectory Planning for Multirotor Drones*.

> **Project status (2026-12-02): early development.** Two energy models are implemented and verified
> against analytical limits and an independent re-implementation. The trajectory optimizer runs
> with `fmincon`, and its first simulated experiments (exp01, exp02) are done. The Simulink
> validation model and all physical experiments are **not yet done**. Every number and
> figure in this repository is a **simulation with illustrative, unmeasured parameters** unless it
> is explicitly labelled *measured*.

## Engineering problem

Energy-optimal trajectory planners promise longer missions from the same battery. Their savings
are almost always predicted by the same model that produced the plan. Published flight tests
(e.g. Michel et al., 2023–2024) show that predicted and measured savings can differ by several
percentage points per operation. They also have few repeats, so it is not known when a saving is
real and when it is model error or flight-to-flight noise. This project asks:

> For short indoor missions of a small multirotor, does planning with a higher-fidelity,
> experimentally calibrated energy model reduce **measured** battery energy compared with
> lower-fidelity models and strong conventional baselines, and under which conditions do the
> predicted savings survive real flight?

See `docs/research_plan.md` for the research questions, falsifiable hypotheses, and the literature
gap (`docs/literature_review.md`, `docs/novelty_matrix.md`).

## Methodology

1. **Energy-model hierarchy** (`src/energy/`, derivations in `docs/mathematical_formulation.md`):
   - **Model A**: hover-calibrated analytical model with two parameters, identifiable from a hover
     test and a few steady flights.
   - **Model B**: Glauert momentum-theory inflow, blade-element profile power, DC-machine motor,
     ESC, and a first-order Thevenin battery with SOC-dependent voltage sag and a maximum-power
     limit. Drag, climb, and inertial power are shown to be contained in the rotor axial power, so
     nothing is counted twice.
   - **Model C / D** (planned): empirical regression and physics + Gaussian-process residual with
     temporally correlated energy uncertainty, fitted on flight data with grouped splits.
2. **Trajectory optimization** (P1, implemented and running): exact piecewise-constant-jerk
   transcription for `fmincon`, with Model A or Model B electrical energy as the objective.
   Constraints cover thrust, tilt, motor current, bus power, voltage headroom, windmilling, speed,
   obstacles, an optional energy budget, and a **smooth inner approximation of Model B's validity
   region**. Gradients are complex-step exact and checked against finite differences
   (`src/optimization/`, formulation Section 9).
3. **Independent validation** (planned, P2): a Simulink/Simscape 6-DOF model that does not share
   the planner's equations, then paired physical flights with measured battery-terminal energy.
4. **Measurement science**: calibration-error propagation and sample-size tools (`src/analysis/`).
   These show that gain errors cancel in paired savings while current-offset errors do not.

## Principal results so far (simulation, illustrative parameters)

- Model A cannot represent translational lift. It places minimum power at hover, whereas Model B
  shows the rotorcraft power bucket (`figures/demo_power_vs_speed.png`).
- Model A overestimates the climb-power slope near hover by exactly 1/(1 − κ/2). This is
  derived analytically and verified in tests.
- **Within the minimum-jerk family, short hops enter a regime that Model B itself flags as
  invalid** (vortex-ring-like inflow during hard braking): minimum jerk on a 10 m hop is
  infeasible below 4.28 s (`figures/demo_hop_energy_vs_duration.png`, exp02).
- **The full optimizer does not need to go there.** At fixed durations of 3–10 s, Model B's
  energy optimum stays inside the validity region even with the validity constraint switched
  off (exp01). The two solutions coincide to 0.005%. On these missions, the flight test of H5
  (validity-constrained vs unconstrained plans, `docs/research_plan.md`) would compare two copies of
  the same trajectory. H5 needs missions where the constraint is active, and none has been
  identified yet.
- **Duration matters far more than shape.** Energy is lowest close to the minimum time (2.6 s
  vs t_min = 2.49 s). The free-time energy-optimal hop uses **32% less** Model B energy than
  minimum jerk at its shortest feasible duration. At any fixed duration where minimum jerk is
  feasible, reshaping saves only 0.09–0.61% (`figures/exp02_pareto.png`). Most of the benefit
  is being able to fly fast *within* the limits and the validity region.
- **Planning with the simpler model can be worse than not optimizing.** Trajectories optimized
  for Model A use slightly *more* Model B energy than minimum jerk at 6–10 s (+0.03 to +0.06%).
- **Energy-optimal hops dive.** Without an altitude floor, every Model B energy optimum of a
  level 10 m hop at 1.5 m dipped 0.7–1.9 m, once through the ground. With a 1.0 m floor (kept by
  the student's decision), every exp01 Model B energy solution at 3–10 s dives to the floor, and the
  fixed-duration savings shrink from 0.29–0.75% to 0.18–0.35% (5–10 s). The dive is a Model B prediction that has not been tested in flight, and
  ground effect (not modelled) would change it.

![Model A vs B power](figures/demo_power_vs_speed.png)

## MATLAB and Simulink usage

| Product | Use | Status |
|---|---|---|
| MATLAB R2025b | energy models, analysis, tests (`matlab.unittest`), figures | in use |
| Statistics and Machine Learning Toolbox | sample-size (`nctcdf`), GP residuals (`fitrgp`) | in use / planned |
| Optimization Toolbox | `fmincon` trajectory optimization (`src/optimization/planTrajectory.m`) | in use (installed 2026-12-02) |
| Simulink, Simscape, Simscape Multibody, Simscape Battery | 6-DOF validation model based on the recommended *Quadcopter Drone Model in Simscape* | planned (Simscape products licensed, not yet installed) |
| UAV Toolbox, Aerospace Blockset | flight-log import, visualization | planned |

## Generative AI usage

AI assistance (Claude Code with Claude Opus 5.5) was used for literature discovery and
verification, derivation review, implementation, test generation, and adversarial checking of
results. Every significant use, the mistakes the AI or the student found, and how each was
corrected are logged in `docs/generative_ai_usage.md`. Human verification of each entry is
tracked there.

## Reproduce

```matlab
>> setup                 % add paths, report installed toolboxes
>> run_tests             % 70 unit tests; solver tests report INCOMPLETE without fmincon
>> run_all_experiments   % tests + Python cross-check + demo figures + exp01/exp02 + output path check (about 6 min)
```

Headless: `matlab -batch "run_all_experiments"`. The Python cross-check needs `python3` with
numpy and scipy. Hardware experiments are not run by any script. They follow
`docs/experimental_protocol.md` and require human review and lab approval.

## Repository structure

```
config/        parameter sets (example set is ILLUSTRATIVE)
src/           dynamics/ propulsion/ battery/ energy/ analysis/ util/ (+ optimization/, uncertainty/, ... planned)
tests/         matlab.unittest suites; python_crosscheck/ independent re-implementation
hardware/      platform_comparison.md, bill_of_materials.csv, acquisition/, calibration/, experimental_protocols/
data/          raw/ (immutable) processed/ metadata/  (empty: no experiments yet)
results/       generated outputs (tests, cross-check, demo)
figures/       generated figures
docs/          competition requirements, literature review, novelty matrix, formulation,
               research plan, protocol, measurement uncertainty, validation, limitations,
               decisions, test status, generative AI log
manuscript/    references.bib (manuscript not started)
```

## License

Code: MIT (`LICENSE`). Data (when released): CC BY 4.0. Third-party models keep their own licenses.
