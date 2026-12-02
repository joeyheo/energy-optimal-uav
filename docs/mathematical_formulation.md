# Mathematical formulation

Status: **Draft v0.1 (2026-12-01).** Sections 1–5 are implemented and tested in MATLAB
(`src/`, `tests/`). Sections 6–10 are specifications for work not yet implemented.
Parameters in `config/params_example_quad.m` are **illustrative and unmeasured**.

---

## 1. Conventions

| Item | Convention |
|---|---|
| Units | SI throughout (m, s, kg, N, W, J, V, A, rad). Battery capacity is the only non-SI input (A h), converted internally to coulombs. |
| World frame W | ENU: x east, y north, **z up**. Gravity `g_vec = [0, 0, −g]`. Motion-capture data must be rotated into W before use. |
| Body frame B | FLU: x forward, y left, z up. Collective thrust acts along +z_B. |
| Wind | `w` is the velocity of the air relative to the ground, expressed in W. |
| Air-relative velocity | `u = v − w` |
| Power sign | Positive = power drawn from the battery / delivered by the rotors to the air. |

### Symbols

| Symbol | Meaning | Unit |
|---|---|---|
| m, g, ρ | mass, gravity, air density | kg, m/s², kg/m³ |
| N_r, R, A = πR² | number of rotors, rotor radius, disk area per rotor | –, m, m² |
| C_DA | airframe drag area (isotropic) | m² |
| T⃗, T, n̂ | total thrust vector, magnitude, direction | N, N, – |
| T_r = T/N_r | thrust per rotor | N |
| u_n = u·n̂, u_t = ‖u − u_n n̂‖ | axial and edgewise air-relative speed at the rotor | m/s |
| v_i, v_h | induced velocity, hover induced velocity `sqrt(T_r/(2ρA))` | m/s |
| Ω, μ = u_t/(ΩR) | rotor speed, advance ratio | rad/s, – |
| κ, σ, C_d0, K_μ, C_T | induced-power factor, solidity, profile drag coeff., advance-ratio factor, thrust coeff. | – |
| K_t, R_m, I_0 | motor torque constant (= back-EMF constant), resistance, no-load current | N m/A, Ω, A |
| η_esc | ESC efficiency | – |
| P_av | avionics power | W |
| V_oc(SOC), R_0, R_1, C_1 | battery OCV, ohmic resistance, RC polarization pair | V, Ω, Ω, F |
| V_t, I | battery terminal voltage and current | V, A |

---

## 2. Translational planning model

The planner treats the vehicle as a point mass with thrust along body z. With airframe drag
`F_aero = −½ ρ C_DA ‖u‖ u`, Newton's law `m a = T⃗ + m g_vec + F_aero` gives the thrust that the
rotors must produce to realise a given (v, a):

```
T⃗ = m (a + g e_z) − F_aero,     T = ‖T⃗‖,     n̂ = T⃗ / T,     tilt = arccos(n̂_z)
```

`src/dynamics/requiredThrust.m`. The attitude is implied by n̂ (differential flatness of the
multirotor; yaw is free and does not affect the energy model here). Rotational dynamics,
rotor-drag (H-force) moments, and thrust sharing between rotors are neglected in the planner;
they are represented in the independent Simulink validation model (Section 10).

---

## 3. Energy accounting chain and what is measured

```
air  ←  rotors  ←  motors  ←  ESCs  ←  DC bus  ←  battery terminals  ←  battery internal source
       P_shaft     P_motor     P_esc     P_bus = V_t·I                      P_chem = V_oc·I
```

| Quantity | Definition | Measured? |
|---|---|---|
| **E_bus** = ∫ V_t I dt | electrical energy delivered at the battery terminals | **Yes**: power module / shunt between battery and vehicle. **Primary objective and primary outcome.** |
| E_chem = ∫ V_oc I dt | energy drawn from the internal source (E_bus + battery losses) | No (model-based) |
| Q = ∫ I dt | charge drawn | Yes (same sensor) |
| ΔSOC = Q / Q_cap | state-of-charge change | Derived; Q_cap from bench capacity test |
| P_shaft | mechanical rotor power | No (only via bench thrust-stand) |

Energy is always the time integral of power; battery percentage, throttle, or estimated current
are never used as energy measurements.

### 3.1 No double counting: the axial-power identity

Momentum theory gives the ideal power of a rotor in arbitrary inflow as `T_r (v_i + u_n)`.
Summed over rotors, the freestream term is `T u_n = T⃗·u`. Substituting the thrust from Section 2:

```
T⃗·u  =  m a·u  +  m g u_z  +  ½ ρ C_DA ‖u‖³
        inertial   climb       parasitic drag
```

So **parasitic, climb, and inertial power are already contained in the rotor axial term** and
must not be added separately. Model B reports them only as a decomposition of `P_axial`
(test `TestModelB/axialPowerIdentityNoDoubleCounting`, relative error < 1e-9). With constant
wind, `m a·u` is the rate of change of air-relative kinetic energy. With vertical wind, the
climb term uses the air-relative u_z (an updraft reduces required power).

---

## 4. Model A — simplified analytical baseline

```
P_A(t) = P_av + (P_h − P_av) (T/(m g))^{3/2} + (T⃗·u) / η_A
```

- `P_h`: battery-terminal power in steady hover (measured directly in a hover test).
- `(T/mg)^{3/2}`: momentum-theory scaling of rotor power with thrust at frozen inflow.
  Profile power scales the same way at fixed C_T (Ω ∝ T^{1/2} ⇒ ΩR³ ∝ T^{3/2}).
- `(T⃗·u)/η_A`: axial power (drag + climb + inertial, Section 3.1) converted to electrical power
  with an incremental efficiency η_A.
- Hover-consistent defaults: `modelAParamsFromModelB` gives `P_h` from Model B and
  `η_A = η_esc K_tΩ / (K_tΩ + 2 R_m I)` at hover, i.e. (∂P_shaft/∂P_bus) at fixed Ω.

**Identification.** With P_av known, P_A is linear in θ_A = [P_h − P_av, 1/η_A] given
measured T (from accelerations and the drag model) and u, so θ_A follows from ordinary least
squares (or ridge) on the flight data, with parameter covariance from the residuals.

**Known structural biases (by construction, not by data):**

1. *No translational lift.* The inflow is frozen at hover, so the predicted level-flight
   power never falls below hover. Model A puts the minimum-power speed at hover (demo:
   `figures/demo_power_vs_speed.png`).
2. *Climb slope.* For a small steady climb from hover, momentum theory gives
   ∂v_i/∂V_c = −½, so the true shaft-power slope is `m g (1 − κ/2)`. Model A uses `m g`, an
   overestimate by `1/(1 − κ/2)` (≈ 2.35 for κ = 1.15). It also over-predicts the saving
   in descent. Verified analytically in `TestModelA/climbSlopeAtHoverDiffersByInducedInflowFactor`.
3. No profile-power growth with advance ratio, no rotor-speed-dependent motor losses, no
   battery dynamics in the power prediction.

These biases make Model A a meaningful low-fidelity rung for RQ1/RQ5, not a straw man. It
is the form of many planning-oriented models, and its parameters come from two simple tests.

`src/energy/energyModelA.m`, tests `tests/TestModelA.m`.

---

## 5. Model B — physics-based propulsion and battery model

### 5.1 Rotor inflow (Glauert momentum theory)

For each rotor, solve for `v_i > 0`:

```
T_r = 2 ρ A v_i sqrt( u_t² + (u_n + v_i)² )        (5.1)
```

Limits (each checked by a unit test):
- Hover (u = 0): `v_i = v_h`.
- Axial climb (u_t = 0, u_n = V_c > 0): `v_i = −V_c/2 + sqrt(V_c²/4 + v_h²)`.
- High edgewise speed (u_t ≫ v_h): `v_i → T_r / (2 ρ A u_t)` (Glauert's fixed-wing-like limit).

**Solver and existence.** Let `g(v) = v sqrt(u_t² + (u_n+v)²)`. Then `g(0) = 0 < v_h²`, and at
`v̄ = −u_n/2 + sqrt(u_n²/4 + v_h²)`, `g(v̄) ≥ v̄ |u_n + v̄| = v_h²`. A root therefore lies in
`(0, v̄]`. On the region `u_n + v ≥ 0`, g is increasing and convex
(`g'' = 2s/h + v u_t²/h³ > 0`, with s = u_n + v and h = sqrt(u_t² + s²)). Outside it, monotonicity
can fail; that is the vortex-ring state. `inducedVelocity.m` uses a vectorised Newton
iteration safeguarded by bisection on `[0, v̄]`. Over the envelope tested
(u_n ∈ [−6, 8], u_t ∈ [0, 25] m/s) the residual is below 1e-10.

**Validity.** Momentum theory is unreliable in the vortex-ring state. A heuristic flag is
raised when `−2 < u_n/v_h < −0.2` and `u_t/v_h < 1`. The thresholds are approximate and are to be
checked against the literature before use as planner constraints. Negative shaft power
(windmilling) is also flagged. **Finding from the demo:** short rest-to-rest hops brake hard
enough to enter these regimes, and the unconstrained energy minimum lies there. A planner
that does not constrain validity will exploit the model where it is least trustworthy
(`results/demo/demo_summary.json`).

### 5.2 Shaft power per rotor

```
P_shaft,r = κ T_r v_i  +  T_r u_n  +  (σ C_d0 / 8) ρ A (ΩR)³ (1 + K_μ μ²)
            induced       axial       profile (blade-element, uniform C_d0)
```

with `Ω = sqrt(T_r / (C_T ρ A)) / R` and `μ = u_t/(ΩR)`. Hover figure of merit:
`FM = T_r v_h / (κ T_r v_h + P_0)`. The illustrative parameters give FM ≈ 0.68.

Assumptions: equal thrust sharing, coplanar parallel rotors, constant C_T (no advance-ratio
dependence of the propeller thrust coefficient), uniform inflow, no rotor–rotor or
rotor–airframe interference, no ground effect.

### 5.3 Motor and ESC (average-value DC machine)

```
Q = P_shaft,r / Ω,   I_m = Q/K_t + I_0,   V_m = R_m I_m + K_t Ω
P_motor = V_m I_m = QΩ + R_m I_m² + K_t I_0 Ω          (shaft + copper + no-load)
P_esc   = P_motor / η_esc
P_bus   = N_r P_esc + P_av
```

Flags: `I_m > I_max` (overcurrent), `V_m > V_t` (voltage saturation, i.e. demanded duty > 1).

### 5.4 Battery (first-order Thevenin)

```
V_t = V_oc(SOC) − V_1 − R_0 I
dV_1/dt  = −V_1/(R_1 C_1) + I/C_1
dSOC/dt  = −I / Q_cap
P_bus = V_t I  ⇒  I = 2 P_bus / ( E + sqrt(E² − 4 R_0 P_bus) ),   E = V_oc − V_1
```

The closed form is the low-current (physical) root, written without cancellation so it stays
valid as R_0 → 0. A real solution exists only if `P_bus ≤ E²/(4R_0)`. This is the maximum-power-
transfer limit, an SOC-dependent power constraint for the planner. Discretisation: zero-order
hold on I over each sample interval with the exact RC update
`V_1⁺ = V_1 e^{−Δt/τ} + R_1 (1 − e^{−Δt/τ}) I`, τ = R_1C_1. The OCV curve in the example parameters
is a **generic, unmeasured LiPo shape** and must be replaced by a measured curve (Stage A).

### 5.5 Power balance (tested to 1e-12)

```
P_bus = P_induced + P_axial + P_profile + P_copper + P_noload + P_esc,loss + P_av
P_axial = P_parasitic + P_climb + P_inertial
E_chem = E_bus + ∫ (R_0 I² + V_1 I) dt ≥ E_bus
```

### 5.6 Dimensional check

| Term | Dimensions |
|---|---|
| `2ρA v_i sqrt(·)` | kg m⁻³ · m² · m s⁻¹ · m s⁻¹ = kg m s⁻² = N ✓ |
| `(σC_d0/8) ρ A (ΩR)³` | kg m⁻³ · m² · m³ s⁻³ = kg m² s⁻³ = W ✓ |
| `K_t Ω` | (N m A⁻¹)(s⁻¹) = W A⁻¹ = V ✓ |
| `½ ρ C_DA ‖u‖³` | kg m⁻³ · m² · m³ s⁻³ = W ✓ |
| `I/Q_cap` | A / C = s⁻¹ ✓ |

Scaling tests: hover induced power ∝ ρ^{−1/2} and ∝ m^{3/2} (exact).

`src/energy/energyModelB.m`, `src/propulsion/*`, `src/battery/*`; tests `tests/TestModelB.m`,
`tests/TestBattery.m`, `tests/TestInducedVelocity.m`; independent Python re-implementation
`tests/python_crosscheck/` (agreement < 1e-12 relative on 4 203 samples).

---

## 6. Model C — empirical model (specification, not implemented)

Interpretable, linear-in-parameters regression on measured states, fitted before any
nonlinear learner:

```
P_C = θ_0 + θ_1 T^{3/2} + θ_2 T⃗·u + θ_3 ‖u‖³ + θ_4 T^{3/2} φ(u_t) + θ_5 ‖a‖² + …
```

Fitting: ridge/LASSO with grouped cross-validation (Section 8). Physically motivated features
come first, then generic polynomial features only if grouped-CV error improves.

## 7. Model D — hybrid physics-informed residual (specification, not implemented)

```
P_D(x) = P_B(x; θ_B) + r(φ(x)),     r ~ {ridge polynomial, GP}
```

Candidate features φ: u (air-relative velocity, body-frame components), a, tilt, T,
Ω or motor command, V_t, SOC, payload mass. GP: zero or linear mean, ARD Matérn-5/2 kernel,
hyperparameters by marginal likelihood (`fitrgp`, Statistics and Machine Learning Toolbox,
installed).

**Energy uncertainty needs temporal correlation.** For a trajectory, the predicted energy
variance is `Var[E] = ∫∫ k_post(x(t), x(t')) dt dt'`, the double integral of the GP posterior
covariance, **not** the sum of pointwise variances. The latter underestimates the
uncertainty of integrated energy when residuals are correlated along a flight. Calibration
of the resulting intervals is checked by coverage on held-out flights (Section 8).

Constraint: predicted bus power must stay ≥ P_av. Use a softplus output transform or
truncation, and report which.

## 8. Identification protocol and error metrics

**Splits.** Grouped by entire flight. Hyperparameters are tuned by leave-one-session-out or
leave-one-battery-pack-out CV, with a final untouched test set of flights from a separate
session. Random splits of adjacent time samples are prohibited (leakage through
autocorrelation).

For a flight with measured power P_k and prediction P̂_k at times t_k:

| Metric | Definition |
|---|---|
| MAE | `(1/K) Σ |P̂_k − P_k|` |
| RMSE | `sqrt((1/K) Σ (P̂_k − P_k)²)` |
| Relative integrated-energy error | `e_E = (Ê − E)/E`, `E = ∫P dt` (trapezoid on synchronized samples) |
| Bias | mean of e_E across held-out flights (with bootstrap CI over flights) |
| Interval coverage | fraction of held-out flights whose measured E lies in the nominal (1−α) prediction interval; target ≈ 1−α |

Uncertainty of the *measured* E (sensor calibration, synchronization, sampling) is propagated
as specified in `docs/measurement_uncertainty.md` and reported alongside every e_E.

## 9. Deterministic trajectory optimization (implemented; first solver runs 2026-12-02)

Code: `src/optimization/`. The transcription, objective, constraints and analytic derivatives
were verified without a solver (`tests/TestPlannerTranscription.m`, 14 tests). Optimization
Toolbox was installed on 2026-12-02. `fmincon` solves now run in `tests/TestPlannerSolve.m`
(5 tests) and in experiments exp01 and exp02 (`docs/test_status.md`).

### 9.0 Problem

Rest-to-rest mission from p₀ to p_f (v = a = 0 at both ends), duration t_f fixed or free in
[t_min, t_max] (deadline), constant wind w known to the planner.

```
min  E_model(t_f, p, v, a)/E_ref  +  ε · R,     R = t_f⁵ ∫‖j‖² dt / J_ref
s.t. ṗ = v,  v̇ = a,  ȧ = j                         (exact, see 9.1)
     boundary conditions, safe box, path constraints (9.3), model validity (9.4)
```

E_model ∈ {E_A, E_B} (Models C/D later). E_ref = P_hover·t_f0, where t_f0 is the fixed duration
or the midpoint of the duration bounds. ε = 1e-3 by default. **Reported energies never include
the regularization**: they come from `evaluatePlan`, which re-evaluates Model A and Model B on
dense samples. Objectives `minJerk` (R only) and `minTime` (t_f only) share every constraint.

**The regularizer R is the jerk roughness of the trajectory's shape.** In normalized time
τ = t/t_f the jerk is t_f³·j, so ∫‖d³p/dτ³‖² dτ = t_f⁵ ∫‖j‖² dt. J_ref is the same quantity for
the discrete minimum-jerk trajectory of this mission. For fixed N it does not depend on t_f,
because the discrete minimum-jerk jerk scales exactly as t_f⁻³. So R = 1 for minimum jerk at
every duration (`jerkRegulariserIsTimeScaleInvariant`).

*Correction (2026-12-02).* The first implementation used R = ∫‖j‖² dt / J_ref with J_ref taken
from the **initial guess**. The first real solver runs (exp02) exposed two defects.
(i) In free-t_f solves J_ref was frozen at t_f0 = 11.2 s, while a rest-to-rest jerk integral
grows as t_f⁻⁵. At 2.5 s the "small" regularizer was therefore 1.8, against an energy term of
0.28, and it moved the free-time optimum from about 2.6 s to 4.67 s (+60% energy).
(ii) A warm start changed J_ref. After five warm starts the jerk penalty was 317 times weaker
than in a cold start, so warm- and cold-started solves were different optimization problems.
Restoring the cold-start J_ref under the same warm start reproduced the cold-start energy
(638.71 J vs 638.72 J at 8 s). The present definition equals the old cold-start objective for
fixed t_f, and it depends only on z and the mission (`objectiveIndependentOfInitialGuess`).

### 9.1 Transcription: piecewise-constant jerk, exact integration

Decision vector `z = [P; V; A; J; t_f]` with node states P, V, A ∈ ℝ^{(N+1)×3}, jerk
J ∈ ℝ^{N×3} held constant on each interval, and h = t_f/N. The triple integrator is integrated
**exactly** over each interval, so the dynamics defects are linear in (P, V, A, J) for fixed t_f
and have no discretization error:

```
a_{k+1} = a_k + h j_k
v_{k+1} = v_k + h a_k + h²/2 j_k
p_{k+1} = p_k + h v_k + h²/2 a_k + h³/6 j_k
```

Interval midpoints follow exactly: `a_m = a_k + h/2 j_k`, `v_m = v_k + h/2 a_k + h²/8 j_k`,
`p_m = p_k + h/2 v_k + h²/8 a_k + h³/48 j_k`. Path quantities are evaluated at the 2N+1 nodes
and midpoints. Energy uses composite Simpson quadrature aligned with the jerk breakpoints,
`E ≈ Σ_k (h/6)(P_k + 4P_{k+½} + P_{k+1})`. P is smooth inside each interval and has derivative
kinks only at nodes, so this alignment keeps fourth-order accuracy. Measured: for the 10 m / 6 s
hop at N = 40, quadrature and dense trapezoidal Model B agree to 3e-8 relative.

Deviation from the original specification (trapezoidal → Hermite–Simpson collocation): exact
integration removes the dynamics discretization error entirely. The remaining approximation is
the jerk parametrization and the 2N+1-point enforcement of path constraints.

**Fixed variables** (boundary states, fixed t_f) are passed to the solver as linear equalities
`A_eq z = b_eq`, not as lb = ub.

### 9.2 Closed-form minimum-jerk trajectory (initial guess and baseline)

For fixed t_f the terminal state is linear in the jerk sequence, `x_N = B j` per axis, with
`B = [h·1ᵀ; h²(N − k + ½); h³((N − k)(N − k + 1)/2 + 1/6)]`. The discrete minimum-jerk
trajectory is the minimum-norm solution `j = Bᵀ(BBᵀ)⁻¹ r` with r = (0, 0, p_f − p₀)
(`minJerkDiscrete.m`). It satisfies the dynamics and boundary conditions to round-off. It is
the global optimum of the `minJerk` objective whenever no path constraint is active. Because
piecewise-constant jerk restricts the continuous problem, its cost is never below the
continuous quintic's `720 d²/t_f⁵`. Measured ratio: 1.0031 at N = 40, decreasing monotonically
in N (tested). It serves both as the default initial guess and as the minimum-jerk baseline, so
that baseline needs no solver.

### 9.3 Path constraints (all methods, all evaluated with Model B physics)

Each constraint is written as c ≤ 0 and scaled to O(1):

| Group | Expression | Scale |
|---|---|---|
| tilt | `cos θ_max · T − T_z` | m g |
| thrust upper / lower | `T − T_max`, `T_min − T` (T_max from Ω_max; T_min = 0.3 m g) | m g |
| motor current | `I_m − I_max` | I_max |
| bus power | `P_B − P_bus,max`, P_bus,max = 0.8·E²/(4R₀) | P_bus,max |
| voltage headroom | `V_m − V_t`, V_t = (E + √(E² − 4R₀P_B))/2 | E |
| no windmilling | `−P_shaft` | hover shaft power |
| model validity | `−g_val` (9.4) | — |
| speed | `‖v‖² − v_max²` | v_max² |
| obstacles (spheres) | `r² − ‖p − c‖²` | r² |
| energy budget (optional) | `E_B − E_budget` | E_budget |

E is the battery's open-circuit voltage at the **reserve** SOC. This makes the voltage and
power limits conservative over the whole flight while the battery state is not yet part of the
NLP. The safe box is enforced as bounds on node positions. Acceleration is limited implicitly
through tilt and thrust.

### 9.4 Model-validity constraint: a smooth inner approximation

Model B flags vortex-ring risk on the set
`F = {−2 < ũ < −0.2  and  r < 1}`, with ũ = u_n/v_h and r = (u_t/v_h)². The planner requires
`g_val ≥ 0`, where

```
g_val = ũ − u_min − δ + s·σ(k(r − r_c)),   σ(x) = 1/(1 + e^{−x})
u_min = −0.2,  δ = 0.02,  s = 1.8,  k = 10,  r_c = 1.25² = 1.5625
```

*Claim:* g_val ≥ 0 ⇒ the point is not in F. *Proof:* if r ≥ 1 the point is outside F by
definition. If r < 1, then σ(k(r − r_c)) < σ(10(1 − 1.5625)) = σ(−5.625) = 3.59·10⁻³, so g_val ≥ 0
implies ũ ≥ −0.2 + 0.02 − 1.8·3.59·10⁻³ = −0.1865 > −0.2, which is outside F. ∎

Because σ < 1, g_val ≥ 0 also implies ũ ≥ −1.98. The windmill-brake branch (ũ ≤ −2) is
therefore excluded too, as is negative shaft power (9.3). The approximation is conservative:
in a 20 000-point random sweep (`validityConstraintIsInnerApproximation`), **0** accepted points
were VRS-flagged, and 16.0% of the points Model B treats as valid were rejected. The thresholds
themselves are heuristics that still need checking against the literature (`docs/limitations.md`).

### 9.5 Derivatives

All per-point physics (`nodeQuantities.m`) is written to be complex-step safe: no `abs`,
`min`, `max` or branching on complex data, with the edgewise speed entering squared. Exact
first derivatives with respect to each point's (v, a) come from six vectorised complex
evaluations with step 10⁻³⁰ (`nodeGradients.m`). The induced velocity is solved on real data,
then refined by **one Newton step in complex arithmetic**. Starting from the converged real
root, this step returns the implicit-function derivative `∂v_i/∂z = −(∂F/∂z)/(∂F/∂v_i)` exactly
to first order. `pointJacobian.m` applies the chain rule through the midpoint formulas,
including ∂/∂t_f. Objective gradients and all constraint Jacobians (sparse, analytic) were
checked against central finite differences on a perturbed free-t_f problem with wind,
obstacles and an energy budget. Largest relative error: 5.7·10⁻¹⁰.

### 9.6 Solver and claims

`planTrajectory.m`: `fmincon` interior-point with analytic gradients and a BFGS Hessian
approximation (Optimization Toolbox 25.2, R2025b). Solves have run since 2026-12-02 (exp01,
exp02, `TestPlannerSolve`). **Not yet executed:** SQP comparison, multi-start statistics, ε
sensitivity. Solutions are local optima of a nonconvex NLP; no global optimality is claimed.

**Baselines on equal footing** (same endpoints, limits, evaluator and, in flight, controller):
minimum jerk (closed form, 9.2); minimum time; energy-optimal with Model A and with Model B; and
energy-optimal with Model B without the validity constraint (to measure what the constraint
costs and what the unconstrained optimizer exploits). Still to implement: straight line at
constant speed, best constant speed, minimum snap, Model D. Methods with different durations
are compared on an energy–time Pareto front (`experiments/exp02_pareto_runtime.m`).

## 10. Simulation-to-reality error decomposition and validation-model independence

For a planned trajectory x_plan, executed trajectory x_exec (from motion capture), and measured
energy E_meas:

```
E_meas − Ê(x_plan)  =  [E_meas − Ê(x_exec)]  +  [Ê(x_exec) − Ê(x_plan)]
   sim-to-real error      model error            tracking-induced error
```

This separates "the energy model is wrong" from "the controller did not fly the plan", which
is required to interpret RQ3/RQ4 results.

**Independence of the validation model.** The Simulink/Simscape 6-DOF model must not reuse
Model B's equations. It differs in structure: rotational dynamics and a flight controller,
per-rotor thrust and torque from propeller data tables or Simscape propeller blocks, motor
electrical dynamics, and a Simscape Battery or table-based cell model. Its parameters are
sourced separately (datasheets and bench data). Agreement between planner and validation
model therefore tests the planner's simplifications rather than confirming its assumptions.

## 11. Uncertainty-aware extension (P3, method to be selected)

To be selected after the literature review (`docs/literature_review.md`). Candidates under
evaluation: a Gaussian chance constraint on integrated energy using the GP posterior
(`μ_E + z_{1−δ} σ_E ≤ E_available − E_reserve`), and a sample-average CVaR of terminal SOC over
scenarios of wind error, mass, R_0, and initial SOC. Results will report both expected
energy and empirical reserve-violation probability. Perfect-information (oracle wind)
results will be kept separate from forecast-information results.
