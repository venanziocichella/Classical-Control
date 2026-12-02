%CH16_FIGURES  Chapter 16 (stability of state-space systems) figures.
%   ch16_saddle   state trajectories of the linearized upright pendulum
%                 A = [0 1; 9.8 -1] with its stable and unstable eigenvector lines
%   ch16_lyap     nonlinear damped pendulum th'' + th' + 9.8 sin(th) = 0 from
%                 x0 = [2.5; 0]: trajectory crossing the level sets of the energy
%                 V = 9.8(1 - cos th) + th'^2/2
S = me3600_plotstyle();

%% Saddle
A = [0 1; 9.8 -1]; [V, L] = eig(A); [lam, i] = sort(diag(L), 'descend'); V = V(:, i);
fig = me3600_figure(2.9, 2.6); ax = axes(fig);
r = 1.2;
for k = 1:2
    v = V(:, k)/norm(V(:, k))*3;
    plot(ax, [-v(1) v(1)], [-v(2) v(2)], '-', 'Color', S.gray, 'LineWidth', 1);
end
t = linspace(0, 2, 600);
st = [[linspace(-1.2, 1.2, 9); 3.5*ones(1, 9)], [linspace(-1.2, 1.2, 9); -3.5*ones(1, 9)]];
for x0 = st
    X = cell2mat(arrayfun(@(tt) expm(A*tt)*x0, t, 'UniformOutput', false));
    plot(ax, X(1, :), X(2, :), 'Color', S.blue, 'LineWidth', 0.9);
end
set(ax, 'XLim', [-r r], 'YLim', [-3.5 3.5]);
xlabel(ax, '$\theta$ (rad)'); ylabel(ax, '$\dot\theta$ (rad/s)');
v1 = V(:, 1)/norm(V(:, 1)); v2 = V(:, 2)/norm(V(:, 2));
text(ax, 0.95, 0.95*v1(2)/v1(1) + 0.35, '$v_1$ (unstable)', 'HorizontalAlignment', 'right');
text(ax, -0.32, -0.32*v2(2)/v2(1) + 0.2, '$v_2$ (stable)', 'HorizontalAlignment', 'right');
me3600_save(fig, 'ch16_saddle');

%% Lyapunov level sets for the nonlinear pendulum
f = @(t, x) [x(2); -9.8*sin(x(1)) - x(2)];
[~, X] = ode45(f, linspace(0, 12, 3000), [2.5; 0]);
[TH, W] = meshgrid(linspace(-3, 3, 301), linspace(-6, 6, 301));
Vf = 9.8*(1 - cos(TH)) + W.^2/2;
fig = me3600_figure(4.4, 2.8); ax = axes(fig);
contour(ax, TH, W, Vf, [0.5 2 5 10 15 19.6 25], 'LineColor', S.gray, 'LineWidth', 0.6);
plot(ax, X(:, 1), X(:, 2), 'Color', S.blue);
plot(ax, 2.5, 0, 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 4);
set(ax, 'XLim', [-3 3], 'YLim', [-6 6]);
xlabel(ax, '$\theta$ (rad)'); ylabel(ax, '$\dot\theta$ (rad/s)');
me3600_save(fig, 'ch16_lyap');
