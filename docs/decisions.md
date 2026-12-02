# Decisions log and open decisions

## Decided (by the AI assistant as defaults; reversible, student to confirm)

| Date | Decision | Rationale |
|---|---|---|
| 2026-12-01 | World frame ENU (z up), body FLU | Matches indoor motion-capture and Crazyflie conventions. Converting to NED for PX4 data is one documented rotation. |
| 2026-12-01 | Primary energy quantity = battery-terminal energy E_bus = ∫V_t I dt | Directly measurable by a power module or shunt at the battery leads; model-independent. |
| 2026-12-01 | Energy models live in `src/energy/` (not in the prompt's tree) | Separates model wrappers (A–D) from component physics (`propulsion/`, `battery/`). |
| 2026-12-01 | Code license MIT; data license CC BY 4.0 | Common permissive choices; student may prefer BSD-3 to match MathWorks examples. |
| 2026-12-01 | Model validity enforced as optimizer constraints (VRS / windmill avoidance) | The demo shows unconstrained optima fall in model-invalid regimes. |
| 2026-12-01 | Transcription: piecewise-constant jerk with exact triple-integrator update (not trapezoidal or Hermite–Simpson collocation) | Removes the dynamics discretization error. Defects are linear for fixed t_f. The closed-form min-jerk solution then becomes available. |
| 2026-12-01 | Energy quadrature: per-interval Simpson on nodes + midpoints | Aligned with the jerk breakpoints where P has kinks. Measured agreement with dense Model B is 3e-8. |
| 2026-12-01 | Derivatives: complex step through per-point physics, plus one complex Newton step for the induced velocity | Exact to round-off, with no hand-derived Jacobian of the induced-velocity root to maintain. FD-checked to 5.7e-10. |
| 2026-12-01 | All methods constrained and scored with Model B physics, and validity ON in the evaluator | Methods then differ only in the objective. Validity violations of the no-validity variant are reported, not hidden. |
| 2026-12-01 | Voltage and power limits use OCV at the reserve SOC | Conservative for the whole flight until SOC is added to the NLP. |
| 2026-12-01 | Fixed boundary values passed to fmincon as linear equalities, not lb = ub | Supported by every fmincon algorithm. Equal-bound handling could not be confirmed without the toolbox docs. |
| 2026-12-02 | Optimization Toolbox installed with MathWorks' `mpm` command-line installer (student's choice after an Add-On Explorer install did not arrive) | Headless install into the existing R2025b Update 3. Installer signature checked before running. |
| 2026-12-02 | Jerk regularizer normalized by shape roughness, t_f⁵∫‖j‖²dt over the minimum-jerk value, instead of by the initial guess's ∫‖j‖²dt | The old definition made warm-started and free-time solves optimize different, duration-biased objectives (formulation 9.0). The new one equals the old cold-start objective at fixed t_f, so exp01 numbers are unchanged. |
| 2026-12-02 | exp02 duration grid refined to 0.1 s over 2.5–3.5 s | The first run showed the energy–time trade-off exists only between t_min = 2.41 s and about 2.6 s. A 0.5 s grid had one point there. Changed after seeing the data, and recorded as such. |
| 2026-12-02 | Experiment altitude floor z ≥ 1.0 m (`cfg.zMin`), start/goal at 1.5 m | Without it, energy-optimal solutions dived through the ground. 1.0 m ≈ 7.9 rotor radii. There, a classical image-method ground-effect estimate (Cheeseman–Bennett, not yet in the verified literature database) suggests about 0.1% thrust change, against about 0.4% at 0.5 m. **Kept at 1.0 m by the student's decision (2026-12-02).** The fixed-duration savings depend on this value. No ceiling is set: the highest point in exp01/exp02 is 2.23 m (exp02, 2.5 s hop, 0.73 m above start); every other run stays within 0.18 m above start. |
| 2026-12-02 | Headline baseline = minimum jerk at its **shortest feasible** duration (bisection on the closed form) | Minimum jerk violates limits or validity at short durations, so comparing to it there is meaningless. Its energy rises with duration, so the shortest feasible duration is its best feasible timing. |

## Open decisions for the student

1. **Install toolboxes** (licensed, not installed): UAV Toolbox, Simscape, Simscape Multibody,
   Simscape Battery (required by the recommended #237 model), and System Identification Toolbox
   (optional). Use MATLAB → Home → Add-Ons, signed in to the MathWorks account, or `mpm`.
   Optimization Toolbox (required for P1) was installed on 2026-12-02.
2. **Confirm the submission deadline time zone** with MathWorks (`docs/competition_requirements.md`).
3. **Experimental platform and lab access**: choose from `hardware/platform_comparison.md`;
   ask Olin labs about motion capture, thrust stand, bench supply, and a calibrated DMM/shunt.
4. **Flight approval**: who signs off indoor flight testing at Olin, and under what safety rules.
5. **Primary research question**: see `docs/research_plan.md` (recommendation pending your review).
6. Confirm author name/affiliation in `CITATION.cff` and `LICENSE`.
7. Whether to make the GitHub repository public now or at submission. A local git repository
   with an initial commit exists (2026-12-02). No remote has been created: the student uploads
   it to GitHub.
