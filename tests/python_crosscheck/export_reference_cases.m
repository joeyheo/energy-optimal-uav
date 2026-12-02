function export_reference_cases(outDir)
%EXPORT_REFERENCE_CASES Write Model B inputs/outputs for the independent Python cross-check.
%   export_reference_cases(outDir) writes params.json and one CSV per case
%   to outDir (default results/crosscheck). Run from the repository root:
%       matlab -batch "setup; export_reference_cases"

root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
if nargin < 1, outDir = fullfile(root, 'results', 'crosscheck'); end
if ~isfolder(outDir), mkdir(outDir); end
addpath(fullfile(root, 'config')); addpath(genpath(fullfile(root, 'src')));

p = params_example_quad();
fid = fopen(fullfile(outDir, 'params.json'), 'w');
fprintf(fid, '%s', jsonencode(p, 'PrettyPrint', true));
fclose(fid);

cases = struct('name', {}, 'traj', {});

% 1) smooth 3-D trajectory with constant wind
t = (0:0.01:20)';
v = [3*sin(0.4*t) + 2, 2*cos(0.3*t), 0.5*sin(0.5*t)];
a = [1.2*cos(0.4*t), -0.6*sin(0.3*t), 0.25*cos(0.5*t)];
cases(end+1) = struct('name', 'smooth_wind', 'traj', struct('t', t, 'v', v, 'a', a, 'w', [1.5 -0.7 0])); %#ok<AGROW>

% 2) rest-to-rest climbing hop (quintic), no wind
tr = quinticRestToRest([0 0 0], [20 5 4], 8, 0.005);
cases(end+1) = struct('name', 'quintic_hop', 'traj', struct('t', tr.t, 'v', tr.v, 'a', tr.a, 'w', [0 0 0]));

% 3) high-speed cruise with descent and side wind
tr = steadyFlightTrajectory([14 0 -1.0], 30, 0.05);
cases(end+1) = struct('name', 'fast_descent_wind', 'traj', struct('t', tr.t, 'v', tr.v, 'a', tr.a, 'w', [0 3 0]));

for k = 1:numel(cases)
    c = cases(k); tr = c.traj;
    o = energyModelB(tr, p, struct('battery', true, 'soc0', 0.9));
    w = repmat(tr.w, numel(tr.t), 1);
    T = table(tr.t, tr.v(:,1), tr.v(:,2), tr.v(:,3), tr.a(:,1), tr.a(:,2), tr.a(:,3), ...
        w(:,1), w(:,2), w(:,3), o.rotor.vi, o.rotor.Omega, o.P.induced, o.P.profile, ...
        o.P.axial, o.P.shaft, o.P.bus, o.battery.I, o.battery.Vt, o.battery.soc, ...
        'VariableNames', {'t','vx','vy','vz','ax','ay','az','wx','wy','wz','vi','Omega', ...
        'P_induced','P_profile','P_axial','P_shaft','P_bus','I_batt','Vt','soc'});
    writetable(T, fullfile(outDir, [c.name '.csv']));
    fprintf('%-18s  E_bus = %10.3f J   socFinal = %.6f   valid = %d\n', ...
        c.name, o.E.bus, o.battery.socFinal, o.valid);
end
end
