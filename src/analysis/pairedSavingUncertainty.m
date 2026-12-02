function out = pairedSavingUncertainty(base, opt, unc, nMC, seed)
%PAIREDSAVINGUNCERTAINTY Monte Carlo propagation of sensor calibration uncertainty
%   into the measured energies of a paired (baseline, optimized) flight and their
%   relative saving s = 1 - E_opt / E_base.
%
%   out = pairedSavingUncertainty(base, opt, unc)
%   out = pairedSavingUncertainty(base, opt, unc, nMC, seed)
%
%   base, opt  structs with fields t, V, I (raw logged samples of each flight)
%   unc        struct of 1-sigma calibration uncertainties (residual, after calibration):
%                relGainV, offsetV [V], relGainI, offsetI [A], timeScale (relative clock error)
%              Missing fields are treated as 0.
%   nMC        number of Monte Carlo draws (default 20000);  seed (default 0)
%
%   The SAME calibration error draw is applied to both flights of a pair
%   (same sensor, same session). Consequences, verified in tests:
%     * a pure gain error cancels exactly in s;
%     * a current offset b changes the energies by about b * mean(V) * duration
%       and does NOT cancel when the two flights differ in duration or voltage.
%
%   out.E_base, out.E_opt, out.saving   nominal values
%   out.sd_E_base, out.sd_E_opt, out.sd_saving   Monte Carlo standard deviations
%   out.ci95_saving                      2.5/97.5 percentiles of s

if nargin < 4 || isempty(nMC), nMC = 20000; end
if nargin < 5 || isempty(seed), seed = 0; end
f = @(n) getf(unc, n);

Eb = measuredEnergy(base.t, base.V, base.I);
Eo = measuredEnergy(opt.t,  opt.V,  opt.I);

% Sufficient statistics: E = s * (gV gI SVI + gV oI SV + oV gI SI + oV oI ST)
[SVIb, SVb, SIb, STb] = moments(base);
[SVIo, SVo, SIo, STo] = moments(opt);

rs = RandStream('mt19937ar', 'Seed', seed);
gV = 1 + f('relGainV') * randn(rs, nMC, 1);
oV =      f('offsetV') * randn(rs, nMC, 1);
gI = 1 + f('relGainI') * randn(rs, nMC, 1);
oI =      f('offsetI') * randn(rs, nMC, 1);
ts = 1 + f('timeScale') * randn(rs, nMC, 1);

EbMC = ts .* (gV.*gI*SVIb + gV.*oI*SVb + oV.*gI*SIb + oV.*oI*STb);
EoMC = ts .* (gV.*gI*SVIo + gV.*oI*SVo + oV.*gI*SIo + oV.*oI*STo);
sMC  = 1 - EoMC ./ EbMC;

out.E_base = Eb; out.E_opt = Eo; out.saving = 1 - Eo/Eb;
out.sd_E_base = std(EbMC); out.sd_E_opt = std(EoMC); out.sd_saving = std(sMC);
out.ci95_saving = prctile(sMC, [2.5 97.5]);
end

function [SVI, SV, SI, ST] = moments(fl)
t = fl.t(:); V = fl.V(:); I = fl.I(:);
SVI = trapz(t, V.*I); SV = trapz(t, V); SI = trapz(t, I); ST = t(end) - t(1);
end

function v = getf(s, n)
if isfield(s, n), v = s.(n); else, v = 0; end
end
