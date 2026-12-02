classdef TestParamsAndTrajectories < matlab.unittest.TestCase
    %TESTPARAMSANDTRAJECTORIES Parameter validation and reference-trajectory generators.

    properties
        p
    end

    methods (TestClassSetup)
        function addPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src'), 'IncludingSubfolders', true));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'config')));
            tc.p = params_example_quad();
        end
    end

    methods (Test)
        function exampleParametersAreValid(tc)
            tc.verifyWarningFree(@() validateParams(tc.p));
        end

        function rejectsUnphysicalParameters(tc)
            q = tc.p; q.vehicle.mass = -1;  tc.verifyError(@() validateParams(q), 'eou:params:domain');
            q = tc.p; q.rotor.kappa = 0.9;  tc.verifyError(@() validateParams(q), 'eou:params:domain');
            q = tc.p; q.esc.eta = 1.2;      tc.verifyError(@() validateParams(q), 'eou:params:domain');
            q = tc.p; q.battery.ocvCell(3) = 5; tc.verifyError(@() validateParams(q), 'eou:params:ocv');
            q = rmfield(tc.p, 'aero');      tc.verifyError(@() validateParams(q), 'eou:params:missing');
        end

        function quinticIsRestToRest(tc)
            tr = quinticRestToRest([0 0 1], [10 5 3], 6, 0.01);
            tc.verifyEqual(tr.p(1,:), [0 0 1], 'AbsTol', 1e-12);
            tc.verifyEqual(tr.p(end,:), [10 5 3], 'AbsTol', 1e-12);
            tc.verifyEqual(tr.v([1 end],:), zeros(2,3), 'AbsTol', 1e-12);
            tc.verifyEqual(tr.a([1 end],:), zeros(2,3), 'AbsTol', 1e-12);
        end

        function quinticDerivativesAreConsistent(tc)
            tr = quinticRestToRest([0 0 0], [8 0 2], 5, 1e-3);
            vNum = gradient(tr.p(:,1), tr.t);
            aNum = gradient(tr.v(:,1), tr.t);
            tc.verifyEqual(vNum(2:end-1), tr.v(2:end-1,1), 'AbsTol', 1e-5);
            tc.verifyEqual(aNum(2:end-1), tr.a(2:end-1,1), 'AbsTol', 1e-4);
        end
    end
end
