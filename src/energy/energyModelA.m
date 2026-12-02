function out = energyModelA(traj, p, opts)
%ENERGYMODELA Simplified analytical electrical energy model (Model A).
%
%   out = energyModelA(traj, p)
%   out = energyModelA(traj, p, opts)
%
%   Model A keeps only quantities that can be identified from a hover test
%   and a few steady flights:
%
%     P_A(t) = P_av + (P_h - P_av) * (T/(m g))^(3/2)  +  (Tvec . u) / eta_A
%              \avionics/ \__ hover-calibrated rotor +   \_ axial (drag + climb
%                             drive power, momentum-      + inertial) power via
%                             theory thrust scaling __/   incremental efficiency _/
%
%   with T and Tvec from requiredThrust (drag-aware) and u = v - w.
%   Compared with Model B it omits: induced-velocity reduction in forward
%   flight (translational lift), profile-power growth with advance ratio,
%   rotor-speed-dependent motor losses, and battery dynamics in the power
%   prediction. Model A is the inexpensive baseline of the model hierarchy.
%
%   Parameters: p.modelA.Ph [W], p.modelA.eta [-], p.modelA.Pav [W].
%   If p.modelA is absent they are derived from Model B at hover with
%   modelAParamsFromModelB(p) (illustrative consistency only; experimentally
%   they are identified from data, docs/mathematical_formulation.md Sec. 3).
%
%   opts.battery (default false) also runs simulateBattery on P_A.
%   opts.soc0    (default 1).

if nargin < 3, opts = struct(); end
if ~isfield(opts, 'battery'), opts.battery = false; end
if ~isfield(opts, 'soc0'),    opts.soc0 = 1.0;      end

if isfield(p, 'modelA')
    pa = p.modelA;
else
    pa = modelAParamsFromModelB(p);
end

t = traj.t(:);
w = zeros(1, 3);
if isfield(traj, 'w') && ~isempty(traj.w), w = traj.w; end

m = p.vehicle.mass; g = p.env.g;
thr = requiredThrust(traj.v, traj.a, w, p);

P.rotorDrive = (pa.Ph - pa.Pav) .* (thr.T ./ (m * g)).^1.5;
P.axial      = sum(thr.Tvec .* thr.u, 2) ./ pa.eta;
P.avionics   = pa.Pav * ones(size(t));
P.bus        = P.avionics + P.rotorDrive + P.axial;

fn = fieldnames(P);
for k = 1:numel(fn)
    E.(fn{k}) = trapz(t, P.(fn{k}));
end

out.t = t; out.P = P; out.E = E; out.params = pa; out.thrust = thr;
out.flags.belowFloor = P.bus < pa.Pav;
out.model = 'A';
if opts.battery
    out.battery = simulateBattery(t, P.bus, p, opts.soc0);
end
end
