classdef TestPlannerTranscription < matlab.unittest.TestCase
    %TESTPLANNERTRANSCRIPTION Solver-independent checks of the trajectory-planning NLP.
    %
    %   None of these tests call fmincon. They verify that
    %     * the planner's per-point physics equals energyModelA/energyModelB,
    %     * complex-step gradients equal finite differences,
    %     * objective and constraint gradients/Jacobians equal finite differences
    %       for every objective and every constraint group (incl. free tf),
    %     * the transcription (defects, midpoints, dense sampling) is exact for
    %       piecewise-constant jerk, and Simpson quadrature matches dense Model B,
    %     * the smooth validity constraint is an INNER approximation of the
    %       region where Model B raises no VRS flag.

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
        function nodeQuantitiesMatchesEnergyModels(tc)
            [V, A, w] = TestPlannerTranscription.randomStates(200, 1);
            pa = modelAParamsFromModelB(tc.p);
            lim = defaultPlannerLimits(tc.p);
            q = nodeQuantities(V, A, w, tc.p, pa, lim);
            traj = struct('t', (0:199)', 'v', V, 'a', A, 'w', w);
            outB = energyModelB(traj, tc.p, struct('battery', false));
            pq = tc.p; pq.modelA = pa;
            outA = energyModelA(traj, pq);
            nR = tc.p.vehicle.nRotors;
            tc.verifyEqual(q.PB,  outB.P.bus,     'RelTol', 1e-12);
            tc.verifyEqual(q.PA,  outA.P.bus,     'RelTol', 1e-12);
            tc.verifyEqual(q.T,   outB.thrust.T,  'RelTol', 1e-12);
            tc.verifyEqual(q.Psh, outB.rotor.P_shaft / nR, 'RelTol', 1e-10, 'AbsTol', 1e-9);
            tc.verifyEqual(q.Im,  outB.motor.I,   'RelTol', 1e-12);
            tc.verifyEqual(q.Vm,  outB.motor.V,   'RelTol', 1e-12);
        end

        function complexStepMatchesFiniteDifference(tc)
            [V, A, w] = TestPlannerTranscription.randomStates(25, 2);
            pa = modelAParamsFromModelB(tc.p);
            lim = defaultPlannerLimits(tc.p);
            [q, dv, da] = nodeGradients(V, A, w, tc.p, pa, lim);
            fn = fieldnames(q);
            hfd = 1e-6;
            for d = 1:3
                E = zeros(size(V)); E(:, d) = hfd;
                qvp = nodeQuantities(V + E, A, w, tc.p, pa, lim);
                qvm = nodeQuantities(V - E, A, w, tc.p, pa, lim);
                qap = nodeQuantities(V, A + E, w, tc.p, pa, lim);
                qam = nodeQuantities(V, A - E, w, tc.p, pa, lim);
                for k = 1:numel(fn)
                    f = fn{k};
                    fdv = (qvp.(f) - qvm.(f)) / (2*hfd);
                    fda = (qap.(f) - qam.(f)) / (2*hfd);
                    scl = max([1; abs(dv.(f)(:)); abs(da.(f)(:))]);
                    tc.verifyLessThan(max(abs(dv.(f)(:, d) - fdv)) / scl, 1e-6, ...
                        sprintf('d%s/dV%d', f, d));
                    tc.verifyLessThan(max(abs(da.(f)(:, d) - fda)) / scl, 1e-6, ...
                        sprintf('d%s/dA%d', f, d));
                end
            end
        end

        function objectiveGradientsMatchFiniteDifference(tc)
            objs = {'energyB', 'energyA', 'minJerk', 'minTime'};
            for o = 1:numel(objs)
                prob = TestPlannerTranscription.smallProblem(tc.p, objs{o});
                z = TestPlannerTranscription.perturbed(prob, 3);
                [~, g] = plannerObjective(z, prob);
                gfd = TestPlannerTranscription.fdGradient(@(zz) plannerObjective(zz, prob), z);
                err = norm(g - gfd, inf) / max(1, norm(g, inf));
                tc.verifyLessThan(err, 1e-6, ['objective gradient: ' objs{o}]);
            end
        end

        function constraintJacobiansMatchFiniteDifference(tc)
            prob = TestPlannerTranscription.smallProblem(tc.p, 'energyB');
            % exercise every constraint group, including obstacles and the energy budget
            prob.obstacles = struct('c', {[2 0.5 1.0], [4 -1 1.5]}, 'r', {0.6, 0.8});
            prob.lim.energyBudget = 400;
            z = TestPlannerTranscription.perturbed(prob, 4);
            [c, ceq, gc, gceq, info] = plannerConstraints(z, prob);
            tc.verifySize(gc, [prob.nz, numel(c)]);
            tc.verifySize(gceq, [prob.nz, numel(ceq)]);
            groups = unique(info.names);
            tc.verifyTrue(all(ismember({'tilt','Tmax','Tmin','current','power','voltage', ...
                'shaft','validity','speed','obstacle1','obstacle2','budget'}, groups)));
            Jfd  = TestPlannerTranscription.fdJacobian(@(zz) TestPlannerTranscription.cOnly(zz, prob), z);
            Jeqf = TestPlannerTranscription.fdJacobian(@(zz) TestPlannerTranscription.ceqOnly(zz, prob), z);
            for gname = groups(:)'
                rows = strcmp(info.names, gname{1});
                Ga = full(gc(:, rows))'; Gf = Jfd(rows, :);
                err = max(abs(Ga(:) - Gf(:))) / max(1, max(abs(Ga(:))));
                tc.verifyLessThan(err, 1e-6, ['constraint Jacobian: ' gname{1}]);
            end
            Ga = full(gceq)';
            tc.verifyLessThan(max(abs(Ga(:) - Jeqf(:))) / max(1, max(abs(Ga(:)))), 1e-7, 'defect Jacobian');
        end

        function cubicTrajectoryHasZeroDefects(tc)
            % A global cubic has constant jerk: the transcription must represent it exactly.
            prob = TestPlannerTranscription.smallProblem(tc.p, 'minJerk');
            N = prob.N; tf = 3.2; h = tf/N; t = (0:N)' * h;
            c0 = [0.3 -1 2]; c1 = [1 0.5 -0.2]; c2 = [-0.4 0.3 0.1]; c3 = [0.05 -0.02 0.03];
            P = c0 + t.*c1 + t.^2.*c2 + t.^3.*c3;
            V = c1 + 2*t.*c2 + 3*t.^2.*c3;
            A = 2*c2 + 6*t.*c3;
            Jk = repmat(6*c3, N, 1);
            z = TestPlannerTranscription.pack(prob, P, V, A, Jk, tf);
            [~, ceq] = plannerConstraints(z, prob);
            tc.verifyLessThan(max(abs(ceq)), 1e-13);
            % midpoints
            x = unpackDecision(z, prob);
            tm = ((1:N)' - 0.5) * h;
            tc.verifyEqual(x.Ppts(N+2:end, :), c0 + tm.*c1 + tm.^2.*c2 + tm.^3.*c3, 'AbsTol', 1e-13);
            tc.verifyEqual(x.Vpts(N+2:end, :), c1 + 2*tm.*c2 + 3*tm.^2.*c3, 'AbsTol', 1e-13);
            tc.verifyEqual(x.Apts(N+2:end, :), 2*c2 + 6*tm.*c3, 'AbsTol', 1e-13);
            % dense samples
            tr = sampleSolution(z, prob, 7);
            tc.verifyEqual(tr.p, c0 + tr.t.*c1 + tr.t.^2.*c2 + tr.t.^3.*c3, 'AbsTol', 1e-12);
            tc.verifyEqual(tr.v, c1 + 2*tr.t.*c2 + 3*tr.t.^2.*c3, 'AbsTol', 1e-12);
        end

        function defaultGuessSatisfiesDynamicsAndBoundaryConditions(tc)
            prob = TestPlannerTranscription.hopProblem(tc.p, 'energyB', 40);
            [~, ceq] = plannerConstraints(prob.z0, prob);
            tc.verifyLessThan(max(abs(ceq)), 1e-12);
            x = unpackDecision(prob.z0, prob);
            tc.verifyEqual(x.P(end, :), prob.mission.pf, 'AbsTol', 1e-10);
            tc.verifyEqual(x.V(end, :), [0 0 0], 'AbsTol', 1e-10);
            tc.verifyEqual(x.A(end, :), [0 0 0], 'AbsTol', 1e-10);
            tc.verifyTrue(all(prob.z0 >= prob.lb - 1e-10 & prob.z0 <= prob.ub + 1e-10));
        end

        function minJerkDiscreteIsOptimalAndConverges(tc)
            p0 = [0 0 1.5]; pf = [10 -2 3]; T = 6; dd = pf - p0;
            ratio = zeros(1, 3); Ns = [10 20 40];
            for i = 1:numel(Ns)
                N = Ns(i); h = T/N;
                s = minJerkDiscrete(p0, pf, T, N);
                % terminal-state map built INDEPENDENTLY by simulating unit jerks
                B = zeros(3, N);
                for k = 1:N
                    jj = zeros(N, 1); jj(k) = 1; a = 0; v = 0; q = 0;
                    for n = 1:N
                        q = q + h*v + h^2/2*a + h^3/6*jj(n);
                        v = v + h*a + h^2/2*jj(n);
                        a = a + h*jj(n);
                    end
                    B(:, k) = [a; v; q];
                end
                for d = 1:3
                    tc.verifyEqual(B * s.J(:, d), [0; 0; dd(d)], 'AbsTol', 1e-10);
                    % first-order optimality: cost gradient 2hJ lies in range(B')
                    Nb = null(B);
                    tc.verifyLessThan(norm(Nb' * s.J(:, d)) / norm(s.J(:, d)), 1e-10);
                end
                ratio(i) = sum(s.cost) / (720 * sum(dd.^2) / T^5);
            end
            tc.verifyGreaterThanOrEqual(ratio, 1 - 1e-12);   % restriction of the continuous problem
            tc.verifyTrue(all(diff(ratio) < 0));             % monotone convergence
            tc.verifyLessThan(ratio(end), 1.01);
        end

        function simpsonQuadratureMatchesDenseModelB(tc)
            prob = TestPlannerTranscription.hopProblem(tc.p, 'energyB', 40);
            ev = evaluatePlan(prob.z0, prob, 50);
            tc.verifyLessThan(abs(ev.quadRelErr), 1e-4);
            [~, ~, info] = plannerObjective(prob.z0, prob);
            tc.verifyEqual(info.E, ev.EBquad, 'RelTol', 1e-12);
        end

        function validityConstraintIsInnerApproximation(tc)
            % Wide sweep including fast descents; every point the planner accepts
            % (gval >= 0) must be outside Model B's VRS-risk region.
            rng(5);
            M = 20000;
            Vh = 12 * rand(M, 1); Vz = -10 + 13 * rand(M, 1); ang = 2*pi*rand(M, 1);
            V = [Vh.*cos(ang), Vh.*sin(ang), Vz];
            A = 3 * (rand(M, 3) - 0.5);
            w = zeros(1, 3);
            lim = defaultPlannerLimits(tc.p);
            q = nodeQuantities(V, A, w, tc.p, modelAParamsFromModelB(tc.p), lim);
            outB = energyModelB(struct('t', (0:M-1)', 'v', V, 'a', A, 'w', w), tc.p, struct('battery', false));
            vrs = outB.flags.vrsRisk;
            accepted = q.gval >= 0;
            tc.assertGreaterThan(nnz(vrs), 100, 'sweep must reach the VRS region');
            tc.assertGreaterThan(nnz(accepted & q.r2 < 1), 100, 'low-edgewise branch exercised');
            tc.assertGreaterThan(nnz(accepted & q.unvh < -0.5), 100, 'high-edgewise descent branch exercised');
            tc.verifyEqual(nnz(accepted & vrs), 0, 'accepted point inside VRS-risk region');
        end

        function solverInterfaceContract(tc)
            % planTrajectory -> solver call, checked with a mock that has
            % fmincon's signature (runs without the Optimization Toolbox).
            mission = struct('p0', [0 0 1.5], 'pf', [6 2 2.5], 'tfBounds', [2 10]);
            sol = planTrajectory(mission, tc.p, struct('N', 10, 'objective', 'energyB', ...
                'solver', @TestPlannerTranscription.mockFmincon));
            chk = sol.output.checks;
            names = fieldnames(chk);
            for k = 1:numel(names)
                tc.verifyTrue(chk.(names{k}), ['solver contract: ' names{k}]);
            end
            tc.verifyEqual(sol.exitflag, 1);
            tc.verifyEqual(sol.eval.tf, 6, 'AbsTol', 1e-12);   % mean of tfBounds
            tc.verifyLessThan(sol.eval.maxDefect, 1e-12);
        end

        function planTrajectoryReportsMissingSolver(tc)
            tc.assumeTrue(isempty(ver('optim')), 'Optimization Toolbox installed: error path not applicable');
            mission = struct('p0', [0 0 1], 'pf', [3 0 1], 'tf', 3);
            tc.verifyError(@() planTrajectory(mission, tc.p, struct('N', 6)), 'eou:planner:noFmincon');
        end

        function limitOverridesMergeValidityFields(tc)
            lim = defaultPlannerLimits(tc.p, struct('validity', struct('enabled', false), 'vMax', 8));
            tc.verifyFalse(lim.validity.enabled);
            tc.verifyEqual(lim.validity.unMin, -0.2);
            tc.verifyEqual(lim.vMax, 8);
            prob = buildPlannerProblem(struct('p0', [0 0 1], 'pf', [3 0 1], 'tf', 3), tc.p, ...
                struct('N', 6, 'limits', struct('validity', struct('enabled', false))));
            [~, ~, ~, ~, info] = plannerConstraints(prob.z0, prob);
            tc.verifyFalse(any(strcmp(info.names, 'validity')));
        end

        function objectiveIndependentOfInitialGuess(tc)
            % Regression (exp02, 2026-12-02): the jerk normalisation was taken
            % from the initial guess, so a warm start silently changed the
            % problem being solved (a 317-fold weaker jerk penalty after five
            % warm starts). The objective may depend only on z and the mission.
            for o = {'energyB', 'minJerk'}
                prob = TestPlannerTranscription.smallProblem(tc.p, o{1});
                z = TestPlannerTranscription.perturbed(prob, 5);
                xw = unpackDecision(TestPlannerTranscription.perturbed(prob, 6), prob);
                warm = struct('P', xw.P, 'V', xw.V, 'A', xw.A, 'J', 3 * xw.J, 'tf', 5);
                probW = buildPlannerProblem(prob.mission, tc.p, ...
                    struct('N', prob.N, 'objective', o{1}, 'initial', warm));
                tc.verifyEqual(plannerObjective(z, probW), plannerObjective(z, prob), 'RelTol', 1e-12, o{1});
            end
        end

        function jerkRegulariserIsTimeScaleInvariant(tc)
            % Regression (exp02, 2026-12-02): with the normalisation fixed at
            % the initial duration, the regulariser grew as tf^-5 and dominated
            % the energy term in free-time solves (1.8 vs 0.28 at 2.5 s). The
            % same shape flown at a different duration must give the same value;
            % the discrete minimum-jerk shape gives exactly 1.
            prob = TestPlannerTranscription.smallProblem(tc.p, 'minJerk');   % free tf in [2, 8]
            Ts = [2.5 4 7.5]; vals = zeros(size(Ts));
            for k = 1:numel(Ts)
                s = minJerkDiscrete(prob.mission.p0, prob.mission.pf, Ts(k), prob.N);
                z = TestPlannerTranscription.pack(prob, s.P, s.V, s.A, s.J, s.tf);
                vals(k) = plannerObjective(z, prob);
            end
            tc.verifyEqual(vals, ones(size(Ts)), 'RelTol', 1e-10);
        end
    end

    methods (Static)
        function [V, A, w] = randomStates(M, seed)
            rng(seed);
            Vh = 10 * rand(M, 1); Vz = -4 + 7 * rand(M, 1); ang = 2*pi*rand(M, 1);
            V = [Vh.*cos(ang), Vh.*sin(ang), Vz];
            A = 4 * (rand(M, 3) - 0.5);
            w = [1.5 -0.8 0.2];
        end

        function prob = smallProblem(p, objective)
            mission = struct('p0', [0 0 1], 'pf', [5 1 2], 'tfBounds', [2 8], 'w', [1 0.5 0]);
            prob = buildPlannerProblem(mission, p, struct('N', 6, 'objective', objective));
        end

        function prob = hopProblem(p, objective, N)
            mission = struct('p0', [0 0 1.5], 'pf', [10 0 1.5], 'tf', 6);
            prob = buildPlannerProblem(mission, p, struct('N', N, 'objective', objective));
        end

        function z = perturbed(prob, seed)
            % generic interior point: quintic guess + smooth random perturbation
            rng(seed);
            z = prob.z0 + 0.05 * randn(size(prob.z0)) .* max(1, abs(prob.z0));
            z(prob.idx.tf) = 4.3;
        end

        function z = pack(prob, P, V, A, J, tf)
            z = zeros(prob.nz, 1);
            z(prob.idx.p(:)) = P(:); z(prob.idx.v(:)) = V(:);
            z(prob.idx.a(:)) = A(:); z(prob.idx.j(:)) = J(:); z(prob.idx.tf) = tf;
        end

        function g = fdGradient(f, z)
            g = zeros(size(z));
            for i = 1:numel(z)
                hh = 1e-6 * max(1, abs(z(i)));
                e = zeros(size(z)); e(i) = hh;
                g(i) = (f(z + e) - f(z - e)) / (2*hh);
            end
        end

        function J = fdJacobian(f, z)
            f0 = f(z); J = zeros(numel(f0), numel(z));
            for i = 1:numel(z)
                hh = 1e-6 * max(1, abs(z(i)));
                e = zeros(size(z)); e(i) = hh;
                J(:, i) = (f(z + e) - f(z - e)) / (2*hh);
            end
        end

        function [x, fval, exitflag, output, lambda] = mockFmincon(fun, x0, A, b, Aeq, beq, lb, ub, nonlcon, options)
            % Checks fmincon's documented input contract, then returns x0.
            n = numel(x0);
            [f, g] = fun(x0);
            [c, ceq, gc, gceq] = nonlcon(x0);
            [c2, ceq2] = nonlcon(x0);
            ch.x0Column      = iscolumn(x0);
            ch.noLinearIneq  = isempty(A) && isempty(b);
            ch.AeqShape      = size(Aeq, 2) == n && size(Aeq, 1) == numel(beq);
            ch.AeqHoldsAtX0  = max(abs(Aeq * x0 - beq)) < 1e-12;
            ch.boundsShape   = isequal(size(lb), [n 1]) && isequal(size(ub), [n 1]) && all(lb <= ub);
            ch.noEqualBounds = ~any(lb == ub);
            ch.x0InBounds    = all(x0 >= lb & x0 <= ub);
            ch.objScalar     = isscalar(f) && isreal(f) && isfinite(f);
            ch.gradColumn    = isequal(size(g), [n 1]) && isreal(g) && all(isfinite(g));
            ch.cColumn       = iscolumn(c) && iscolumn(ceq) && isreal(c) && isreal(ceq);
            ch.gcShape       = isequal(size(gc), [n numel(c)]) && isreal(gc);
            ch.gceqShape     = isequal(size(gceq), [n numel(ceq)]) && isreal(gceq);
            ch.twoOutputCall = isequal(c, c2) && isequal(ceq, ceq2);
            ch.gradOptions   = options.SpecifyObjectiveGradient && options.SpecifyConstraintGradient;
            x = x0; fval = f; exitflag = 1; lambda = struct();
            output = struct('checks', ch);
        end

        function c = cOnly(z, prob)
            c = plannerConstraints(z, prob);
        end

        function ceq = ceqOnly(z, prob)
            [~, ceq] = plannerConstraints(z, prob);
        end
    end
end
