function prob = buildPlannerProblem(mission, p, opts)
%BUILDPLANNERPROBLEM Direct-transcription NLP for rest-to-rest multirotor trajectory planning.
%
%   prob = buildPlannerProblem(mission, p, opts)
%
%   mission struct:
%     p0, pf      1-by-3 start/goal positions [m] (rest-to-rest: v = a = 0 at both ends)
%     tf          fixed duration [s]            -- or --
%     tfBounds    [tfMin tfMax] free duration [s]
%     w           1-by-3 constant wind [m/s]  (default zero; the planner's wind INFORMATION)
%     box         struct with lb, ub (1-by-3) position bounds at nodes (optional)
%     obstacles   struct array with fields c (1-by-3) and r (scalar): spherical
%                 keep-out regions enforced at nodes and interval midpoints (optional)
%   opts struct (all optional):
%     objective   'energyB' (default) | 'energyA' | 'minJerk' | 'minTime'
%     N           number of intervals (default 40)
%     limits      overrides for defaultPlannerLimits (e.g. struct('validity', struct('enabled', false)))
%     epsJerk     jerk regularisation weight for energy objectives (default 1e-3, relative)
%     initial     struct with fields P, V, A, J, tf (warm start) -- default:
%                 exact discrete minimum-jerk trajectory (minJerkDiscrete)
%
%   Transcription (docs/mathematical_formulation.md Sec. 9):
%     decision z = [P(:); V(:); A(:); J(:); tf], P,V,A: (N+1)-by-3 node states,
%     J: N-by-3 piecewise-constant jerk, uniform step h = tf/N.
%     Exact triple-integrator update per interval (defects in plannerConstraints):
%       a+ = a + h j,  v+ = v + h a + h^2/2 j,  p+ = p + h v + h^2/2 a + h^3/6 j
%     Path quantities are evaluated at the N+1 nodes and N interval midpoints;
%     energy uses Simpson's rule on those 2N+1 points.

if nargin < 3, opts = struct(); end
d = @(f, v) getDefault(opts, f, v);

N = d('N', 40);
prob.N = N;
prob.objective = d('objective', 'energyB');
assert(ismember(prob.objective, {'energyA', 'energyB', 'minJerk', 'minTime'}), ...
    'eou:planner:objective', 'Unknown objective %s', prob.objective);
prob.p   = p;
prob.lim = defaultPlannerLimits(p, d('limits', struct()));
if isfield(p, 'modelA'), prob.pa = p.modelA; else, prob.pa = modelAParamsFromModelB(p); end
prob.w = zeros(1, 3);
if isfield(mission, 'w') && ~isempty(mission.w), prob.w = mission.w(:)'; end
prob.mission = mission;
prob.obstacles = struct('c', {}, 'r', {});
if isfield(mission, 'obstacles'), prob.obstacles = mission.obstacles; end

% ---------------------------------------------------------------- indexing
nN = N + 1;
idx.p  = reshape(1:3*nN, nN, 3);
idx.v  = 3*nN + idx.p;
idx.a  = 6*nN + idx.p;
idx.j  = 9*nN + reshape(1:3*N, N, 3);
idx.tf = 9*nN + 3*N + 1;
prob.idx = idx;
prob.nz  = idx.tf;

% ------------------------------------------------------------------ bounds
lb = -inf(prob.nz, 1); ub = inf(prob.nz, 1);
p0 = mission.p0(:)'; pf = mission.pf(:)';
lb(idx.p(1, :)) = p0;     ub(idx.p(1, :)) = p0;
lb(idx.p(end, :)) = pf;   ub(idx.p(end, :)) = pf;
lb([idx.v(1, :), idx.v(end, :), idx.a(1, :), idx.a(end, :)]) = 0;
ub([idx.v(1, :), idx.v(end, :), idx.a(1, :), idx.a(end, :)]) = 0;
if isfield(mission, 'box') && ~isempty(mission.box)
    for c = 1:3
        lb(idx.p(2:end-1, c)) = mission.box.lb(c);
        ub(idx.p(2:end-1, c)) = mission.box.ub(c);
    end
end
if isfield(mission, 'tf') && ~isempty(mission.tf)
    lb(idx.tf) = mission.tf; ub(idx.tf) = mission.tf; tf0 = mission.tf;
else
    lb(idx.tf) = mission.tfBounds(1); ub(idx.tf) = mission.tfBounds(2);
    tf0 = mean(mission.tfBounds);
end
if strcmp(prob.objective, 'minTime')
    assert(lb(idx.tf) < ub(idx.tf), 'eou:planner:minTime', 'minTime needs tfBounds');
end
prob.lb = lb; prob.ub = ub;

% ----------------------------------------------------------- initial guess
init = d('initial', []);
if isempty(init)
    init = minJerkDiscrete(p0, pf, tf0, N);   % satisfies defects and boundary conditions exactly
end
prob.z0 = packDecision(init, prob);

% ------------------------------------------------------------------ scaling
hover = nodeQuantities(zeros(1,3), zeros(1,3), prob.w * 0, p, prob.pa, prob.lim);
prob.Phover = hover.PB;
prob.Pref_rotor = hover.Psh;
prob.Eref = hover.PB * tf0;
% Jerk normalisation: the minimum-jerk ROUGHNESS tf^5 * int |j|^2 dt of this
% mission. For fixed N it does not depend on tf (the discrete minimum-jerk
% jerk scales as tf^-3), and it never depends on the initial guess, so warm
% starts and free-time solves optimise the same objective (see
% plannerObjective and docs/mathematical_formulation.md 9.0).
mj1 = minJerkDiscrete(p0, pf, 1, N);
prob.Jref = max(sum(mj1.J(:).^2) / N, eps);
prob.tref = tf0;
prob.epsJ = d('epsJerk', 1e-3);
end

% ======================================================================
function z = packDecision(s, prob)
z = zeros(prob.nz, 1);
z(prob.idx.p(:)) = s.P(:); z(prob.idx.v(:)) = s.V(:);
z(prob.idx.a(:)) = s.A(:); z(prob.idx.j(:)) = s.J(:);
z(prob.idx.tf)   = s.tf;
end

function v = getDefault(s, f, v)
if isfield(s, f) && ~isempty(s.(f)), v = s.(f); end
end
