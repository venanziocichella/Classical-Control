%CH04_FIGURES  Chapter 4 (dynamic response) figures.
%   ch04_first_step_resp, ch04_first_ramp_response, ch04_first_impulse_response
%       sketches of the step, ramp and impulse responses of 1/(tau s+1)
%   ch04_decay1, ch04_decay2, ch04_osc1, ch04_osc2, ch04_dampedosc
%       impulse responses of 1/(s+1), 1/(s+2), 1/(s^2+1), 1/(s^2+4),
%       1/((s+1)^2+100)
%   ch04_pz_realpole, ch04_pz_2realpole, ch04_pz_impole, ch04_pz_2impole,
%   ch04_pz_combined   s-plane pole locations of the same five systems
%   ch04_sec_order_step_curves  step responses of wn^2/(s^2+2 zeta wn s+wn^2)
%       versus wn t for several zeta
%   ch04_step_specs     annotated step response (zeta = 0.5, wn = 1):
%       t_d, t_r (10-90%), t_p, M_p, t_s (2% band)
%   ch04_dominant_poles step responses of 1/((s/10+1)(s^2+2s+4)) and
%       1/(s^2+2s+4)
S = me3600_plotstyle();

%% First-order response sketches (tau = 1, no numeric time axis)
T = 1; t = linspace(0, 5*T, 400);
specs = {'ch04_first_step_resp',        1.15
         'ch04_first_ramp_response',    5.3*T
         'ch04_first_impulse_response', 1.15/T};
for c = 1:3
    fig = me3600_figure(1.95, 1.2); ax = axes(fig);
    switch c
        case 1
            plot(ax, t, 1 - exp(-t/T), 'Color', S.blue);
            plot(ax, [0 5.3*T], [1 1], '--', 'Color', S.gray, 'LineWidth', 0.9);
            set(ax, 'YTick', [0 1]);
        case 2
            plot(ax, t, t, '--', 'Color', S.gray, 'LineWidth', 0.9);
            plot(ax, t, t - T + T*exp(-t/T), 'Color', S.blue);
            set(ax, 'YTick', 0);
        case 3
            plot(ax, t, exp(-t/T)/T, 'Color', S.blue);
            set(ax, 'YTick', [0 1/T], 'YTickLabel', {'0', '$1/\tau$'});
    end
    sketch_axes(ax, 5.3*T, specs{c, 2});
    me3600_save(fig, specs{c, 1});
end

%% Impulse responses for the s-plane examples
t = linspace(0, 10, 4001);
imp = @(num, den) impulse(tf(num, den), t);
ex = {'ch04_decay1',    {[1 1]},          {'$s_p=-1$'},             [0 1.05]
      'ch04_decay2',    {[1 1], [1 2]},   {'$s_p=-1$', '$s_p=-2$'}, [0 1.05]
      'ch04_osc1',      {[1 0 1]},        {'$s_p=\pm j$'},          [-1.1 1.5]
      'ch04_osc2',      {[1 0 1], [1 0 4]}, {'$s_p=\pm j$', '$s_p=\pm 2j$'}, [-1.1 2.0]
      'ch04_dampedosc', {[1 2 101]},      {'$s_p=-1\pm 10j$'},      [-0.1 0.1]};
for c = 1:size(ex, 1)
    fig = me3600_figure(2.9, 2.2); ax = axes(fig);
    dens = ex{c, 2}; h = gobjects(size(dens));
    for k = 1:numel(dens), h(k) = plot(ax, t, imp(1, dens{k})); end
    set(ax, 'XLim', [0 10], 'YLim', ex{c, 4});
    xlabel(ax, 'Time (s)'); ylabel(ax, 'Amplitude');
    legend(h, ex{c, 3}, 'Location', 'northeast');
    me3600_save(fig, ex{c, 1});
end

%% Pole locations of the same systems
pz = {'ch04_pz_realpole',  -1,               [-2.5 1],  [-1 1],   {'$-1$'}
      'ch04_pz_2realpole', [-1 -2],          [-2.5 1],  [-1 1],   {'$-1$', '$-2$'}
      'ch04_pz_impole',    [1j -1j],         [-1.5 1.5], [-2.5 2.5], {'$j$', '$-j$'}
      'ch04_pz_2impole',   [1j -1j 2j -2j],  [-1.5 1.5], [-2.5 2.5], {'$j$', '$-j$', '$2j$', '$-2j$'}
      'ch04_pz_combined',  [-1+10j -1-10j],  [-3 1.5], [-13 13], {'$-1+10j$', '$-1-10j$'}};
for c = 1:size(pz, 1)
    fig = me3600_figure(2.9, 2.2); ax = axes(fig);
    set(ax, 'XLim', pz{c, 3}, 'YLim', pz{c, 4});
    me3600_splane(ax);
    p = pz{c, 2};
    me3600_pz(ax, p);
    for k = 1:numel(p)
        if imag(p(k)) == 0
            text(ax, real(p(k)), 0.12*diff(ax.YLim)/2, pz{c, 5}{k}, 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'bottom');
        else
            text(ax, real(p(k)) + 0.06*diff(ax.XLim), imag(p(k)), pz{c, 5}{k}, 'VerticalAlignment', 'middle');
        end
    end
    if c == 5   % angle beta between the pole vector and the negative real axis
        plot(ax, [0 -1], [0 10], '--', 'Color', S.gray, 'LineWidth', 0.8);
        [fw, bw] = me3600_axmap(ax); o = fw([0 0]); q = fw([-1 10]) - o;
        th = linspace(atan2(q(2), q(1)), pi, 40);       % arc drawn in page space
        arc = cell2mat(arrayfun(@(a) bw(o + 16*[cos(a) sin(a)]), th(:), 'UniformOutput', false));
        plot(ax, arc(:,1), arc(:,2), 'Color', S.gray, 'LineWidth', 0.8);
        text(ax, -1.15, 1.6, '$\beta=0.468\pi$', 'HorizontalAlignment', 'right', 'Color', S.gray);
    end
    me3600_save(fig, pz{c, 1});
end

%% Second-order step responses versus normalized time
tau = linspace(0, 12, 1200);
zetas = [0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 1.0 2.0];
fig = me3600_figure(S.W, 4.2); ax = axes(fig);
set(ax, 'XLim', [0 12], 'YLim', [0 2.05], 'XTick', 0:12, 'YTick', 0:0.2:2);
for z = zetas
    y = step(tf(1, [1 2*z 1]), tau);
    plot(ax, tau, y, 'Color', S.blue, 'LineWidth', 1.2);
    if z < 1
        tp = pi/sqrt(1 - z^2); yp = 1 + exp(-z*pi/sqrt(1 - z^2));
        if z == 0, lab = '$\zeta=0$'; else, lab = sprintf('$%g$', z); end
        leader(ax, [tp yp], [tp + 1.5, yp + 0.02], lab);
    else
        tl = 2.2*(z == 1) + 3.0*(z ~= 1);
        yl = interp1(tau, y, tl);
        leader(ax, [tl yl], [tl + 0.9, yl - 0.18], sprintf('$%.1f$', z));
    end
end
xlabel(ax, '$\omega_n t$'); ylabel(ax, '$y(t)$');
me3600_save(fig, 'ch04_sec_order_step_curves');

%% Annotated step response: time-domain specifications
zeta = 0.5; wn = 1;
t = linspace(0, 12, 6001);
y = step(tf(wn^2, [1 2*zeta*wn wn^2]), t).';
t10 = t(find(y >= 0.1, 1)); t50 = t(find(y >= 0.5, 1)); t90 = t(find(y >= 0.9, 1));
[yp, ip] = max(y); tp = t(ip);
out = find(abs(y - 1) > 0.02, 1, 'last'); ts = t(out + 1); ys = y(out + 1);
fprintf('t10=%.2f td=%.2f t90=%.2f tp=%.2f Mp=%.3f ts=%.2f\n', t10, t50, t90, tp, yp - 1, ts);
fig = me3600_figure(S.W, 3.6);
ax = axes(fig, 'Position', [0.10 0.20 0.86 0.76]);
set(ax, 'XLim', [0 12], 'YLim', [0 1.4]);
plot(ax, t, y, 'Color', S.blue);
yline(ax, 1, '--', 'Color', S.gray, 'LineWidth', 0.9);
yline(ax, 0.98, ':', 'Color', S.gray, 'LineWidth', 0.8);
yline(ax, 1.02, ':', 'Color', S.gray, 'LineWidth', 0.8);
P = [t10 0.1; t50 0.5; t90 0.9; tp yp; ts ys];
for k = 1:size(P, 1), plot(ax, [P(k,1) P(k,1)], [0 P(k,2)], 'Color', S.gray, 'LineWidth', 0.6); end
plot(ax, P(:,1), P(:,2), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 3.5);
me3600_arrow(ax, [t10 0.1], [t90 0.1], 'Head', 'both', 'LineWidth', 0.8);
text(ax, t90 + 0.15, 0.1, '$t_r$');
me3600_arrow(ax, [tp 1.0], [tp yp - 0.01], 'LineWidth', 0.8);
text(ax, tp, yp + 0.04, '$M_p$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
text(ax, 11.9, 1.03, '$\pm 2\%$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
     'Color', S.gray);
for v = {t50, '$t_d$'; tp, '$t_p$'; ts, '$t_s$'}.'
    text(ax, v{1}, -0.1, v{2}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
end
xlabel(ax, 'Time (s)'); ax.XLabel.Units = 'data'; ax.XLabel.Position(2) = -0.2;
ylabel(ax, 'Output');
me3600_save(fig, 'ch04_step_specs');

%% Dominant poles
t = linspace(0, 7, 2001);
s = tf('s');
G  = 1/((s/10 + 1)*(s^2 + 2*s + 4));
Gt = 1/(s^2 + 2*s + 4);
fig = me3600_figure(); ax = axes(fig);
h1 = plot(ax, t, step(G, t), 'Color', S.red);
h2 = plot(ax, t, step(Gt, t), '--', 'Color', S.blue);
yline(ax, 0.25, ':', 'Color', S.gray, 'LineWidth', 0.8);
set(ax, 'XLim', [0 7], 'YLim', [0 0.3]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Amplitude');
legend([h1 h2], {'$G_{CL}(s)$', '$\tilde{G}_{CL}(s)$'}, 'Location', 'southeast');
me3600_save(fig, 'ch04_dominant_poles');

%% ------------------------------------------------------------------------
function sketch_axes(ax, xmax, ymax)
% Axes through the origin with arrowheads, no grid or box, no time ticks.
set(ax, 'XLim', [0 xmax], 'YLim', [0 ymax], 'XGrid', 'off', 'YGrid', 'off', 'Box', 'off', ...
        'XTick', [], 'XColor', 'k', 'YColor', 'k', 'Clipping', 'off', 'TickLength', [0 0]);
me3600_arrow(ax, [0 0], [xmax 0], 'LineWidth', ax.LineWidth, 'HeadLength', 4, 'HeadWidth', 3);
me3600_arrow(ax, [0 0], [0 ymax], 'LineWidth', ax.LineWidth, 'HeadLength', 4, 'HeadWidth', 3);
text(ax, xmax, -0.04*ymax, '$t$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
end

function leader(ax, xy, xytext, lab)
% Thin leader line from a curve point to its label.
plot(ax, [xy(1) xytext(1)], [xy(2) xytext(2)], 'k', 'LineWidth', 0.5);
text(ax, xytext(1), xytext(2), lab, 'VerticalAlignment', 'middle');
end
