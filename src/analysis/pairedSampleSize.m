function n = pairedSampleSize(delta, sigmaD, alpha, power)
%PAIREDSAMPLESIZE Number of pairs for a two-sided paired t-test.
%
%   n = pairedSampleSize(delta, sigmaD)
%   n = pairedSampleSize(delta, sigmaD, alpha, power)
%
%   delta   smallest paired mean difference worth detecting (e.g. energy saving [J] or [-])
%   sigmaD  standard deviation of the paired differences (from pilot flights)
%   alpha   two-sided significance level (default 0.05)
%   power   1 - beta (default 0.80)
%
%   Smallest integer n >= 2 with power of the noncentral-t test >= target:
%     P( |T| > t_{1-alpha/2, n-1} ),  T ~ nct(n-1, delta*sqrt(n)/sigmaD)
%   Uses tinv / nctcdf (Statistics and Machine Learning Toolbox).
%   Reference value: delta/sigmaD = 0.5, alpha = 0.05, power = 0.8 -> n = 34.

if nargin < 3 || isempty(alpha), alpha = 0.05; end
if nargin < 4 || isempty(power), power = 0.80; end
assert(delta > 0 && sigmaD > 0, 'eou:sampleSize:domain', 'delta and sigmaD must be positive');

d = delta / sigmaD;
for n = 2:100000
    df = n - 1;
    tc = tinv(1 - alpha/2, df);
    nc = d * sqrt(n);
    achieved = (1 - nctcdf(tc, df, nc)) + nctcdf(-tc, df, nc);
    if achieved >= power
        return
    end
end
error('eou:sampleSize:notFound', 'Required n exceeds 100000');
end
