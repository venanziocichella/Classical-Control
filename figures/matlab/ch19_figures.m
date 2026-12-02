%CH19_FIGURES  Chapter 19 (state observers) figures.
%   Upright pendulum A = [0 1; 9.8 -1], B = [0; 1], C = [1 0], stabilized by the state
%   feedback K = [45.8 7.4] of Chapter 17 (here acting on the true state), from
%   x0 = [0.3; 0]; the estimators start from xhat0 = [0; 0]:
%   ch19_velocity   true angular velocity, open-loop copy (naive) estimate, and
%                   observer estimates with eigenvalues {-15,-20} and {-4,-5}
%   ch19_error      norm of the estimation error for the three estimators
S = me3600_plotstyle();
A = [0 1; 9.8 -1]; B = [0; 1]; C = [1 0]; K = [45.8 7.4];
x0 = [0.3; 0]; xh0 = [0; 0];
Lf = place(A', C', [-15 -20])'; Ls = place(A', C', [-4 -5])';
fprintf('L fast = [%.1f %.1f], L slow = [%.1f %.1f]\n', Lf, Ls);
t = linspace(0, 1.5, 1501);
% augmented systems [x; xhat], input u = -K x (true state)
Acl = A - B*K;
mk = @(L) [Acl, zeros(2); L*C - B*K, A - L*C];
sim = @(L) initial(ss(mk(L), zeros(4, 1), eye(4), 0), [x0; xh0], t);
[~, ~, Xn] = initial(ss([Acl, zeros(2); -B*K, A], zeros(4, 1), eye(4), 0), [x0; xh0], t);
[~, ~, Xf] = sim(Lf); [~, ~, Xs] = sim(Ls);
fig = me3600_figure(2.9, 2.4); ax = axes(fig);
h1 = plot(ax, t, Xf(:, 2), 'Color', 'k', 'LineWidth', 1.8);
h2 = plot(ax, t, Xn(:, 4), '--', 'Color', S.red);
h3 = plot(ax, t, Xs(:, 4), 'Color', S.orange);
h4 = plot(ax, t, Xf(:, 4), 'Color', S.blue);
set(ax, 'XLim', [0 1.5], 'YLim', [-2 1.5]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Angular velocity (rad/s)');
legend([h1 h2 h3 h4], {'true $\dot\psi$', 'naive copy', 'observer, slow', 'observer, fast'}, 'Location', 'southeast');
me3600_save(fig, 'ch19_velocity');
fig = me3600_figure(2.9, 2.4); ax = axes(fig);
en = vecnorm(Xn(:, 1:2) - Xn(:, 3:4), 2, 2); es = vecnorm(Xs(:, 1:2) - Xs(:, 3:4), 2, 2); ef = vecnorm(Xf(:, 1:2) - Xf(:, 3:4), 2, 2);
semilogy(ax, t, en, '--', 'Color', S.red); semilogy(ax, t, es, 'Color', S.orange); semilogy(ax, t, ef, 'Color', S.blue);
set(ax, 'YScale', 'log', 'XLim', [0 1.5], 'YLim', [1e-4 10]); xlabel(ax, 'Time (s)'); ylabel(ax, '$\|x-\hat x\|$');
legend({'naive copy', 'observer, slow', 'observer, fast'}, 'Location', 'southwest');
me3600_save(fig, 'ch19_error');
