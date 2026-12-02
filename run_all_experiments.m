function run_all_experiments()
%RUN_ALL_EXPERIMENTS Reproduce every simulated result currently in the repository.
%
%   From the repository root:   matlab -batch "run_all_experiments"
%
%   Steps (each writes to results/ or figures/):
%     1. MATLAB unit tests                  -> results/tests/junit.xml
%     2. Model B reference cases            -> results/crosscheck/*.csv
%     3. Independent Python cross-check     -> results/crosscheck/crosscheck_report.json
%        (skipped with a warning if python3 with numpy/scipy is unavailable)
%     4. Model A vs B demonstration         -> figures/demo_*, results/demo/*
%     5. Planner experiments exp01, exp02   -> figures/exp0*, results/exp0*/
%        (SKIPPED, with a message, if the Optimization Toolbox is not installed)
%     6. Check that no text output under results/ or figures/ records an absolute
%        path (user name, machine layout); errors if one does
%
%   Hardware experiments are NOT run by this script; see
%   hardware/experimental_protocols/ and docs/experimental_protocol.md.

root = fileparts(mfilename('fullpath'));
cd(root);
setup();

fprintf('\n== 1/6 MATLAB unit tests ==\n');
res = run_tests();
assert(~any([res.Failed]), 'Unit tests failed; stopping.');

fprintf('\n== 2/6 Export Model B reference cases ==\n');
addpath(fullfile(root, 'tests', 'python_crosscheck'));
export_reference_cases(fullfile(root, 'results', 'crosscheck'));

fprintf('\n== 3/6 Independent Python cross-check ==\n');
[status, out] = system(['python3 -I "' fullfile(root, 'tests', 'python_crosscheck', 'crosscheck_model_b.py') ...
                        '" "' fullfile(root, 'results', 'crosscheck') '"']);
fprintf('%s', out);
if status ~= 0
    warning('eou:crosscheck', 'Python cross-check failed or unavailable (status %d).', status);
end

fprintf('\n== 4/6 Model A vs Model B demonstration (illustrative parameters) ==\n');
run_demo();

fprintf('\n== 5/6 Planner experiments (illustrative parameters) ==\n');
if isempty(ver('optim')) || ~license('test', 'Optimization_Toolbox')
    fprintf(['SKIPPED, NOT EXECUTED: exp01_fixed_time_hop, exp02_pareto_runtime ' ...
             '(Optimization Toolbox not installed).\n']);
else
    addpath(fullfile(root, 'experiments'));
    exp01_fixed_time_hop();
    exp02_pareto_runtime();
end
fprintf('\n== 6/6 Check outputs for absolute paths ==\n');
hits = [findAbsolutePaths(fullfile(root, 'results'), root); findAbsolutePaths(fullfile(root, 'figures'), root)];
if ~isempty(hits)
    error('eou:outputs:absolutePath', 'Absolute paths recorded in:\n  %s', strjoin(hits, '\n  '));
end
fprintf('No absolute paths in the text outputs under results/ and figures/.\n');

fprintf('\nDone. All outputs are simulations with illustrative parameters.\n');
end
