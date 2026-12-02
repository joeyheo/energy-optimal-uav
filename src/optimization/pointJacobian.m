function G = pointJacobian(dfdv, dfda, dfdp, x, prob)
%POINTJACOBIAN Chain rule from per-point derivatives to the decision vector.
%
%   G = pointJacobian(dfdv, dfda, dfdp, x, prob)
%
%   dfdv, dfda, dfdp  (2N+1)-by-3 derivatives of a per-point scalar f with
%                     respect to that point's velocity, acceleration, position
%                     (pass [] for zero). Rows 1..N+1 are nodes, rows N+2..2N+1
%                     are interval midpoints (see unpackDecision).
%   G                 sparse (2N+1)-by-nz Jacobian d f_i / d z.

N = prob.N; idx = prob.idx; h = x.h; nN = N + 1; k = (1:N)';
M = 2*N + 1;
if isempty(dfdv), dfdv = zeros(M, 3); end
if isempty(dfda), dfda = zeros(M, 3); end
if isempty(dfdp), dfdp = zeros(M, 3); end

rN = (1:nN)'; rM = nN + k;
Dv = dfdv(rM, :); Da = dfda(rM, :); Dp = dfdp(rM, :);

nnzEst = 3*3*nN + 3*4*N + N;
I = zeros(nnzEst, 1); Jc = I; S = I; n = 0;
    function add(r, c, s)
        m = numel(r); I(n+1:n+m) = r; Jc(n+1:n+m) = c; S(n+1:n+m) = s; n = n + m;
    end
for d = 1:3
    % nodes
    add(rN, idx.p(:, d), dfdp(rN, d));
    add(rN, idx.v(:, d), dfdv(rN, d));
    add(rN, idx.a(:, d), dfda(rN, d));
    % midpoints
    add(rM, idx.p(k, d), Dp(:, d));
    add(rM, idx.v(k, d), Dp(:, d)*h/2 + Dv(:, d));
    add(rM, idx.a(k, d), Dp(:, d)*h^2/8 + Dv(:, d)*h/2 + Da(:, d));
    add(rM, idx.j(:, d), Dp(:, d)*h^3/48 + Dv(:, d)*h^2/8 + Da(:, d)*h/2);
end
% d(midpoint state)/d tf = d/dh * (1/N)
dPm = x.V(k, :)/2 + h*x.A(k, :)/4 + h^2*x.J/16;
dVm = x.A(k, :)/2 + h*x.J/4;
dAm = x.J/2;
add(rM, repmat(idx.tf, N, 1), sum(Dp .* dPm + Dv .* dVm + Da .* dAm, 2) / N);

G = sparse(I(1:n), Jc(1:n), S(1:n), M, prob.nz);
end
