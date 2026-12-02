function ev = evaluatePlan(z, prob, nSub)
%EVALUATEPLAN Post-hoc, solver-independent evaluation of a transcribed trajectory.
%
%   ev = evaluatePlan(z, prob)
%   ev = evaluatePlan(z, prob, nSub)       % dense samples per interval (default 20)
%
%   Used identically for optimizer outputs and for baselines (any decision
%   vector, e.g. prob.z0 = the minimum-jerk quintic), so every method is
%   scored by the same code:
%     ev.EB, ev.EA      Model B / Model A battery-terminal energy [J] on the
%                       dense samples (trapezoidal, as in energyModelB/A)
%     ev.EBquad         Model B energy from the planner's Simpson quadrature [J]
%     ev.quadRelErr     (EBquad - EB)/EB  (transcription accuracy)
%     ev.maxDefect      largest dynamics defect (inf-norm of ceq)
%     ev.maxViolation   largest scaled path-constraint value, max(c) (<= 0 feasible)
%     ev.worst          name of the constraint group attaining maxViolation
%     ev.minValidity    smallest validity margin gval over the 2N+1 points
%     ev.denseValid     energyModelB's own validity verdict on the dense samples
%     ev.flags          counts of energyModelB flags on the dense samples
%     ev.jerkIntegral   int |j|^2 dt;   ev.tf  duration [s]
%     ev.traj, ev.outB, ev.outA   dense trajectory and full model outputs

if nargin < 3, nSub = 20; end
traj = sampleSolution(z, prob, nSub);
outB = energyModelB(traj, prob.p, struct('battery', true));
pq = prob.p; pq.modelA = prob.pa;
outA = energyModelA(traj, pq);

[c, ceq, ~, ~, cinfo] = plannerConstraints(z, prob);
x = unpackDecision(z, prob);
N = prob.N;
wn = 2*ones(N+1, 1); wn([1 end]) = 1; wq = (x.h/6) * [wn; 4*ones(N, 1)];

ev.tf = x.tf;
ev.EB = outB.E.bus;
ev.EA = outA.E.bus;
ev.EBquad = wq' * cinfo.q.PB;
ev.quadRelErr = (ev.EBquad - ev.EB) / ev.EB;
ev.maxDefect = max(abs(ceq));
[ev.maxViolation, iw] = max(c);
ev.worst = cinfo.names{iw};
ev.minValidity = min(cinfo.q.gval);
ev.denseValid = outB.valid;
fl = outB.flags; fn = fieldnames(fl);
for k = 1:numel(fn), ev.flags.(fn{k}) = nnz(fl.(fn{k})); end
ev.jerkIntegral = x.h * sum(x.J(:).^2);
ev.traj = traj; ev.outB = outB; ev.outA = outA;
end
