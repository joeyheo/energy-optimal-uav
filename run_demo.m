function summary = run_demo()
%RUN_DEMO Compare Model A and Model B on steady flight and a rest-to-rest hop.
%
%   summary = run_demo() writes figures to figures/demo_*.{png,pdf}, the
%   plotted data to results/demo/*.csv, and key numbers to
%   results/demo/demo_summary.json.
%
%   ALL OUTPUTS ARE SIMULATIONS WITH ILLUSTRATIVE, UNMEASURED PARAMETERS
%   (config/params_example_quad.m). They show model behaviour, not aircraft
%   performance, and must not be cited as predictions for a real vehicle.

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'config')); addpath(genpath(fullfile(root, 'src')));
figDir = fullfile(root, 'figures'); resDir = fullfile(root, 'results', 'demo');
if ~isfolder(resDir), mkdir(resDir); end

p = params_example_quad();
validateParams(p);
opt = struct('battery', false);
label = 'Simulation, illustrative unmeasured parameters (not a real aircraft)';

% ---------------------------------------------------------------- steady level flight
V  = (0:0.25:20)';
PA = zeros(size(V)); PB = zeros(size(V));
comp = zeros(numel(V), 5);        % induced, profile, parasite, motor+ESC losses, avionics
for k = 1:numel(V)
    tr = steadyFlightTrajectory([V(k) 0 0], 1, 1);
    a = energyModelA(tr, p);   b = energyModelB(tr, p, opt);
    PA(k) = a.P.bus(1);        PB(k) = b.P.bus(1);
    comp(k, :) = [b.P.induced(1), b.P.profile(1), b.P.parasite(1), ...
                  b.P.copper(1) + b.P.noload(1) + b.P.escLoss(1), b.P.avionics(1)];
    assert(abs(sum(comp(k,:)) - PB(k)) < 1e-9 * PB(k), 'level-flight breakdown must sum to P_bus');
end
[minPA, iA] = min(PA); [minPB, iB] = min(PB);
epdA = PA(2:end) ./ V(2:end);  epdB = PB(2:end) ./ V(2:end);    % energy per metre [J/m]
[minEA, jA] = min(epdA); [minEB, jB] = min(epdB);

writetable(table(V, PA, PB, comp(:,1), comp(:,2), comp(:,3), comp(:,4), comp(:,5), ...
    'VariableNames', {'airspeed_mps','P_modelA_W','P_modelB_W','B_induced_W','B_profile_W', ...
    'B_parasite_W','B_motorEscLoss_W','B_avionics_W'}), fullfile(resDir, 'steady_level_power.csv'));

% ---------------------------------------------------------------- rest-to-rest hop
dist = 20; Tf = (3:0.25:20)';
EA = zeros(size(Tf)); EB = zeros(size(Tf)); validB = true(size(Tf));
for k = 1:numel(Tf)
    tr = quinticRestToRest([0 0 1], [dist 0 1], Tf(k), 0.01);
    a = energyModelA(tr, p);  b = energyModelB(tr, p, opt);
    EA(k) = a.E.bus;  EB(k) = b.E.bus;  validB(k) = b.valid;
end
% Short, aggressive hops brake hard enough to drive the rotors into vortex-ring-like
% inflow or windmilling, where momentum theory is unreliable. Minima are therefore
% taken only over durations for which Model B reports a valid regime; the
% unrestricted minima are reported separately to expose the model-exploitation risk.
[uHA, ukA] = min(EA); [uHB, ukB] = min(EB);
EAv = EA; EAv(~validB) = inf; EBv = EB; EBv(~validB) = inf;
[minHA, kA] = min(EAv); [minHB, kB] = min(EBv);
% Model B energy of the duration Model A would choose, relative to Model B's own choice:
regret = EB(kA) - minHB;
writetable(table(Tf, EA, EB, validB, 'VariableNames', ...
    {'duration_s','E_modelA_J','E_modelB_J','modelB_valid'}), fullfile(resDir, 'hop_energy_vs_duration.csv'));

% ---------------------------------------------------------------- figures
C = struct('B', hex('#257de0'), 'A', hex('#f47230'), ...
           'slots', {{hex('#257de0'), hex('#f47230'), hex('#00b894'), hex('#f2a600'), hex('#ee7fac')}});

f = newFigure();
plot(V, PB, 'Color', C.B, 'LineWidth', 2); hold on
plot(V, PA, 'Color', C.A, 'LineWidth', 2);
plot(V(iB), minPB, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.B, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
plot(V(iA), minPA, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.A, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
i12 = find(V >= 12, 1);
directLabel(V(i12), PA(i12) + 3, 'Model A (hover-scaled)', 'right', 'bottom');
directLabel(V(i12), PB(i12) - 3, 'Model B (physics)', 'left', 'top');
directLabel(V(iB), minPB - 2, sprintf('B minimum power: %.2f m/s', V(iB)), 'center', 'top');
directLabel(V(iA) + 0.4, minPA + 2, 'A minimum: hover', 'left', 'bottom');
ylim([0.8*minPB, 1.08*max([PA; PB])]);
styleAxes('Airspeed (m/s)', 'Battery-terminal power (W)', ...
    'Steady level flight: power required', label);
legend({'Model B','Model A'}, 'Location', 'northwest', 'Box', 'off');
saveFig(f, figDir, 'demo_power_vs_speed');

f = newFigure();
ha = area(V, comp, 'LineStyle', 'none');
for k = 1:5, ha(k).FaceColor = C.slots{k}; ha(k).FaceAlpha = 0.9; end
names = {'Induced','Profile','Parasitic drag','Motor + ESC losses','Avionics'};
styleAxes('Airspeed (m/s)', 'Power (W)', 'Model B power breakdown, steady level flight', label);
legend(names, 'Location', 'northwest', 'Box', 'off');
saveFig(f, figDir, 'demo_modelB_breakdown');

f = newFigure();
plot(V(2:end), epdB, 'Color', C.B, 'LineWidth', 2); hold on
plot(V(2:end), epdA, 'Color', C.A, 'LineWidth', 2);
plot(V(jB+1), minEB, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.B, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
plot(V(jA+1), minEA, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.A, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
directLabel(V(jB+1), minEB - 0.4, sprintf('B maximum-range speed: %.2f m/s', V(jB+1)), 'center', 'top');
directLabel(V(jA+1), minEA + 0.4, sprintf('A maximum-range speed: %.2f m/s', V(jA+1)), 'center', 'bottom');
ylim([0, 4*max(minEA, minEB)]);
styleAxes('Airspeed (m/s)', 'Energy per distance (J/m)', ...
    'Steady level flight: energy per metre (maximum-range speed)', label);
legend({'Model B','Model A'}, 'Location', 'northeast', 'Box', 'off');
saveFig(f, figDir, 'demo_energy_per_distance');

f = newFigure();
tInvalid = max(Tf(~validB));
yl = [0, 1.05*max([EA; EB])];
patch([Tf(1) tInvalid tInvalid Tf(1)], [yl(1) yl(1) yl(2) yl(2)], [0.93 0.93 0.93], ...
    'EdgeColor', 'none', 'HandleVisibility', 'off'); hold on
text(Tf(1) + 0.15, 0.97*yl(2), {'Model B validity flag:', 'vortex-ring risk /', 'windmilling'}, ...
    'FontSize', 8, 'Color', [0.4 0.4 0.4], 'VerticalAlignment', 'top');
plot(Tf, EB, 'Color', C.B, 'LineWidth', 2);
plot(Tf, EA, 'Color', C.A, 'LineWidth', 2);
ylim(yl);
plot(Tf(kB), minHB, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.B, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
plot(Tf(kA), minHA, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C.A, 'MarkerEdgeColor', 'w', 'LineWidth', 2);
directLabel(Tf(kB) + 0.5, minHB - 20, sprintf('B valid-regime minimum: %.2f s', Tf(kB)), 'left', 'top');
directLabel(Tf(kA) + 0.5, minHA + 20, sprintf('A valid-regime minimum: %.2f s', Tf(kA)), 'left', 'bottom');
xlim([Tf(1), Tf(end)]);
styleAxes('Manoeuvre duration (s)', 'Battery-terminal energy (J)', ...
    sprintf('%g m rest-to-rest hop, minimum-jerk profile', dist), label);
legend({'Model B','Model A'}, 'Location', 'southeast', 'Box', 'off');
saveFig(f, figDir, 'demo_hop_energy_vs_duration');

% ---------------------------------------------------------------- summary
summary = struct( ...
    'status', 'SIMULATION_ILLUSTRATIVE_PARAMETERS', ...
    'parameters', p.vehicle.name, ...
    'hover_power_W', struct('modelA', PA(1), 'modelB', PB(1)), ...
    'min_power_speed_mps', struct('modelA', V(iA), 'modelB', V(iB)), ...
    'max_range_speed_mps', struct('modelA', V(jA+1), 'modelB', V(jB+1)), ...
    'min_energy_per_m_Jpm', struct('modelA', minEA, 'modelB', minEB), ...
    'hop', struct('distance_m', dist, ...
        'optimal_duration_s', struct('modelA', Tf(kA), 'modelB', Tf(kB)), ...
        'min_energy_J', struct('modelA', minHA, 'modelB', minHB), ...
        'modelB_energy_at_modelA_choice_J', EB(kA), ...
        'regret_of_modelA_choice_under_modelB_J', regret, ...
        'minima_restricted_to_modelB_valid_regime', true, ...
        'longest_invalid_duration_s', tInvalid, ...
        'unrestricted_optimal_duration_s', struct('modelA', Tf(ukA), 'modelB', Tf(ukB)), ...
        'unrestricted_min_energy_J', struct('modelA', uHA, 'modelB', uHB)));
fid = fopen(fullfile(resDir, 'demo_summary.json'), 'w');
fprintf(fid, '%s', jsonencode(summary, 'PrettyPrint', true)); fclose(fid);
fprintf('%s\n', jsonencode(summary, 'PrettyPrint', true));
end

% ======================================================================== helpers
function c = hex(h)
c = sscanf(h(2:end), '%2x%2x%2x', [1 3]) / 255;
end

function f = newFigure()
f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 16 10]);
if exist('theme', 'file'), theme(f, 'light'); end   % R2025a+ may default to dark in batch
f.Color = 'w';
end

function styleAxes(xl, yl, ttl, sub)
ax = gca;
set(ax, 'FontName', 'Helvetica', 'FontSize', 10, 'Box', 'off', 'TickDir', 'out', ...
    'XColor', [0.4 0.4 0.4], 'YColor', [0.4 0.4 0.4], 'LineWidth', 0.75, ...
    'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'Layer', 'bottom', 'Color', 'w');
lg = findobj(gcf, 'Type', 'Legend'); set(lg, 'TextColor', [0.1 0.1 0.1], 'Color', 'w');
grid(ax, 'on'); ax.XGrid = 'off';
xlabel(xl, 'Color', [0.1 0.1 0.1]); ylabel(yl, 'Color', [0.1 0.1 0.1]);
title(ttl, 'FontWeight', 'bold', 'FontSize', 11, 'Color', [0.1 0.1 0.1]);
subtitle(sub, 'FontSize', 9, 'Color', [0.4 0.4 0.4]);
end

function directLabel(x, y, txt, hAlign, vAlign)
text(x, y, txt, 'FontSize', 9, 'Color', [0.1 0.1 0.1], ...
    'HorizontalAlignment', hAlign, 'VerticalAlignment', vAlign);
end

function saveFig(f, figDir, name)
exportgraphics(f, fullfile(figDir, [name '.png']), 'Resolution', 200);
exportgraphics(f, fullfile(figDir, [name '.pdf']), 'ContentType', 'vector');
close(f);
end
