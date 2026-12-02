function [J, gJ, info] = plannerObjective(z, prob)
%PLANNEROBJECTIVE Objective and analytic gradient of the trajectory-planning NLP.
%
%   [J, gJ] = plannerObjective(z, prob)
%
%   energyA / energyB:  J = E/Eref + epsJ * R
%                       E = Simpson quadrature of the model's battery-terminal
%                       power over the 2N+1 evaluation points.
%   minJerk:            J = R
%   minTime:            J = tf/tref
%   R = tf^5 * (int |j|^2 dt) / Jref is the jerk ROUGHNESS of the trajectory
%   shape in normalised time tau = t/tf (exact for piecewise-constant jerk);
%   Jref is the same quantity for the discrete minimum-jerk trajectory, so
%   R = 1 for minimum jerk at ANY duration. Normalising by the shape, not by
%   the duration-dependent jerk integral, keeps the regulariser from biasing
%   the duration in free-time solves.
%   info.E (model energy, J), info.jerkIntegral (int |j|^2 dt), info.roughness (R).

x = unpackDecision(z, prob);
N = prob.N; idx = prob.idx; h = x.h;

jInt = h * sum(x.J(:).^2);
s5   = x.tf^5 / prob.Jref;
R    = s5 * jInt;
dR   = zeros(prob.nz, 1);
dR(idx.j(:)) = s5 * 2 * h * x.J(:);
dR(idx.tf)   = 6 * R / x.tf;          % R = tf^6/(N Jref) * sum(J.^2)

info.jerkIntegral = jInt;
info.roughness = R;
info.E = NaN;

switch prob.objective
    case {'energyA', 'energyB'}
        fld = 'PB'; if strcmp(prob.objective, 'energyA'), fld = 'PA'; end
        [q, dv, da] = nodeGradients(x.Vpts, x.Apts, prob.w, prob.p, prob.pa, prob.lim);
        wq = simpsonWeights(N, h);
        E  = wq' * q.(fld);
        G  = pointJacobian(dv.(fld), da.(fld), [], x, prob);
        dE = (wq' * G)';
        dE(idx.tf) = dE(idx.tf) + E / x.tf;
        J  = E / prob.Eref + prob.epsJ * R;
        gJ = dE / prob.Eref + prob.epsJ * dR;
        info.E = E;
    case 'minJerk'
        J  = R;
        gJ = dR;
    case 'minTime'
        J  = x.tf / prob.tref;
        gJ = zeros(prob.nz, 1); gJ(idx.tf) = 1 / prob.tref;
end
end

function wq = simpsonWeights(N, h)
% Composite Simpson on [nodes; midpoints]: (h/6)(f_k + 4 f_m + f_{k+1}).
wn = 2 * ones(N + 1, 1); wn([1 end]) = 1;
wq = (h / 6) * [wn; 4 * ones(N, 1)];
end
