function traj = steadyFlightTrajectory(vel, duration, dt)
%STEADYFLIGHTTRAJECTORY Constant-velocity (unaccelerated) flight segment.
%
%   traj = steadyFlightTrajectory(vel, duration, dt)
%
%   vel       1-by-3 constant inertial velocity [m/s] (world ENU)
%   duration  segment length [s];  dt  sample period [s]
%
%   Returns struct with fields t, p, v, a. Used for steady power curves
%   (hover, level cruise, steady climb/descent).

t = (0:dt:duration)';
if t(end) < duration, t(end+1) = duration; end
N = numel(t);
traj.t = t;
traj.v = repmat(vel(:)', N, 1);
traj.a = zeros(N, 3);
traj.p = t .* vel(:)';
end
