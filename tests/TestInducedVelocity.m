classdef TestInducedVelocity < matlab.unittest.TestCase
    %TESTINDUCEDVELOCITY Glauert momentum-theory solver: closed-form limits and residuals.

    properties (Constant)
        rho = 1.225
        A   = pi * 0.127^2
        Tr  = 2.5
    end

    methods (TestClassSetup)
        function addPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src'), 'IncludingSubfolders', true));
        end
    end

    methods (Test)
        function hoverEqualsMomentumTheory(tc)
            vh = sqrt(tc.Tr / (2 * tc.rho * tc.A));
            vi = inducedVelocity(tc.Tr, 0, 0, tc.rho, tc.A);
            tc.verifyEqual(vi, vh, 'RelTol', 1e-12);
        end

        function axialClimbClosedForm(tc)
            vh = sqrt(tc.Tr / (2 * tc.rho * tc.A));
            Vc = [0.5; 1; 3; 10];
            vi = inducedVelocity(tc.Tr, Vc, 0, tc.rho, tc.A);
            tc.verifyEqual(vi, -Vc/2 + sqrt(Vc.^2/4 + vh^2), 'RelTol', 1e-12);
        end

        function highSpeedLimitIsGlauertApproximation(tc)
            % ut >> vh  =>  vi -> Tr / (2 rho A ut)
            vh = sqrt(tc.Tr / (2 * tc.rho * tc.A));
            ut = 40 * vh;
            vi = inducedVelocity(tc.Tr, 0, ut, tc.rho, tc.A);
            tc.verifyEqual(vi, tc.Tr / (2 * tc.rho * tc.A * ut), 'RelTol', 1e-3);
        end

        function residualSmallOverWideEnvelope(tc)
            [UN, UT] = ndgrid(linspace(-6, 8, 57), linspace(0, 25, 51));
            [vi, info] = inducedVelocity(tc.Tr, UN(:), UT(:), tc.rho, tc.A); %#ok<ASGLU>
            tc.verifyLessThan(info.residual, 1e-10);
            tc.verifyTrue(all(vi > 0));
        end

        function decreasesWithEdgewiseSpeed(tc)
            ut = linspace(0, 20, 200)';
            vi = inducedVelocity(tc.Tr, 0, ut, tc.rho, tc.A);
            tc.verifyTrue(all(diff(vi) < 0));
        end

        function flagsVortexRingStateRegion(tc)
            vh = sqrt(tc.Tr / (2 * tc.rho * tc.A));
            [~, info] = inducedVelocity(tc.Tr, [-vh; 0; -vh], [0; 0; 3*vh], tc.rho, tc.A);
            tc.verifyEqual(info.vrsRisk, [true; false; false]);
        end

        function rejectsNonPositiveThrust(tc)
            tc.verifyError(@() inducedVelocity(0, 0, 0, tc.rho, tc.A), 'eou:inducedVelocity:thrust');
        end
    end
end
