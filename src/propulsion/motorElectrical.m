function mo = motorElectrical(Omega, Q, p)
%MOTORELECTRICAL Steady-state DC-machine model of a brushless motor + ESC.
%
%   mo = motorElectrical(Omega, Q, p)
%
%   Omega  rotor speed [rad/s] (N-by-1, > 0)
%   Q      aerodynamic load torque per motor [N m] (N-by-1)
%
%   Average-value model (Kt = Ke in SI units):
%     I   = Q/Kt + I0                    motor current [A]
%     V   = Rm*I + Kt*Omega              motor terminal voltage [V]
%     Pm  = V*I = Q*Omega + Rm*I^2 + Kt*I0*Omega
%                 \shaft/   \copper/   \no-load (iron+friction)/
%     Pesc = Pm / eta_esc                ESC input (DC bus) power [W]
%
%   Output struct (per motor, N-by-1): I, V, P_in (motor electrical input),
%   P_copper, P_noload, P_escIn, P_escLoss, overcurrent (logical).

Kt = p.motor.Kt; Rm = p.motor.Rm; I0 = p.motor.I0;

I = Q ./ Kt + I0;
V = Rm .* I + Kt .* Omega;

mo.I         = I;
mo.V         = V;
mo.P_in      = V .* I;
mo.P_copper  = Rm .* I.^2;
mo.P_noload  = Kt .* I0 .* Omega;
mo.P_escIn   = mo.P_in ./ p.esc.eta;
mo.P_escLoss = mo.P_escIn - mo.P_in;
if isfield(p.motor, 'Imax')
    mo.overcurrent = I > p.motor.Imax;
else
    mo.overcurrent = false(size(I));
end
end
