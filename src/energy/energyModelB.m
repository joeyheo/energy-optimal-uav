function out = energyModelB(traj, p, opts)
%ENERGYMODELB Physics-based electrical energy model (Model B).
%
%   out = energyModelB(traj, p)
%   out = energyModelB(traj, p, opts)
%
%   traj  struct with fields (world frame ENU, SI):
%           t  N-by-1 time [s], strictly increasing
%           v  N-by-3 inertial velocity [m/s]
%           a  N-by-3 inertial acceleration [m/s^2]
%           w  (optional) N-by-3 or 1-by-3 wind velocity [m/s], default zero
%   p     parameter struct (config/params_example_quad.m)
%   opts  struct, optional fields:
%           battery  logical, simulate the battery ECM (default true)
%           soc0     initial SOC (default 1)
%
%   Power chain (each arrow is a documented loss, no term counted twice):
%     airframe drag + climb + inertial  ->  rotor axial power      (identity, see below)
%     rotor axial + induced + profile   ->  shaft power  P_shaft   (mechanical)
%     shaft + copper + no-load losses   ->  motor input  P_motor   (electrical, AC side avg.)
%     motor input / eta_esc             ->  ESC input    P_esc     (electrical, DC bus)
%     sum(P_esc) + avionics             ->  battery terminal power P_bus  <-- measurable
%     P_bus + R0 I^2 + V1 I             ->  internal source power  P_chem = Voc*I
%
%   Identity used to avoid double counting (u = v - w air-relative velocity):
%     P_axial = Tvec.u = m a.u + m g u_z + 1/2 rho CdA |u|^3
%                        \inertial/ \climb/  \parasitic drag/
%
%   Output struct: time series in out.P (N-by-1 fields), integrated
%   energies in out.E [J], flags in out.flags, raw sub-model outputs in
%   out.thrust / out.rotor / out.motor / out.battery.
%
%   See docs/mathematical_formulation.md, Section 4.

if nargin < 3, opts = struct(); end
if ~isfield(opts, 'battery'), opts.battery = true; end
if ~isfield(opts, 'soc0'),    opts.soc0 = 1.0;     end

t = traj.t(:);
w = zeros(1, 3);
if isfield(traj, 'w') && ~isempty(traj.w), w = traj.w; end

m  = p.vehicle.mass; g = p.env.g; nR = p.vehicle.nRotors;

thr = requiredThrust(traj.v, traj.a, w, p);
rot = rotorAeroPower(thr, p);
mot = motorElectrical(rot.Omega, rot.Qr, p);

P.induced   = rot.P_induced;
P.profile   = rot.P_profile;
P.axial     = rot.P_axial;
P.parasite  = -sum(thr.Faero .* thr.u, 2);
P.climb     = m * g * thr.u(:, 3);
P.inertial  = m * sum(traj.a .* thr.u, 2);
P.shaft     = rot.P_shaft;
P.motorIn   = nR * mot.P_in;
P.copper    = nR * mot.P_copper;
P.noload    = nR * mot.P_noload;
P.escLoss   = nR * mot.P_escLoss;
P.avionics  = p.avionics.P * ones(size(t));
P.bus       = nR * mot.P_escIn + p.avionics.P;

fn = fieldnames(P);
for k = 1:numel(fn)
    E.(fn{k}) = trapz(t, P.(fn{k}));
end

flags.vrsRisk       = rot.vrsRisk;
flags.negativeShaft = rot.negativeShaft;
flags.overspeed     = rot.overspeed;
flags.overcurrent   = mot.overcurrent;

out.t = t; out.P = P; out.E = E; out.flags = flags;
out.thrust = thr; out.rotor = rot; out.motor = mot;
out.model = 'B';

if opts.battery
    b = simulateBattery(t, P.bus, p, opts.soc0);
    out.battery = b;
    out.flags.batteryInfeasible = ~b.feasible;
    out.flags.voltageSaturation = mot.V > b.Vt;   % motor needs more than bus voltage
end

out.valid = ~any(flags.vrsRisk | flags.negativeShaft | flags.overspeed | flags.overcurrent);
if opts.battery
    out.valid = out.valid && all(b.feasible) && ~any(out.flags.voltageSaturation);
end
end
