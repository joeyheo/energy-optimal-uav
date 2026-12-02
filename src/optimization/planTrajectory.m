function sol = planTrajectory(mission, p, opts)
%PLANTRAJECTORY Solve the rest-to-rest planning NLP with fmincon and evaluate the result.
%
%   sol = planTrajectory(mission, p, opts)
%
%   mission, opts: see buildPlannerProblem. Additional opts fields:
%     fmincon   struct of optimoptions name/value overrides (e.g. struct('Display','iter'))
%     nSub      dense samples per interval for the post-hoc evaluation (default 20)
%     solver    function handle with fmincon's signature (default @fmincon;
%               for interface testing only)
%
%   Requires the Optimization Toolbox (fmincon). Gradients of the objective
%   and of all constraints are supplied analytically (complex-step through
%   the per-point physics, exact chain rule through the transcription); they
%   are checked against finite differences in tests/TestPlannerTranscription.m.
%
%   sol fields: z, prob, exitflag, output (fmincon), lambda, solveTime [s],
%   eval (see evaluatePlan), objective.
%
%   The solution is a LOCAL optimum of the transcribed problem from the
%   given initial guess; no global optimality is claimed.

if nargin < 3, opts = struct(); end
useFmincon = ~isfield(opts, 'solver') || isempty(opts.solver);
if useFmincon && ~fminconAvailable()
    error('eou:planner:noFmincon', ['fmincon is unavailable: install and license the ' ...
        'Optimization Toolbox (MATLAB > Home > Add-Ons).']);
end
prob = buildPlannerProblem(mission, p, opts);

settings = {'Algorithm', 'interior-point', ...
    'SpecifyObjectiveGradient', true, ...
    'SpecifyConstraintGradient', true, ...
    'HessianApproximation', 'bfgs', ...
    'MaxIterations', 3000, ...
    'MaxFunctionEvaluations', 1e5, ...
    'OptimalityTolerance', 1e-6, ...
    'ConstraintTolerance', 1e-8, ...
    'StepTolerance', 1e-12, ...
    'Display', 'off'};
if useFmincon
    solver = @fmincon;
    fo = optimoptions('fmincon', settings{:});
else
    % Injected solver with fmincon's calling convention (used by the
    % interface test with a mock); options are passed as a plain struct.
    solver = opts.solver;
    fo = struct(settings{:});
end
if isfield(opts, 'fmincon') && ~isempty(opts.fmincon)
    fn = fieldnames(opts.fmincon);
    for k = 1:numel(fn), fo.(fn{k}) = opts.fmincon.(fn{k}); end
end

% Fixed variables (boundary states, fixed tf) are passed as LINEAR EQUALITIES
% rather than lb == ub, which every fmincon algorithm supports.
fixed = find(prob.lb == prob.ub);
Aeq = sparse(1:numel(fixed), fixed, 1, numel(fixed), prob.nz);
beq = prob.lb(fixed);
lb = prob.lb; ub = prob.ub; lb(fixed) = -inf; ub(fixed) = inf;

objFun = @(z) plannerObjective(z, prob);
conFun = @(z) constraintsOnly(z, prob);
t0 = tic;
[z, fval, exitflag, output, lambda] = solver(objFun, prob.z0, [], [], Aeq, beq, ...
    lb, ub, conFun, fo);
sol.solveTime = toc(t0);

sol.z = z; sol.prob = prob; sol.objective = fval;
sol.exitflag = exitflag; sol.output = output; sol.lambda = lambda;
nSub = 20; if isfield(opts, 'nSub') && ~isempty(opts.nSub), nSub = opts.nSub; end
sol.eval = evaluatePlan(z, prob, nSub);
end

function [c, ceq, gc, gceq] = constraintsOnly(z, prob)
if nargout > 2
    [c, ceq, gc, gceq] = plannerConstraints(z, prob);
else
    [c, ceq] = plannerConstraints(z, prob);
end
end

function tf = fminconAvailable()
tf = ~isempty(which('fmincon'));
if tf
    try
        tf = license('test', 'Optimization_Toolbox') && ...
             ~isempty(ver('optim'));
    catch
        tf = false;
    end
end
end
