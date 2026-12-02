function out = requiredThrust(v, a, w, p)
%REQUIREDTHRUST Total rotor thrust needed for a point-mass multirotor to follow (v, a).
%
%   out = requiredThrust(v, a, w, p)
%
%   Inputs (world frame ENU, z up, SI units):
%     v  N-by-3 inertial velocity [m/s]
%     a  N-by-3 inertial acceleration [m/s^2]
%     w  N-by-3 or 1-by-3 wind velocity (air velocity w.r.t. ground) [m/s]
%     p  parameter struct (see config/params_example_quad.m)
%
%   Model (translational dynamics, thrust along body z, isotropic drag):
%     m a = Tvec + m g_vec + Faero,   g_vec = [0 0 -g]
%     Faero = -1/2 rho CdA |u| u,     u = v - w  (air-relative velocity)
%     =>  Tvec = m (a + g e_z) - Faero
%
%   Output struct fields:
%     Tvec  N-by-3 thrust vector [N]        T     N-by-1 thrust magnitude [N]
%     nhat  N-by-3 unit thrust direction    u     N-by-3 air-relative velocity [m/s]
%     Faero N-by-3 airframe drag force [N]  tilt  N-by-1 angle between thrust and +z [rad]

narginchk(4, 4);
N = size(v, 1);
assert(isequal(size(v), [N 3]) && isequal(size(a), [N 3]), ...
    'eou:dims', 'v and a must be N-by-3');
if isequal(size(w), [1 3])
    w = repmat(w, N, 1);
end
assert(isequal(size(w), [N 3]), 'eou:dims', 'w must be N-by-3 or 1-by-3');

m   = p.vehicle.mass;
g   = p.env.g;
rho = p.env.rho;

u     = v - w;
speed = sqrt(sum(u.^2, 2));
Faero = -0.5 * rho * p.aero.CdA .* speed .* u;

Tvec = m .* (a + [0 0 g]) - Faero;
T    = sqrt(sum(Tvec.^2, 2));

out.Tvec  = Tvec;
out.T     = T;
out.nhat  = Tvec ./ T;
out.u     = u;
out.Faero = Faero;
out.tilt  = acos(min(1, max(-1, Tvec(:, 3) ./ T)));
end
