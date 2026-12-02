function results = run_tests()
%RUN_TESTS Run the MATLAB unit-test suite and write a JUnit report.
%   results = run_tests() runs every test class in tests/, prints a summary,
%   and writes results/tests/junit.xml. In batch mode it exits with a
%   non-zero status if any test FAILS:
%       matlab -batch "run_tests"
%   Tests that need an unavailable toolbox (e.g. fmincon) are filtered by an
%   assumption and reported as INCOMPLETE -- they are listed by name, not
%   counted as passed, and do not change the exit status.

import matlab.unittest.TestRunner
import matlab.unittest.plugins.XMLPlugin

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'src', 'util'));
outDir = fullfile(root, 'results', 'tests');
if ~isfolder(outDir), mkdir(outDir); end
junitFile = fullfile(outDir, 'junit.xml');

suite  = matlab.unittest.TestSuite.fromFolder(fullfile(root, 'tests'));
runner = TestRunner.withTextOutput;
runner.addPlugin(XMLPlugin.producingJUnitFormat(junitFile));
results = runner.run(suite);
% The report's stack traces carry absolute file paths; keep them repository-relative.
stripRootFromTextFile(junitFile, root);

fprintf('\n%d passed, %d failed, %d incomplete (MATLAB %s)\n', ...
    nnz([results.Passed]), nnz([results.Failed]), nnz([results.Incomplete]), version);
inc = results([results.Incomplete]);
for k = 1:numel(inc)
    fprintf('  INCOMPLETE (not executed): %s\n', inc(k).Name);
end
if batchStartupOptionUsed && any([results.Failed])
    exit(1);
end
end
