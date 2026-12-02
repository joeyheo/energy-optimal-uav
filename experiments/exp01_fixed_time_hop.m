function R = exp01_fixed_time_hop(cfg)
%EXP01_FIXED_TIME_HOP Energy-optimal vs minimum-jerk on fixed-duration rest-to-rest hops.
%
%   R = exp01_fixed_time_hop()        % requires the Optimization Toolbox
%   R = exp01_fixed_time_hop(cfg)
%
%   Questions (docs/research_plan.md, RQ-P and H5):
%     * For a fixed duration, how much Model B energy does an energy-optimal
%       trajectory save over the minimum-jerk trajectory under identical limits?
%     * Without the validity constraint, does the optimiser move into states
%       where momentum theory (and hence Model B) is not trustworthy?
%     * What does planning with Model A cost when the vehicle behaves like Model B?
%
%   Methods (same limits, same initial guess, same post-hoc evaluator):
%     minJerk      closed-form discrete minimum jerk (minJerkDiscrete): no solver
%     energyA      minimise Model A energy, validity constraint ON
%     energyB      minimise Model B energy, validity constraint ON
%     energyB_noV  minimise Model B energy, validity constraint OFF
%   Every method is scored by evaluatePlan against the FULL constraint set
%   (validity ON), so constraint violations of energyB_noV are reported, not hidden.
%
%   SIMULATION ONLY, ILLUSTRATIVE UNMEASURED PARAMETERS (config/params_example_quad.m).
%   Outputs: <outDir>/exp01_runs.csv, exp01_profiles.csv, exp01_summary.json;
%            <figDir>/exp01_energy_vs_duration.{png,pdf}, exp01_validity_profile.{png,pdf}
%
%   cfg (optional fields): distance [m] (10), altitude [m] (1.5), zMin [m] altitude floor (1.0;
%   about 7.9 rotor radii, where Model B's missing ground effect is small), durations [s]
%   ([3 4 5 6 8 10]), profileDuration [s] (4), N (40), outDir, figDir,
%   solver (function handle with fmincon's signature: SMOKE TESTS ONLY -- all
%   outputs are then stamped MOCK and must be written outside results/).

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'config')); addpath(genpath(fullfile(root, 'src')));
if nargin < 1, cfg = struct(); end
cfg = withDefaults(cfg, struct('distance', 10, 'altitude', 1.5, 'zMin', 1.0, 'durations', [3 4 5 6 8 10], ...
    'profileDuration', 4, 'N', 40, 'outDir', fullfile(root, 'results', 'exp01'), ...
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

methods = {'minJerk', 'energyA', 'energyB', 'energyB_noV'};
p0 = [0 0 cfg.altitude]; pf = [cfg.distance 0 cfg.altitude];
% Altitude floor: without it, energy-optimal solutions dived below the ground
% (first run, 2026-12-02). Enforced at nodes; the dense minimum is reported.
box = struct('lb', [-inf -inf cfg.zMin], 'ub', inf(1, 3));
rows = {}; profiles = struct();
for iT = 1:numel(cfg.durations)
    T = cfg.durations(iT);
    mission = struct('p0', p0, 'pf', pf, 'tf', T, 'box', box);
    evalProb = buildPlannerProblem(mission, p, struct('N', cfg.N, 'objective', 'energyB'));
    for iM = 1:numel(methods)
        m = methods{iM};
        o = struct('N', cfg.N, 'solver', cfg.solver);
        switch m
            case 'minJerk'
                z = evalProb.z0; info = struct('exitflag', NaN, 'iterations', 0, 'solveTime', 0);
            otherwise
                o.objective = strrep(m, '_noV', '');
                if endsWith(m, '_noV'), o.limits = struct('validity', struct('enabled', false)); end
                sol = planTrajectory(mission, p, o);
                z = sol.z;
                info = struct('exitflag', sol.exitflag, 'iterations', getf(sol.output, 'iterations', NaN), ...
                              'solveTime', sol.solveTime);
        end
        ev = evaluatePlan(z, evalProb);
        z3 = ev.traj.p(:, 3);
        rows(end+1, :) = {T, m, ev.EB, ev.EA, ev.EBquad, ev.maxViolation, ev.worst, ev.minValidity, ...
            ev.flags.vrsRisk, ev.flags.negativeShaft, ev.denseValid, info.exitflag, info.iterations, ...
            info.solveTime, ev.maxDefect, max(z3) - cfg.altitude, cfg.altitude - min(z3), ...
            max(vecnorm(ev.traj.v, 2, 2))}; %#ok<AGROW>
        if T == cfg.profileDuration
            qd = nodeQuantities(ev.traj.v, ev.traj.a, evalProb.w, p, evalProb.pa, evalProb.lim);
            profiles.(m) = struct('t', ev.traj.t, 'speed', vecnorm(ev.traj.v, 2, 2), ...
                'gval', qd.gval, 'unvh', qd.unvh, 'PB', ev.outB.P.bus, 'vrs', ev.outB.flags.vrsRisk);
        end
    end
end

Tb = cell2table(rows, 'VariableNames', {'duration_s', 'method', 'EB_J', 'EA_J', 'EBquad_J', ...
    'maxViolation', 'worstConstraint', 'minValidityMargin', 'nVRSdense', 'nNegShaftDense', ...
    'denseValid', 'exitflag', 'iterations', 'solveTime_s', 'maxDefect', 'climbAboveStart_m', ...
    'dropBelowStart_m', 'peakSpeed_mps'});
Tb.minAltitude_m = cfg.altitude - Tb.dropBelowStart_m;
Tb.saving_vs_minJerk_pct = zeros(height(Tb), 1);
for iT = 1:numel(cfg.durations)
    r = Tb.duration_s == cfg.durations(iT);
    Tb.saving_vs_minJerk_pct(r) = 100 * (1 - Tb.EB_J(r) ./ Tb.EB_J(r & strcmp(Tb.method, 'minJerk')));
end
writetable(Tb, fullfile(cfg.outDir, 'exp01_runs.csv'));

% ------------------------------------------------------------ profiles CSV
P = table();
for iM = 1:numel(methods)
    m = methods{iM};
    if ~isfield(profiles, m), continue; end
    pr = profiles.(m);
    P = [P; table(repmat({m}, numel(pr.t), 1), pr.t, pr.speed, pr.gval, pr.unvh, pr.PB, pr.vrs, ...
        'VariableNames', {'method', 't_s', 'speed_mps', 'validityMargin', 'un_over_vh', 'PB_W', 'vrsFlag'})]; %#ok<AGROW>
end
writetable(P, fullfile(cfg.outDir, 'exp01_profiles.csv'));

% ------------------------------------------------------------ figure 1
% Top: absolute energy (duration dominates, so the methods overlap at this
% scale). Bottom: the same runs relative to minimum jerk, where the
% differences between planning methods are actually visible.
names = containers.Map(methods, {'Minimum jerk', 'Energy-optimal (Model A)', ...
    'Energy-optimal (Model B)', 'Energy-optimal (Model B, no validity constraint)'});
lineStyle = containers.Map(methods, {'-', '-', '-', '--'});   % dashed: coincides with energyB
f = S.newFigure(16, 16); tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
ax1 = nexttile(tl); hold(ax1, 'on'); ax2 = nexttile(tl); hold(ax2, 'on');
for iM = 1:numel(methods)
    m = methods{iM}; r = strcmp(Tb.method, m);
    x = Tb.duration_s(r); ok = Tb.denseValid(r) & Tb.maxViolation(r) <= 1e-6;
    ys = {Tb.EB_J(r), -Tb.saving_vs_minJerk_pct(r)};
    axs = [ax1 ax2];
    for k = 1:2
        y = ys{k};
        plot(axs(k), x, y, lineStyle(m), 'Color', S.c{iM}, 'LineWidth', 2, 'DisplayName', names(m), ...
            'HandleVisibility', ternary(k == 1, 'on', 'off'));
        plot(axs(k), x(ok), y(ok), 'o', 'MarkerSize', 6, 'MarkerFaceColor', S.c{iM}, ...
            'MarkerEdgeColor', 'w', 'LineWidth', 1.5, 'HandleVisibility', 'off');
        plot(axs(k), x(~ok), y(~ok), 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', S.c{iM}, 'LineWidth', 1.5, 'HandleVisibility', 'off');
    end
end
text(ax2, max(cfg.durations), ax2.YLim(1), '0 = minimum jerk; below 0 = less energy ', 'Color', S.muted, ...
    'FontSize', 8, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
S.styleAxes(ax1, '', 'Model B battery energy [J]', '', '');
S.styleAxes(ax2, 'Hop duration [s]', 'Energy vs minimum jerk [%]', '', '');
lg = legend(ax1, 'NumColumns', 2, 'Box', 'off', 'TextColor', S.ink); lg.Layout.Tile = 'south';
title(tl, sprintf('%g m rest-to-rest hop: energy by planning method', cfg.distance), ...
    'FontWeight', 'bold', 'FontSize', 11, 'Color', S.ink);
subtitle(tl, [label, {'Hollow markers: violates a vehicle limit or the model-validity region'}], ...
    'FontSize', 9, 'Color', S.muted);
S.saveFig(f, cfg.figDir, 'exp01_energy_vs_duration');

% ------------------------------------------------------------ figure 2
if ~isempty(fieldnames(profiles))
    f = S.newFigure(16, 14); tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    ax1 = nexttile(tl); hold(ax1, 'on'); ax2 = nexttile(tl); hold(ax2, 'on');
    for iM = 1:numel(methods)
        m = methods{iM}; if ~isfield(profiles, m), continue; end
        pr = profiles.(m);
        plot(ax1, pr.t, pr.speed, lineStyle(m), 'Color', S.c{iM}, 'LineWidth', 2, 'DisplayName', names(m));
        plot(ax2, pr.t, pr.gval, lineStyle(m), 'Color', S.c{iM}, 'LineWidth', 2, 'HandleVisibility', 'off');
    end
    yline(ax2, 0, '-', 'Color', S.ink, 'LineWidth', 1, 'HandleVisibility', 'off');
    text(ax2, 0.02*cfg.profileDuration, 0, ' below 0: outside validity region', 'Color', S.muted, ...
        'FontSize', 8, 'VerticalAlignment', 'top');
    S.styleAxes(ax1, '', 'Speed [m/s]', '', '');
    S.styleAxes(ax2, 'Time [s]', 'Validity margin g [-]', '', '');
    lg = legend(ax1, 'Box', 'off', 'NumColumns', 2, 'TextColor', S.ink); lg.Layout.Tile = 'south';
    title(tl, sprintf('Profiles at %g s duration', cfg.profileDuration), 'FontWeight', 'bold', ...
        'FontSize', 11, 'Color', S.ink);
    subtitle(tl, label, 'FontSize', 9, 'Color', S.muted);
    S.saveFig(f, cfg.figDir, 'exp01_validity_profile');
end

% ------------------------------------------------------------ summary
R = struct('status', ternary(isMock, 'MOCK_SOLVER_SMOKE_TEST_NOT_RESULTS', 'SIMULATION_ILLUSTRATIVE_PARAMETERS'), ...
    'experiment', 'exp01_fixed_time_hop', 'date', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
    'matlab', version, 'parameters', p.vehicle.name, 'cfg', portableCfg(cfg, root), ...
    'runs', table2struct(Tb));
fid = fopen(fullfile(cfg.outDir, 'exp01_summary.json'), 'w');
fprintf(fid, '%s', jsonencode(R, 'PrettyPrint', true)); fclose(fid);
disp(Tb(:, {'duration_s', 'method', 'EB_J', 'saving_vs_minJerk_pct', 'maxViolation', 'worstConstraint', 'denseValid', 'exitflag'}));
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
