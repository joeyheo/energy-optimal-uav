function p = params_example_quad()
%PARAMS_EXAMPLE_QUAD Illustrative parameter set for a generic ~1 kg quadrotor.
%
%   p = params_example_quad() returns a parameter struct used to exercise
%   and test the energy models before the experimental platform is chosen.
%
%   STATUS: ILLUSTRATIVE. None of these values are measured. They were
%   chosen to be mutually consistent and physically plausible for a 1 kg,
%   10-inch-propeller, 4S quadrotor (hover figure of merit ~0.68, motor
%   efficiency ~0.86 at hover, hover electrical power ~80 W). They must be
%   replaced by bench- and flight-identified values (docs/experimental_protocol.md)
%   before any result is reported as a prediction for a real aircraft.
%
%   Conventions: SI units throughout; world frame ENU (z up); body frame
%   FLU (x forward, y left, z up); thrust acts along +z_body.
%   See docs/mathematical_formulation.md.

% ---------------------------------------------------------------- environment
p.env.rho = 1.225;            % air density [kg/m^3] (ISA sea level)
p.env.g   = 9.80665;          % gravitational acceleration [m/s^2] (standard)

% -------------------------------------------------------------------- vehicle
p.vehicle.name     = 'illustrative_1kg_quad';
p.vehicle.mass     = 1.0;     % total take-off mass incl. battery [kg]
p.vehicle.nRotors  = 4;       % number of rotors [-]

% ----------------------------------------------------------- airframe drag
% Isotropic equivalent flat-plate drag area C_D*A [m^2]; F = -1/2 rho CdA |u| u.
p.aero.CdA = 0.015;

% --------------------------------------------------------------------- rotor
p.rotor.radius   = 0.127;     % rotor radius R [m] (10-inch propeller)
p.rotor.nBlades  = 2;         % blades per rotor [-]
p.rotor.solidity = 0.10;      % sigma = Nb*c/(pi*R) [-]
p.rotor.Cd0      = 0.03;      % mean blade profile drag coefficient [-]
p.rotor.Kmu      = 4.65;      % profile-power advance-ratio factor (1 + K mu^2) [-]
p.rotor.kappa    = 1.15;      % induced-power correction factor [-]
p.rotor.CT       = 0.014;     % thrust coeff., T = CT*rho*A*(Omega*R)^2 (helicopter convention) [-]
p.rotor.OmegaMax = 1100;      % maximum rotor speed [rad/s]

% --------------------------------------------------------------------- motor
% Brushless DC motor treated as a DC machine (trapezoidal-commutation average model).
p.motor.Kv   = 700;           % speed constant [rpm/V]
p.motor.Kt   = 60/(2*pi*p.motor.Kv);  % torque constant = back-EMF constant [N m/A] = [V s/rad]
p.motor.Rm   = 0.10;          % phase-to-phase winding resistance [ohm]
p.motor.I0   = 0.30;          % no-load current [A]
p.motor.Imax = 25;            % continuous current limit [A]

% ----------------------------------------------------------------------- ESC
p.esc.eta = 0.95;             % ESC efficiency (constant) [-]

% ------------------------------------------------------------------ avionics
p.avionics.P = 3.0;           % flight controller, radios, sensors [W]

% ------------------------------------------------------------------- battery
% First-order Thevenin equivalent circuit, pack level.
p.battery.nSeries     = 4;        % cells in series [-]
p.battery.capacityAh  = 3.0;      % rated capacity [A h]
p.battery.R0          = 0.030;    % ohmic resistance incl. wiring [ohm]
p.battery.R1          = 0.010;    % polarization resistance [ohm]
p.battery.C1          = 2000;     % polarization capacitance [F]  (tau = 20 s)
p.battery.socReserve  = 0.20;     % minimum allowed SOC at mission end [-]
% Per-cell open-circuit voltage vs state of charge.
% ILLUSTRATIVE generic LiPo curve -- NOT a measured or vendor curve.
p.battery.ocvSoc  = [0.00 0.05 0.10 0.20 0.30 0.40 0.50 0.60 0.70 0.80 0.90 1.00];
p.battery.ocvCell = [3.30 3.55 3.65 3.72 3.76 3.79 3.82 3.87 3.93 4.00 4.08 4.20];

% ---------------------------------------------------------------- provenance
p.provenance = struct( ...
    'status', 'ILLUSTRATIVE', ...
    'source', ['Hand-chosen, mutually consistent values for code verification only. ' ...
               'No value is measured or taken from a datasheet.'], ...
    'date',   '2026-12-01');
end
