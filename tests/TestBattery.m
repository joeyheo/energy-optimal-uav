classdef TestBattery < matlab.unittest.TestCase
    %TESTBATTERY Thevenin battery: power delivery, coulomb counting, limits.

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
        function zeroPowerKeepsStateAndOpenCircuitVoltage(tc)
            t = (0:1:60)'; b = simulateBattery(t, zeros(size(t)), tc.p, 0.8);
            tc.verifyEqual(b.I, zeros(size(t)), 'AbsTol', 1e-15);
            tc.verifyEqual(b.soc, 0.8 * ones(size(t)), 'AbsTol', 1e-15);
            tc.verifyEqual(b.Vt, b.Voc, 'AbsTol', 1e-12);
        end

        function deliversRequestedTerminalPower(tc)
            t = (0:0.1:300)'; P = 80 + 40*sin(0.05*t);
            b = simulateBattery(t, P, tc.p, 1.0);
            tc.verifyTrue(all(b.feasible));
            tc.verifyEqual(b.Vt .* b.I, P, 'RelTol', 1e-12);
        end

        function coulombCountingConsistentWithSoc(tc)
            t = (0:0.05:200)'; P = 100 * ones(size(t));
            b = simulateBattery(t, P, tc.p, 0.95);
            tc.verifyEqual(0.95 - b.socFinal, b.charge_Ah / tc.p.battery.capacityAh, 'RelTol', 1e-12);
        end

        function internalEnergyExceedsTerminalEnergy(tc)
            t = (0:0.05:200)'; P = 100 * ones(size(t));
            b = simulateBattery(t, P, tc.p, 1.0);
            tc.verifyGreaterThan(b.E_chem, b.E_terminal);
            tc.verifyGreaterThanOrEqual(b.P_loss, 0);
        end

        function voltageSagIncreasesCurrentAsSocFalls(tc)
            t = (0:1:400)'; P = 120 * ones(size(t));
            b = simulateBattery(t, P, tc.p, 0.9);
            tc.verifyTrue(all(diff(b.I(5:end)) > 0));
        end

        function flagsPowerAboveMaximumTransfer(tc)
            Voc = batteryOCV(0.5, tc.p);
            Pmax = Voc^2 / (4 * tc.p.battery.R0);
            [~, ~, ok] = batterySolveCurrent([0.5*Pmax; 1.01*Pmax], [Voc; Voc], tc.p.battery.R0);
            tc.verifyEqual(ok, [true; false]);
        end

        function currentSolutionHasCorrectZeroResistanceLimit(tc)
            [I, Vt] = batterySolveCurrent(100, 15, 0);
            tc.verifyEqual(I, 100/15, 'RelTol', 1e-14);
            tc.verifyEqual(Vt, 15, 'RelTol', 1e-14);
        end

        function ocvIsMonotoneAndScalesWithSeriesCells(tc)
            s = linspace(0, 1, 501)';
            V = batteryOCV(s, tc.p);
            tc.verifyTrue(all(diff(V) >= 0));
            tc.verifyEqual(V(end), tc.p.battery.nSeries * tc.p.battery.ocvCell(end), 'RelTol', 1e-14);
        end
    end
end
