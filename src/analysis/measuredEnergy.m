function [E, info] = measuredEnergy(t, V, I, calib)
%MEASUREDENERGY Battery-terminal energy from logged voltage and current samples.
%
%   [E, info] = measuredEnergy(t, V, I)
%   [E, info] = measuredEnergy(t, V, I, calib)
%
%   t  N-by-1 sample times [s] (need not be uniform; must be increasing)
%   V  N-by-1 raw voltage reading [V];  I  N-by-1 raw current reading [A]
%   calib  optional struct applying a linear calibration
%            V_true = gainV * V + offsetV,   I_true = gainI * I + offsetI
%          (defaults: gain 1, offset 0)
%
%   E = trapz(t, V_true .* I_true)  [J]
%   info.charge_Ah, info.duration, info.maxGap (largest sampling gap [s]),
%   info.nonIncreasing (count of non-increasing time stamps, which are rejected).

if nargin < 4, calib = struct(); end
gV = getf(calib, 'gainV', 1); oV = getf(calib, 'offsetV', 0);
gI = getf(calib, 'gainI', 1); oI = getf(calib, 'offsetI', 0);

t = t(:); V = V(:); I = I(:);
bad = [false; diff(t) <= 0];
info.nonIncreasing = nnz(bad);
t = t(~bad); V = V(~bad); I = I(~bad);

Vc = gV .* V + oV;
Ic = gI .* I + oI;
E  = trapz(t, Vc .* Ic);

info.charge_Ah = trapz(t, Ic) / 3600;
info.duration  = t(end) - t(1);
info.maxGap    = max(diff(t));
end

function v = getf(s, f, d)
if isfield(s, f), v = s.(f); else, v = d; end
end
