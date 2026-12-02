function [q, dv, da] = nodeGradients(V, A, w, p, pa, lim)
%NODEGRADIENTS Values and exact first derivatives of nodeQuantities by complex step.
%
%   [q, dv, da] = nodeGradients(V, A, w, p, pa, lim)
%
%   q   struct of M-by-1 values (see nodeQuantities)
%   dv  struct with the same fields, each M-by-3: d q.f(i) / d V(i, :)
%   da  struct with the same fields, each M-by-3: d q.f(i) / d A(i, :)
%
%   Each point's outputs depend only on that point's (V, A), so six
%   vectorised complex evaluations give all derivatives. The complex-step
%   derivative imag(f(x + i h))/h has no subtractive cancellation, so h can
%   be tiny (1e-30) and the result is exact to round-off.

hcs = 1e-30;
q  = nodeQuantities(V, A, w, p, pa, lim);
fn = fieldnames(q);
M  = size(V, 1);
for k = 1:numel(fn)
    dv.(fn{k}) = zeros(M, 3);
    da.(fn{k}) = zeros(M, 3);
end
for d = 1:3
    E = zeros(M, 3); E(:, d) = 1i * hcs;
    qv = nodeQuantities(V + E, A, w, p, pa, lim);
    qa = nodeQuantities(V, A + E, w, p, pa, lim);
    for k = 1:numel(fn)
        dv.(fn{k})(:, d) = imag(qv.(fn{k})) / hcs;
        da.(fn{k})(:, d) = imag(qa.(fn{k})) / hcs;
    end
end
end
