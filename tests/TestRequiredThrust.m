classdef TestRequiredThrust < matlab.unittest.TestCase
    %TESTREQUIREDTHRUST Point-mass thrust requirement: equilibrium cases and invariances.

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
        function hoverThrustEqualsWeight(tc)
            out = requiredThrust(zeros(1,3), zeros(1,3), zeros(1,3), tc.p);
            tc.verifyEqual(out.T, tc.p.vehicle.mass * tc.p.env.g, 'RelTol', 1e-14);
            tc.verifyEqual(out.tilt, 0, 'AbsTol', 1e-12);
            tc.verifyEqual(out.nhat, [0 0 1], 'AbsTol', 1e-14);
        end

        function steadyLevelFlightBalancesDrag(tc)
            V = 8; rho = tc.p.env.rho; CdA = tc.p.aero.CdA; W = tc.p.vehicle.mass * tc.p.env.g;
            out = requiredThrust([V 0 0], zeros(1,3), zeros(1,3), tc.p);
            D = 0.5 * rho * CdA * V^2;
            tc.verifyEqual(out.Tvec, [D 0 W], 'RelTol', 1e-13);
            tc.verifyEqual(out.tilt, atan(D / W), 'RelTol', 1e-12);
            tc.verifyEqual(out.Faero, [-D 0 0], 'RelTol', 1e-13);
        end

        function onlyAirRelativeVelocityMatters(tc)
            % Hovering in a 6 m/s headwind needs the same thrust as flying 6 m/s in still air.
            a = requiredThrust([0 0 0], zeros(1,3), [-6 0 0], tc.p);
            b = requiredThrust([6 0 0], zeros(1,3), [ 0 0 0], tc.p);
            tc.verifyEqual(a.Tvec, b.Tvec, 'AbsTol', 1e-12);
        end

        function verticalAccelerationAddsInertialThrust(tc)
            out = requiredThrust(zeros(1,3), [0 0 2], zeros(1,3), tc.p);
            tc.verifyEqual(out.T, tc.p.vehicle.mass * (tc.p.env.g + 2), 'RelTol', 1e-14);
        end

        function vectorizedRowsAreIndependent(tc)
            rng(1);
            v = randn(50, 3) * 4; a = randn(50, 3); w = randn(50, 3);
            all3 = requiredThrust(v, a, w, tc.p);
            one  = requiredThrust(v(17,:), a(17,:), w(17,:), tc.p);
            tc.verifyEqual(all3.Tvec(17,:), one.Tvec, 'AbsTol', 1e-12);
        end

        function rejectsBadDimensions(tc)
            tc.verifyError(@() requiredThrust(zeros(3,2), zeros(3,2), zeros(1,3), tc.p), 'eou:dims');
        end
    end
end
