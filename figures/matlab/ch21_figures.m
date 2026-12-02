%CH21_FIGURES  Chapter 21 (observer-based control) figures.
%   Upright pendulum A = [0 1; 9.8 -1], B = [0; 1], C = [1 0]:
%   ch21_response   psi(t) from x0 = [0.3; 0] with state feedback K = [45.8 7.4] on the
%                   true state and on observer estimates (xhat0 = 0, observer
%                   eigenvalues {-15,-20} and {-4,-5})
%   ch21_input      the corresponding inputs
%   ch21_nyquist    loop at the plant input: LQR (Q = diag(100,1), R = 1/2500) with the
%                   true state, and LQG with a Kalman filter (E = B, W = 1, V = 1e-6)
S = me3600_plotstyle();

%% Observer-based state feedback
A = [0 1; 9.8 -1]; B = [0; 1]; C = [1 0]; K = [45.8 7.4];
x0 = [0.3; 0]; t = linspace(0, 2, 2001);
Ls = {place(A', C', [-15 -20])', place(A', C', [-4 -5])'};
figr = me3600_figure(2.9, 2.4); axr = axes(figr);
figu = me3600_figure(2.9, 2.4); axu = axes(figu);
[~, ~, xs] = initial(ss(A - B*K, zeros(2, 1), eye(2), 0), x0, t);
h = gobjects(1, 3);
h(1) = plot(axr, t, xs(:, 1), 'Color', 'k', 'LineWidth', 1.6); plot(axu, t, -(K*xs')', 'Color', 'k', 'LineWidth', 1.6);
col = {S.blue, S.orange};
for k = 1:2
    L = Ls{k};
    Acl = [A, -B*K; L*C, A - L*C - B*K];          % state [x; xhat]
    [~, ~, X] = initial(ss(Acl, zeros(4, 1), eye(4), 0), [x0; 0; 0], t);
    h(k+1) = plot(axr, t, X(:, 1), 'Color', col{k});
    plot(axu, t, -(K*X(:, 3:4)')', 'Color', col{k});
    fprintf('observer %d: closed-loop eig %s\n', k, mat2str(eig(Acl).', 3));
end
set(axr, 'XLim', [0 2]); xlabel(axr, 'Time (s)'); ylabel(axr, '$\psi$ (rad)');
legend(h, {'true state', 'observer, fast', 'observer, slow'}, 'Location', 'northeast');
set(axu, 'XLim', [0 2]); xlabel(axu, 'Time (s)'); ylabel(axu, 'Input $u$ (rad/s$^2$)');
me3600_save(figr, 'ch21_response');
me3600_save(figu, 'ch21_input');

%% LQR versus LQG loops at the plant input
Klqr = lqr(A, B, diag([100 1]), 1/2500);
Lkf = lqe(A, B, C, 1, 1e-6);
Lsf = ss(A, B, Klqr, 0);                                  % K (sI-A)^{-1} B
Cobs = ss(A - B*Klqr - Lkf*C, Lkf, Klqr, 0);               % y -> -u
Llqg = Cobs*ss(A, B, C, 0);                               % loop at the input
w = logspace(-2, 4, 6000);
f1 = squeeze(freqresp(Lsf, w)); f2 = squeeze(freqresp(Llqg, w));
fprintf('LQR: min|1+L| = %.3f;  LQG: min|1+L| = %.3f\n', min(abs(1 + f1)), min(abs(1 + f2)));
[gm1, pm1] = margin(Lsf); [gm2, pm2] = margin(Llqg);
fprintf('LQR margins: GM %.2f PM %.1f; LQG margins: GM %.2f PM %.1f\n', gm1, pm1, gm2, pm2);
fprintf('Kalman L = [%.1f %.1f], eig %s; Klqr = [%.1f %.2f]\n', Lkf, mat2str(eig(A - Lkf*C).', 3), Klqr);
fig = me3600_figure(2.9, 2.6); ax = axes(fig);
th = linspace(0, 2*pi, 400);
fill(ax, -1 + cos(th), sin(th), S.gray, 'FaceAlpha', 0.12, 'EdgeColor', S.gray, 'LineWidth', 0.6);
h1 = plot(ax, real(f1), imag(f1), 'Color', S.blue); plot(ax, real(f1), -imag(f1), '--', 'Color', S.blue);
h2 = plot(ax, real(f2), imag(f2), 'Color', S.red); plot(ax, real(f2), -imag(f2), '--', 'Color', S.red);
plot(ax, -1, 0, '+', 'Color', 'k', 'MarkerSize', 7, 'LineWidth', 1.2);
axis(ax, 'equal'); set(ax, 'XLim', [-3 2], 'YLim', [-2.5 2.5]); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
legend([h1 h2], {'LQR (true state)', 'LQG (Kalman filter)'}, 'Location', 'southwest');
me3600_save(fig, 'ch21_nyquist');
