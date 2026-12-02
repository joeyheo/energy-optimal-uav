classdef TestModelB < matlab.unittest.TestCase
    %TESTMODELB Physics-based energy model: power balance, no double counting,
    %   independent hover hand-calculation, and analytical scaling laws.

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

    methods (Static)
        function traj = randomTrajectory(seed)
            % Smooth, moderate random trajectory with wind (no VRS descents).
            rng(seed);
            t = (0:0.01:10)';
            c = randn(3, 3);
            v = [3*sin(0.4*t + c(1,1)) + 2, 2*cos(0.3*t + c(1,2)), 0.5*sin(0.5*t)];
            a = [1.2*cos(0.4*t + c(1,1)), -0.6*sin(0.3*t + c(1,2)), 0.25*cos(0.5*t)];
            traj = struct('t', t, 'v', v, 'a', a, 'w', [1.5 -0.7 0]);
        end

        function traj = hover(T)
            traj = steadyFlightTrajectory([0 0 0], T, 0.1);
        end
    end

    methods (Test)
        function axialPowerIdentityNoDoubleCounting(tc)
            % Tvec.u == drag power + climb power + inertial power, sample by sample.
            out = energyModelB(TestModelB.randomTrajectory(3), tc.p);
            P = out.P;
            tc.verifyEqual(P.axial, P.parasite + P.climb + P.inertial, ...
                'AbsTol', 1e-9 * max(abs(P.axial)));
        end

        function shaftPowerDecomposition(tc)
            out = energyModelB(TestModelB.randomTrajectory(4), tc.p);
            P = out.P;
            tc.verifyEqual(P.shaft, P.induced + P.axial + P.profile, 'RelTol', 1e-12);
        end

        function busPowerBalance(tc)
            % Battery-terminal power = shaft power + every electrical loss + avionics.
            out = energyModelB(TestModelB.randomTrajectory(5), tc.p);
            P = out.P;
            tc.verifyEqual(P.bus, P.shaft + P.copper + P.noload + P.escLoss + P.avionics, 'RelTol', 1e-12);
            tc.verifyEqual(P.motorIn, P.shaft + P.copper + P.noload, 'RelTol', 1e-12);
        end

        function lossesAreNonNegative(tc)
            out = energyModelB(TestModelB.randomTrajectory(6), tc.p);
            P = out.P;
            tc.verifyGreaterThanOrEqual([P.induced; P.profile; P.parasite; P.copper; P.noload; P.escLoss], 0);
            tc.verifyTrue(out.valid);
        end

        function energyIsTimeIntegralOfPower(tc)
            traj = TestModelB.randomTrajectory(7);
            out = energyModelB(traj, tc.p);
            tc.verifyEqual(out.E.bus, trapz(traj.t, out.P.bus), 'RelTol', 1e-14);
            tc.verifyEqual(out.battery.E_terminal, out.E.bus, 'RelTol', 1e-14);
        end

        function hoverMatchesIndependentHandCalculation(tc)
            % Re-derive hover electrical power from first principles, without calling model code.
            q = tc.p;
            m = q.vehicle.mass; g = q.env.g; rho = q.env.rho; N = q.vehicle.nRotors;
            R = q.rotor.radius; A = pi*R^2;
            Tr    = m*g/N;
            vh    = sqrt(Tr/(2*rho*A));
            Om    = sqrt(Tr/(q.rotor.CT*rho*A))/R;
            Pind  = q.rotor.kappa*Tr*vh;
            Pprof = q.rotor.solidity*q.rotor.Cd0/8*rho*A*(Om*R)^3;
            Q     = (Pind + Pprof)/Om;
            I     = Q/q.motor.Kt + q.motor.I0;
            Vm    = q.motor.Rm*I + q.motor.Kt*Om;
            Pbus  = N*Vm*I/q.esc.eta + q.avionics.P;

            out = energyModelB(TestModelB.hover(5), q, struct('battery', false));
            tc.verifyEqual(out.P.bus(1), Pbus, 'RelTol', 1e-12);
            tc.verifyEqual(out.rotor.Omega(1), Om, 'RelTol', 1e-12);
            tc.verifyEqual(out.P.parasite(1), 0, 'AbsTol', 1e-15);
        end

        function idealInducedPowerScalesWithDensity(tc)
            % Hover: P_induced = kappa (mg)^(3/2) / sqrt(2 rho A_total)  =>  4x density halves it.
            q4 = tc.p; q4.env.rho = 4 * tc.p.env.rho;
            a = energyModelB(TestModelB.hover(1), tc.p, struct('battery', false));
            b = energyModelB(TestModelB.hover(1), q4,   struct('battery', false));
            tc.verifyEqual(b.P.induced(1), 0.5 * a.P.induced(1), 'RelTol', 1e-12);
        end

        function idealInducedPowerScalesWithMass(tc)
            q2 = tc.p; q2.vehicle.mass = 2 * tc.p.vehicle.mass;
            a = energyModelB(TestModelB.hover(1), tc.p, struct('battery', false));
            b = energyModelB(TestModelB.hover(1), q2,   struct('battery', false));
            tc.verifyEqual(b.P.induced(1), 2^1.5 * a.P.induced(1), 'RelTol', 1e-12);
        end

        function climbCostsMoreAndSlowDescentLessThanHover(tc)
            opt = struct('battery', false);
            h = energyModelB(steadyFlightTrajectory([0 0  0  ], 1, 0.1), tc.p, opt);
            c = energyModelB(steadyFlightTrajectory([0 0  1  ], 1, 0.1), tc.p, opt);
            d = energyModelB(steadyFlightTrajectory([0 0 -0.5], 1, 0.1), tc.p, opt);
            tc.verifyGreaterThan(c.P.bus(1), h.P.bus(1));
            tc.verifyLessThan(d.P.bus(1), h.P.bus(1));
            tc.verifyFalse(any(d.flags.vrsRisk));
        end

        function steadyLevelPowerCurveHasInteriorMinimum(tc)
            % Sanity check of rotorcraft behaviour (power bucket) for the illustrative parameters.
            V = (0:0.5:20)';
            P = zeros(size(V));
            for k = 1:numel(V)
                o = energyModelB(steadyFlightTrajectory([V(k) 0 0], 1, 0.5), tc.p, struct('battery', false));
                P(k) = o.P.bus(1);
            end
            [~, iMin] = min(P);
            tc.verifyGreaterThan(iMin, 1);
            tc.verifyLessThan(iMin, numel(V));
        end

        function windIsGalileanForSteadyFlight(tc)
            % Steady hover in wind w == steady flight at -w in still air (power depends on u only).
            opt = struct('battery', false);
            a = energyModelB(struct('t', [0;1], 'v', zeros(2,3), 'a', zeros(2,3), 'w', [-5 2 0]), tc.p, opt);
            b = energyModelB(steadyFlightTrajectory([5 -2 0], 1, 1), tc.p, opt);
            tc.verifyEqual(a.P.bus, b.P.bus, 'RelTol', 1e-12);
        end
    end
end
