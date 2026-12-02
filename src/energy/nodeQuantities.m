function q = nodeQuantities(V, A, w, p, pa, lim)
%NODEQUANTITIES Per-point power and vehicle-limit quantities for the trajectory planner.
%
%   q = nodeQuantities(V, A, w, p, pa, lim)
%
%   V, A  M-by-3 velocity and acceleration (world ENU) -- MAY BE COMPLEX:
%         this function is written to be complex-step safe (no abs, min,
%         max, or branch on complex data), so exact first derivatives are
%         obtained as imag(q(x + i*h))/h (see nodeGradients).
%   w     1-by-3 or M-by-3 wind [m/s] (real)
%   p     parameter struct;  pa  Model A parameters (Ph, Pav, eta)
%   lim   planner limits (see defaultPlannerLimits): uses lim.Ebat and lim.validity
%
%   Physics is identical to energyModelB / energyModelA (checked to 1e-12 in
%   tests/TestPlannerTranscription.m). Differences are only in form:
%     * the edgewise speed enters squared (ut2), which keeps every output
%       smooth where ut = 0;
%     * the induced velocity is solved on real data with inducedVelocity and
%       then refined by ONE Newton step in complex arithmetic. From the exact
%       real root this step yields the implicit-function derivative
%       dvi = -(dG/dz)/(dG/dvi) exactly to first order.
%
%   Output fields (M-by-1):
%     PB    Model B battery-terminal power [W]      PA   Model A power [W]
%     T, Tz total thrust and its vertical component [N]
%     Im, Vm  motor current [A] and voltage [V] (per motor)
%     Vt    battery terminal-voltage estimate at internal voltage lim.Ebat [V]
%     Psh   shaft power per rotor [W]
%     gval  validity margin (>= 0 inside the smooth inner approximation of the
%           momentum-theory-valid region; see docs/mathematical_formulation.md 9.1)
%     unvh  u_n/v_h [-];  r2  (u_t/v_h)^2 [-];  Omega  rotor speed [rad/s]

M = size(V, 1);
if size(w, 1) == 1, w = repmat(w, M, 1); end

m = p.vehicle.mass; g = p.env.g; rho = p.env.rho; nR = p.vehicle.nRotors;
R = p.rotor.radius; Ad = pi * R^2;
cD = 0.5 * rho * p.aero.CdA;

% ----------------------------------------------------------- thrust (Sec. 2)
U     = V - w;
uu    = sum(U.^2, 2);
s     = sqrt(uu);
Tvec  = m .* (A + [0 0 g]) + cD .* s .* U;      % = m(a + g e_z) - F_aero
T     = sqrt(sum(Tvec.^2, 2));
Tz    = Tvec(:, 3);
TdotU = sum(Tvec .* U, 2);
un    = TdotU ./ T;
ut2   = uu - un.^2;
ut2   = ut2 - (real(ut2) < 0) .* real(ut2);     % remove round-off negatives, keep imag part

% ------------------------------------------------------ induced velocity (5.1)
Tr  = T ./ nR;
vh2 = Tr ./ (2 * rho * Ad);
vi0 = inducedVelocity(max(real(Tr), 1e-9), real(un), sqrt(real(ut2)), rho, Ad);
hh  = sqrt(ut2 + (un + vi0).^2);
G   = vi0 .* hh - vh2;
dG  = hh + vi0 .* (un + vi0) ./ hh;
vi  = vi0 - G ./ dG;

% ------------------------------------------------------------- rotor (5.2)
OmR   = sqrt(Tr ./ (p.rotor.CT * rho * Ad));     % tip speed Omega*R
Omega = OmR ./ R;
c0    = p.rotor.solidity * p.rotor.Cd0 / 8 * rho * Ad;
Psh   = p.rotor.kappa .* Tr .* vi + Tr .* un + c0 .* (OmR.^3 + p.rotor.Kmu .* ut2 .* OmR);

% ------------------------------------------------------- motor + ESC (5.3)
Im = (Psh ./ Omega) ./ p.motor.Kt + p.motor.I0;
Vm = p.motor.Rm .* Im + p.motor.Kt .* Omega;
PB = nR .* Vm .* Im ./ p.esc.eta + p.avionics.P;

% -------------------------------------------------------------- Model A (4)
PA = pa.Pav + (pa.Ph - pa.Pav) .* (T ./ (m * g)).^1.5 + TdotU ./ pa.eta;

% --------------------------------------------------------- validity margin
vld  = lim.validity;
unvh = un ./ sqrt(vh2);
r2   = ut2 ./ vh2;
sig  = 1 ./ (1 + exp(-vld.k .* (r2 - vld.r2c)));
gval = unvh - vld.unMin - vld.margin + vld.span .* sig;

% ------------------------------------------- battery terminal-voltage estimate
arg = lim.Ebat^2 - 4 * p.battery.R0 .* PB;
flo = 1e-6 * lim.Ebat^2;
arg = arg + (real(arg) < flo) .* (flo - real(arg));   % keep sqrt real outside feasibility
Vt  = (lim.Ebat + sqrt(arg)) / 2;

q = struct('PB', PB, 'PA', PA, 'T', T, 'Tz', Tz, 'Im', Im, 'Vm', Vm, 'Vt', Vt, ...
           'Psh', Psh, 'gval', gval, 'unvh', unvh, 'r2', r2, 'Omega', Omega);
end
