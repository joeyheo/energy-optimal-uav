#!/usr/bin/env python3
"""Independent re-implementation of Model B for cross-checking the MATLAB code.

Written from docs/mathematical_formulation.md (Sections 2-5), NOT by translating
the MATLAB source. Deliberate differences from the MATLAB implementation:
  * induced velocity: scipy.optimize.brentq on a scalar residual (MATLAB uses a
    vectorised bracketed Newton iteration);
  * battery current: numpy quadratic roots (MATLAB uses the cancellation-free form);
  * per-sample loop structure.
Agreement therefore tests for transcription errors, not for modelling errors:
both implementations share the same equations and the same parameters.

Usage (from the repository root, after running export_reference_cases in MATLAB):
    python3 -I tests/python_crosscheck/crosscheck_model_b.py results/crosscheck
Exit status 0 if every compared quantity agrees within tolerance.
"""
import csv
import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

RTOL = 1e-8


def induced_velocity(Tr, un, ut, rho, A):
    vh2 = Tr / (2.0 * rho * A)
    f = lambda v: v * math.hypot(ut, un + v) - vh2
    hi = -un / 2.0 + math.sqrt(un * un / 4.0 + vh2)
    if f(hi) == 0.0:
        return hi
    return brentq(f, 0.0, hi, xtol=1e-14, rtol=np.float64(1e-14), maxiter=500)


def model_b_sample(v, a, w, p):
    m, g, rho = p["vehicle"]["mass"], p["env"]["g"], p["env"]["rho"]
    N = p["vehicle"]["nRotors"]
    R = p["rotor"]["radius"]
    A = math.pi * R * R
    u = v - w
    drag = -0.5 * rho * p["aero"]["CdA"] * np.linalg.norm(u) * u
    T_vec = m * (a + np.array([0.0, 0.0, g])) - drag
    T = np.linalg.norm(T_vec)
    n = T_vec / T
    un = float(u @ n)
    ut = float(np.linalg.norm(u - un * n))
    Tr = T / N
    vi = induced_velocity(Tr, un, ut, rho, A)
    Omega = math.sqrt(Tr / (p["rotor"]["CT"] * rho * A)) / R
    mu = ut / (Omega * R)
    P_ind = N * p["rotor"]["kappa"] * Tr * vi
    P_ax = N * Tr * un
    P_prof = N * (p["rotor"]["solidity"] * p["rotor"]["Cd0"] / 8.0) * rho * A * (Omega * R) ** 3 \
        * (1.0 + p["rotor"]["Kmu"] * mu * mu)
    P_shaft = P_ind + P_ax + P_prof
    Q = P_shaft / N / Omega
    Kt, Rm, I0 = p["motor"]["Kt"], p["motor"]["Rm"], p["motor"]["I0"]
    I_m = Q / Kt + I0
    V_m = Rm * I_m + Kt * Omega
    P_bus = N * V_m * I_m / p["esc"]["eta"] + p["avionics"]["P"]
    return dict(vi=vi, Omega=Omega, P_induced=P_ind, P_profile=P_prof,
                P_axial=P_ax, P_shaft=P_shaft, P_bus=P_bus)


def ocv_pack(soc, p):
    from scipy.interpolate import PchipInterpolator
    b = p["battery"]
    f = PchipInterpolator(np.asarray(b["ocvSoc"], float), np.asarray(b["ocvCell"], float))
    return b["nSeries"] * float(f(min(1.0, max(0.0, soc))))


def battery(t, P_bus, p, soc0):
    b = p["battery"]
    R0, R1, C1 = b["R0"], b["R1"], b["C1"]
    Qc = 3600.0 * b["capacityAh"]
    soc, V1 = soc0, 0.0
    out_I, out_Vt, out_soc = [], [], []
    for k in range(len(t)):
        E = ocv_pack(soc, p) - V1
        roots = np.roots([R0, -E, P_bus[k]])          # R0 I^2 - E I + P = 0
        I = float(np.min(roots.real))                 # physical (low-current) root
        out_I.append(I); out_Vt.append(E - R0 * I); out_soc.append(soc)
        if k + 1 < len(t):
            dt = t[k + 1] - t[k]
            d = math.exp(-dt / (R1 * C1))
            V1 = V1 * d + R1 * (1.0 - d) * I
            soc -= I * dt / Qc
    return np.array(out_I), np.array(out_Vt), np.array(out_soc)


def compare(ref, new):
    scale = max(np.max(np.abs(ref)), 1e-12)
    err = np.max(np.abs(ref - new)) / scale
    return err


def main(folder):
    folder = Path(folder)
    p = json.loads((folder / "params.json").read_text())
    report, ok = {}, True
    for csv_path in sorted(folder.glob("*.csv")):
        rows = list(csv.DictReader(csv_path.open()))
        col = lambda k: np.array([float(r[k]) for r in rows])
        t = col("t")
        V = np.column_stack([col("vx"), col("vy"), col("vz")])
        Acc = np.column_stack([col("ax"), col("ay"), col("az")])
        W = np.column_stack([col("wx"), col("wy"), col("wz")])
        samples = [model_b_sample(V[i], Acc[i], W[i], p) for i in range(len(t))]
        py = {k: np.array([s[k] for s in samples]) for k in samples[0]}
        I, Vt, soc = battery(t, py["P_bus"], p, soc0=float(col("soc")[0]))
        py.update(I_batt=I, Vt=Vt, soc=soc)
        errs = {k: compare(col(k), py[k]) for k in
                ["vi", "Omega", "P_induced", "P_profile", "P_axial", "P_shaft", "P_bus", "I_batt", "Vt", "soc"]}
        E_ref = np.trapezoid(col("P_bus"), t)
        E_py = np.trapezoid(py["P_bus"], t)
        errs["E_bus"] = abs(E_ref - E_py) / abs(E_ref)
        case_ok = all(e < RTOL for e in errs.values())
        ok &= case_ok
        report[csv_path.stem] = {"max_rel_error": errs, "pass": case_ok, "n_samples": len(t)}
        worst = max(errs, key=lambda k: errs[k])
        print(f"{csv_path.stem:20s} n={len(t):5d}  worst={worst:9s} {errs[worst]:.2e}  {'PASS' if case_ok else 'FAIL'}")
    (folder / "crosscheck_report.json").write_text(json.dumps(report, indent=2))
    print("ALL PASS" if ok else "FAILURES PRESENT", f"(tolerance {RTOL:g})")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "results/crosscheck"))
