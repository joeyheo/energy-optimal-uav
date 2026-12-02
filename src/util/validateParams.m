function validateParams(p)
%VALIDATEPARAMS Check that a parameter struct is complete and physically admissible.
%   validateParams(p) throws an error with identifier 'eou:params:*' if a
%   required field is missing or a value is outside its physical domain.

required = { ...
    'env.rho', 'env.g', 'vehicle.mass', 'vehicle.nRotors', 'aero.CdA', ...
    'rotor.radius', 'rotor.solidity', 'rotor.Cd0', 'rotor.Kmu', 'rotor.kappa', ...
    'rotor.CT', 'motor.Kt', 'motor.Rm', 'motor.I0', 'esc.eta', 'avionics.P', ...
    'battery.nSeries', 'battery.capacityAh', 'battery.R0', 'battery.R1', ...
    'battery.C1', 'battery.ocvSoc', 'battery.ocvCell'};

for k = 1:numel(required)
    parts = strsplit(required{k}, '.');
    if ~isfield(p, parts{1}) || ~isfield(p.(parts{1}), parts{2})
        error('eou:params:missing', 'Missing parameter p.%s', required{k});
    end
end

positive = {p.env.rho, p.env.g, p.vehicle.mass, p.rotor.radius, p.rotor.solidity, ...
            p.rotor.CT, p.motor.Kt, p.battery.capacityAh, p.battery.C1};
names    = {'env.rho','env.g','vehicle.mass','rotor.radius','rotor.solidity', ...
            'rotor.CT','motor.Kt','battery.capacityAh','battery.C1'};
for k = 1:numel(positive)
    if ~(isscalar(positive{k}) && positive{k} > 0)
        error('eou:params:domain', 'p.%s must be a positive scalar', names{k});
    end
end

nonneg = [p.aero.CdA, p.rotor.Cd0, p.rotor.Kmu, p.motor.Rm, p.motor.I0, ...
          p.avionics.P, p.battery.R0, p.battery.R1];
if any(nonneg < 0)
    error('eou:params:domain', 'Drag, loss, and resistance parameters must be >= 0');
end
if p.rotor.kappa < 1
    error('eou:params:domain', 'Induced-power factor kappa must be >= 1 (ideal = 1)');
end
if ~(p.esc.eta > 0 && p.esc.eta <= 1)
    error('eou:params:domain', 'ESC efficiency must lie in (0, 1]');
end
if p.vehicle.nRotors < 1 || mod(p.vehicle.nRotors, 1) ~= 0
    error('eou:params:domain', 'nRotors must be a positive integer');
end
soc = p.battery.ocvSoc(:); ocv = p.battery.ocvCell(:);
if numel(soc) ~= numel(ocv) || any(diff(soc) <= 0) || soc(1) > 0 || soc(end) < 1
    error('eou:params:ocv', 'OCV table must be strictly increasing in SOC and span [0, 1]');
end
if any(diff(ocv) < 0)
    error('eou:params:ocv', 'OCV must be non-decreasing in SOC');
end
end
