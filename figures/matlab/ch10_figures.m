%CH10_FIGURES  Chapter 10 (stability margins) figures.
%   ch10_nyq_simple_{full,zoom,gains}   L = 3/(s(s+1)(s+3)), gains K = 1, 2, 3
%   ch10_nyq_unstable_{zoom,sketch}     L = (3s+2)/(s(s-1))
%   ch10_nyq_multi_{zoom,sketch}        L = 0.3257(s^2+0.2728s+0.05945)/
%                                           (s^2(s+0.25)(s+0.5039)(s+1.129))
%   ch10_inf_{nyq1,nyq2,bode1,bode2}    L1 = 100/(s(s+1)), L2 = 0.05/(s^3+50s^2+2s+10)
%   ch10_inf_gain_change, ch10_inf_phase_change
%   ch10_vector_margin_sketch           schematic vector margin
%   ch10_multfreq                       schematic multiple phase / gain crossovers
%   ch10_dompole_{nominal,family,vm}    uncertainty in a dominant pole pair
S = me3600_plotstyle();

%% Simple example: L = 3/(s(s+1)(s+3))
G = @(s) 3./(s.*(s + 1).*(s + 3));
wp = logspace(-2.5, 3, 6000); w = [-fliplr(wp) NaN wp]; Lw = G(1i*w);
cross = @(K) crossings(K*G(1i*wp));
wimag = @(K, y) wp(argmin(abs(imag(K*G(1i*wp)) - y)));
% full view
[fig, ax] = nyqaxes(2.75, 2.85, [-1.2 1.2], [-1.2 1.2], true);
unit_circle(ax, S);
plot(ax, real(Lw), imag(Lw), 'Color', S.blue);
[gc, pc] = cross(1);
plot(ax, [0 real(gc)], [0 imag(gc)], 'Color', S.gray, 'LineWidth', 1.0);
dots(ax, [gc pc], S.blue);
critical(ax, S);
wa = wimag(1, -0.95);
arrow_at_param(ax, Lw, w, -wa, S.blue); arrow_at_param(ax, Lw, w, wa, S.blue);
text(ax, 0.08, 0.12, '$\omega=\pm\infty$', 'FontSize', 8, 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch10_nyq_simple_full');
% close-up
[fig, ax] = nyqaxes(2.75, 2.85, [-0.6 0.02], [-0.3 0.3], false);
plot(ax, real(Lw), imag(Lw), 'Color', S.blue);
dots(ax, pc, S.blue);
arrow_at_param(ax, Lw, w, -1.2, S.blue); arrow_at_param(ax, Lw, w, 1.2, S.blue);
me3600_annotate(ax, sprintf('$%.2f$', real(pc)), [real(pc) imag(pc)], [real(pc) - 0.03, -0.16], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch10_nyq_simple_zoom');
% gains 1, 2, 3
[fig, ax] = nyqaxes(4.4, 3.0, [-1.5 0.1], [-0.5 0.5], true);
unit_circle(ax, S);
cols = [S.blue; S.orange; S.green]; h = gobjects(1, 3);
for K = 1:3
    L = K*Lw; c = cols(K, :);
    h(K) = plot(ax, real(L), imag(L), 'Color', c);
    [gc, pc] = cross(K);
    plot(ax, [0 real(gc)], [0 imag(gc)], 'Color', c, 'LineWidth', 0.9);
    dots(ax, [gc pc], c);
    wa = wimag(K, -0.4);
    arrow_at_param(ax, L, w, -wa, c); arrow_at_param(ax, L, w, wa, c);
end
critical(ax, S);
legend(ax, h, {'$K=1$', '$K=2$', '$K=3$'}, 'Location', 'northeast');
me3600_save(fig, 'ch10_nyq_simple_gains');

%% Unstable open loop: L = (3s+2)/(s(s-1))
L = @(s) (3*s + 2)./(s.*(s - 1));
wp = logspace(-3, 3, 6000); w = [-fliplr(wp) NaN wp]; Lw = L(1i*w); Lp = L(1i*wp);
[gc, pc] = crossings(Lp);
fprintf('unstable example: real-axis crossing %.3f, PM = %.1f deg\n', real(pc), 180 + angle(gc)*180/pi);
[fig, ax] = nyqaxes(4.6, 3.2, [-4 1.1], [-1.5 1.5], true);
unit_circle(ax, S);
plot(ax, real(Lw), imag(Lw), 'Color', S.blue);
plot(ax, [0 real(gc)], [0 imag(gc)], 'Color', S.gray, 'LineWidth', 1.0);
dots(ax, [gc pc], S.blue);
critical(ax, S);
wa = wp(argmin(abs(imag(Lp) + 1.25)));
arrow_at_param(ax, Lw, w, -wa, S.blue); arrow_at_param(ax, Lw, w, wa, S.blue);
wb = wp(argmin(abs(imag(Lp) + 0.6) + 10*(real(Lp) < -2)));
arrow_at_param(ax, Lw, w, -wb, S.blue); arrow_at_param(ax, Lw, w, wb, S.blue);
me3600_annotate(ax, sprintf('$%.0f$', real(pc)), [real(pc) 0], [real(pc) - 0.55, 0.3], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
text(ax, -0.33, -0.17, '$\phi_m$');
me3600_save(fig, 'ch10_nyq_unstable_zoom');
% whole contour image, radius compressed
A = 3.0;
[fig, ax] = nyqaxes(3.8, 4.2, [-4.4 2.0], [-4.4 4.4], true, false);
z = compress(Lw, A);
plot(ax, real(z), imag(z), 'Color', S.orange, 'LineWidth', 2.0);
th = linspace(-pi/2, pi/2, 400);
za = compress(L(1e-6*exp(1i*th)), A);
plot(ax, real(za), imag(za), 'Color', S.orange, 'LineWidth', 2.0);
arrow_on(ax, za, 120, S.orange); arrow_on(ax, za, 280, S.orange);
for wx = [-0.8 -2.0 0.8 2.0], arrow_at_param(ax, z, w, wx, S.orange); end
unit_circle(ax, S, 0.7);
critical(ax, S);
zc = compress_r(abs(real(pc)), A);
dots(ax, -zc, S.orange);
text(ax, -1.05, 0.12, '$-1$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
text(ax, -zc - 0.08, -0.45, '$-3$', 'HorizontalAlignment', 'right');
text(ax, 0.15, 3.85, '$\omega\to 0^+$'); text(ax, 0.15, -4.15, '$\omega\to 0^-$');
me3600_annotate(ax, '$\omega\to\pm\infty$', [0 0], [0.6 0.6], 'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch10_nyq_unstable_sketch');

%% Multiple crossovers
num = 0.3257*[1 0.2728 0.05945];
den = conv([1 0 0], conv([1 0.25], conv([1 0.5039], [1 1.129])));
L = @(s) polyval(num, s)./polyval(den, s);
wp = logspace(-3, 3, 20000); w = [-fliplr(wp) NaN wp]; Lw = L(1i*w); Lp = L(1i*wp);
jj = find(diff(sign(imag(Lp))) ~= 0); pcs = Lp(jj);
i = find(diff(sign(abs(Lp) - 1)) ~= 0, 1); gc = Lp(i);
fprintf('multi: real-axis crossings %s, PM = %.1f deg\n', mat2str(real(pcs), 3), 180 + angle(gc)*180/pi);
% close-up
[fig, ax] = nyqaxes(4.8, 3.0, [-5 0.1], [-0.4 0.4], false);
unit_circle(ax, S);
plot(ax, real(Lw), imag(Lw), 'Color', S.blue);
plot(ax, [0 real(gc)], [0 imag(gc)], 'Color', S.gray, 'LineWidth', 1.0);
dots(ax, gc, S.blue);
for p = pcs
    dots(ax, real(p), S.blue);
    if real(p) < -1, xt = [real(p) - 0.45, 0.12]; else, xt = [real(p) + 0.05, 0.2]; end
    me3600_annotate(ax, sprintf('$%.2f$', real(p)), [real(p) 0], xt, 'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'bottom');
end
critical(ax, S);
wa = wp(argmin(abs(imag(Lp) + 0.33) + 10*(real(Lp) > -3)));
arrow_at_param(ax, Lw, w, -wa, S.blue); arrow_at_param(ax, Lw, w, wa, S.blue);
me3600_save(fig, 'ch10_nyq_multi_zoom');
% whole image, radius compressed
A = 1.5;
[fig, ax] = nyqaxes(3.8, 3.8, [-2.75 2.75], [-2.75 2.75], true, false);
z = compress(Lw, A);
plot(ax, real(z), imag(z), 'Color', S.blue, 'LineWidth', 1.6);
th = linspace(-pi/2, pi/2, 800);
za = compress(L(1e-7*exp(1i*th)), A);
plot(ax, real(za), imag(za), 'Color', S.blue, 'LineWidth', 1.6);
for k = [100 300 500 700], arrow_on(ax, za, k, S.blue); end
for wx = [-0.5 0.5 -0.25 0.25], arrow_at_param(ax, z, w, wx, S.blue); end
unit_circle(ax, S, 0.7);
critical(ax, S);
for p = pcs
    zc = compress_r(abs(real(p)), A);
    dots(ax, -zc, S.blue);
    if real(p) < -1, xt = [-zc - 0.2, -0.45]; else, xt = [-zc + 0.1, 0.35]; end
    me3600_annotate(ax, sprintf('$%.2f$', real(p)), [-zc 0], xt, 'Head', 'none', ...
                    'HorizontalAlignment', 'center', 'FontSize', 8);
end
text(ax, -1.0, -0.3, '$-1$', 'HorizontalAlignment', 'center', 'FontSize', 8);
me3600_annotate(ax, '$\omega\to 0^{\pm}$', [-2.48 0.02], [-2.2 0.75], 'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'bottom', 'FontSize', 8);
me3600_save(fig, 'ch10_nyq_multi_sketch');

%% Infinite gain and phase margins
L1 = @(s) 100./(s.*(s + 1));
L2 = @(s) 0.05./(s.^3 + 50*s.^2 + 2*s + 10);
SUBW = 2.75; SUBH = 3.3;
wp = logspace(-3, 4, 20000); w = [-fliplr(wp) NaN wp];
% Nyquist of L1
G = L1(1i*w); Gp = L1(1i*wp);
[gc, ~] = crossings(Gp); pm1 = 180 + angle(gc)*180/pi;
wc = wp(find(diff(sign(abs(Gp) - 1)) ~= 0, 1));
[fig, ax] = nyqaxes(SUBW, 2.6, [-1.6 1.2], [-1.2 1.2], true);
unit_circle(ax, S);
plot(ax, real(G), imag(G), 'Color', S.blue);
plot(ax, [0 real(gc)], [0 imag(gc)], 'Color', S.gray, 'LineWidth', 1.0);
dots(ax, [gc conj(gc)], S.blue);
critical(ax, S);
wa = wp(argmin(abs(real(Gp) + 1.45)));
arrow_at_param(ax, G, w, -wa, S.blue); arrow_at_param(ax, G, w, wa, S.blue);
me3600_annotate(ax, sprintf('$\\phi_m=%.1f^\\circ$', pm1), [real(gc) imag(gc)], [-1.2 -0.65], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'FontSize', 8);
me3600_save(fig, 'ch10_inf_nyq1');
% Nyquist of L2
G = L2(1i*w);
lim = 1.1*max(abs(G(isfinite(G))));
[fig, ax] = nyqaxes(SUBW, 2.6, [-lim lim], [-lim lim], true);
plot(ax, real(G), imag(G), 'Color', S.blue);
for w0 = [0.3 0.6], arrow_at_param(ax, G, w, -w0, S.blue); arrow_at_param(ax, G, w, w0, S.blue); end
ax.XAxis.Exponent = 0; ax.YAxis.Exponent = 0;
me3600_save(fig, 'ch10_inf_nyq2');
% Bode of L1
w = logspace(-2, 2, 2000);
[mag, ph] = me3600_fresp(L1, w, -90);
[fig, am, ap] = me3600_bodeaxes(SUBH, SUBW);
plot(am, w, mag, 'Color', S.blue); plot(ap, w, ph, 'Color', S.blue);
am.XLim = w([1 end]);
yline(am, 0, '--', 'Color', S.gray, 'LineWidth', 0.8); yline(ap, -180, '--', 'Color', S.gray, 'LineWidth', 0.8);
xline(am, wc, 'k:', 'LineWidth', 0.8); xline(ap, wc, 'k:', 'LineWidth', 0.8);
plot(ap, [wc wc], [-180 -180 + pm1], 'Color', S.red, 'LineWidth', 2);
title(am, sprintf('$g_m=\\infty$,  $\\phi_m=%.1f^\\circ$ at $%.2f$ rad/s', pm1, wc), 'FontSize', 8.5);
set(ap, 'YLim', [-185 -85], 'YTick', -180:45:-90);
me3600_save(fig, 'ch10_inf_bode1');
% Bode of L2
w = logspace(-2, 3, 40000);
[mag, ph] = me3600_fresp(L2, w, 0);
k = find(diff(sign(ph + 180)) ~= 0, 1); wpc = w(k); mpc = mag(k);
fprintf('L2: phase crossover %.3f rad/s, GM = %.2f dB\n', wpc, -mpc);
[fig, am, ap] = me3600_bodeaxes(SUBH, SUBW);
plot(am, w, mag, 'Color', S.blue); plot(ap, w, ph, 'Color', S.blue);
am.XLim = w([1 end]);
yline(am, 0, '--', 'Color', S.gray, 'LineWidth', 0.8); yline(ap, -180, '--', 'Color', S.gray, 'LineWidth', 0.8);
plot(am, [wpc wpc], [mpc 0], 'Color', S.red, 'LineWidth', 2);
xline(am, wpc, 'k:', 'LineWidth', 0.8); xline(ap, wpc, 'k:', 'LineWidth', 0.8);
title(am, sprintf('$g_m=%.1f$ dB at $%.2f$ rad/s,  $\\phi_m=\\infty$', -mpc, wpc), 'FontSize', 8.5);
yl = am.YLim; am.YTick = 50*ceil(yl(1)/50):50:yl(2);
set(ap, 'YLim', [-280 10], 'YTick', -270:90:0);
me3600_save(fig, 'ch10_inf_bode2');
% gain change: K/(s(s+1))
w = logspace(-2, 2, 2000);
[fig, am, ap] = me3600_bodeaxes(SUBH, SUBW);
[~, ph] = me3600_fresp(@(s) 1./(s.*(s + 1)), w, -90);
plot(ap, w, ph, 'Color', S.gray, 'LineWidth', 1.2);
Ks = [1 10 100 1000]; h = gobjects(1, 4);
for k = 1:4
    H = @(s) Ks(k)./(s.*(s + 1));
    mag = me3600_fresp(H, w);
    h(k) = plot(am, w, mag, 'Color', S.cycle(k, :));
    g = H(1i*w); i = find(diff(sign(abs(g) - 1)) ~= 0, 1);
    plot(ap, w(i), angle(g(i))*180/pi, 'o', 'Color', S.cycle(k, :), 'MarkerFaceColor', S.cycle(k, :), 'MarkerSize', 4.5);
end
am.XLim = w([1 end]);
yline(am, 0, '--', 'Color', S.gray, 'LineWidth', 0.8); yline(ap, -180, '--', 'Color', S.gray, 'LineWidth', 0.8);
legend(am, h, compose('$K=%d$', Ks), 'Location', 'northeast', 'FontSize', 7.5);
yl = am.YLim; am.YTick = 50*ceil(yl(1)/50):50:yl(2);
set(ap, 'YLim', [-185 -85], 'YTick', -180:45:-90);
me3600_save(fig, 'ch10_inf_gain_change');
% phase change: L2 with extra phase lag
w = logspace(-2, 3, 20000);
[mag, ph0] = me3600_fresp(L2, w, 0);
[fig, am, ap] = me3600_bodeaxes(SUBH, SUBW);
plot(am, w, mag, 'Color', S.blue);
am.XLim = w([1 end]);
yline(am, 0, '--', 'Color', S.gray, 'LineWidth', 0.8); yline(ap, -180, '--', 'Color', S.gray, 'LineWidth', 0.8);
phis = [0 22.5 45]; cols = [S.blue; S.orange; S.green]; h = gobjects(1, 3); labs = cell(1, 3);
for k = 1:3
    ph = ph0 - phis(k);
    idx = find(diff(sign(ph + 180)) ~= 0);
    [mpc, j] = max(mag(idx)); wpc = w(idx(j));
    plot(ap, w, ph, 'Color', cols(k, :));
    h(k) = plot(am, NaN, NaN, 'Color', cols(k, :));
    labs{k} = sprintf('$%g^\\circ$: $g_m=%.1f$ dB', phis(k), -mpc);
    plot(am, [wpc wpc], [mpc 0], 'Color', cols(k, :), 'LineWidth', 1.8);
    xline(ap, wpc, ':', 'Color', cols(k, :), 'LineWidth', 0.8);
end
yl = am.YLim; am.YTick = 50*ceil(yl(1)/50):50:yl(2);
set(ap, 'YLim', [-330 10], 'YTick', -270:90:0);
legend(am, h, labs, 'Location', 'southwest', 'FontSize', 7);
me3600_save(fig, 'ch10_inf_phase_change');

%% Vector margin (schematic curve traced from the original sketch)
pts = [-0.67 -1.37; -0.65 -0.84; -0.56 -0.27; -0.49 0.0; -0.38 0.20; -0.27 0.30; -0.18 0.29; -0.09 0.19; 0 0];
t = [0; cumsum(sqrt(sum(diff(pts).^2, 2)))];
tt = linspace(0, t(end), 800);
x = csape(t, pts(:,1).', 'variational'); y = csape(t, pts(:,2).', 'variational');
x = fnval(x, tt); y = fnval(y, tt);
[d, k] = min(hypot(x + 1, y));
fprintf('vector margin (sketch) = %.3f\n', d);
[fig, ax] = nyqaxes(3.3, 3.3, [-1.5 1.3], [-1.5 1.3], true, false);
unit_circle(ax, S);
plot(ax, x, y, 'Color', S.purple, 'LineWidth', 2.2);
arrow_on(ax, x + 1i*y, 250, S.purple);
critical(ax, S);
me3600_arrow(ax, [-1 0], [x(k) y(k)], 'LineWidth', 1.0);
c = [-1.35 -0.75]; e = [-0.78 -0.08];      % curved leader to the label
tq = linspace(0, 1, 40); ctrl = [-0.95 -0.62];
B = (1 - tq').^2*c + 2*(1 - tq').*tq'*ctrl + tq'.^2*e;
plot(ax, B(:,1), B(:,2) + 0.08, 'k', 'LineWidth', 0.7);
text(ax, c(1), c(2) + 0.06, {'vector', 'margin'}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, -1.08, 0.1, '$-1$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
text(ax, -0.55, -1.4, '$\omega\to 0^+$');
me3600_annotate(ax, '$\omega\to\infty$', [0 0], [0.25 0.35], 'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch10_vector_margin_sketch');

%% Multiple phase and gain crossovers (schematic curves traced from the original sketch)
P = {[-0.147 -1.479; -0.426 -0.926; -0.689 -0.521; -0.821 -0.1; -0.795 0; -0.637 0.163; ...
      -0.505 0; -0.358 -0.205; -0.263 0; -0.163 0.311; -0.032 0.163; 0 0], ...
     [-0.253 -1.479; -0.358 -0.942; -0.747 -0.679; -1.053 -0.574; -0.932 -0.374; -0.474 -0.153; 0 0]};
ttl = {'Multiple phase crossover frequencies', 'Multiple gain crossover frequencies'};
fig = me3600_figure(S.W, 3.0);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for c = 1:2
    ax = nexttile(tl);
    me3600_sketchaxes(ax, [-1.35 1.35], [-1.6 1.35], [], [], false, true);
    unit_circle(ax, S, 0.8);
    q = P{c}; t = [0; cumsum(sqrt(sum(diff(q).^2, 2)))]; tt = linspace(0, t(end), 1500);
    x = fnval(csape(t, q(:,1).', 'variational'), tt); y = fnval(csape(t, q(:,2).', 'variational'), tt);
    plot(ax, x, y, 'Color', S.purple, 'LineWidth', 2.2);
    arrow_on(ax, x + 1i*y, 200, S.purple);
    if c == 1, f = y; else, f = hypot(x, y) - 1; end      % real-axis / unit-circle crossings
    k = find(diff(sign(f)) ~= 0 & tt(1:end-1) < 0.995*t(end));
    for i = 1:numel(k)
        a = abs(f(k(i)))/(abs(f(k(i))) + abs(f(k(i)+1)));
        xc = x(k(i)) + a*(x(k(i)+1) - x(k(i))); yc = y(k(i)) + a*(y(k(i)+1) - y(k(i)));
        plot(ax, xc, yc, 'o', 'Color', S.purple, 'MarkerFaceColor', 'w', 'MarkerSize', 3.5, 'LineWidth', 1);
        if c == 1, lab = sprintf('$\\omega_{p%d}$', numel(k) - i + 1); off = [3 -6];
        else, lab = sprintf('$\\omega_{g%d}$', numel(k) - i + 1); off = [5 -4]; end
        me3600_offtext(ax, [xc yc], off, lab, 'VerticalAlignment', 'top', 'FontSize', 8);
    end
    text(ax, -1.02, -0.06, '$-1$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
    text(ax, q(1,1) - 0.08, q(1,2) + 0.05, '$\omega\to 0^+$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
    me3600_annotate(ax, '$\omega\to\infty$', [0.02 0.02], [0.2 0.45], 'HorizontalAlignment', 'left', ...
                    'VerticalAlignment', 'bottom');
    text(ax, 0, -1.68, ttl{c}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
end
me3600_save(fig, 'ch10_multfreq');

%% Uncertainty in a dominant pole pair
NUM = 0.117*conv([1 0.296], [1 0.132 0.234]);
BASE = conv(conv([1 0], [1 0.25]), [1 0.567 1.66]);
Le = @(e, w) polyval(NUM, 1i*w)./polyval(conv(BASE, [1, 0.063 + 2*e, e^2 + 0.063*e + 0.177]), 1i*w);
w = logspace(-3, 2, 200000); L0 = Le(0, w);
ig = find(diff(sign(abs(L0) - 1)) ~= 0, 1); ip = find(diff(sign(imag(L0))) ~= 0, 1);
Lg = L0(ig); Lp = L0(ip);
gmdb = -20*log10(-real(Lp)); pm = 180 + angle(Lg)*180/pi;
[vm, kv] = min(abs(1 + L0));
fprintf('dominant pole: g_m = %.1f dB, phi_m = %.1f deg, vector margin = %.3f\n', gmdb, pm, vm);
% nominal
[fig, ax] = dpframe(4.2, S);
plot(ax, real(L0), imag(L0), 'Color', S.blue);
dots(ax, [real(Lp) Lg], S.orange, 5);
me3600_annotate(ax, sprintf('$g_m = %.1f$ dB', gmdb), [real(Lp) 0], [-0.55 0.28], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
me3600_annotate(ax, sprintf('$\\phi_m = %.1f^\\circ$', pm), [real(Lg) imag(Lg)], [-0.75 -1.3], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
arrow_at_param(ax, L0, w, 0.7, S.blue);
me3600_save(fig, 'ch10_dompole_nominal');
% family
[fig, ax] = dpframe(4.2, S);
lb = 1 - 0.6*(1 - S.blue);
for e = linspace(-0.015, 0.015, 13)
    L = Le(e, w); plot(ax, real(L), imag(L), 'Color', lb, 'LineWidth', 0.7);
end
L = Le(-0.02, w);
h1 = plot(ax, real(L), imag(L), 'Color', S.red, 'LineWidth', 1.4);
h2 = plot(ax, real(L0), imag(L0), 'k', 'LineWidth', 1.2);
h3 = plot(ax, NaN, NaN, 'Color', lb, 'LineWidth', 0.8);
legend(ax, [h1 h2 h3], {'$\epsilon=-0.02$ (unstable)', '$\epsilon=0$ (nominal)', ...
       '$-0.015\leq\epsilon\leq 0.015$'}, 'Location', 'southwest');
me3600_save(fig, 'ch10_dompole_family');
% vector margin
[fig, ax] = dpframe(3.6, S);
plot(ax, real(L0), imag(L0), 'Color', S.blue);
p = L0(kv);
plot(ax, [-1 real(p)], [0 imag(p)], 'Color', S.red, 'LineWidth', 1.4);
dots(ax, p, S.red, 4);
me3600_annotate(ax, sprintf('vector margin $=%.2f$', vm), [0.5*(real(p) - 1), 0.5*imag(p)], [-1.45 0.3], ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch10_dompole_vm');

%% ------------------------------------------------------------------------
function [fig, ax] = nyqaxes(w, h, xl, yl, equal, ticks)
if nargin < 6, ticks = true; end
fig = me3600_figure(w, h); ax = axes(fig);
set(ax, 'XLim', xl, 'YLim', yl);
if equal, ax.DataAspectRatio = [1 1 1]; end
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
xlabel(ax, 'Real axis'); ylabel(ax, 'Imaginary axis');
if ~ticks, set(ax, 'XTick', [], 'YTick', [], 'XGrid', 'off', 'YGrid', 'off'); end
end

function [fig, ax] = dpframe(sz, S)
[fig, ax] = nyqaxes(sz, sz, [-1.5 0.5], [-1.5 0.5], true);
unit_circle(ax, S); critical(ax, S);
end

function unit_circle(ax, S, lw)
if nargin < 3, lw = 0.9; end
th = linspace(0, 2*pi, 721);
plot(ax, cos(th), sin(th), '--', 'Color', S.gray, 'LineWidth', lw);
end

function critical(ax, S)
plot(ax, -1, 0, '+', 'Color', S.red, 'MarkerSize', 7, 'LineWidth', 1.8);
end

function dots(ax, z, c, ms)
if nargin < 4, ms = 4.5; end
plot(ax, real(z), imag(z), 'o', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', ms, 'LineStyle', 'none');
end

function [gc, pc] = crossings(Lp)
% gain crossover (|L| = 1) and first phase crossover (Im L = 0), w > 0
i = find(diff(sign(abs(Lp) - 1)) ~= 0, 1); j = find(diff(sign(imag(Lp))) ~= 0, 1);
gc = Lp(i); pc = Lp(j);
end

function k = argmin(v)
[~, k] = min(v);
end

function arrow_on(ax, z, i, c)
% arrowhead on the curve z at index i pointing towards increasing index
z = z(:); i = min(max(i, 1), numel(z) - 1);
[fw, bw] = me3600_axmap(ax);
q1 = fw([real(z(i)) imag(z(i))]); q2 = fw([real(z(i+1)) imag(z(i+1))]);
if any(~isfinite([q1 q2])) || norm(q2 - q1) == 0, return; end
d = (q2 - q1)/norm(q2 - q1); tip = q1 + 3.5*d;
me3600_arrow(ax, bw(tip - 7*d), bw(tip), 'Color', c, 'LineStyle', 'none', 'HeadLength', 7, 'HeadWidth', 5);
end

function arrow_at_param(ax, z, par, p0, c)
[~, i] = min(abs(par - p0));
i = min(max(i, 2), numel(z) - 2);
arrow_on(ax, z, i, c);
end

function z = compress(z, a)
% |z| = 1 is kept, |z| -> inf maps to 1 + a
r = abs(z); g = ones(size(z));
g(r > 0) = (1 + a)./(r(r > 0) + a);
z = z.*g;
end

function r = compress_r(r, a)
r = r*(1 + a)/(r + a);
end
