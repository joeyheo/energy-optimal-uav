classdef TestPlannerSolve < matlab.unittest.TestCase
    %TESTPLANNERSOLVE End-to-end fmincon solves of the planning NLP.
    %
    %   Requires the Optimization Toolbox. When it is not installed every test
    %   here is filtered by an assumption and reported as INCOMPLETE (never as
    %   passed); see docs/test_status.md.
    %
    %   Illustrative parameters (config/params_example_quad.m): these tests
    %   check the solver pipeline, not predictions for a real aircraft.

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

        function requireFmincon(tc)
            ok = ~isempty(ver('optim')) && license('test', 'Optimization_Toolbox');
            tc.assumeTrue(ok, 'Optimization Toolbox (fmincon) is not installed: solver tests NOT executed.');
        end
    end

    methods (Test)
        function minJerkSolveReproducesClosedForm(tc)
            % Start AWAY from the optimum (perturbed jerk, boundary conditions
            % violated) so that the solver has to do the work.
            mission = struct('p0', [0 0 1.5], 'pf', [10 0 1.5], 'tf', 6);
            N = 40;
            ref = minJerkDiscrete(mission.p0, mission.pf, mission.tf, N);
            rng(11);
            bad = minJerkDiscrete(mission.p0, mission.pf + [1 0.5 -0.3], mission.tf, N);
            bad.J = bad.J .* (1 + 0.2 * randn(size(bad.J)));
            sol = planTrajectory(mission, tc.p, struct('N', N, 'objective', 'minJerk', 'initial', bad));
            tc.verifyGreaterThan(sol.exitflag, 0);
            tc.verifyLessThan(sol.eval.maxDefect, 1e-7);
            x = unpackDecision(sol.z, sol.prob);
            tc.verifyEqual(x.J, ref.J, 'AbsTol', 1e-3 * max(abs(ref.J(:))));
            tc.verifyEqual(sol.eval.jerkIntegral, sum(ref.cost), 'RelTol', 1e-4);
        end

        function energyOptimalIsFeasibleAndNoWorseThanMinJerk(tc)
            mission = struct('p0', [0 0 1.5], 'pf', [10 0 1.5], 'tf', 6);
            N = 40;
            sol = planTrajectory(mission, tc.p, struct('N', N, 'objective', 'energyB'));
            mj  = evaluatePlan(sol.prob.z0, sol.prob);            % min-jerk baseline, same evaluator
            tc.verifyGreaterThan(sol.exitflag, 0);
            tc.verifyLessThan(sol.eval.maxDefect, 1e-7);
            tc.verifyLessThan(sol.eval.maxViolation, 1e-6);
            tc.verifyGreaterThanOrEqual(sol.eval.minValidity, -1e-6);
            tc.verifyLessThanOrEqual(sol.eval.EBquad, mj.EBquad * (1 + 1e-9));
            tc.verifyLessThan(abs(sol.eval.quadRelErr), 1e-3);
            tc.verifyTrue(sol.eval.denseValid, 'dense Model B evaluation raised a validity flag');
        end

        function freeTimeEnergySolveStaysInBounds(tc)
            mission = struct('p0', [0 0 1.5], 'pf', [10 0 1.5], 'tfBounds', [3 15]);
            sol = planTrajectory(mission, tc.p, struct('N', 40, 'objective', 'energyB'));
            tc.verifyGreaterThan(sol.exitflag, 0);
            tc.verifyGreaterThanOrEqual(sol.eval.tf, 3 - 1e-9);
            tc.verifyLessThanOrEqual(sol.eval.tf, 15 + 1e-9);
            tc.verifyLessThan(sol.eval.maxViolation, 1e-6);
        end

        function altitudeFloorHoldsOnDenseSamples(tc)
            % Regression (exp01, 2026-12-02): without a floor the 8 s energy
            % optimum dived 1.91 m below its 1.5 m start altitude, i.e. below
            % ground. The box is enforced at nodes; check the dense samples too.
            mission = struct('p0', [0 0 1.5], 'pf', [10 0 1.5], 'tf', 8, ...
                'box', struct('lb', [-inf -inf 1.0], 'ub', inf(1, 3)));
            sol = planTrajectory(mission, tc.p, struct('N', 40, 'objective', 'energyB'));
            tc.verifyGreaterThan(sol.exitflag, 0);
            tc.verifyGreaterThanOrEqual(min(sol.eval.traj.p(:, 3)), 1.0 - 1e-3);
        end

        function freeTimeOptimumNotWorseThanFixedTimeSolves(tc)
            % Regression (exp02, 2026-12-02): the free-time solve stopped at
            % t_f = 4.67 s with 372.5 J although fixed-time solves at 3 s need
            % about 248 J, because the jerk regulariser grew as t_f^-5.
            % 0.5% slack covers the (small) regulariser share of the objective.
            p0 = [0 0 1.5]; pf = [10 0 1.5];
            ft = planTrajectory(struct('p0', p0, 'pf', pf, 'tfBounds', [2.5 20]), tc.p, struct('N', 40));
            tc.verifyGreaterThan(ft.exitflag, 0);
            tc.verifyLessThan(ft.eval.maxViolation, 1e-6);
            for T = [3 4]
                fx = planTrajectory(struct('p0', p0, 'pf', pf, 'tf', T), tc.p, struct('N', 40));
                tc.verifyLessThanOrEqual(ft.eval.EB, fx.eval.EB * 1.005, sprintf('fixed t_f = %g s', T));
            end
        end
    end
end
