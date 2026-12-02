function pa = modelAParamsFromModelB(p)
%MODELAPARAMSFROMMODELB Hover-consistent Model A parameters derived from Model B.
%
%   pa = modelAParamsFromModelB(p) returns
%     pa.Ph   battery-terminal power in steady hover predicted by Model B [W]
%     pa.Pav  avionics power [W]
%     pa.eta  incremental mechanical-to-electrical efficiency at hover [-]:
%               eta = eta_esc * Kt*Omega / (Kt*Omega + 2*Rm*I)
%             i.e. (dP_shaft / dP_bus) at constant rotor speed, from
%             P_motor = Q*Omega + Rm*I^2 + Kt*I0*Omega with I = Q/Kt + I0.
%
%   This is for illustrative, internally consistent comparisons only.
%   For real aircraft, Ph and eta are identified from flight data.

hover.t = [0; 1];
hover.v = zeros(2, 3);
hover.a = zeros(2, 3);
b = energyModelB(hover, p, struct('battery', false));

Omega = b.rotor.Omega(1);
I     = b.motor.I(1);
Kt    = p.motor.Kt;

pa.Ph  = b.P.bus(1);
pa.Pav = p.avionics.P;
pa.eta = p.esc.eta * Kt * Omega / (Kt * Omega + 2 * p.motor.Rm * I);
pa.source = 'Derived from Model B at hover (modelAParamsFromModelB)';
end
