classdef TestMeasurementAnalysis < matlab.unittest.TestCase
    %TESTMEASUREMENTANALYSIS Measured-energy integration, calibration-error propagation,
    %   and paired-design sample size.

    methods (TestClassSetup)
        function addPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src'), 'IncludingSubfolders', true));
        end
    end

    methods (Static)
        function fl = flight(T, Vmean, Imean, seed)
            rng(seed);
            t = (0:0.01:T)';
            fl.t = t;
            fl.V = Vmean - 0.02*t + 0.05*randn(size(t));
            fl.I = Imean + 2*sin(0.7*t) + 0.3*randn(size(t));
        end
    end

    methods (Test)
        function constantPowerEnergy(tc)
            t = (0:0.1:10)';
            E = measuredEnergy(t, 15*ones(size(t)), 4*ones(size(t)));
            tc.verifyEqual(E, 15*4*10, 'RelTol', 1e-12);
        end

        function calibrationIsApplied(tc)
            t = (0:0.1:10)';
            E = measuredEnergy(t, 15*ones(size(t)), 4*ones(size(t)), ...
                struct('gainV', 1.01, 'offsetV', 0, 'gainI', 0.98, 'offsetI', 0.1));
            tc.verifyEqual(E, (15*1.01)*(4*0.98 + 0.1)*10, 'RelTol', 1e-12);
        end

        function rejectsNonIncreasingTimestamps(tc)
            t = [0; 1; 1; 2; 3]; v = 10*ones(5,1); i = ones(5,1);
            [E, info] = measuredEnergy(t, v, i);
            tc.verifyEqual(info.nonIncreasing, 1);
            tc.verifyEqual(E, 30, 'RelTol', 1e-12);
        end

        function gainErrorCancelsInPairedSaving(tc)
            b = TestMeasurementAnalysis.flight(60, 15, 6, 1);
            o = TestMeasurementAnalysis.flight(45, 15, 7, 2);
            out = pairedSavingUncertainty(b, o, struct('relGainV', 0.01, 'relGainI', 0.02, 'timeScale', 1e-4), 5000);
            tc.verifyLessThan(out.sd_saving, 1e-12);
            tc.verifyGreaterThan(out.sd_E_base / out.E_base, 0.015);   % energies themselves are uncertain
        end

        function offsetErrorDoesNotCancelWhenDurationsDiffer(tc)
            b = TestMeasurementAnalysis.flight(60, 15, 6, 3);
            o = TestMeasurementAnalysis.flight(45, 15, 7, 4);
            sOff = 0.05;
            out = pairedSavingUncertainty(b, o, struct('offsetI', sOff), 20000);
            % First-order prediction: ds/dOffset = -(SV_o*E_b - SV_b*E_o)/E_b^2
            SVb = trapz(b.t, b.V); SVo = trapz(o.t, o.V);
            sens = -(SVo*out.E_base - SVb*out.E_opt) / out.E_base^2;
            tc.verifyEqual(out.sd_saving, abs(sens)*sOff, 'RelTol', 0.05);
            tc.verifyGreaterThan(out.sd_saving, 1e-5);
        end

        function sampleSizeMatchesReferenceValue(tc)
            tc.verifyEqual(pairedSampleSize(0.5, 1, 0.05, 0.80), 34);
            tc.verifyEqual(pairedSampleSize(1.0, 1, 0.05, 0.80), 10);
        end

        function sampleSizeDecreasesWithEffect(tc)
            n = arrayfun(@(d) pairedSampleSize(d, 1), [0.3 0.6 1.2]);
            tc.verifyTrue(all(diff(n) < 0));
        end
    end
end
