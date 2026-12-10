%CH17_FIGURES  Chapter 17 (state feedback) figures.
%   Upright pendulum psi'' + psi' - 9.8 sin(psi) = u, linearization A = [0 1; 9.8 -1], B = [0; 1]:
%   ch17_pend_angle   closed loop with K = [45.8 7.4] (wn = 6, zeta = 0.7) and
%                     K = [153.8 15.8] (wn = 12, zeta = 0.7) from psi0 = 0.3 rad:
%                     linear and nonlinear models
%   ch17_pend_input   the corresponding inputs u = -Kx
%   ch17_pend_portrait  phase portraits of the upright pendulum in open loop
%                     (a saddle) and with K = [45.8 7.4] (a stable focus), with
%                     the trajectory from x0 = [0.3; 0], drawn with me3600_portrait
%   ch17_highwire     highwire artist with eigenvalues placed at -3 +/- 2j, -2 +/- j,
%                     from theta0 = 0.05 rad: theta, phi and u
S = me3600_plotstyle();

%% Upright pendulum: two designs, linear and nonlinear
A = [0 1; 9.8 -1]; B = [0; 1];
Ks = {[45.8 7.4], [153.8 15.8]}; col = {S.blue, S.red}; lab = {'$\omega_n=6$', '$\omega_n=12$'};
t = linspace(0, 2, 1001); x0 = [0.3; 0];
figa = me3600_figure(2.9, 2.3); axa = axes(figa);
figu = me3600_figure(2.9, 2.3); axu = axes(figu);
ha = gobjects(1, 3); hu = gobjects(1, 2);
for k = 1:2
    K = Ks{k};
    [~, ~, xl] = initial(ss(A - B*K, zeros(2, 1), eye(2), 0), x0, t);
    f = @(tt, x) [x(2); -x(2) + 9.8*sin(x(1)) - K*x];
    [~, xn] = ode45(f, t, x0);
    ha(k) = plot(axa, t, xl(:, 1), 'Color', col{k});
    if k == 1, ha(3) = plot(axa, t, xn(:, 1), '--', 'Color', S.orange); end
    hu(k) = plot(axu, t, -(K*xl')', 'Color', col{k});
end
set(axa, 'XLim', [0 2], 'YLim', [-0.05 0.32]); xlabel(axa, 'Time (s)'); ylabel(axa, '$\psi=\theta-\pi$ (rad)');
legend(ha, {[lab{1} ', linear'], [lab{2} ', linear'], [lab{1} ', nonlinear']}, 'Location', 'northeast');
set(axu, 'XLim', [0 2]); xlabel(axu, 'Time (s)'); ylabel(axu, 'Input $u$ (rad/s$^2$)');
legend(hu, lab, 'Location', 'southeast');
me3600_save(figa, 'ch17_pend_angle');
me3600_save(figu, 'ch17_pend_input');

%% Upright pendulum in the phase plane, before and after feedback
A = [0 1; 9.8 -1]; B = [0; 1]; K = [45.8 7.4]; x0 = [0.3; 0];
As = {A, A - B*K}; ttl = {'Open loop: saddle', 'Closed loop: stable focus'};
seeds = {[linspace(-1.2, 1.2, 7), linspace(-1.2, 1.2, 7); 3.5*ones(1, 7), -3.5*ones(1, 7)], ...
         [linspace(-1.2, 1.2, 5), linspace(-1.2, 1.2, 5), 1.2, -1.2; 3.5*ones(1, 5), -3.5*ones(1, 5), 0, 0]};
fig = me3600_figure(S.W, 2.7);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = gobjects(1, 2);
for k = 1:2
    ax(k) = nexttile(tl, k);
    set(ax(k), 'XLim', [-1.2 1.2], 'YLim', [-3.5 3.5]);
    title(ax(k), ttl{k}); xlabel(ax(k), '$\psi$ (rad)');
end
ylabel(ax(1), '$\dot\psi$ (rad/s)'); set(ax(2), 'YTickLabel', []);
for k = 1:2
    me3600_portrait(ax(k), As{k}, seeds{k}, 'Backward', k == 1, 'T', 4, 'Arrow', 0.3);
    me3600_portrait(ax(k), As{k}, x0, 'Backward', false, 'Field', false, 'Eig', false, ...
                    'T', 4, 'Color', S.orange, 'LineWidth', S.lw, 'Arrow', 0.5);
    plot(ax(k), x0(1), x0(2), 'o', 'Color', S.orange, 'MarkerFaceColor', S.orange, 'MarkerSize', 4);
    text(ax(k), x0(1), x0(2) + 0.45, '$x_0$', 'HorizontalAlignment', 'center');
end
me3600_save(fig, 'ch17_pend_portrait');

%% Highwire artist
Ia = 111.25; c = (75*2/2 + 5*1.5)*9.8; J = 10.4;
A = [0 0 1 0; 0 0 0 1; c/Ia 0 0 0; 0 0 0 0]; B = [0; 0; 1/Ia; -1/J];
K = place(A, B, [-3+2i -3-2i -2+1i -2-1i]);
t = linspace(0, 5, 1001);
[~, ~, x] = initial(ss(A - B*K, zeros(4, 1), eye(4), 0), [0.05; 0; 0; 0], t);
fig = me3600_figure(4.4, 2.6); ax = axes(fig);
yyaxis(ax, 'left');
h1 = plot(ax, t, x(:, 1), '-', 'Color', S.blue);
h2 = plot(ax, t, x(:, 2), '-', 'Color', S.orange);
ylabel(ax, 'Angle (rad)'); yl = [min(x(:, 2)) max(x(:, 2))]; set(ax, 'YColor', [0.15 0.15 0.15], 'YLim', [-0.1 1.1*yl(2)]); fprintf('phi max %.2f rad\n', yl(2));
yyaxis(ax, 'right');
h3 = plot(ax, t, -(K*x')', '-', 'Color', S.gray, 'LineWidth', 1);
ylabel(ax, 'Torque $u$ (N\,m)'); uu = -(K*x')'; set(ax, 'YColor', S.gray, 'YLim', [min(uu) - 20, max(uu) + 20]); fprintf('u range %.0f %.0f\n', min(uu), max(uu));
set(ax, 'XLim', [0 5]); xlabel(ax, 'Time (s)');
legend([h1 h2 h3], {'$\theta$ (body)', '$\varphi$ (pole)', '$u$'}, 'Location', 'northeast');
me3600_save(fig, 'ch17_highwire');
