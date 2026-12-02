classdef TestModelA < matlab.unittest.TestCase
    %TESTMODELA Simplified Model A: hover calibration, climb term, consistency with Model B.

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
        function hoverEqualsCalibratedHoverPower(tc)
            q = tc.p; q.modelA = struct('Ph', 90, 'Pav', 3, 'eta', 0.8);
            out = energyModelA(steadyFlightTrajectory([0 0 0], 2, 0.1), q);
            tc.verifyEqual(out.P.bus, 90 * ones(size(out.t)), 'RelTol', 1e-14);
            tc.verifyEqual(out.E.bus, 90 * 2, 'RelTol', 1e-12);
        end

        function steadyClimbFormula(tc)
            q = tc.p; q.modelA = struct('Ph', 90, 'Pav', 3, 'eta', 0.8);
            Vc = 1.5; m = q.vehicle.mass; g = q.env.g;
            D  = 0.5 * q.env.rho * q.aero.CdA * Vc^2;
            T  = m*g + D;
            expected = 3 + (90 - 3) * (T/(m*g))^1.5 + T*Vc/0.8;
            out = energyModelA(steadyFlightTrajectory([0 0 Vc], 1, 0.5), q);
            tc.verifyEqual(out.P.bus(1), expected, 'RelTol', 1e-13);
        end

        function derivedParametersReproduceModelBHover(tc)
            a = energyModelA(steadyFlightTrajectory([0 0 0], 1, 0.5), tc.p);
            b = energyModelB(steadyFlightTrajectory([0 0 0], 1, 0.5), tc.p, struct('battery', false));
            tc.verifyEqual(a.P.bus, b.P.bus, 'RelTol', 1e-12);
        end

        function climbSlopeAtHoverDiffersByInducedInflowFactor(tc)
            % Small steady climb from hover, thrust fixed at m g (vertical drag is O(Vc^2)),
            % hence rotor speed and profile power are fixed. Momentum theory gives
            % dvi/dVc = -1/2, so dP_shaft/dVc = m g (1 - kappa/2) in Model B, whereas
            % Model A freezes the induced velocity: dP_shaft/dVc = m g.
            % With Omega fixed, dP_bus/dP_shaft = 1/eta_A exactly, therefore
            %   slopeB = (1 - kappa/2) * slopeA.
            % This documents Model A's known climb bias (a factor ~2.35 for kappa = 1.15).
            opt = struct('battery', false);
            pa = modelAParamsFromModelB(tc.p);
            slopeA = tc.p.vehicle.mass * tc.p.env.g / pa.eta;
            % Vertical drag 1/2 rho CdA |Vc| Vc contributes an O(dV) finite-difference
            % error, so dV is kept small (round-off ~eps*P/dV is still < 1e-8 relative).
            dV = 1e-6;
            bP = energyModelB(steadyFlightTrajectory([0 0  dV], 1, 1), tc.p, opt);
            bM = energyModelB(steadyFlightTrajectory([0 0 -dV], 1, 1), tc.p, opt);
            slopeB = (bP.P.bus(1) - bM.P.bus(1)) / (2*dV);
            tc.verifyEqual(slopeB, (1 - tc.p.rotor.kappa/2) * slopeA, 'RelTol', 1e-5);

            aP = energyModelA(steadyFlightTrajectory([0 0  dV], 1, 1), tc.p);
            aM = energyModelA(steadyFlightTrajectory([0 0 -dV], 1, 1), tc.p);
            tc.verifyEqual((aP.P.bus(1) - aM.P.bus(1)) / (2*dV), slopeA, 'RelTol', 1e-5);
        end
    end
end
