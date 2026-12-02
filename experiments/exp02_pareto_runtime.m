function R = exp02_pareto_runtime(cfg)
%EXP02_PARETO_RUNTIME Energy-time Pareto front, free-time optimum and mesh/runtime study.
%
%   R = exp02_pareto_runtime()        % requires the Optimization Toolbox
%   R = exp02_pareto_runtime(cfg)
%
%   For a rest-to-rest hop of fixed distance:
%     1. minimum feasible duration t_min (objective minTime, all limits, validity ON);
%     2. fixed-duration energy-optimal solves (Model B, validity ON) on a grid
%        tf >= t_min, warm-started along the grid, plus the closed-form
%        minimum-jerk trajectory at every tf;
%     3. the Pareto front {(tf, E)}: points not dominated in both time and energy;
%     4. a FREE-time energy-optimal solve, which must agree with the minimum of
%        the grid (internal consistency check of the tf gradient);
%     5. mesh refinement N in cfg.Ns at cfg.tfMesh: energy change vs the finest
%        mesh, solve time, iterations (runtime evidence for the report).
%
%   SIMULATION ONLY, ILLUSTRATIVE UNMEASURED PARAMETERS.
%   Outputs: <outDir>/exp02_pareto.csv, exp02_mesh.csv, exp02_summary.json;
%            <figDir>/exp02_pareto.{png,pdf}
%
%   cfg (optional): distance (10), altitude (1.5), tfGrid ([2.5:0.1:3.5, 4:0.5:12]; 0.1 s
%   steps where the energy-time trade-off lies, found in the first run), zMin (1.0, altitude
%   floor at nodes), tfMax (20),
%   N (40), Ns ([20 40 80]), tfMesh (6), outDir, figDir,
%   solver (fmincon-signature handle: SMOKE TESTS ONLY, outputs stamped MOCK).

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'config')); addpath(genpath(fullfile(root, 'src')));
if nargin < 1, cfg = struct(); end
cfg = withDefaults(cfg, struct('distance', 10, 'altitude', 1.5, 'zMin', 1.0, 'tfGrid', [2.5:0.1:3.5, 4:0.5:12], 'tfMax', 20, ...
    'N', 40, 'Ns', [20 40 80], 'tfMesh', 6, 'outDir', fullfile(root, 'results', 'exp02'), ...
    'figDir', fullfile(root, 'figures'), 'solver', []));
isMock = ~isempty(cfg.solver);
if isMock && (startsWith(cfg.outDir, root) || startsWith(cfg.figDir, root))
    error('eou:exp:mockOutput', 'Mock-solver runs must not write inside the repository.');
end
if ~isfolder(cfg.outDir), mkdir(cfg.outDir); end

p = params_example_quad(); validateParams(p);
S = plotStyle();
label = {'Simulation, illustrative unmeasured parameters (not a real aircraft)', ...
    sprintf('Start/goal altitude %g m, altitude floor %g m', cfg.altitude, cfg.zMin)};
if isMock, label = [{'MOCK SOLVER SMOKE TEST: NOT RESULTS'}, label]; end
p0 = [0 0 cfg.altitude]; pf = [cfg.distance 0 cfg.altitude];
box = struct('lb', [-inf -inf cfg.zMin], 'ub', inf(1, 3));   % altitude floor (see exp01)
base = struct('N', cfg.N, 'solver', cfg.solver);

% ------------------------------------------------------------ 1. minimum time
o = base; o.objective = 'minTime';
mt = planTrajectory(struct('p0', p0, 'pf', pf, 'tfBounds', [0.5 cfg.tfMax], 'box', box), p, o);
tmin = mt.eval.tf;
fprintf('t_min = %.4f s (exitflag %d, max violation %.2e)\n', tmin, mt.exitflag, mt.eval.maxViolation);

% ------------------------------------------------------------ 2. duration sweep
tfs = cfg.tfGrid(cfg.tfGrid >= tmin);
n = numel(tfs);
EBopt = nan(n, 1); EBmj = nan(n, 1); viol = nan(n, 1); validOpt = false(n, 1); validMJ = false(n, 1);
flag = nan(n, 1); tsol = nan(n, 1); warm = []; climb = nan(n, 1); vpk = nan(n, 1); zLow = nan(n, 1);
for i = 1:n
    mission = struct('p0', p0, 'pf', pf, 'tf', tfs(i), 'box', box);
    o = base; o.objective = 'energyB';
    if ~isempty(warm), warm.tf = tfs(i); o.initial = warm; end
    sol = planTrajectory(mission, p, o);
    x = unpackDecision(sol.z, sol.prob);
    if sol.exitflag > 0, warm = struct('P', x.P, 'V', x.V, 'A', x.A, 'J', x.J, 'tf', x.tf); end
    mjProb = buildPlannerProblem(mission, p, struct('N', cfg.N, 'objective', 'energyB'));
    mj = evaluatePlan(mjProb.z0, mjProb);                % closed-form minimum jerk, same evaluator
    climb(i) = max(sol.eval.traj.p(:, 3)) - cfg.altitude;
    zLow(i) = min(sol.eval.traj.p(:, 3));
    vpk(i) = max(vecnorm(sol.eval.traj.v, 2, 2));
    EBopt(i) = sol.eval.EB; viol(i) = sol.eval.maxViolation; validOpt(i) = sol.eval.denseValid;
    EBmj(i) = mj.EB; validMJ(i) = mj.denseValid && mj.maxViolation <= 1e-6;
    flag(i) = sol.exitflag; tsol(i) = sol.solveTime;
end
feasibleOpt = validOpt & viol <= 1e-6 & flag > 0;

% ------------------------------------------------------------ 3. Pareto front
pareto = false(n, 1); best = inf;
for i = 1:n                                  % tfs is increasing
    if feasibleOpt(i) && EBopt(i) < best, pareto(i) = true; best = EBopt(i); end
end

% ------------------------------------------------------------ 3b. shortest feasible minimum jerk
% Minimum jerk violates limits or the validity region at short durations, so
% comparing against it there is meaningless. The fair fixed-shape baseline is
% minimum jerk at its shortest FEASIBLE duration (closed form, no solver):
% bisection between the last infeasible and the first feasible grid duration.
% Assumes feasibility is monotone in t_f inside that one bracket.
tMJ = NaN; EBtMJ = NaN; iF = find(validMJ, 1);
if ~isempty(iF) && all(validMJ(iF:end))
    hi = tfs(iF);
    if iF > 1, lo = tfs(iF - 1); else, lo = tmin; end
    if mjCheck(p0, pf, lo, p, cfg.N), hi = lo; end
    while hi - lo > 1e-3
        mid = (lo + hi) / 2;
        if mjCheck(p0, pf, mid, p, cfg.N), hi = mid; else, lo = mid; end
    end
    tMJ = hi; [~, EBtMJ] = mjCheck(p0, pf, hi, p, cfg.N);
end

% ------------------------------------------------------------ 4. free-time optimum
o = base; o.objective = 'energyB';
ft = planTrajectory(struct('p0', p0, 'pf', pf, 'tfBounds', [max(tmin, 0.5) cfg.tfMax], 'box', box), p, o);
[gridMin, iMin] = min(EBopt(feasibleOpt)); tg = tfs(feasibleOpt);
consistency = struct('freeTime_tf_s', ft.eval.tf, 'freeTime_EB_J', ft.eval.EB, ...
    'gridBest_tf_s', tg(iMin), 'gridBest_EB_J', gridMin, ...
    'freeTimeMinusGrid_pct', 100 * (ft.eval.EB / gridMin - 1), ...
    'freeTimeNotWorseThanGrid', ft.eval.EB <= gridMin * (1 + 1e-6));
ftFeasible = ft.exitflag > 0 && ft.eval.denseValid && ft.eval.maxViolation <= 1e-6;
headline = struct('energyOptimal_freeTime_tf_s', ft.eval.tf, 'energyOptimal_freeTime_EB_J', ft.eval.EB, ...
    'energyOptimal_freeTime_feasible', ftFeasible, ...
    'energyOptimal_freeTime_climbAboveStart_m', max(ft.eval.traj.p(:, 3)) - cfg.altitude, ...
    'energyOptimal_freeTime_minAltitude_m', min(ft.eval.traj.p(:, 3)), ...
    'energyOptimal_freeTime_peakSpeed_mps', max(vecnorm(ft.eval.traj.v, 2, 2)), ...
    'minJerk_shortestFeasible_tf_s', tMJ, ...
    'minJerk_shortestFeasible_EB_J', EBtMJ, 'minJerk_feasibleGridMin_EB_J', min(EBmj(validMJ)), ...
    'saving_vs_shortestFeasibleMinJerk_pct', 100 * (1 - ft.eval.EB / EBtMJ));

% ------------------------------------------------------------ 5. mesh / runtime
Ns = cfg.Ns(:); m = numel(Ns);
EBm = nan(m, 1); tm = nan(m, 1); it = nan(m, 1); fc = nan(m, 1); ef = nan(m, 1); qe = nan(m, 1);
for k = 1:m
    o = base; o.objective = 'energyB'; o.N = Ns(k);
    sol = planTrajectory(struct('p0', p0, 'pf', pf, 'tf', cfg.tfMesh, 'box', box), p, o);
    EBm(k) = sol.eval.EB; tm(k) = sol.solveTime; ef(k) = sol.exitflag; qe(k) = sol.eval.quadRelErr;
    it(k) = getf(sol.output, 'iterations', NaN); fc(k) = getf(sol.output, 'funcCount', NaN);
end
Mesh = table(Ns, EBm, 100 * (EBm / EBm(end) - 1), qe, tm, it, fc, ef, 'VariableNames', ...
    {'N', 'EB_J', 'relChangeVsFinest_pct', 'quadRelErr', 'solveTime_s', 'iterations', 'funcCount', 'exitflag'});
writetable(Mesh, fullfile(cfg.outDir, 'exp02_mesh.csv'));

Par = table(tfs(:), EBopt, EBmj, 100 * (1 - EBopt ./ EBmj), feasibleOpt, validMJ, pareto, viol, flag, tsol, ...
    climb, zLow, vpk, 'VariableNames', {'tf_s', 'EB_energyOptimal_J', 'EB_minJerk_J', 'saving_pct', ...
    'energyOptimalFeasible', 'minJerkFeasible', 'onParetoFront', 'maxViolation', 'exitflag', 'solveTime_s', ...
    'climbAboveStart_m', 'minAltitude_m', 'peakSpeed_mps'});
writetable(Par, fullfile(cfg.outDir, 'exp02_pareto.csv'));

% ------------------------------------------------------------ figure
% Top: full duration range. Bottom: detail near t_min, where the trade-off is.
f = S.newFigure(16, 17); tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
zoomHi = 5; axs = gobjects(2, 1);
for k = 1:2
    ax = nexttile(tl); hold(ax, 'on'); axs(k) = ax;
    plot(ax, tfs, EBmj, ':', 'Color', S.c{2}, 'LineWidth', 1.5, 'HandleVisibility', 'off');
    mjF = EBmj; mjF(~validMJ) = NaN;
    plot(ax, tfs, mjF, '-', 'Color', S.c{2}, 'LineWidth', 2, 'DisplayName', 'Minimum jerk');
    plot(ax, tfs(~validMJ), EBmj(~validMJ), 'o', 'MarkerSize', 5, 'MarkerFaceColor', 'w', ...
        'MarkerEdgeColor', S.c{2}, 'LineWidth', 1.2, 'DisplayName', 'Minimum jerk, infeasible (limit or validity)');
    plot(ax, tfs, EBopt, '-', 'Color', S.c{1}, 'LineWidth', 2, 'DisplayName', 'Energy-optimal (Model B)');
    if any(~feasibleOpt)
        plot(ax, tfs(~feasibleOpt), EBopt(~feasibleOpt), 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', S.c{1}, 'LineWidth', 1.5, 'DisplayName', 'Energy-optimal: solver failed or infeasible');
    end
    plot(ax, tfs(pareto), EBopt(pareto), 'o', 'MarkerSize', 7, 'MarkerFaceColor', S.c{1}, ...
        'MarkerEdgeColor', 'w', 'LineWidth', 1.5, 'DisplayName', 'Pareto-optimal (time, energy)');
    plot(ax, ft.eval.tf, ft.eval.EB, 'd', 'MarkerSize', 8, 'MarkerFaceColor', S.c{3}, 'MarkerEdgeColor', 'w', ...
        'LineWidth', 1.5, 'DisplayName', 'Free-time energy optimum');
    if ~isnan(tMJ)
        plot(ax, tMJ, EBtMJ, 's', 'MarkerSize', 8, 'MarkerFaceColor', S.c{2}, 'MarkerEdgeColor', 'w', ...
            'LineWidth', 1.5, 'DisplayName', 'Minimum jerk at its shortest feasible duration');
    end
    xline(ax, tmin, '--', 'Color', S.muted, 'LineWidth', 1, 'HandleVisibility', 'off');
end
inZ = tfs <= zoomHi;
xlim(axs(2), [floor(10 * tmin) / 10 - 0.1, zoomHi]);
ylim(axs(2), [0.95 * min([EBopt(inZ); EBmj(inZ); ft.eval.EB]), 1.03 * max([EBopt(inZ); EBmj(inZ)])]);
for k = 1:2
    text(axs(k), tmin, axs(k).YLim(2), sprintf(' t_{min} = %.2f s', tmin), 'Color', S.ink, ...
        'FontSize', 9, 'VerticalAlignment', 'top');
end
S.styleAxes(axs(1), '', 'Model B battery energy [J]', '', '');
S.styleAxes(axs(2), 'Duration t_f [s]', 'Model B battery energy [J]', '', '');
lg = legend(axs(1), 'NumColumns', 2, 'Box', 'off', 'TextColor', S.ink); lg.Layout.Tile = 'south';
title(tl, sprintf('Energy-time trade-off, %g m rest-to-rest hop', cfg.distance), ...
    'FontWeight', 'bold', 'FontSize', 11, 'Color', S.ink);
subtitle(tl, [label, {sprintf('Bottom: detail for t_f \\leq %g s', zoomHi)}], 'FontSize', 9, 'Color', S.muted);
S.saveFig(f, cfg.figDir, 'exp02_pareto');

R = struct('status', ternary(isMock, 'MOCK_SOLVER_SMOKE_TEST_NOT_RESULTS', 'SIMULATION_ILLUSTRATIVE_PARAMETERS'), ...
    'experiment', 'exp02_pareto_runtime', 'date', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
    'matlab', version, 'parameters', p.vehicle.name, 'cfg', portableCfg(cfg, root), ...
    'tmin_s', tmin, 'tmin_exitflag', mt.exitflag, 'consistency', consistency, 'headline', headline, ...
    'pareto', table2struct(Par), 'mesh', table2struct(Mesh));
fid = fopen(fullfile(cfg.outDir, 'exp02_summary.json'), 'w');
fprintf(fid, '%s', jsonencode(R, 'PrettyPrint', true)); fclose(fid);
disp(Par); disp(Mesh); disp(consistency); disp(headline);
end

function [ok, EB] = mjCheck(p0, pf, T, p, N)
% Closed-form minimum jerk at duration T, scored by the common evaluator.
pr = buildPlannerProblem(struct('p0', p0, 'pf', pf, 'tf', T), p, struct('N', N, 'objective', 'energyB'));
ev = evaluatePlan(pr.z0, pr);
ok = ev.denseValid && ev.maxViolation <= 1e-6;
EB = ev.EB;
end

function c = portableCfg(cfg, root)
% Settings as recorded in the summary: no solver handle, and output folders relative to
% the repository root, so that published results carry no machine-specific paths.
c = rmfield(cfg, 'solver');
c.outDir = repoRelativePath(cfg.outDir, root);
c.figDir = repoRelativePath(cfg.figDir, root);
end

function s = withDefaults(s, d)
fn = fieldnames(d);
for k = 1:numel(fn)
    if ~isfield(s, fn{k}), s.(fn{k}) = d.(fn{k}); end
end
end

function v = getf(s, f, v)
if isstruct(s) && isfield(s, f), v = s.(f); end
end

function out = ternary(c, a, b)
if c, out = a; else, out = b; end
end
