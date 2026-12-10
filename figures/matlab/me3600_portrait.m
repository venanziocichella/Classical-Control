function me3600_portrait(ax, A, seeds, varargin)
%ME3600_PORTRAIT  Phase portrait of xdot = A x (2 states) on the axes AX.
%   Draws the direction field (gray arrows), the trajectory through each
%   column of SEEDS (forward and backward in time, clipped to the axes), an
%   arrowhead on each trajectory, the real eigenvector lines (dashed) and the
%   equilibrium. Axis limits, labels and titles must be final before calling.
%   Options: 'Color' (blue), 'LineWidth' (0.9), 'Field' (true), 'Eig' (true),
%   'T' (time span, automatic), 'Arrow' (0.45, fraction of the arc length),
%   'Backward' (true: also draw each trajectory backward in time).
S = me3600_plotstyle();
o = struct('Color', S.blue, 'LineWidth', 0.9, 'Field', true, 'Eig', true, ...
           'T', [], 'Arrow', 0.45, 'Backward', true);
for k = 1:2:numel(varargin), o.(varargin{k}) = varargin{k+1}; end
xl = ax.XLim; yl = ax.YLim;
lam = eig(A);
if o.Field
    [X1, X2] = meshgrid(linspace(xl(1), xl(2), 15), linspace(yl(1), yl(2), 15));
    U = A(1, 1)*X1 + A(1, 2)*X2; W = A(2, 1)*X1 + A(2, 2)*X2;
    % normalize on the page, so that every arrow has the same length
    n = hypot(U/diff(xl), W/diff(yl)); n(n == 0) = 1;
    quiver(ax, X1, X2, U./n/22, W./n/22, 0, ...
           'Color', [0.72 0.72 0.72], 'LineWidth', 0.5, 'MaxHeadSize', 0.6);
end
if o.Eig && isreal(lam)
    [V, ~] = eig(A);
    for k = 1:2
        v = V(:, k)/norm(V(:, k))*10*max(abs([xl yl]));
        plot(ax, [-v(1) v(1)], [-v(2) v(2)], '--', 'Color', S.gray, 'LineWidth', 0.8);
    end
end
T = o.T;
if isempty(T)
    s = abs(real(lam)); s = min(s(s > 1e-9));
    if isempty(s), T = 2*pi/max(abs(imag(lam))); else, T = min(6/s, 20); end
end
if o.Backward, t = linspace(-T, T, 2001); else, t = linspace(0, T, 1001); end
[V, L] = eig(A); E = @(tt) real(V*diag(exp(diag(L)*tt))/V);   % e^{At}
if rank(V) < 2, E = @(tt) expm(A*tt); end
P = cell(1, size(seeds, 2));
for j = 1:size(seeds, 2)
    X = zeros(2, numel(t));
    for k = 1:numel(t), X(:, k) = E(t(k))*seeds(:, j); end
    in = X(1, :) >= 1.02*xl(1) & X(1, :) <= 1.02*xl(2) & X(2, :) >= 1.02*yl(1) & X(2, :) <= 1.02*yl(2);
    % keep the visible run that contains the seed
    [~, k0] = min(abs(t)); a = k0; b = k0;
    while a > 1 && in(a - 1), a = a - 1; end
    while b < numel(t) && in(b + 1), b = b + 1; end
    P{j} = X(:, a:b);
    plot(ax, P{j}(1, :), P{j}(2, :), 'Color', o.Color, 'LineWidth', o.LineWidth);
end
plot(ax, 0, 0, '+', 'Color', 'k', 'MarkerSize', 6, 'LineWidth', 1);
set(ax, 'XLim', xl, 'YLim', yl);
for j = 1:numel(P)
    me3600_patharrow(ax, P{j}(1, :), P{j}(2, :), o.Arrow, o.Color, false, 5);
end
end
