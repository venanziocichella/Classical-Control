%CH12_FIGURES  Chapter 12 (non-minimum phase zeros) figures.
%   ch12_car_forward, ch12_car_reverse  step responses of (s+1)/s^2 and -(s-1)/s^2
%   ch12_bode_mp_nmp   Bode plots of s+a and s-a, a = 10
%   ch12_weight        y(t) and e^{-z1 t}, Y(s) = -(s-10)/((s+1)(s+0.5)) 1/s, z1 = 10
%   ch12_area          y(t) e^{-z1 t}: positive area blue, negative area red
%   ch12_waterbed_nmp  |S|, angle S for G = (s-1)/((s+2)(s+5)), C = -(2s+3)/s, -(2s+6)/s
%   ch12_waterbed_mp   |S|, angle S for G = (s+1)/((s+2)(s+5)), C = (5s+20)/s, (5s+40)/s
S = me3600_plotstyle();
SUBW = 2.75; SUBH = 2.2;

%% Car example
t = linspace(0, 3, 600);
Y = {'ch12_car_forward', t + t.^2/2; 'ch12_car_reverse', -t + t.^2/2};
for k = 1:2
    fig = me3600_figure(SUBW, SUBH); ax = axes(fig);
    plot(ax, t, Y{k, 2}, 'Color', S.blue);
    yline(ax, 0, 'k', 'LineWidth', 0.6);
    ax.XLim = [0 3];
    xlabel(ax, 'Time (s)'); ylabel(ax, 'Nose position $y(t)$');
    me3600_save(fig, Y{k, 1});
end

%% Bode of s + a and s - a
a = 10; w = logspace(-1, 3, 1000);
[fig, am, ap] = me3600_bodeaxes(3.8, 4.6);
[m1, p1] = me3600_fresp(tf([1 a], 1), w); [m2, p2] = me3600_fresp(tf([1 -a], 1), w);
p1 = mod(p1, 360); p2 = mod(p2, 360);
plot(am, w, m1, 'Color', S.blue); plot(am, w, m2, '--', 'Color', S.orange);
h1 = plot(ap, w, p1, 'Color', S.blue); h2 = plot(ap, w, p2, 'Color', S.orange);
am.XLim = w([1 end]);
xline(am, a, ':', 'Color', S.gray, 'LineWidth', 0.8); xline(ap, a, ':', 'Color', S.gray, 'LineWidth', 0.8);
set(am, 'YLim', [15 62], 'YTick', 20:10:60);
set(ap, 'YLim', [-5 185], 'YTick', 0:45:180);
legend(ap, [h1 h2], {'$G_1(s)=s+a$', '$G_2(s)=s-a$'}, 'Location', 'west');
me3600_save(fig, 'ch12_bode_mp_nmp');

%% Undershoot and the area condition
z1 = 10; s = tf('s');
G = -(s - z1)/((s + 1)*(s + 0.5));
t = linspace(0, 1.5, 3001);
y = step(G, t).'; wgt = exp(-z1*t);
fig = me3600_figure(SUBW, SUBH); ax = axes(fig);
m = t <= 0.5;
h1 = plot(ax, t(m), y(m), 'Color', S.blue); h2 = plot(ax, t(m), wgt(m), 'Color', S.green);
yline(ax, 0, 'k', 'LineWidth', 0.6);
ax.XLim = [0 0.5];
xlabel(ax, 'Time (s)'); ylabel(ax, 'Amplitude');
legend(ax, [h1 h2], {'$y(t)$', '$e^{-z_1 t}$'}, 'Location', 'northeast');
me3600_save(fig, 'ch12_weight');
f = y.*wgt;
fig = me3600_figure(SUBW, SUBH); ax = axes(fig);
lt = @(c) 1 - 0.75*(1 - c);      % opaque version of a 75% tint
fill(ax, [t fliplr(t)], [max(f, 0) zeros(size(t))], lt(S.blue), 'EdgeColor', 'none');
fill(ax, [t fliplr(t)], [min(f, 0) zeros(size(t))], lt(S.red), 'EdgeColor', 'none');
plot(ax, t, f, 'k', 'LineWidth', 0.8);
yline(ax, 0, 'k', 'LineWidth', 0.6);
ax.XLim = [0 1.5]; ax.Layer = 'top';
xlabel(ax, 'Time (s)'); ylabel(ax, '$y(t)\,e^{-z_1 t}$');
fprintf('integral of y e^(-z1 t) over [0,1.5] = %.2e\n', trapz(t, f));
me3600_save(fig, 'ch12_area');

%% Waterbed effect
waterbed((s - 1)/((s + 2)*(s + 5)), {-(2*s + 3)/s, -(2*s + 6)/s}, 'ch12_waterbed_nmp', [-60 20], S);
waterbed((s + 1)/((s + 2)*(s + 5)), {(5*s + 20)/s, (5*s + 40)/s}, 'ch12_waterbed_mp', [-60 5], S);

%% ------------------------------------------------------------------------
function waterbed(G, Cs, name, yl, S)
w = logspace(-2, 2, 2000);
[fig, am, ap] = me3600_bodeaxes(4.0, 4.6);
cols = [S.blue; S.orange]; h = gobjects(1, 2);
for k = 1:2
    [m, p] = me3600_fresp(feedback(1, Cs{k}*G), w, 90);
    h(k) = plot(am, w, m, 'Color', cols(k, :)); plot(ap, w, p, 'Color', cols(k, :));
    [mx, i] = max(m); fprintf('%s C%d: max |S| = %.2f dB at w = %.2f\n', name, k, mx, w(i));
end
am.XLim = w([1 end]);
yline(am, 0, '--', 'Color', S.gray, 'LineWidth', 0.8);
set(am, 'YLim', yl, 'YTick', 10*ceil(yl(1)/10):10:yl(2));
yp = ap.YLim; ap.YTick = 45*ceil(yp(1)/45):45:yp(2);
legend(am, h, {'$S_1(s)=\displaystyle\frac{1}{1+C_1(s)G(s)}$', '$S_2(s)=\displaystyle\frac{1}{1+C_2(s)G(s)}$'}, ...
       'Location', 'southeast', 'FontSize', 8.5);
me3600_save(fig, name);
end
