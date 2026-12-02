function b = simulateBattery(t, Pbus, p, soc0)
%SIMULATEBATTERY First-order Thevenin battery driven by a terminal-power history.
%
%   b = simulateBattery(t, Pbus, p, soc0)
%
%   t     N-by-1 strictly increasing time [s]
%   Pbus  N-by-1 power drawn at the battery terminals [W]
%   soc0  initial state of charge [-] (default 1); polarization starts relaxed (V1 = 0)
%
%   Circuit:  Vt = Voc(SOC) - V1 - R0*I
%             dV1/dt  = -V1/(R1*C1) + I/C1
%             dSOC/dt = -I / (3600*Q_Ah)
%   Each interval [t_k, t_k+1) holds I_k constant (zero-order hold), and V1
%   is propagated with the exact RC solution for a constant current.
%
%   Output struct b (N-by-1 unless noted):
%     I, Vt, Voc, V1, soc        time histories
%     P_chem = Voc*I             power drawn from the ideal internal source [W]
%     P_loss = R0*I^2 + V1*I     battery internal dissipation [W]
%     feasible                   false where P exceeds the max-power limit
%     E_terminal, E_chem [J]     integrated energies (trapezoid on P samples; E_chem
%                                uses the same ZOH as the state update)
%     charge_Ah                  charge drawn [A h] (ZOH, consistent with SOC)
%     socFinal, socMin, VtMin    scalars

if nargin < 4 || isempty(soc0), soc0 = 1.0; end
t = t(:); Pbus = Pbus(:);
N = numel(t);
assert(numel(Pbus) == N, 'eou:dims', 't and Pbus must have equal length');
assert(all(diff(t) > 0), 'eou:battery:time', 't must be strictly increasing');

R0 = p.battery.R0; R1 = p.battery.R1; C1 = p.battery.C1;
Qc = 3600 * p.battery.capacityAh;   % capacity [C]
tau = R1 * C1;

soc = zeros(N, 1); V1 = zeros(N, 1); I = zeros(N, 1);
Vt  = zeros(N, 1); Voc = zeros(N, 1); feasible = true(N, 1);
soc(1) = soc0;

for k = 1:N
    Voc(k) = batteryOCV(soc(k), p);
    [I(k), Vt(k), feasible(k)] = batterySolveCurrent(Pbus(k), Voc(k) - V1(k), R0);
    if k < N
        dt = t(k+1) - t(k);
        if tau > 0
            decay = exp(-dt / tau);
            V1(k+1) = V1(k) * decay + R1 * (1 - decay) * I(k);
        else
            V1(k+1) = 0;
        end
        soc(k+1) = soc(k) - I(k) * dt / Qc;
    end
end

dt = diff(t);
b.t = t; b.I = I; b.Vt = Vt; b.Voc = Voc; b.V1 = V1; b.soc = soc;
b.P_terminal = Vt .* I;
b.P_chem = Voc .* I;
b.P_loss = R0 .* I.^2 + V1 .* I;
b.feasible   = feasible;
b.E_terminal = trapz(t, Pbus);
b.E_chem     = sum(b.P_chem(1:end-1) .* dt);
b.charge_Ah  = sum(I(1:end-1) .* dt) / 3600;
b.socFinal   = soc(end);
b.socMin     = min(soc);
b.VtMin      = min(Vt);
end
