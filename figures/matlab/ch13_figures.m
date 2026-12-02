%CH13_FIGURES  Chapter 13 (controllability) figures.
%   ch13_minenergy_u, ch13_minenergy_th   upright pendulum A = [0 1; 9.8 -1],
%       B = [0; 1], steered from x0 = [0.1; 0] to the origin in tf = 0.5, 1, 2 s
%       with the minimum-energy input u(t) = -B' e^{-A' t} Wc(tf)^{-1} x0
%   ch13_twin   two identical mass-spring-dampers (m = 1, k = 1, b = 0.2) driven by
%       the same force u(t) = 1: positions q1, q2 and their difference q1 - q2
S = me3600_plotstyle();

%% Minimum-energy transfer to the origin
A = [0 1; 9.8 -1]; B = [0; 1]; x0 = [0.1; 0];
tfs = [0.5 1 2]; col = {S.red, S.orange, S.blue};
figu = me3600_figure(2.9, 2.3); axu = axes(figu);
figp = me3600_figure(2.9, 2.3); axp = axes(figp);
hu = gobjects(1, 3); hp = gobjects(1, 3); lab = cell(1, 3);
for c = 1:3
    tf_ = tfs(c);
    Wc = integral(@(tau) expm(-A*tau)*(B*B')*expm(-A'*tau), 0, tf_, 'ArrayValued', true);
    t = linspace(0, tf_, 600);
    u = arrayfun(@(tt) -B'*expm(-A'*tt)*(Wc\x0), t);
    [~, ~, x] = lsim(ss(A, B, eye(2), 0), u, t, x0);
    hu(c) = plot(axu, t, u, 'Color', col{c});
    hp(c) = plot(axp, t, x(:, 1), 'Color', col{c});
    lab{c} = sprintf('$t_f=%g$ s', tf_);
    fprintf('tf = %.2f: x(tf) = [%.2e %.2e], max|u| = %.1f N, energy = %.2f\n', tf_, x(end, :), max(abs(u)), trapz(t, u.^2));
end
set(axu, 'XLim', [0 2]); xlabel(axu, 'Time (s)'); ylabel(axu, 'Input $u(t)$ (rad/s$^2$)');
legend(hu, lab, 'Location', 'southeast');
set(axp, 'XLim', [0 2]); xlabel(axp, 'Time (s)'); ylabel(axp, 'Angle $\theta(t)$ (rad)');
legend(hp, lab, 'Location', 'northeast');
me3600_save(figu, 'ch13_minenergy_u');
me3600_save(figp, 'ch13_minenergy_th');

%% Two identical oscillators driven by the same force
a = [0 1; -1 -0.2]; b = [0; 1];
At = blkdiag(a, a); Bt = [b; b];
t = linspace(0, 30, 3001); u = ones(size(t));
[~, ~, x] = lsim(ss(At, Bt, eye(4), 0), u, t, [0.5; 0; 0; 0]);
fig = me3600_figure(4.4, 2.6); ax = axes(fig);
h1 = plot(ax, t, x(:, 1), 'Color', S.blue);
h2 = plot(ax, t, x(:, 3), 'Color', S.orange);
h3 = plot(ax, t, x(:, 1) - x(:, 3), 'Color', S.gray, 'LineWidth', 1.2, 'LineStyle', '--');
set(ax, 'XLim', [0 30], 'YLim', [-0.6 2.2]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Position (m)');
legend([h1 h2 h3], {'$q_1$', '$q_2$', '$q_1-q_2$'}, 'Location', 'northeast');
me3600_save(fig, 'ch13_twin');
