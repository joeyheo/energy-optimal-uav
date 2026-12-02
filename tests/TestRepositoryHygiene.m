classdef TestRepositoryHygiene < matlab.unittest.TestCase
    %TESTREPOSITORYHYGIENE Generated outputs must not record machine-specific absolute paths.
    %   Regression (2026-12-02): exp01/exp02 summaries and the JUnit report stored
    %   /Users/<name>/Desktop/... paths, which would be published with the repository.

    properties
        tmp
    end

    methods (TestClassSetup)
        function addPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src'), 'IncludingSubfolders', true));
        end
    end

    methods (TestMethodSetup)
        function makeTempFolder(tc)
            f = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            tc.tmp = f.Folder;
        end
    end

    methods (Test)
        function pathsInsideRootBecomeRelative(tc)
            root = fullfile(tc.tmp, 'repo');
            tc.verifyEqual(repoRelativePath(fullfile(root, 'results', 'exp01'), root), 'results/exp01');
            tc.verifyEqual(repoRelativePath([fullfile(root, 'figures') filesep], root), 'figures');
            tc.verifyEqual(repoRelativePath(root, root), '.');
            tc.verifyEqual(repoRelativePath([root filesep], root), '.');
        end

        function pathsOutsideRootAreUnchanged(tc)
            root = fullfile(tc.tmp, 'repo');
            sibling = fullfile(tc.tmp, 'repo-other', 'out');   % shares the prefix "repo"
            tc.verifyEqual(repoRelativePath(sibling, root), sibling);
            tc.verifyEqual(repoRelativePath(tc.tmp, root), tc.tmp);
        end

        function stripRootFromTextFileKeepsOtherText(tc)
            root = fullfile(tc.tmp, 'repo');
            f = fullfile(tc.tmp, 'report.xml');
            txt = sprintf('In %s (T.m) at 5\nroot=%s\nε = 1e-3, ü\n', ...
                fullfile(root, 'tests', 'T.m'), root);
            writeUtf8(f, txt);
            n = stripRootFromTextFile(f, root);
            out = fileread(f, 'Encoding', 'UTF-8');
            tc.verifyEqual(n, 2);
            tc.verifyEqual(out, sprintf('In tests%sT.m (T.m) at 5\nroot=.\nε = 1e-3, ü\n', filesep));
        end

        function findAbsolutePathsFlagsOnlyOffendingFiles(tc)
            root = fullfile(tc.tmp, 'repo');
            d = fullfile(tc.tmp, 'results'); mkdir(fullfile(d, 'sub'));
            writeUtf8(fullfile(d, 'clean.json'), '{"outDir": "results/exp01"}');
            writeUtf8(fullfile(d, 'sub', 'root.csv'), sprintf('a,b\n1,%s\n', root));
            writeUtf8(fullfile(d, 'home.xml'), '<f>/Users/someone/x.m</f>');
            writeUtf8(fullfile(d, 'win.json'), '{"p": "C:\\Users\\someone\\x"}');
            writeUtf8(fullfile(d, 'skip.png'), '/Users/someone/ (binary type: not scanned)');
            hits = findAbsolutePaths(d, root);
            tc.verifyEqual(sort(hits), sort({fullfile(d, 'home.xml'); fullfile(d, 'sub', 'root.csv'); ...
                fullfile(d, 'win.json')}));
        end
    end
end

function writeUtf8(f, txt)
fid = fopen(f, 'w', 'n', 'UTF-8');
fprintf(fid, '%s', txt);
fclose(fid);
end
