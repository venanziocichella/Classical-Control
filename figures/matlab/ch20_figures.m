%CH20_FIGURES  Chapter 20 (linear quadratic estimator) figures.
%   Mass-spring-damper A = [0 1; -40 -8.8], E = B = [0; 1], C = [1 0], driven by white
%   force noise of intensity W = 0.02 and measured with white position noise of
%   intensity V (simulated with step dt = 1e-3, so noise variances W/dt and V/dt):
%   ch20_meas       true position and noisy measurement (V = 1e-9)
%   ch20_velocity   true velocity, Kalman estimate (V = 1e-9), and the estimate of a
%                   Kalman filter designed for V = 1e-11 (trusting the sensor too much)
S = me3600_plotstyle();
A = [0 1; -40 -8.8]; E = [0; 1]; C = [1 0]; W = 0.02; V = 1e-9;
dt = 1e-3; t = 0:dt:3; N = numel(t);
rng(3);
w = sqrt(W/dt)*randn(1, N); v = sqrt(V/dt)*randn(1, N);
L1 = lqe(A, E, C, W, V); L2 = lqe(A, E, C, W, 1e-2*V);
fprintf('L (V=1e-6) = [%.1f %.1f], eig %s\n', L1, mat2str(eig(A - L1*C).', 3));
fprintf('L (V=1e-8) = [%.1f %.1f], eig %s\n', L2, mat2str(eig(A - L2*C).', 3));
Ad = expm(A*dt); x = zeros(2, N); xh1 = x; xh2 = x; y = zeros(1, N);
for k = 1:N-1
    y(k) = C*x(:, k) + v(k);
    x(:, k+1) = Ad*x(:, k) + dt*E*w(k);
    xh1(:, k+1) = xh1(:, k) + dt*(A*xh1(:, k) + L1*(y(k) - C*xh1(:, k)));
    xh2(:, k+1) = xh2(:, k) + dt*(A*xh2(:, k) + L2*(y(k) - C*xh2(:, k)));
end
y(N) = C*x(:, N) + v(N);
fprintf('rms vel error: %.4f (V design), %.4f (1e-2 V design)\n', rms(x(2, :) - xh1(2, :)), rms(x(2, :) - xh2(2, :)));
fig = me3600_figure(2.9, 2.4); ax = axes(fig);
plot(ax, t, 1e3*y, 'Color', [S.gray 0.5], 'LineWidth', 0.5);
plot(ax, t, 1e3*x(1, :), 'Color', 'k', 'LineWidth', 1.2);
plot(ax, t, 1e3*xh1(1, :), 'Color', S.blue, 'LineWidth', 1);
set(ax, 'XLim', [0 3]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Position (mm)');
legend({'measured $y$', 'true $p$', 'estimate $\hat p$'}, 'Location', 'southwest');
me3600_save(fig, 'ch20_meas');
fig = me3600_figure(2.9, 2.4); ax = axes(fig);
plot(ax, t, 1e3*xh2(2, :), 'Color', S.orange, 'LineWidth', 0.6);
plot(ax, t, 1e3*x(2, :), 'Color', 'k', 'LineWidth', 1.2);
plot(ax, t, 1e3*xh1(2, :), 'Color', S.blue, 'LineWidth', 1);
set(ax, 'XLim', [0 3]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Velocity (mm/s)');
legend({'$V_{\rm design}=V/100$', 'true $\dot p$', 'Kalman ($V_{\rm design}=V$)'}, 'Location', 'southwest');
me3600_save(fig, 'ch20_velocity');
