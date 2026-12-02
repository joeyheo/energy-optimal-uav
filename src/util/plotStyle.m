function S = plotStyle()
%PLOTSTYLE Shared figure conventions for experiment scripts.
%
%   S = plotStyle() returns a struct of function handles and colours:
%     S.newFigure(widthCm, heightCm)  invisible light-theme figure
%     S.styleAxes(ax, xl, yl, ttl, sub)
%     S.saveFig(f, figDir, name)      PNG (200 dpi) + vector PDF, then close
%     S.c                             categorical colours in fixed order
%                                     (blue, orange, green, amber, pink)
%     S.ink, S.muted                  text colours
%   Same conventions as run_demo.m (light theme forced for batch exports).

hex = @(h) sscanf(h(2:end), '%2x%2x%2x', [1 3]) / 255;
S.c = {hex('#257de0'), hex('#f47230'), hex('#00b894'), hex('#f2a600'), hex('#ee7fac')};
S.ink = [0.1 0.1 0.1];
S.muted = [0.4 0.4 0.4];
S.newFigure = @newFigure;
S.styleAxes = @styleAxes;
S.saveFig = @saveFig;
end

function f = newFigure(w, h)
if nargin < 1, w = 16; end
if nargin < 2, h = 10; end
f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 w h]);
if exist('theme', 'file'), theme(f, 'light'); end   % R2025a+ may default to dark in batch
f.Color = 'w';
end

function styleAxes(ax, xl, yl, ttl, sub)
set(ax, 'FontName', 'Helvetica', 'FontSize', 10, 'Box', 'off', 'TickDir', 'out', ...
    'XColor', [0.4 0.4 0.4], 'YColor', [0.4 0.4 0.4], 'LineWidth', 0.75, ...
    'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'Layer', 'bottom', 'Color', 'w');
grid(ax, 'on'); ax.XGrid = 'off';
xlabel(ax, xl, 'Color', [0.1 0.1 0.1]); ylabel(ax, yl, 'Color', [0.1 0.1 0.1]);
if ~isempty(ttl), title(ax, ttl, 'FontWeight', 'bold', 'FontSize', 11, 'Color', [0.1 0.1 0.1]); end
if nargin > 4 && ~isempty(sub), subtitle(ax, sub, 'FontSize', 9, 'Color', [0.4 0.4 0.4]); end
lg = findobj(ancestor(ax, 'figure'), 'Type', 'Legend');
set(lg, 'TextColor', [0.1 0.1 0.1], 'Color', 'w');
end

function saveFig(f, figDir, name)
if ~isfolder(figDir), mkdir(figDir); end
exportgraphics(f, fullfile(figDir, [name '.png']), 'Resolution', 200);
exportgraphics(f, fullfile(figDir, [name '.pdf']), 'ContentType', 'vector');
close(f);
end
