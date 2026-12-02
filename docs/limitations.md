# Assumptions and limitations

Updated 2026-12-01. Each item names where it applies and how it will be addressed or tested.

## Parameters

- **All numerical parameters are illustrative** (`config/params_example_quad.m`). They are
  internally consistent and physically plausible for a 1 kg quadrotor, but none are measured or
  taken from a datasheet. The OCV–SOC curve is a generic LiPo shape. No figure or number produced
  so far describes a real aircraft.

## Planning model (Section 2 of the formulation)

- Point mass with thrust along body z. Rotational dynamics, rotor-drag moments, and thrust
  sharing between rotors are neglected.
- Isotropic airframe drag (single C_DA). Real multirotors have direction-dependent drag and
  attitude-dependent frontal area.
- Yaw is assumed not to affect energy.

## Model A

- Frozen inflow (no translational lift). By construction it cannot reproduce the power bucket.
- Climb-power slope overestimated by 1/(1 − κ/2) near hover; descent saving overestimated.
- No battery dynamics in the power prediction.

## Model B

- Uniform-inflow momentum theory with a constant induced-power factor κ. Unreliable in the
  vortex-ring state and windmill-brake state. These regimes are flagged with heuristic thresholds
  (−2 < u_n/v_h < −0.2 and u_t/v_h < 1) that still need checking against the literature.
- Constant thrust coefficient C_T. Propeller thrust and torque coefficients actually vary with
  advance ratio and Reynolds number. Small propellers operate at low Reynolds number, where C_d0
  is uncertain.
- Equal thrust sharing, no rotor–rotor or rotor–airframe interference, no ground effect. Indoor
  flights near the floor or walls may violate this.
- Average-value DC-machine motor with constant R_m, K_t, I_0. Temperature dependence of R_m,
  commutation and switching losses, and ESC efficiency variation with load are not modelled.
- First-order Thevenin battery with constant R_0, R_1, C_1. No temperature dependence, hysteresis,
  or ageing. The battery current uses a zero-order hold per sample (first-order accurate in Δt).
- Steady-state (quasi-static) rotor aerodynamics. Rotor-speed transients, inflow dynamics and
  motor inductance are ignored. This matters for aggressive maneuvers.

## Trajectory planner (`src/optimization/`)

- **Every optimizer result is a simulation with illustrative, unmeasured parameters**
  (`config/params_example_quad.m`). It describes this model of this example vehicle, not a real
  aircraft.
- Solutions are **local** optima of a nonconvex NLP. Evidence so far: two different starts
  (cold from minimum jerk in exp01, warm-started along the duration sweep in exp02) agree to
  better than 1e-4 relative at all six common durations. That is a two-start check, not a
  multi-start study, and no global optimality is claimed.
- Fixed-t_f solves reproduce to about 1e-5 relative across the two starts, so even the 0.09%
  fixed-duration differences in exp02 are numerically resolved. The **free-t_f** solve is less
  precise: it ended 0.14% above the best fixed-t_f grid point (232.20 J vs 231.88 J at almost
  the same duration). Separately, savings of a few tenths of a percent are far below what a
  flight measurement can resolve (`docs/measurement_uncertainty.md`). Numerically resolved does
  not mean measurable.
- The objective contains a jerk-roughness regularizer (ε = 1e-3). Reported energies exclude
  it, but it still shapes the solution. The ε-sensitivity study has not been run.
- **Energy-optimal trajectories dive.** On a level 10 m hop at 1.5 m, every Model B energy
  optimum descends and climbs back. Without a floor it reached 0.35, 0.24 and −0.41 m at 5, 6 and
  8 s. The experiments now enforce z ≥ 1.0 m (`cfg.zMin`; about 7.9 rotor radii; kept at 1.0 m
  by the student's decision, 2026-12-02). Every exp01 Model B energy solution (3–10 s) then dives
  to the floor (within 3 mm), as does the free-time optimum. The exp02 solutions at 10.5–12 s
  stop 0.01–0.20 m above it. No ceiling is enforced. The highest point reached is 2.23 m
  (exp02, 2.5 s hop). Limiting the dive from up to 1.9 m to 0.5 m removed
  24%, 40%, 76% and 60% of the fixed-duration saving at 5, 6, 8 and 10 s, so **the saving
  depends directly on the chosen floor**. How much of the remaining 0.18–0.35% needs the 0.5 m
  dive is unmeasured: no level-only run and no floor-sensitivity study has been done. Ground effect is not modelled. The bound is enforced
  at nodes only, and the dense minimum was 0.996 m (4 mm low). This is a model prediction that has
  not been tested in flight.
- The energy-optimal fast hop flies close to the tilt and thrust limits. Tracking error and
  controller margin are not modelled (point-mass, flatness-based), so the real energy and the
  feasibility of such aggressive trajectories are untested.
- Path constraints are enforced at nodes and interval midpoints only (2N+1 points). `evaluatePlan`
  re-checks Model B's own flags on dense samples, and every reported solution passed that check,
  but tilt, obstacle and smooth-validity margins are not re-checked between those points.
- The validity constraint is a conservative inner approximation: it rejected 16% of sampled
  states that Model B treats as valid. It also decides where minimum jerk counts as feasible
  (shortest feasible duration 4.28 s for the 10 m hop). The headline comparison in exp02
  therefore depends on this criterion and on the heuristic VRS bounds above.
- Battery SOC is not a decision state. The reserve requirement enters only through conservative
  voltage and power limits evaluated at the reserve-SOC open-circuit voltage.
- Constant, known wind; no gusts; no attitude dynamics.
- Runtime: fixed-t_f solves at N = 40 take 1–14 s on an M1 Pro with BFGS. This is an offline
  planner, not a real-time one.

## Validation logic

- Agreement between MATLAB and the Python cross-check only demonstrates correct coding of the
  stated equations.
- The demo finding (energy-optimal short hops lie in a flagged regime) holds only within the
  minimum-jerk trajectory family. With the full optimizer (exp01), Model B's energy optimum at
  fixed durations of 3–10 s stays inside the validity region even with the validity constraint
  switched off. The flagged regime is a property of the minimum-jerk shape, not of energy
  optimality itself.

## Scope limits accepted for a one-person project

- One aircraft type; indoor flights unless outdoor testing is approved. Wind experiments depend
  on a controlled airflow source with measured airflow.
- Local (not global) optimality of trajectory solutions.
