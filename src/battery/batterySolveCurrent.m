function [I, Vt, feasible] = batterySolveCurrent(P, E, R0)
%BATTERYSOLVECURRENT Battery current that delivers terminal power P.
%
%   [I, Vt, feasible] = batterySolveCurrent(P, E, R0)
%
%   P   power demanded at the battery terminals [W]
%   E   internal source voltage Voc - V1 (OCV minus polarization) [V]
%   R0  ohmic resistance [ohm]
%
%   Solves P = Vt*I with Vt = E - R0*I, taking the physical (low-current)
%   root, written in a cancellation-free form that remains valid as R0 -> 0:
%       I = 2P / (E + sqrt(E^2 - 4 R0 P))
%   A real solution exists only if P <= E^2/(4 R0) (maximum power transfer).
%   Where infeasible, I is set to the maximum-power current E/(2 R0) and
%   feasible(k) = false.

disc     = E.^2 - 4 .* R0 .* P;
feasible = disc >= 0;
I        = 2 .* P ./ (E + sqrt(max(disc, 0)));
if any(~feasible)
    I(~feasible) = E(~feasible) ./ (2 .* R0);
end
Vt = E - R0 .* I;
end
