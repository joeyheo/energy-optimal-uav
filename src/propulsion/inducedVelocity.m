function [vi, info] = inducedVelocity(Tr, un, ut, rho, A)
%INDUCEDVELOCITY Rotor induced velocity from Glauert's momentum theory.
%
%   [vi, info] = inducedVelocity(Tr, un, ut, rho, A)
%
%   Solves, element-wise for vi > 0,
%       Tr = 2 rho A vi sqrt( ut^2 + (un + vi)^2 )
%   where
%     Tr  rotor thrust [N] (> 0)
%     un  component of the air-relative vehicle velocity along the thrust
%         axis [m/s]; un > 0 means air flows through the disk in the same
%         direction as the induced flow (climb, or forward flight with the
%         disk tilted into the wind)
%     ut  in-plane (edgewise) air-relative speed [m/s] (>= 0)
%     rho air density [kg/m^3];  A rotor disk area [m^2]
%
%   The root lies in (0, vAxial], where vAxial = -un/2 + sqrt(un^2/4 + vh^2)
%   is the exact solution for ut = 0 and vh = sqrt(Tr/(2 rho A)) is the hover
%   induced velocity. A bracketed Newton iteration (bisection safeguard) is
%   used, so convergence does not depend on the initial guess.
%
%   info.vh         hover induced velocity [m/s]
%   info.iterations Newton iterations used
%   info.residual   max |g(vi) - vh^2| / vh^2
%   info.vrsRisk    logical; true where momentum theory is unreliable
%                   (vortex-ring-state region, heuristic: -2 < un/vh < -0.2
%                   and ut/vh < 1). See docs/mathematical_formulation.md.

Tr = Tr(:); un = un(:); ut = abs(ut(:));
n  = max([numel(Tr), numel(un), numel(ut)]);
Tr = expand(Tr, n); un = expand(un, n); ut = expand(ut, n);
assert(all(Tr > 0), 'eou:inducedVelocity:thrust', 'Rotor thrust must be positive');

vh2 = Tr ./ (2 * rho * A);
vh  = sqrt(vh2);

hi = -un/2 + sqrt(un.^2/4 + vh2);   % g(hi) >= vh^2 (upper bracket)
lo = zeros(n, 1);                    % g(0)  =  0    (lower bracket)
vi = hi;

tol = 1e-12; maxIter = 60; it = 0;
for it = 1:maxIter
    s  = un + vi;
    h  = sqrt(ut.^2 + s.^2);
    f  = vi .* h - vh2;
    if max(abs(f) ./ vh2) < tol
        break
    end
    lo(f < 0) = vi(f < 0);
    hi(f > 0) = vi(f > 0);
    df    = h + vi .* s ./ max(h, eps);
    vNew  = vi - f ./ df;
    bad   = ~(vNew > lo & vNew < hi) | ~isfinite(vNew) | df <= 0;
    vNew(bad) = 0.5 * (lo(bad) + hi(bad));
    vi = vNew;
end

s = un + vi;
info.vh         = vh;
info.iterations = it;
info.residual   = max(abs(vi .* sqrt(ut.^2 + s.^2) - vh2) ./ vh2);
info.vrsRisk    = (un ./ vh > -2) & (un ./ vh < -0.2) & (ut ./ vh < 1);
end

function x = expand(x, n)
if isscalar(x)
    x = repmat(x, n, 1);
end
end
