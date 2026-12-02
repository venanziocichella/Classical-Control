%CH18_FIGURES  Chapter 18 (linear quadratic regulator) figures.
%   Upright pendulum A = [0 1; 9.8 -1], B = [0; 1], Q = diag(100, 1), R = rho/2500:
%   ch18_pend_angle, ch18_pend_input   closed loop from x0 = [0.3; 0] for rho = 0.1, 1, 10
%   ch18_srl       closed-loop eigenvalues as rho goes from 1e-3 to 1e3 (symmetric root locus)
%   ch18_nyquist   Nyquist plot of the LQR loop K(sI-A)^{-1}B (rho = 1) and the unit
%                  circle centered at -1 that it never enters
%   ch18_riccati   solution p(t) of the Riccati differential equation for x' = x + u,
%                  J = int_0^T (x^2 + u^2) dt, T = 5, p(T) = 0, and p_bar = 1 + sqrt(2)
S = me3600_plotstyle();

%% Closed loop for three values of rho
A = [0 1; 9.8 -1]; B = [0; 1]; Q = diag([100 1]);
rhos = [0.1 1 10]; col = {S.red, S.blue, S.green};
t = linspace(0, 2, 801); x0 = [0.3; 0];
figa = me3600_figure(2.9, 2.3); axa = axes(figa);
figu = me3600_figure(2.9, 2.3); axu = axes(figu);
h = gobjects(1, 3); lab = cell(1, 3);
for k = 1:3
    [K, ~, e] = lqr(A, B, Q, rhos(k)/2500);
    [~, ~, x] = initial(ss(A - B*K, zeros(2, 1), eye(2), 0), x0, t);
    h(k) = plot(axa, t, x(:, 1), 'Color', col{k});
    plot(axu, t, -(K*x')', 'Color', col{k});
    lab{k} = sprintf('$\\rho=%g$', rhos(k));
    fprintf('rho = %g: K = [%.1f %.2f], eig = %s, max|u| = %.1f\n', rhos(k), K, mat2str(e.', 3), max(abs(K*x')));
end
set(axa, 'XLim', [0 2], 'YLim', [-0.05 0.32]); xlabel(axa, 'Time (s)'); ylabel(axa, '$\psi$ (rad)');
legend(h, lab, 'Location', 'northeast');
set(axu, 'XLim', [0 2]); xlabel(axu, 'Time (s)'); ylabel(axu, 'Input $u$ (rad/s$^2$)');
me3600_save(figa, 'ch18_pend_angle');
me3600_save(figu, 'ch18_pend_input');

%% Symmetric root locus
rr = logspace(-3, 3, 400); E = zeros(2, numel(rr));
for k = 1:numel(rr), [~, ~, e] = lqr(A, B, Q, rr(k)/2500); E(:, k) = e; end
fig = me3600_figure(2.9, 2.5); ax = axes(fig);
plot(ax, real(E(1, :)), imag(E(1, :)), '.', 'Color', S.blue, 'MarkerSize', 4);
plot(ax, real(E(2, :)), imag(E(2, :)), '.', 'Color', S.blue, 'MarkerSize', 4);
ol = eig(A);
plot(ax, ol, [0 0], 'x', 'Color', S.red, 'MarkerSize', 7, 'LineWidth', 1.2);
plot(ax, -abs(ol), [0 0], 'o', 'Color', S.orange, 'MarkerSize', 6, 'LineWidth', 1.2);
set(ax, 'XLim', [-20 4], 'YLim', [-10 10]); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch18_srl');

%% Nyquist of the LQR loop
K = lqr(A, B, Q, 1/2500); L = ss(A, B, K, 0);
w = logspace(-2, 3, 4000); Lw = squeeze(freqresp(L, w));
fig = me3600_figure(2.9, 2.6); ax = axes(fig);
th = linspace(0, 2*pi, 400);
fill(ax, -1 + cos(th), sin(th), S.gray, 'FaceAlpha', 0.12, 'EdgeColor', S.gray, 'LineWidth', 0.6);
plot(ax, real(Lw), imag(Lw), 'Color', S.blue); plot(ax, real(Lw), -imag(Lw), '--', 'Color', S.blue);
plot(ax, -1, 0, '+', 'Color', S.red, 'MarkerSize', 7, 'LineWidth', 1.2);
axis(ax, 'equal'); set(ax, 'XLim', [-3 2], 'YLim', [-2.5 2.5]);
xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
fprintf('min |1+L| = %.3f\n', min(abs(1 + Lw)));
me3600_save(fig, 'ch18_nyquist');

%% Riccati differential equation
T = 5; [tt, pp] = ode45(@(t, p) -(2*p + 1 - p^2), [T 0], 0);
fig = me3600_figure(2.9, 2.3); ax = axes(fig);
plot(ax, tt, pp, 'Color', S.blue);
plot(ax, [0 T], (1 + sqrt(2))*[1 1], '--', 'Color', S.gray, 'LineWidth', 0.9);
text(ax, 0.2, 1 + sqrt(2) + 0.15, '$\bar p=1+\sqrt2$', 'VerticalAlignment', 'bottom');
set(ax, 'XLim', [0 T], 'YLim', [0 3]); xlabel(ax, 'Time $t$ (s)'); ylabel(ax, '$p(t)$');
me3600_save(fig, 'ch18_riccati');
