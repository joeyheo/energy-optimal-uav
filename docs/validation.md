# Validation plan and status

Draft v0.1, 2026-12-01. This document separates the levels of evidence and states what each one
can and cannot show.

| Level | Question | Method | Status |
|---|---|---|---|
| V0 Code verification | Are the stated equations implemented correctly? | Unit tests of identities, limits, scaling (`tests/`); independent Python re-implementation | **Done**: 47/47 tests pass; cross-check agreement 4.5e-13 |
| V1 Solver verification | Does the optimizer converge, and are gradients right? | `checkGradients`, complex step, multi-start statistics, refinement of the collocation grid | Pending (P1; needs Optimization Toolbox installed) |
| V2 Model validation (energy) | Do Models A–D predict measured energy? | Held-out flights, grouped splits, metrics in formulation Section 8 | Pending (needs Stage B data) |
| V3 Planner vs independent simulation | Are the optimized trajectories feasible and energy-efficient in a higher-fidelity closed loop? | Simulink/Simscape 6-DOF with controller, motor dynamics, battery; structurally independent of Model B (formulation Section 10) | Pending (needs Simscape toolboxes; no `.slx` exists) |
| V4 Physical validation | Do the savings survive real flight? | Stage E paired campaign; sim-to-real decomposition | Pending (needs hardware and approval) |

## Rules

- A result is labelled **measured**, **simulated**, **predicted**, or **illustrative** wherever it
  appears (figures, README, video).
- V3 agreement never substitutes for V4.
- Every V2/V4 number carries its measurement uncertainty (`docs/measurement_uncertainty.md`).
- Failed and negative results are reported in `results/` and in the manuscript.
