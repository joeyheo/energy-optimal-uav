function traj = sampleSolution(z, prob, nSub)
%SAMPLESOLUTION Dense, exact samples of a transcribed trajectory.
%
%   traj = sampleSolution(z, prob)         % 20 samples per interval
%   traj = sampleSolution(z, prob, nSub)
%
%   Between nodes the jerk is constant, so position, velocity and
%   acceleration are the exact cubic/quadratic/linear polynomials of the
%   triple integrator, started from each interval's node state. The samples
%   therefore show any defect the solver left (they are NOT re-integrated
%   from the start). traj has fields t (column), p, v, a, j (rows = samples)
%   and w (the planning wind), ready for energyModelA/energyModelB.

if nargin < 3 || isempty(nSub), nSub = 20; end
x = unpackDecision(z, prob);
N = prob.N; h = x.h;
s = (0:nSub-1)' * (h / nSub);                    % local time inside an interval
K = N * nSub + 1;
t = zeros(K, 1); P = zeros(K, 3); V = P; A = P; J = P;
for k = 1:N
    r = (k-1)*nSub + (1:nSub);
    jk = x.J(k, :); ak = x.A(k, :); vk = x.V(k, :); pk = x.P(k, :);
    t(r)    = (k-1)*h + s;
    J(r, :) = repmat(jk, nSub, 1);
    A(r, :) = ak + s .* jk;
    V(r, :) = vk + s .* ak + s.^2/2 .* jk;
    P(r, :) = pk + s .* vk + s.^2/2 .* ak + s.^3/6 .* jk;
end
t(K) = x.tf; P(K, :) = x.P(end, :); V(K, :) = x.V(end, :); A(K, :) = x.A(end, :);
J(K, :) = x.J(end, :);
traj = struct('t', t, 'p', P, 'v', V, 'a', A, 'j', J, 'w', prob.w);
end
