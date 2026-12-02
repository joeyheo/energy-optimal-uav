function r = rotorAeroPower(thr, p)
%ROTORAEROPOWER Aerodynamic shaft power of N identical rotors (momentum theory + blade-element profile power).
%
%   r = rotorAeroPower(thr, p)
%
%   thr is the output of requiredThrust (fields T, nhat, u). Thrust is
%   assumed to be shared equally by p.vehicle.nRotors coplanar rotors whose
%   axes are parallel to the thrust vector (moments and rotor interference
%   neglected -- see docs/limitations.md).
%
%   Per-rotor shaft power (all terms are MECHANICAL power at the shaft):
%     P_shaft = kappa*Tr*vi  +  Tr*un  +  (sigma*Cd0/8)*rho*A*(Omega*R)^3*(1 + Kmu*mu^2)
%               \_induced_/   \axial/   \__________________profile_______________________/
%   The axial term Tr*un is the rotor work against the freestream. Summed
%   over rotors it equals Tvec.u, which is exactly the parasitic-drag power
%   plus climb power plus the rate of change of air-relative kinetic energy.
%   Parasitic power must therefore NOT be added again (no double counting).
%
%   Rotor speed follows from the thrust-coefficient relation
%     Tr = CT*rho*A*(Omega*R)^2,   mu = ut/(Omega*R).
%
%   Output struct r (N-by-1 arrays, totals over all rotors unless noted):
%     Tr, vi, vh, Omega, mu, un, ut      per-rotor quantities
%     Qr                                 per-rotor shaft torque [N m]
%     P_induced, P_axial, P_profile, P_shaft   totals [W]
%     vrsRisk, negativeShaft, overspeed  logical flags

nR  = p.vehicle.nRotors;
R   = p.rotor.radius;
A   = pi * R^2;
rho = p.env.rho;

Tr = thr.T / nR;
un = sum(thr.u .* thr.nhat, 2);
ut = sqrt(max(0, sum(thr.u.^2, 2) - un.^2));

[vi, info] = inducedVelocity(Tr, un, ut, rho, A);

Omega = sqrt(Tr ./ (p.rotor.CT * rho * A)) / R;
tipSpeed = Omega * R;
mu = ut ./ tipSpeed;

Pind_r  = p.rotor.kappa .* Tr .* vi;
Pax_r   = Tr .* un;
Pprof_r = (p.rotor.solidity * p.rotor.Cd0 / 8) * rho * A .* tipSpeed.^3 .* (1 + p.rotor.Kmu .* mu.^2);
Pshaft_r = Pind_r + Pax_r + Pprof_r;

r.Tr = Tr;  r.vi = vi;  r.vh = info.vh;  r.Omega = Omega;  r.mu = mu;
r.un = un;  r.ut = ut;
r.Qr = Pshaft_r ./ Omega;
r.P_induced = nR * Pind_r;
r.P_axial   = nR * Pax_r;
r.P_profile = nR * Pprof_r;
r.P_shaft   = nR * Pshaft_r;
r.vrsRisk       = info.vrsRisk;
r.negativeShaft = Pshaft_r <= 0;
if isfield(p.rotor, 'OmegaMax')
    r.overspeed = Omega > p.rotor.OmegaMax;
else
    r.overspeed = false(size(Omega));
end
r.solverResidual = info.residual;
end
