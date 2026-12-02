%CH12_FIGURES  Chapter 12 (state-space models) figures.
%   Mass-spring-damper A = [0 1; -40 -8.8], B = [0; 1] (m = 1, b = 8.8, k = 40):
%   ch12_msd_free_time    free response x(t) = e^{At} x0, x0 = [0.1; 0]
%   ch12_msd_free_phase   the same trajectory in the state plane (x1, x2)
%   ch12_modes            upright pendulum A = [0 1; 9.8 -1]: free responses
%                         from initial states on the two eigenvectors
%   ch12_zoh              mass-spring-damper driven through a zero-order hold,
%                         T = 0.1 s: continuous output and discrete samples
S = me3600_plotstyle();
A = [0 1; -40 -8.8]; B = [0; 1]; C = [1 0];

%% Free response of the mass-spring-damper
x0 = [0.1; 0]; t = linspace(0, 1.5, 1501);
X = zeros(2, numel(t));
for k = 1:numel(t), X(:, k) = expm(A*t(k))*x0; end
fig = me3600_figure(2.9, 2.3); ax = axes(fig);
h1 = plot(ax, t, X(1, :), 'Color', S.blue);
h2 = plot(ax, t, X(2, :)/10, 'Color', S.orange);
set(ax, 'XLim', [0 1.5], 'YLim', [-0.1 0.11]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'State');
legend([h1 h2], {'$x_1=p$ (m)', '$x_2/10=\dot p/10$ (m/s)'}, 'Location', 'southeast');
me3600_save(fig, 'ch12_msd_free_time');

fig = me3600_figure(2.9, 2.3); ax = axes(fig);
plot(ax, X(1, :), X(2, :), 'Color', S.blue);
plot(ax, x0(1), x0(2), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 4);
plot(ax, 0, 0, '+', 'Color', S.gray, 'MarkerSize', 7, 'LineWidth', 1);
text(ax, x0(1), x0(2) + 0.08, '$x_0$', 'HorizontalAlignment', 'center');
set(ax, 'XLim', [-0.03 0.11], 'YLim', [-0.6 0.25]);
xlabel(ax, '$x_1=p$ (m)'); ylabel(ax, '$x_2=\dot p$ (m/s)');
me3600_save(fig, 'ch12_msd_free_phase');

%% Modes of the upright pendulum
Ap = [0 1; 9.8 -1]; [V, L] = eig(Ap); [lam, i] = sort(diag(L), 'descend'); V = V(:, i);
t = linspace(0, 1.2, 1201);
fig = me3600_figure(4.4, 2.6); ax = axes(fig);
h = gobjects(1, 2); col = {S.red, S.blue};
for c = 1:2
    v = V(:, c)/V(1, c)*0.05;            % initial angle 0.05 rad on each eigenvector
    th = arrayfun(@(tt) [1 0]*expm(Ap*tt)*v, t);
    h(c) = plot(ax, t, th, 'Color', col{c});
end
set(ax, 'XLim', [0 1.2], 'YLim', [0 1.0]);
xlabel(ax, 'Time (s)'); ylabel(ax, '$\theta(t)$ (rad)');
legend(h, {sprintf('$x_0$ on $v_1$ ($\\lambda_1=%.2f$)', lam(1)), ...
           sprintf('$x_0$ on $v_2$ ($\\lambda_2=%.2f$)', lam(2))}, 'Location', 'northwest');
me3600_save(fig, 'ch12_modes');

%% Zero-order-hold discretization
Ts = 0.1; N = 25; k = 0:N; ud = sin(2*Ts*k) + 0.5;      % samples of the input
sysd = c2d(ss(A, B, C, 0), Ts, 'zoh');
yd = lsim(sysd, ud, k*Ts);
tf_ = linspace(0, N*Ts, 2501); uh = ud(min(floor(tf_/Ts) + 1, N + 1));
yc = lsim(ss(A, B, C, 0), uh, tf_);
fig = me3600_figure(4.4, 2.7); ax = axes(fig);
yyaxis(ax, 'left');
h1 = plot(ax, tf_, yc, '-', 'Color', S.blue);
h2 = plot(ax, k*Ts, yd, 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3.5);
ylabel(ax, 'Output $y$ (m)'); set(ax, 'YLim', [-0.04 0.05], 'YColor', S.blue);
yyaxis(ax, 'right');
h3 = plot(ax, tf_, uh, '-', 'Color', S.orange, 'LineWidth', 1);
ylabel(ax, 'Held input $u$ (N)'); set(ax, 'YLim', [-2 2.5], 'YColor', S.orange);
set(ax, 'XLim', [0 N*Ts]); xlabel(ax, 'Time (s)');
legend([h1 h2 h3], {'$y(t)$, continuous model', '$y[k]$, discrete model', '$u(t)$, zero-order hold'}, ...
       'Location', 'southwest');
me3600_save(fig, 'ch12_zoh');
