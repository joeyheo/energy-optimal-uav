function setup()
%SETUP Add project folders to the MATLAB path and report the environment.
%   Run once per MATLAB session from the repository root:  >> setup

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'config'));
addpath(genpath(fullfile(root, 'src')));
addpath(fullfile(root, 'tests'));

fprintf('energy-optimal-uav: paths added from %s\n', root);
fprintf('MATLAB %s\n', version);

products = {'Optimization Toolbox', 'Simulink', 'UAV Toolbox', 'Aerospace Blockset', ...
            'Simscape', 'Simscape Multibody', 'Simscape Battery', ...
            'Statistics and Machine Learning Toolbox', 'System Identification Toolbox'};
v = ver;
installed = {v.Name};
for k = 1:numel(products)
    fprintf('  %-42s %s\n', products{k}, ternary(any(strcmp(installed, products{k})), 'installed', 'NOT installed'));
end
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
