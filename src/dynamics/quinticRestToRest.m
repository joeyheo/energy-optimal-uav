function traj = quinticRestToRest(p0, p1, Tf, dt)
%QUINTICRESTTOREST Straight-line rest-to-rest trajectory with a quintic time scaling.
%
%   traj = quinticRestToRest(p0, p1, Tf, dt)
%
%   p0, p1  1-by-3 start and end positions [m] (world ENU)
%   Tf      duration [s];  dt  sample period [s]
%
%   s(tau) = 10 tau^3 - 15 tau^4 + 6 tau^5,  tau = t/Tf, so velocity and
%   acceleration are zero at both ends. This is the minimum-jerk profile for
%   a rest-to-rest straight line and serves as a simple baseline.
%
%   Returns struct with fields t, p, v, a (N-by-1 / N-by-3).

t   = (0:dt:Tf)';
if t(end) < Tf, t(end+1) = Tf; end
tau = t / Tf;
s   = 10*tau.^3 - 15*tau.^4 + 6*tau.^5;
sd  = (30*tau.^2 - 60*tau.^3 + 30*tau.^4) / Tf;
sdd = (60*tau - 180*tau.^2 + 120*tau.^3) / Tf^2;
d   = p1(:)' - p0(:)';
traj.t = t;
traj.p = p0(:)' + s .* d;
traj.v = sd .* d;
traj.a = sdd .* d;
end
