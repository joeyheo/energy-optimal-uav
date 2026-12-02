function [c, ceq, gc, gceq, info] = plannerConstraints(z, prob)
%PLANNERCONSTRAINTS Nonlinear constraints and analytic Jacobians of the planning NLP.
%
%   [c, ceq, gc, gceq] = plannerConstraints(z, prob)    (fmincon convention:
%   gc is nz-by-numel(c), gceq is nz-by-numel(ceq))
%
%   Equalities: exact triple-integrator defects (3 states x 3 axes x N intervals).
%   Inequalities c <= 0, evaluated at all 2N+1 nodes and midpoints, each
%   scaled to O(1) and computed with the Model B vehicle physics for EVERY
%   objective (fair comparison):
%     tilt     (cos(tiltMax) T - Tz)/(m g)
%     thrust   (T - Tmax)/(m g),  (Tmin - T)/(m g)
%     current  (Im - ImMax)/ImMax
%     power    (PB - PbusMax)/PbusMax
%     voltage  (Vm - Vt)/Ebat          motor voltage below sagged battery voltage
%     shaft    -Psh/Psh_hover          no windmilling
%     validity -gval                   (only if lim.validity.enabled)
%     speed    (|v|^2 - vMax^2)/vMax^2
%     obstacle (r^2 - |p - c|^2)/r^2   per obstacle
%     budget   (E_B - energyBudget)/energyBudget   (scalar, only if finite)
%   info.names lists the constraint group of each row of c.

x = unpackDecision(z, prob);
N = prob.N; idx = prob.idx; h = x.h; lim = prob.lim; p = prob.p;
mg = p.vehicle.mass * p.env.g;

% ------------------------------------------------------------- defects
k = 1:N; kp = 2:N+1;
Dp = x.P(kp,:) - x.P(k,:) - h*x.V(k,:) - h^2/2*x.A(k,:) - h^3/6*x.J;
Dv = x.V(kp,:) - x.V(k,:) - h*x.A(k,:) - h^2/2*x.J;
Da = x.A(kp,:) - x.A(k,:) - h*x.J;
ceq = [Dp(:); Dv(:); Da(:)];

if nargout > 2
    nE = 9*N; I = zeros(nE*6, 1); Jc = I; S = I; n = 0;
    kk = (1:N)';
    for d = 1:3
        rp = (d-1)*N + kk; rv = 3*N + rp; ra = 6*N + rp;
        % position defects
        [I,Jc,S,n] = add(I,Jc,S,n, rp, idx.p(kk+1,d),  1);
        [I,Jc,S,n] = add(I,Jc,S,n, rp, idx.p(kk,d),   -1);
        [I,Jc,S,n] = add(I,Jc,S,n, rp, idx.v(kk,d),   -h);
        [I,Jc,S,n] = add(I,Jc,S,n, rp, idx.a(kk,d),   -h^2/2);
        [I,Jc,S,n] = add(I,Jc,S,n, rp, idx.j(kk,d),   -h^3/6);
        [I,Jc,S,n] = add(I,Jc,S,n, rp, repmat(idx.tf,N,1), -(x.V(kk,d) + h*x.A(kk,d) + h^2/2*x.J(kk,d))/N);
        % velocity defects
        [I,Jc,S,n] = add(I,Jc,S,n, rv, idx.v(kk+1,d),  1);
        [I,Jc,S,n] = add(I,Jc,S,n, rv, idx.v(kk,d),   -1);
        [I,Jc,S,n] = add(I,Jc,S,n, rv, idx.a(kk,d),   -h);
        [I,Jc,S,n] = add(I,Jc,S,n, rv, idx.j(kk,d),   -h^2/2);
        [I,Jc,S,n] = add(I,Jc,S,n, rv, repmat(idx.tf,N,1), -(x.A(kk,d) + h*x.J(kk,d))/N);
        % acceleration defects
        [I,Jc,S,n] = add(I,Jc,S,n, ra, idx.a(kk+1,d),  1);
        [I,Jc,S,n] = add(I,Jc,S,n, ra, idx.a(kk,d),   -1);
        [I,Jc,S,n] = add(I,Jc,S,n, ra, idx.j(kk,d),   -h);
        [I,Jc,S,n] = add(I,Jc,S,n, ra, repmat(idx.tf,N,1), -x.J(kk,d)/N);
    end
    gceq = sparse(I(1:n), Jc(1:n), S(1:n), nE, prob.nz)';
end

% ------------------------------------------------------- path constraints
[q, dv, da] = nodeGradients(x.Vpts, x.Apts, prob.w, p, prob.pa, lim);
M = 2*N + 1; Z = zeros(M, 3);
cosT = cos(lim.tiltMax);

groups = {};
groups(end+1, :) = {'tilt',    (cosT*q.T - q.Tz)/mg,            (cosT*dv.T - dv.Tz)/mg, (cosT*da.T - da.Tz)/mg, Z};
groups(end+1, :) = {'Tmax',    (q.T - lim.Tmax)/mg,             dv.T/mg,                da.T/mg,                Z};
groups(end+1, :) = {'Tmin',    (lim.Tmin - q.T)/mg,            -dv.T/mg,               -da.T/mg,                Z};
groups(end+1, :) = {'current', (q.Im - lim.ImMax)/lim.ImMax,    dv.Im/lim.ImMax,        da.Im/lim.ImMax,        Z};
groups(end+1, :) = {'power',   (q.PB - lim.PbusMax)/lim.PbusMax, dv.PB/lim.PbusMax,     da.PB/lim.PbusMax,      Z};
groups(end+1, :) = {'voltage', (q.Vm - q.Vt)/lim.Ebat,          (dv.Vm - dv.Vt)/lim.Ebat, (da.Vm - da.Vt)/lim.Ebat, Z};
groups(end+1, :) = {'shaft',   -q.Psh/prob.Pref_rotor,          -dv.Psh/prob.Pref_rotor, -da.Psh/prob.Pref_rotor, Z};
if lim.validity.enabled
    groups(end+1, :) = {'validity', -q.gval, -dv.gval, -da.gval, Z};
end
if isfinite(lim.vMax)
    groups(end+1, :) = {'speed', (sum(x.Vpts.^2, 2) - lim.vMax^2)/lim.vMax^2, 2*x.Vpts/lim.vMax^2, Z, Z};
end
for o = 1:numel(prob.obstacles)
    ob = prob.obstacles(o); r2 = ob.r^2; dp = x.Ppts - ob.c(:)';
    groups(end+1, :) = {sprintf('obstacle%d', o), (r2 - sum(dp.^2, 2))/r2, Z, Z, -2*dp/r2}; %#ok<AGROW>
end

c = vertcat(groups{:, 2});
names = repelem(groups(:, 1), cellfun(@numel, groups(:, 2)));
if nargout > 2
    Gs = cell(size(groups, 1), 1);
    for gIdx = 1:size(groups, 1)
        Gs{gIdx} = pointJacobian(groups{gIdx, 3}, groups{gIdx, 4}, groups{gIdx, 5}, x, prob);
    end
    G = vertcat(Gs{:});
end

if isfinite(lim.energyBudget)
    wn = 2*ones(N+1, 1); wn([1 end]) = 1; wq = (h/6) * [wn; 4*ones(N, 1)];
    E = wq' * q.PB;
    c(end+1) = (E - lim.energyBudget) / lim.energyBudget;
    names{end+1} = 'budget';
    if nargout > 2
        gE = wq' * pointJacobian(dv.PB, da.PB, [], x, prob);
        gE(idx.tf) = gE(idx.tf) + E / x.tf;
        G = [G; gE / lim.energyBudget];
    end
end

if nargout > 2
    gc = G';
end
info.names = names;
info.q = q;
end

function [I, Jc, S, n] = add(I, Jc, S, n, r, cidx, s)
m = numel(r);
if isscalar(s), s = s * ones(m, 1); end
I(n+1:n+m) = r; Jc(n+1:n+m) = cidx; S(n+1:n+m) = s; n = n + m;
end
