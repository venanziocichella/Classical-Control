%CH01_FIGURES  Chapter 1 (introduction) figures.
%   Cold storage (Newton's law of cooling), dy/dt = -y + Ta - u,
%   y(0) = 0, 5, 7.5, 10:
%     ch01_noInput     Ta = 15, u = 0
%     ch01_constInput  Ta = 15, u = 10
%     ch01_constInput2 Ta = 20, u = 10
%     ch01_intInput    Ta = 15, u = int_0^t (y - 5) dtau
%     ch01_intInput2   Ta = 20, u = int_0^t (y - 5) dtau
%   ch01_pendulum_linearization  damped pendulum, nonlinear vs linear model,
%     th'' + k th' + (g/L) sin th = 0, k = 2, g/L = 9.81,
%     th(0) = pi/2 and 5 pi/6, th'(0) = 0
%   Broom balancing (inverted pendulum, y'' = 9.8 y + u + d, degrees):
%     ch01_broom_noInput, ch01_broom_openLoop, ch01_broom_p, ch01_broom_pd, ch01_broom_wind
S = me3600_plotstyle();
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-11);

%% Cold storage
t = linspace(0, 10, 1001);
Y0 = [0 5 7.5 10];
cases = {'ch01_noInput',     15, 'none', 'southeast', S.W*0.8, S.H*0.85
         'ch01_constInput',  15, 'u10',  'northeast', S.W*0.8, S.H*0.85
         'ch01_constInput2', 20, 'u10',  'southeast', S.W*0.8, S.H*0.85
         'ch01_intInput',    15, 'int',  'southeast', 2.9, 2.4
         'ch01_intInput2',   20, 'int',  'southeast', 2.9, 2.4};
for c = 1:size(cases, 1)
    [name, Ta, mode, loc, w, h] = cases{c, :};
    fig = me3600_figure(w, h); ax = axes(fig);
    ymax = 0; hl = gobjects(size(Y0));
    for k = 1:numel(Y0)
        switch mode
            case 'none', [~, x] = ode45(@(tt, x) -x + Ta, t, Y0(k), opts);
            case 'u10',  [~, x] = ode45(@(tt, x) -x + Ta - 10, t, Y0(k), opts);
            case 'int',  [~, x] = ode45(@(tt, x) [-x(1) + Ta - x(2); x(1) - 5], t, [Y0(k); 0], opts);
        end
        hl(k) = plot(ax, t, x(:,1)); ymax = max(ymax, max(x(:,1)));
    end
    set(ax, 'XLim', [0 10], 'YLim', [0 ceil(ymax + 1)]);
    xlabel(ax, 'Time (s)');
    ylabel(ax, 'Temperature $y(t)$ ($^\circ$C)');
    legend(hl, compose('$y(0)=%g$', Y0), 'Location', loc);
    me3600_save(fig, name);
end

%% Pendulum: nonlinear versus linearized model
k = 2; gL = 9.81;
t = linspace(0, 10, 2001);
th0 = [pi/2, 5*pi/6]; lab = {'$\theta_0=\pi/2$', '$\theta_0=5\pi/6$'};
fig = me3600_figure(S.W, 2.6);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for i = 1:2
    ax = nexttile(tl);
    [~, nl] = ode45(@(tt, x) [x(2); -k*x(2) - gL*sin(x(1))], t, [th0(i); 0], opts);
    [~, li] = ode45(@(tt, x) [x(2); -k*x(2) - gL*x(1)], t, [th0(i); 0], opts);
    h1 = plot(ax, t, nl(:,1)); h2 = plot(ax, t, li(:,1), '--');
    ax.XLim = [0 10];
    xlabel(ax, 'Time (s)');
    text(ax, 0.96, 0.94, lab{i}, 'Units', 'normalized', 'HorizontalAlignment', 'right', ...
         'VerticalAlignment', 'top', 'BackgroundColor', 'w', 'EdgeColor', [0.8 0.8 0.8], 'Margin', 2);
    if i == 1, ylabel(ax, '$\theta(t)$ (rad)'); end
end
legend(ax, [h1 h2], {'Nonlinear model', 'Linear model'}, 'Location', 'east');
me3600_save(fig, 'ch01_pendulum_linearization');

%% Broom balancing (linearized inverted pendulum, y'' = 9.8 y + u + d)
%   Lean angles in degrees. Replaces the Python/pgfplots version
%   (FigureScripts/tikz/ch01_broom/gen_data.py).
a = 9.8; wn = sqrt(a);
lean = 'Lean angle $y(t)$ (deg)';
% 1) left alone, u = 0:  y = y0 cosh(sqrt(9.8) t)
t = linspace(0, 2.5, 501)'; y0 = [0.5 1 2 4];
fig = me3600_figure(4.33, 2.44); ax = axes(fig);
for k = 1:numel(y0), plot(ax, t, clip30(y0(k)*cosh(wn*t))); end
set(ax, 'XLim', [0 2.5], 'YLim', [0 30]); xlabel(ax, 'Time (s)'); ylabel(ax, lean);
legend(ax, compose('$y(0)=%g^\\circ$', y0), 'Location', 'northwest');
me3600_save(fig, 'ch01_broom_noInput');
% 2) open loop: input planned for y0 = 1 deg, u = -y0 (13.8 + 11.6 t) e^{-2t}
t = linspace(0, 4, 801)'; yd = (1 + 2*t).*exp(-2*t);
fig = me3600_figure(4.33, 2.44); ax = axes(fig);
for dl = [0 0.1 -0.1], plot(ax, t, clip30(yd + dl*cosh(wn*t))); end
set(ax, 'XLim', [0 4], 'YLim', [-30 30]); xlabel(ax, 'Time (s)'); ylabel(ax, lean);
legend(ax, {'$y(0)=1^\circ$ (as planned)', '$y(0)=1.1^\circ$', '$y(0)=0.9^\circ$'}, 'Location', 'southwest');
me3600_save(fig, 'ch01_broom_openLoop');
% 3) feedback u = -Kp y - Kd y': P only (Kp = 20) and PD (Kp = 20, Kd = 6), y'(0) = 0
y0 = [1 2 4];
G = {'ch01_broom_p', 20, 0; 'ch01_broom_pd', 20, 6};
for c = 1:2
    [name, Kp, Kd] = G{c, :};
    fig = me3600_figure(2.91, 2.2); ax = axes(fig);
    for k = 1:numel(y0)
        [~, x] = ode45(@(tt, x) [x(2); a*x(1) - Kp*x(1) - Kd*x(2)], t, [y0(k); 0], opts);
        plot(ax, t, x(:, 1));
    end
    set(ax, 'XLim', [0 4], 'YLim', [-4.5 4.5]); xlabel(ax, 'Time (s)'); ylabel(ax, lean);
    lg = legend(ax, compose('$y(0)=%g^\\circ$', y0), 'Location', 'southeast'); lg.FontSize = 7;
    me3600_save(fig, name);
end
% 4) wind: d = 1 rad/s^2 from t = 2 s, y0 = 1 deg; PD vs PID (Ki = 8)
t = linspace(0, 10, 2001)'; D = 180/pi;
fig = me3600_figure(4.33, 2.44); ax = axes(fig);
patch(ax, [2 10 10 2], [-1 -1 8 8], 0.94*[1 1 1], 'EdgeColor', 'none');
text(ax, 2.1, -0.9, 'wind on', 'VerticalAlignment', 'bottom', 'FontSize', 8);
h = gobjects(1, 2); Ki = [0 8];
for k = 1:2
    [~, x] = ode45(@(tt, x) [x(2); a*x(1) - 20*x(1) - 6*x(2) - Ki(k)*x(3) + (tt >= 2); x(1)], ...
                   t, [1/D; 0; 0], odeset(opts, 'MaxStep', 0.01));
    h(k) = plot(ax, t, D*x(:, 1), 'Color', S.cycle(k, :));
end
set(ax, 'XLim', [0 10], 'YLim', [-1 8], 'Layer', 'top'); xlabel(ax, 'Time (s)'); ylabel(ax, lean);
legend(ax, h, {'proportional and derivative', 'with integral action'}, 'Location', 'northeast');
me3600_save(fig, 'ch01_broom_wind');

function y = clip30(y)
%CLIP30  Cut a curve after it leaves |y| <= 30 deg (NaN, as in the book figures).
i = find(abs(y) > 30, 1);
if ~isempty(i), y(i+1:end) = NaN; end
end
