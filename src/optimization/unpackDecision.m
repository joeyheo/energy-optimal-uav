function x = unpackDecision(z, prob)
%UNPACKDECISION Split the planner decision vector and form midpoint states.
%
%   x = unpackDecision(z, prob) returns node states x.P, x.V, x.A ((N+1)-by-3),
%   jerk x.J (N-by-3), duration x.tf, step x.h, and the stacked evaluation
%   points [nodes; midpoints] x.Ppts, x.Vpts, x.Apts ((2N+1)-by-3), where the
%   midpoint of interval k follows exactly from the piecewise-constant jerk:
%     a_m = a_k + h/2 j_k
%     v_m = v_k + h/2 a_k + h^2/8 j_k
%     p_m = p_k + h/2 v_k + h^2/8 a_k + h^3/48 j_k

N = prob.N; idx = prob.idx;
x.P  = z(idx.p); x.V = z(idx.v); x.A = z(idx.a); x.J = z(idx.j);
x.tf = z(idx.tf);
x.h  = x.tf / N;
h = x.h; k = 1:N;
Am = x.A(k, :) + h/2 * x.J;
Vm = x.V(k, :) + h/2 * x.A(k, :) + h^2/8 * x.J;
Pm = x.P(k, :) + h/2 * x.V(k, :) + h^2/8 * x.A(k, :) + h^3/48 * x.J;
x.Ppts = [x.P; Pm];
x.Vpts = [x.V; Vm];
x.Apts = [x.A; Am];
end
