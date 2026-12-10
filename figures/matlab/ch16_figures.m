%CH16_FIGURES  Chapter 16 (stability of state-space systems) figures.
%   ch16_saddle   state trajectories of the linearized upright pendulum
%                 A = [0 1; 9.8 -1] with its stable and unstable eigenvector lines
%   ch16_lyap     nonlinear damped pendulum th'' + th' + 9.8 sin(th) = 0 from
%                 x0 = [2.5; 0]: trajectory crossing the level sets of the energy
%                 V = 9.8(1 - cos th) + th'^2/2
%   ch16_portraits    phase portraits of the six classes of second-order
%                     equilibria (stable node, saddle, unstable node, stable
%                     focus, center, unstable focus), drawn with me3600_portrait
%   ch16_focus        state trajectories of the linearized hanging pendulum
%                     A = [0 1; -9.8 -1] (a stable focus), same axes as ch16_saddle
%   ch16_lyapquad     A = [0 1; -2 -3]: trajectories and the level sets of
%                     V = x'Px, where A'P + PA = -I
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
xlabel(ax, '$\psi$ (rad)'); ylabel(ax, '$\dot\psi$ (rad/s)');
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

%% Phase portraits of the six classes
As = {[-2 1; 1 -2], [0 2; 2 0], [2 -1; -1 2], [0 1; -4.25 -1], [0 1; -4 0], [0 1; -4.25 1]};
ttl = {'Stable node', 'Saddle', 'Unstable node', 'Stable focus', 'Center', 'Unstable focus'};
lab = {'-1,\ -3', '2,\ -2', '1,\ 3', '-0.5\pm2j', '\pm2j', '0.5\pm2j'};
c = linspace(0, 2*pi, 13); c = c(1:end - 1); ring = 0.8*[cos(c); sin(c)];
d = [0.2 0.45 0.7 -0.2 -0.45 -0.7]; sad = [d, 0*d; 0*d, d];   % one seed per hyperbola
seeds = {ring, [sad, 0.05*[1 -1 1 -1; 1 -1 -1 1]], ring, ...
         0.95*[cos(c(1:3:end)); sin(c(1:3:end))], [0.15 0.3 0.45; 0 0 0], 0.04*[1 -1; 0 0]};
fig = me3600_figure(S.W, 4.0);
tl = tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = gobjects(1, 6);
for k = 1:6
    ax(k) = nexttile(tl, k);
    set(ax(k), 'XLim', [-1 1], 'YLim', [-1 1], 'XTick', -1:1, 'YTick', -1:1, ...
        'PlotBoxAspectRatio', [1 1 1]);
    title(ax(k), {ttl{k}, ['$\lambda=' lab{k} '$']});
    if k > 3, xlabel(ax(k), '$x_1$'); else, set(ax(k), 'XTickLabel', []); end
    if any(k == [1 4]), ylabel(ax(k), '$x_2$'); else, set(ax(k), 'YTickLabel', []); end
end
for k = 1:6
    me3600_portrait(ax(k), As{k}, seeds{k});
end
me3600_save(fig, 'ch16_portraits');

%% Hanging pendulum: a stable focus
A = [0 1; -9.8 -1];
fig = me3600_figure(2.9, 2.6); ax = axes(fig);
set(ax, 'XLim', [-1.2 1.2], 'YLim', [-3.5 3.5]);
xlabel(ax, '$\theta$ (rad)'); ylabel(ax, '$\dot\theta$ (rad/s)');
me3600_portrait(ax, A, [1.1 -1.1; 0 0], 'T', 8, 'Arrow', 0.12, 'Backward', false);
me3600_save(fig, 'ch16_focus');

%% Level sets of a quadratic Lyapunov function on the phase portrait
A = [0 1; -2 -3]; P = lyap(A', eye(2));        % P = [1.25 0.25; 0.25 0.25]
[X1, X2] = meshgrid(linspace(-1.2, 1.2, 301), linspace(-2.2, 2.2, 301));
Vq = P(1, 1)*X1.^2 + 2*P(1, 2)*X1.*X2 + P(2, 2)*X2.^2;
c = linspace(0, 2*pi, 9); c = c(1:end - 1) + pi/8;
x0 = sqrt(0.8)*(chol(P)\[cos(c); sin(c)]);   % initial states on the level set V = 0.8
fig = me3600_figure(4.4, 2.8); ax = axes(fig);
set(ax, 'XLim', [-1.2 1.2], 'YLim', [-2.2 2.2]);
xlabel(ax, '$x_1$'); ylabel(ax, '$x_2$');
contour(ax, X1, X2, Vq, [0.03 0.1 0.2 0.35 0.55 0.8], 'LineColor', S.gray, 'LineWidth', 0.6);
plot(ax, x0(1, :), x0(2, :), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3);
me3600_portrait(ax, A, x0, 'Field', false, 'Eig', false, 'T', 6, 'Arrow', 0.3, 'Backward', false);
me3600_save(fig, 'ch16_lyapquad');
