%CH11_FIGURES  Chapter 11 (gang of six) figures.
%   ch11_bandwidth   cutoff frequency and bandwidth of wn^2/(s^2+2 zeta wn s+wn^2),
%                    wn = 1, zeta = 0.45 (schematic axes)
%   G(s) = 1/((s+1)(s+0.02)) with C(s) = 1 + 0.02/s (design 1) and 1 + 0.2/s (design 2):
%   ch11_step1, ch11_step1_dist, ch11_step2, ch11_step2_dist  (r = 1, without / with d = 1)
%   ch11_ST_mag      |S| and |T| for design 2
%   ch11_dist_sin_low, ch11_dist_sin_high   d = sin(0.1t), sin(t): open vs closed loop
%   ch11_dcm_SG, ch11_dcm_load   DC motor |S_G| and 4 V load step: lead, lag, lead + integral
%   ch11_msd_load    mass-spring-damper 30 N force step: lag, PI (zero 1), PI (zero 2)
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

%% Disturbances at the plant input (Section "Disturbances at the Plant Input")
% DC motor G = 1.53/(s(0.0248s+1)): lead, lag (Example DC motor: lead or lag?) and
% lead with integral action; load step d0 = 4 V (equivalent armature voltage).
G = 1.53/(s*(0.0248*s + 1));
Clead = 65.4*(0.0211*s + 1)/(0.00844*s + 1);
Clag  = 65.4*(0.357*s + 1)/(1.05*s + 1);
CI    = Clead*(s + 7.5)/s;
Cs = {Clead, 'lead', S.orange, '-'; Clag, 'lag', S.green, '-'; CI, 'lead with integral action', S.blue, '--'};
w = logspace(-2, 3, 2000);
fig = me3600_figure(4.2, 2.9); ax = axes(fig);
set(ax, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', w([1 end]), 'YLim', [-75 -20]);
h = gobjects(1, 3);
for k = 1:3
    h(k) = plot(ax, w, me3600_fresp(feedback(G, Cs{k, 1}), w), Cs{k, 4}, 'Color', Cs{k, 3});
end
yline(ax, 20*log10(1/65.4), ':', 'Color', S.gray, 'LineWidth', 0.8);
xlabel(ax, 'Frequency $\omega$ (rad/s)'); ylabel(ax, '$|S_G(j\omega)|$ (dB)');
legend(ax, h, Cs(:, 2), 'Location', 'southwest');
me3600_save(fig, 'ch11_dcm_SG');
distfig('ch11_dcm_load', G, Cs, 4, 180/pi, 1.5, 'Shaft angle $\theta$ (deg)', 4/65.4*180/pi, S);

% Mass-spring-damper G = 1/(s^2+8.8s+40): lag of Chapter 8, PI (lag with beta -> inf),
% PI with the zero at 2; force step d0 = 30 N.
G = 1/(s^2 + 8.8*s + 40);
Cs = {760*(s + 1)/(7.14*s + 1), 'lag', S.green, '-'; 106.4*(s + 1)/s, 'PI, zero at 1', S.blue, '--'
      106.4*(s + 2)/s, 'PI, zero at 2', S.purple, '-.'};
distfig('ch11_msd_load', G, Cs, 30, 1, 6, 'Position $x$ (m)', 30/800, S);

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

function distfig(name, G, Cs, d0, sc, tf_, ylab, yoff, S)
t = linspace(0, tf_, 6000);
fig = me3600_figure(4.2, 2.9); ax = axes(fig);
h = gobjects(1, size(Cs, 1));
for k = 1:size(Cs, 1)
    y = d0*sc*step(feedback(G, Cs{k, 1}), t);
    h(k) = plot(ax, t, y, Cs{k, 4}, 'Color', Cs{k, 3});
    [yp, i] = max(abs(y)); fprintf('%s %s: peak %.4g at t=%.3f, y(tf)=%.4g\n', name, Cs{k, 2}, yp, t(i), y(end));
end
yline(ax, yoff, ':', 'Color', S.gray, 'LineWidth', 0.8);
yline(ax, 0, '-', 'Color', S.gray, 'LineWidth', 0.5);
ax.XLim = [0 tf_];
xlabel(ax, 'Time (s)'); ylabel(ax, ylab);
legend(ax, h, Cs(:, 2), 'Location', 'northeast');
me3600_save(fig, name);
end
