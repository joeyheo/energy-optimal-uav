function s = minJerkDiscrete(p0, pf, tf, N)
%MINJERKDISCRETE Exact minimum-jerk rest-to-rest trajectory with piecewise-constant jerk.
%
%   s = minJerkDiscrete(p0, pf, tf, N)
%
%   Solves, per axis and in closed form,
%       min  h * sum_k j_k^2     s.t.  a_N = 0,  v_N = 0,  p_N = pf
%   for the exact triple integrator with N constant-jerk intervals of
%   length h = tf/N, starting at rest at p0. The terminal state is linear in
%   the jerk, x_N = B j, so the minimiser is the minimum-norm solution
%   j = B' (B B')^{-1} r. This is the global optimum of the planner's
%   'minJerk' objective whenever no path constraint is active, and it
%   converges to the quintic (cost 720 d^2/tf^5) as N grows; for finite N
%   its cost is never below the continuous optimum, because piecewise-constant
%   jerk is a restriction of the continuous problem.
%
%   s: struct with P, V, A ((N+1)-by-3), J (N-by-3), tf, cost (1-by-3 per-axis
%   jerk integral).

p0 = p0(:)'; pf = pf(:)';
h = tf / N; k = (1:N)';
% terminal-state sensitivities to each interval's jerk (derived from the exact update)
B = [h * ones(1, N);
     h^2 * (N - k' + 0.5);
     h^3 * ((N - k') .* (N - k' + 1) / 2 + 1/6)];
S = diag(1 ./ [h; h^2 * N; h^3 * N^2]);   % row scaling for conditioning
Bs = S * B;
J = zeros(N, 3);
for d = 1:3
    r = S * [0; 0; pf(d) - p0(d)];
    J(:, d) = Bs' * ((Bs * Bs') \ r);
end
P = zeros(N+1, 3); V = P; A = P; P(1, :) = p0;
for i = 1:N
    A(i+1, :) = A(i, :) + h * J(i, :);
    V(i+1, :) = V(i, :) + h * A(i, :) + h^2/2 * J(i, :);
    P(i+1, :) = P(i, :) + h * V(i, :) + h^2/2 * A(i, :) + h^3/6 * J(i, :);
end
s = struct('P', P, 'V', V, 'A', A, 'J', J, 'tf', tf, 'cost', h * sum(J.^2, 1));
end
