function lim = defaultPlannerLimits(p, overrides)
%DEFAULTPLANNERLIMITS Physical and model-validity limits shared by every planning method.
%
%   lim = defaultPlannerLimits(p)
%   lim = defaultPlannerLimits(p, overrides)   % struct; its fields replace defaults
%
%   All methods (minimum jerk, minimum time, energy-optimal with Model A or B)
%   are planned under the SAME limits, evaluated with the Model B vehicle
%   physics, so comparisons differ only in the objective.
%
%   Fields:
%     tiltMax   [rad]  maximum thrust-vector tilt (default 40 deg)
%     Tmin      [N]    minimum total thrust (default 0.3 m g)
%     Tmax      [N]    rotor-speed limit: nR*CT*rho*A*(OmegaMax R)^2
%     ImMax     [A]    motor current limit (p.motor.Imax)
%     Ebat      [V]    conservative internal battery voltage = OCV at the reserve SOC
%     PbusMax   [W]    0.8 * Ebat^2/(4 R0)  (80% of the maximum-power-transfer limit)
%     vMax      [m/s]  speed limit (default 15)
%     validity  struct: momentum-theory validity constraint (see formulation 9.1)
%       .enabled (true) .unMin (-0.2) .utMin (1) .r2c ((1.25)^2) .k (10)
%       .margin (0.02) .span (1.8 = unMin - (-2))
%     energyBudget [J] optional cap on Model B mission energy (default Inf: off)

m = p.vehicle.mass; g = p.env.g; Ad = pi * p.rotor.radius^2;

lim.tiltMax = deg2rad(40);
lim.Tmin    = 0.3 * m * g;
if isfield(p.rotor, 'OmegaMax')
    lim.Tmax = p.vehicle.nRotors * p.rotor.CT * p.env.rho * Ad * (p.rotor.OmegaMax * p.rotor.radius)^2;
else
    lim.Tmax = 3 * m * g;
end
lim.ImMax   = p.motor.Imax;
lim.Ebat    = batteryOCV(p.battery.socReserve, p);
lim.PbusMax = 0.8 * lim.Ebat^2 / (4 * p.battery.R0);
lim.vMax    = 15;
lim.validity = struct('enabled', true, 'unMin', -0.2, 'utMin', 1, 'r2c', 1.25^2, ...
                      'k', 10, 'margin', 0.02, 'span', 1.8);
lim.energyBudget = Inf;

if nargin > 1 && ~isempty(overrides)
    fn = fieldnames(overrides);
    for k = 1:numel(fn)
        if strcmp(fn{k}, 'validity')
            vf = fieldnames(overrides.validity);
            for j = 1:numel(vf), lim.validity.(vf{j}) = overrides.validity.(vf{j}); end
        else
            lim.(fn{k}) = overrides.(fn{k});
        end
    end
end
end
