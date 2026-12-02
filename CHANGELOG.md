# Changelog

All notable changes are recorded here. Dates are ISO 8601.

## [0.2.0] – 2026-12-02 (unreleased)

### Environment
- Optimization Toolbox 25.2 installed into R2025b Update 3 with MathWorks' `mpm`; first real
  `fmincon` solves.

### Fixed
- **Jerk-regularizer normalization** (`buildPlannerProblem`, `plannerObjective`). The
  normalization was taken from the initial guess, so free-time solves were biased toward
  t_f ≈ 4.7 s (+60% energy), and warm starts silently weakened the jerk penalty up to 317-fold.
  It is now the shape roughness t_f⁵∫‖j‖²dt over the minimum-jerk value, which is independent of
  the initial guess and of t_f (formulation 9.0). Fixed-duration cold-start results are
  unchanged.
- **Machine-specific paths in generated outputs.** The exp01/exp02 summaries recorded the
  absolute output folders, and the JUnit report's stack traces recorded absolute file paths
  (user name and folder layout). Summaries now record repository-relative folders, `run_tests`
  rewrites the report's paths, and `run_all_experiments` ends by scanning every text output under
  `results/` and `figures/` and errors if one records an absolute path. All result values are
  unchanged (only wall-clock solve times differ between runs).

### Added
- Regression tests: `objectiveIndependentOfInitialGuess`, `jerkRegulariserIsTimeScaleInvariant`
  (solver-free), `freeTimeOptimumNotWorseThanFixedTimeSolves` and
  `altitudeFloorHoldsOnDenseSamples` (solver), and `TestRepositoryHygiene` (4 tests: relative
  output paths and the absolute-path scan). Suite: 69 passed, 0 failed, 1 not applicable
  (missing-solver path).
- `src/util/repoRelativePath.m`, `stripRootFromTextFile.m`, `findAbsolutePaths.m`; `.gitattributes`
  (MATLAB, Simulink and figure formats treated as binary); local git repository with an initial
  commit (no remote).
- exp01 and exp02 results (simulation, illustrative parameters) in `results/exp01`,
  `results/exp02` and `figures/exp0*`.
- exp02: shortest-feasible minimum-jerk baseline (bisection), headline summary, 0.1 s grid near
  t_min, two-panel figure with a detail view. exp01: relative-energy panel. Both experiments
  record altitude excursion and peak speed, and enforce a 1.0 m altitude floor
  (`cfg.zMin`).

### Found
- Energy is lowest near the minimum time (2.6 s vs t_min = 2.49 s for the 10 m hop). The
  energy-optimal free-time hop uses 32% less Model B energy than minimum jerk at its shortest
  feasible duration (4.28 s). At fixed durations where minimum jerk is feasible, reshaping saves
  only 0.09–0.61%.
- The validity constraint is never active for Model B at fixed durations of 3–10 s. The earlier
  demo's "optimum in the flagged regime" came from the minimum-jerk shape, not from energy
  optimality. As a result, H5's planned flight comparison would compare two copies of the same
  trajectory on these missions.
- Energy-optimal solutions dive: without a floor, 0.7–1.9 m below the 1.5 m start altitude
  (below ground at 8 s). Experiments now enforce z ≥ 1.0 m. Limiting the dive to 0.5 m removed
  24–76% of the fixed-duration saving at 5–10 s.

## [0.1.0] – 2026-12-01 (unreleased)

### Added
- Repository skeleton, `setup.m`, `run_tests.m`, `run_demo.m`, `run_all_experiments.m`.
- Model A (hover-scaled analytical) and Model B (Glauert momentum theory + blade-element profile
  power + DC-machine motor + ESC + first-order Thevenin battery) energy models.
- 47 MATLAB unit tests (all passing on R2025b Update 3); independent Python re-implementation of
  Model B (agreement < 1e-12 relative).
- Measurement-analysis tools: calibrated energy integration, Monte Carlo calibration-error
  propagation for paired savings, exact paired-t sample size.
- Demonstration figures comparing Model A and Model B (illustrative, unmeasured parameters).
- Documentation: competition requirements, mathematical formulation, literature notes, test
  status, limitations, decisions, generative-AI usage log.

- Trajectory planner (`src/optimization/`): exact piecewise-constant-jerk transcription,
  complex-step-exact gradients, 12 constraint groups including a smooth inner approximation of
  Model B's validity region, closed-form discrete minimum-jerk baseline, post-hoc evaluator, and
  `fmincon` wrapper. 12 solver-free tests pass; 3 solver tests are INCOMPLETE because the
  Optimization Toolbox is not installed.
- Experiment scripts `experiments/exp01_fixed_time_hop.m` and `experiments/exp02_pareto_runtime.m`,
  smoke-tested with a mock solver only. No optimizer results exist yet.
- `run_tests` exits non-zero only on failures and lists incomplete tests by name.

### Found during development
- The energy-optimal duration of a short rest-to-rest hop falls in a regime that Model B itself
  flags as invalid (vortex-ring risk / windmilling during hard braking). Minima are now reported
  over the valid regime only. Validity constraints are required in the planner.
