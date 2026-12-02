%CH11_FIGURES  Chapter 11 (gang of six) figures.
%   ch11_bandwidth   cutoff frequency and bandwidth of wn^2/(s^2+2 zeta wn s+wn^2),
%                    wn = 1, zeta = 0.45 (schematic axes)
%   G(s) = 1/((s+1)(s+0.02)) with C(s) = 1 + 0.02/s (design 1) and 1 + 0.2/s (design 2):
%   ch11_step1, ch11_step1_dist, ch11_step2, ch11_step2_dist  (r = 1, without / with d = 1)
%   ch11_ST_mag      |S| and |T| for design 2
%   ch11_dist_sin_low, ch11_dist_sin_high   d = sin(0.1t), sin(t): open vs closed loop
S = me3600_plotstyle();

%% Bandwidth (schematic)
w = logspace(-2, 1, 2000);
mag = me3600_fresp(tf(1, [1 0.9 1]), w);
[~, ip] = max(mag); i = find(mag < -3 & (1:numel(w)) > ip, 1); wbw = w(i);
fprintf('w_bw = %.3f rad/s, peak %.2f dB\n', wbw, max(mag));
fig = me3600_figure(4.4, 2.7); ax = axes(fig);
set(ax, 'XScale', 'log', 'XLim', w([1 end]), 'YLim', [-30 8], 'YTick', [-3 0], ...
        'XTick', wbw, 'XTickLabel', {'$\omega_{bw}$'}, 'XGrid', 'off', 'YGrid', 'off', 'XMinorTick', 'off');
plot(ax, w, mag, 'Color', S.purple, 'LineWidth', 2);
plot(ax, [w(1) wbw], [-3 -3], '--', 'Color', S.gray, 'LineWidth', 0.8);
plot(ax, [wbw wbw], [-30 -3], '--', 'Color', S.gray, 'LineWidth', 0.8);
me3600_arrow(ax, [w(1) -12], [wbw -12], 'LineWidth', 0.8, 'Head', 'both');
text(ax, sqrt(w(1)*wbw), -10.8, 'Bandwidth', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
xlabel(ax, 'Frequency $\omega$ (rad/s, log scale)'); ylabel(ax, '$|H(j\omega)|$ (dB)');
me3600_save(fig, 'ch11_bandwidth');

%% Designs 1 and 2
s = tf('s'); G = 1/((s + 1)*(s + 0.02));
D = {0.02, '1', 12, 250; 0.2, '2', 16, 25};
for k = 1:2
    [C, T, SG, Sens] = loop(D{k, 1}, G); %#ok<ASGLU>
    stepfig({T}, D{k, 3}, ['ch11_step' D{k, 2}], [0 1.45], S);
    stepfig({T, SG}, D{k, 4}, ['ch11_step' D{k, 2} '_dist'], [0 2.6], S);
end
[C, T, SG, Sens] = loop(0.2, G);
w = logspace(-3, 2, 2000);
fig = me3600_figure(4.2, 2.9); ax = axes(fig);
set(ax, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', w([1 end]), 'YLim', [-85 10]);
h1 = plot(ax, w, me3600_fresp(T, w), 'Color', S.blue);
h2 = plot(ax, w, me3600_fresp(Sens, w), 'Color', S.orange);
yline(ax, 0, '--', 'Color', S.gray, 'LineWidth', 0.8);
xlabel(ax, 'Frequency $\omega$ (rad/s)'); ylabel(ax, 'Magnitude (dB)');
legend(ax, [h1 h2], {'$|T(j\omega)|$', '$|S(j\omega)|$'}, 'Location', 'west');
me3600_save(fig, 'ch11_ST_mag');
sinfig(0.1, 0, 500, 'ch11_dist_sin_low', G, SG, S);
sinfig(1.0, 450, 500, 'ch11_dist_sin_high', G, SG, S);

%% ------------------------------------------------------------------------
function [C, T, SG, Sens] = loop(ki, G)
s = tf('s');
C = (s + ki)/s;
L = minreal(C*G);
T = feedback(L, 1);
SG = feedback(G, C);          % G/(1+GC): disturbance -> output
Sens = feedback(1, L);
end

function stepfig(sys, tf_, name, yl, S)
t = linspace(0, tf_, 4000);
y = zeros(size(t));
for k = 1:numel(sys), y = y + step(sys{k}, t).'; end
fig = me3600_figure(2.75, 2.2); ax = axes(fig);
plot(ax, t, y, 'Color', S.blue);
yline(ax, 1, '--', 'Color', S.gray, 'LineWidth', 0.8);
set(ax, 'XLim', [0 tf_], 'YLim', yl);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
[yp, i] = max(y); fprintf('%s: peak %.3f at t=%.2f, y(tf)=%.3f\n', name, yp, t(i), y(end));
me3600_save(fig, name);
end

function sinfig(wd, t0, tf_, name, G, SG, S)
t = linspace(0, tf_, 40001); d = sin(wd*t);
yol = lsim(G, d, t); ycl = lsim(SG, d, t);
m = t >= t0;
fig = me3600_figure(4.2, 2.9); ax = axes(fig);
h1 = plot(ax, t(m), yol(m), 'Color', S.blue);
h2 = plot(ax, t(m), ycl(m), 'Color', S.orange);
ax.XLim = [t0 tf_];
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
yl = ax.YLim; ax.YLim = [yl(1), yl(2) + 0.25*diff(yl)];
legend(ax, [h1 h2], {'Open loop', 'Closed loop'}, 'Location', 'northeast', 'NumColumns', 2);
me3600_save(fig, name);
end
