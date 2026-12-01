%CH09_FIGURES  Chapter 9 (Nyquist criterion) figures.
%   Contour mapping:
%     ch09_unit_square_2s1   square |sigma|,|omega| <= 1 mapped by 2s+1
%     ch09_unit_square_s_s2  the same square mapped by s/(s+2)
%     ch09_contour_3p3z      rectangle around 1 pole and 3 zeros (N_cw = 2)
%     ch09_contour_2p1z      rectangle around 1 pole only (N_cw = -1)
%   Polar plots (schematic, T = wn = 1):
%     ch09_polar_integr 1/s, ch09_polar_deriv s, ch09_polar_FOden 1/(Ts+1),
%     ch09_polar_FOnum Ts+1, ch09_polar_SOden, ch09_polar_SOnum, ch09_polar_type
%   Nyquist contours and plots with poles at the origin (the arcs of
%   infinite radius are drawn by compressing |L| > r0 radially):
%     ch09_nyquist_contour, ch09_nyq_pole_origin K/(s(Ts+1)),
%     ch09_nyq_two_poles K/(s^2(Ts+1)), ch09_nyq_2p_zero K(T2s+1)/(s^2(T1s+1)),
%     ch09_nyq_unstable_pole K/(s(Ts-1)), ch09_nyq_gain_dep and
%     ch09_rlocus_gain_dep for K/(s(T1s+1)(T2s+1))
S = me3600_plotstyle();

%% Contour mapping
sq = [1+1i, 1-1i, -1-1i, -1+1i];
offs = [7 7; 7 -7; -7 -7; -7 7];
two_panel(@(s) 2*s + 1, sq, 'ABCD', [], -0.5, [-1.6 1.6; -1.6 1.6], [-1.6 3.6; -2.6 2.6], ...
          {[], []}, {-1:3, -2:2}, false, offs, offs, {}, 'ch09_unit_square_2s1', S);
two_panel(@(s) s./(s + 2), sq, 'ABCD', -2, 0, [-2.3 1.5; -1.9 1.9], [-1.5 1.5; -1.5 1.5], ...
          {[], []}, {[], []}, false, offs, [9 5; 9 -5; -7 -8; -7 8], {}, 'ch09_unit_square_s_s2', S);
p3 = [-4 -1 3]; z3 = [2, 2+2i, 2-2i];
L3 = @(s) (s - z3(1)).*(s - z3(2)).*(s - z3(3)) ./ ((s - p3(1)).*(s - p3(2)).*(s - p3(3)));
two_panel(L3, [1+4i, 5+4i, 5-4i, 1-4i], 'DABC', p3, z3, [-6 6; -6 6], [-0.45 0.6; -0.55 0.55], ...
          {-6:2:6, -6:2:6}, {[], []}, true, [-8 7; 8 7; 8 -7; -8 -7], [-9 6; 9 6; 9 -6; -9 -6], ...
          {0.5, 0.5, 0.5, [0.2 0.5 0.8]}, 'ch09_contour_3p3z', S);
L2 = @(s) (s + 1)./((s + 2).*(s - 3));
two_panel(L2, [2+3i, 4+3i, 4-3i, 2-3i], 'ABCD', [-2 3], -1, [-2.3 5; -3.6 3.6], [-1 1; -1 1], ...
          {[], []}, {[], []}, true, [-8 7; 8 7; 8 -7; -8 -7], [-6 -10; 8 -10; 8 10; -6 10], ...
          {[], 0.5, [], 0.5}, 'ch09_contour_2p1z', S);

%% Polar plots of the standard factors
C = S.blue; SQ = 2.6;
% 1/s and s
for c = 1:2
    fig = me3600_figure(SQ, SQ); ax = axes(fig);
    me3600_sketchaxes(ax, [-1.3 1.3], [-1.3 1.3]);
    plot(ax, [0 0], [-1.15 1.15], 'Color', C, 'LineWidth', 1.8);
    me3600_patharrow(ax, [0 0], [0 1.15], 1.0, C);
    me3600_patharrow(ax, [0 0], [0 -1.15], 1.0, C);
    dir_arrow(ax, [-0.2 0.45], [-0.2 0.7], '$\omega$', [-0.32 0.57]);
    dir_arrow(ax, [-0.2 -0.7], [-0.2 -0.45], '$\omega$', [-0.32 -0.57]);
    if c == 1
        text(ax, 0.15, 1.0, '$\omega\to 0^-$'); text(ax, 0.15, -1.0, '$\omega\to 0^+$');
        note(ax, '$\omega\to-\infty$', [0.03 0.03], [0.35 0.4]);
        note(ax, '$\omega\to+\infty$', [0.03 -0.03], [0.35 -0.4]);
        me3600_save(fig, 'ch09_polar_integr');
    else
        text(ax, 0.15, 1.0, '$\omega\to +\infty$'); text(ax, 0.15, -1.0, '$\omega\to -\infty$');
        note(ax, '$\omega=0$', [0.03 0.03], [0.35 0.4]);
        me3600_save(fig, 'ch09_polar_deriv');
    end
end
% 1/(Ts+1)
w = [-logspace(3, -3, 800), logspace(-3, 3, 800)];
L = 1./(1i*w + 1);
fig = me3600_figure(SQ, SQ); ax = axes(fig);
me3600_sketchaxes(ax, [-0.75 1.45], [-0.82 0.82]);
plot(ax, real(L), imag(L), 'Color', C, 'LineWidth', 1.8);
me3600_patharrow(ax, real(L(1:800)), imag(L(1:800)), 0.5, C);
me3600_patharrow(ax, real(L(801:end)), imag(L(801:end)), 0.5, C);
plot(ax, [0.5 0.5], [-0.025 0.025], 'k', 'LineWidth', 0.7);
text(ax, 0.5, -0.04, '$0.5$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, 1.03, -0.04, '$1$', 'VerticalAlignment', 'top');
note(ax, '$\omega=0$', [1.0 0.0], [0.9 0.7]);
note(ax, '$\omega\to-\infty$', [-0.01 0.01], [-0.72 0.3]);
note(ax, '$\omega\to+\infty$', [-0.01 -0.01], [-0.72 -0.3]);
text(ax, 0.5, 0.58, '$\omega<0$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
text(ax, 0.5, -0.58, '$\omega>0$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
me3600_save(fig, 'ch09_polar_FOden');
% Ts+1
fig = me3600_figure(SQ, SQ); ax = axes(fig);
me3600_sketchaxes(ax, [-0.6 2.0], [-1.3 1.3]);
plot(ax, [1 1], [-1.15 1.15], 'Color', C, 'LineWidth', 1.8);
me3600_patharrow(ax, [1 1], [0 1.15], 1.0, C);
me3600_patharrow(ax, [1 1], [0 -1.15], 1.0, C);
dir_arrow(ax, [0.8 0.45], [0.8 0.7], '$\omega$', [0.68 0.57]);
dir_arrow(ax, [0.8 -0.7], [0.8 -0.45], '$\omega$', [0.68 -0.57]);
text(ax, 1.12, 1.0, '$\omega\to +\infty$'); text(ax, 1.12, -1.0, '$\omega\to -\infty$');
text(ax, 0.96, -0.05, '$1$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
note(ax, '$\omega=0$', [1.03 0.03], [1.3 0.4]);
me3600_save(fig, 'ch09_polar_FOnum');
% wn^2/(s^2+2 zeta wn s+wn^2)
fig = me3600_figure(3.1, 3.1); ax = axes(fig);
me3600_sketchaxes(ax, [-1.15 1.55], [-1.3 1.3]);
zetas = [0.5 0.7 1.2]; cols = [S.blue; S.orange; S.green];
w = [-logspace(3, -3, 1500), logspace(-3, 3, 1500)];
h = gobjects(1, 3);
for k = 1:3
    L = 1./((1i*w).^2 + 2*zetas(k)*1i*w + 1);
    h(k) = plot(ax, real(L), imag(L), 'Color', cols(k,:), 'LineWidth', 1.6);
    me3600_patharrow(ax, real(L(1501:end)), imag(L(1501:end)), 0.45, cols(k,:));
    me3600_patharrow(ax, real(L(1:1500)), imag(L(1:1500)), 0.55, cols(k,:));
    yn = -1/(2*zetas(k));
    plot(ax, [0 0], [yn -yn], 'o', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'MarkerSize', 3.5);
    text(ax, -0.04, yn - 0.02, '$\omega_n$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontSize', 8);
end
text(ax, 1.04, -0.04, '$1$', 'VerticalAlignment', 'top');
note(ax, '$\omega=0$', [1.0 0.0], [1.05 0.55]);
note(ax, '$\omega\to\pm\infty$', [-0.01 0.0], [-1.12 0.3], 'HorizontalAlignment', 'left');
legend(ax, h, compose('$\\zeta=%g$', zetas), 'Location', 'southeast', 'Visible', 'on');
me3600_save(fig, 'ch09_polar_SOden');
% (s^2+2 zeta wn s+wn^2)/wn^2
z = 0.5; w = linspace(-2.1, 2.1, 1200);
L = 1 - w.^2 + 2i*z*w;
fig = me3600_figure(3.0, 2.6); ax = axes(fig);
me3600_sketchaxes(ax, [-3.8 2.3], [-2.6 2.6]);
plot(ax, real(L), imag(L), 'Color', C, 'LineWidth', 1.8);
me3600_patharrow(ax, real(L(1:600)), imag(L(1:600)), 0.6, C);
me3600_patharrow(ax, real(L(601:end)), imag(L(601:end)), 0.4, C);
plot(ax, [0 0], [2*z -2*z], 'o', 'Color', C, 'MarkerFaceColor', C, 'MarkerSize', 3.5);
text(ax, 0.1, 2*z + 0.1, '$\omega_n$', 'VerticalAlignment', 'bottom');
text(ax, 0.1, -2*z - 0.1, '$-\omega_n$', 'VerticalAlignment', 'top');
text(ax, 1.05, -0.1, '$1$', 'VerticalAlignment', 'top');
note(ax, '$\omega=0$', [1.0 0.0], [1.0 0.9]);
text(ax, -3.4, 2.4, '$\omega\to+\infty$', 'VerticalAlignment', 'bottom');
text(ax, -3.4, -2.4, '$\omega\to-\infty$', 'VerticalAlignment', 'top');
me3600_save(fig, 'ch09_polar_SOnum');
% type 0, 1, 2
w = logspace(-3, 3, 4000); s = 1i*w;
sys = {'Type 0', 1./((s + 1).*(0.5*s + 1).*(0.25*s + 1)), S.blue
       'Type 1', 0.6./(s.*(s + 1).*(0.5*s + 1)), S.orange
       'Type 2', (2*s + 1)./(s.^2.*(0.5*s + 1).*(0.4*s + 1)), S.green};
xl = [-2.4 1.5]; yl = [-1.9 0.9];
fig = me3600_figure(3.6, 2.6); ax = axes(fig);
me3600_sketchaxes(ax, xl, yl);
h = gobjects(1, 3);
for k = 1:3
    L = sys{k, 2};
    keep = real(L) > xl(1) & real(L) < xl(2) & imag(L) > yl(1) & imag(L) < yl(2);
    Lk = L(keep);
    h(k) = plot(ax, real(Lk), imag(Lk), 'Color', sys{k, 3}, 'LineWidth', 1.6);
    me3600_patharrow(ax, real(Lk), imag(Lk), 0.4, sys{k, 3});
end
plot(ax, 1, 0, 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3.5);
text(ax, 1.03, 0.06, '$\omega=0$', 'VerticalAlignment', 'bottom', 'FontSize', 8);
note(ax, '$\omega\to+\infty$', [0.01 -0.01], [0.15 -0.55], 'FontSize', 8);
text(ax, -0.95, -1.85, '$\omega\to0^+$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'Color', S.orange, 'FontSize', 8);
text(ax, -2.35, -1.15, '$\omega\to0^+$', 'VerticalAlignment', 'top', 'Color', S.green, 'FontSize', 8);
legend(ax, h, sys(:, 1), 'Location', 'northeast', 'Visible', 'on');
me3600_save(fig, 'ch09_polar_type');

%% Nyquist contour (plain)
C = S.red;
fig = me3600_figure(3.4, 2.9); ax = axes(fig);
me3600_sketchaxes(ax, [-0.9 1.55], [-1.3 1.3], '$\sigma$', '$j\omega$');
draw_contour(ax, 1, 0, C);
radius_inf(ax, 1, 55, [4 -4], false);
text(ax, 0.30, 0.18, {'Radius $=r$', '$r\to\infty$'}, 'VerticalAlignment', 'bottom');
text(ax, 0.75, 0.95, 'Nyquist contour $C$', 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch09_nyquist_contour');

%% Pole at the origin: K/(s(Ts+1)), K = 1, T = 0.6
L1 = @(s) 1./(s.*(0.6*s + 1)); r0 = 2.0; Rr = 3.2;
fig = me3600_figure(S.W, 2.9);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl); a2 = nexttile(tl);
me3600_sketchaxes(a1, [-0.8 1.45], [-1.3 1.3], '$\sigma$', '$j\omega$');
draw_contour(a1, 1, 0.18, C);
radius_inf(a1, 1, 55, [4 -4], true);
lab(a1, [0.12 -0.12], '$s=\varepsilon e^{j\theta}$', [-12 -16], 'right', 'top', true);
text(a1, 0.62, 1.0, {'Modified', 'Nyquist contour $C$'}, 'VerticalAlignment', 'bottom');
lim = Rr + 0.5;
me3600_sketchaxes(a2, [-lim lim], [-lim lim], [], [], true, true);
z = nyq(a2, L1, 1, r0, Rr, struct('pos', 0.35, 'neg', 0.6, 'eps', [0.25 0.75]), 1.7, C);
minus_one(a2, -0.15);
radius_inf(a2, Rr, 62, [6 0], true);
lab(a2, z.pos(1), '$\omega\to0^+$', [-6 0], 'right');
lab(a2, z.neg(end), '$\omega\to0^-$', [-6 0], 'right');
lab(a2, [0.02 0.02], '$\omega\to-\infty$', [18 8], 'left', 'middle', true);
lab(a2, [0.02 -0.02], '$\omega\to+\infty$', [18 -12], 'left', 'middle', true);
me3600_save(fig, 'ch09_nyq_pole_origin');

%% Two poles at the origin: K/(s^2(Ts+1)), K = T = 1
L2 = @(s) 1./(s.^2.*(s + 1)); r0 = 2.2; Rr = 3.2; lim = Rr + 0.5;
fig = me3600_figure(3.4, 3.2); ax = axes(fig);
me3600_sketchaxes(ax, [-lim lim], [-lim lim]);
z = nyq(ax, L2, 2, r0, Rr, struct('pos', 0.5, 'neg', 0.5, 'eps', [0.12 0.38 0.62 0.88]), 1.7, C);
minus_one(ax, -0.15);
radius_inf(ax, Rr, 65, [3 -3], true);
lab(ax, z.pos(1), '$\omega\to0^+$', [4 10], 'left', 'bottom');
lab(ax, z.neg(end), '$\omega\to0^-$', [4 -10], 'left', 'top');
lab(ax, [0.03 0.03], '$\omega\to+\infty$', [14 16], 'left', 'middle', true);
lab(ax, [0.03 -0.03], '$\omega\to-\infty$', [14 -16], 'left', 'middle', true);
me3600_save(fig, 'ch09_nyq_two_poles');

%% Two poles at the origin and a zero: K(T2 s+1)/(s^2(T1 s+1)), T2 = 1
cases = {0.4, '$\tau_1<\tau_2$'; 1.0, '$\tau_1=\tau_2$'; 2.5, '$\tau_1>\tau_2$'};
r0 = 2.0; Rr = 3.0; lim = Rr + 0.4;
fig = me3600_figure(S.W, 2.3);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'tight', 'Padding', 'compact');
for c = 1:3
    T1 = cases{c, 1}; ax = nexttile(tl);
    L3 = @(s) (s + 1)./(s.^2.*(T1*s + 1));
    me3600_sketchaxes(ax, [-lim lim], [-lim lim], [], [], false);
    ar = struct('pos', [], 'neg', [], 'eps', [0.12 0.38 0.62 0.88]);
    if T1 ~= 1, ar.pos = 0.5; ar.neg = 0.5; end
    z = nyq(ax, L3, 2, r0, Rr, ar, 1.4, C);
    minus_one(ax, -0.2, 8);
    up = imag(z.pos(1)) >= 0;
    if up
        lab(ax, z.pos(1), '$\omega\to0^+$', [3 7], 'left', 'bottom', false, 8);
        lab(ax, z.neg(end), '$\omega\to0^-$', [3 -7], 'left', 'top', false, 8);
    else
        lab(ax, z.pos(1), '$\omega\to0^+$', [3 -7], 'left', 'top', false, 8);
        lab(ax, z.neg(end), '$\omega\to0^-$', [3 7], 'left', 'bottom', false, 8);
    end
    text(ax, 0, -lim - 0.1, cases{c, 2}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
end
me3600_save(fig, 'ch09_nyq_2p_zero');

%% Unstable pole and pole at the origin: K/(s(Ts-1)), K = 1, T = 0.6
L4 = @(s) 1./(s.*(0.6*s - 1)); r0 = 2.0; Rr = 3.2; lim = Rr + 0.5;
fig = me3600_figure(3.4, 3.2); ax = axes(fig);
me3600_sketchaxes(ax, [-lim lim], [-lim lim]);
z = nyq(ax, L4, 1, r0, Rr, struct('pos', 0.45, 'neg', 0.55, 'eps', [0.25 0.75]), 1.7, C);
minus_one(ax, -0.15);
radius_inf(ax, Rr, 150, [-4 10], true);
lab(ax, z.pos(1), '$\omega\to0^+$', [6 0]);
lab(ax, z.neg(end), '$\omega\to0^-$', [6 0]);
lab(ax, [0.03 0.03], '$\omega\to+\infty$', [14 16], 'left', 'middle', true);
lab(ax, [0.03 -0.03], '$\omega\to-\infty$', [14 -16], 'left', 'middle', true);
me3600_save(fig, 'ch09_nyq_unstable_pole');

%% Gain-dependent stability: K/(s(T1 s+1)(T2 s+1)), T1 = 1, T2 = 0.5
T1 = 1.0; T2 = 0.5; Klim = (T1 + T2)/(T1*T2);
r0 = 2.4; Rr = 3.4; lim = Rr + 0.5;
fig = me3600_figure(S.W, 2.9);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
KK = {0.5, 'Small $K$ (stable)'; 6.0, 'Large $K$ (unstable)'};
for c = 1:2
    K = KK{c, 1}; ax = nexttile(tl);
    L5 = @(s) K./(s.*(T1*s + 1).*(T2*s + 1));
    me3600_sketchaxes(ax, [-lim lim], [-lim lim], [], [], true, true);
    z = nyq(ax, L5, 1, r0, Rr, struct('pos', [0.3 0.8], 'neg', [0.2 0.7], 'eps', [0.25 0.75]), 1.7, C);
    minus_one(ax, -0.15);
    lab(ax, z.pos(1), '$\omega\to0^+$', [-6 0], 'right');
    lab(ax, z.neg(end), '$\omega\to0^-$', [-6 0], 'right');
    lab(ax, [0.03 0.03], '$\omega\to+\infty$', [14 16], 'left', 'middle', true, 8);
    lab(ax, [0.03 -0.03], '$\omega\to-\infty$', [14 -16], 'left', 'middle', true, 8);
    text(ax, 0, -lim - 0.1, sprintf('%s, $K=%g$', KK{c, 2}, K), 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'top');
end
me3600_save(fig, 'ch09_nyq_gain_dep');

%% Root locus of K/(s(T1 s+1)(T2 s+1))
den = conv([1 0], conv([T1 1], [T2 1]));
fig = me3600_figure(3.6, 3.2); ax = axes(fig);
set(ax, 'XLim', [-3.5 1.5], 'YLim', [-3 3], 'DataAspectRatio', [1 1 1]);
me3600_splane(ax);
[~, R] = me3600_rlbranches(1, den, 1e3, 1e-4, 6000);
me3600_rlplot(ax, R);
me3600_pz(ax, [0 -1/T1 -1/T2]);
wc = 1/sqrt(T1*T2);
plot(ax, [0 0], [wc -wc], 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 3.5);
lab(ax, [0 wc], sprintf('$K_{lim}=%g$', Klim), [10 6], 'left', 'middle', true);
text(ax, -1/T1, -0.15, '$-1/\tau_1$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, -1/T2, -0.15, '$-1/\tau_2$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
me3600_save(fig, 'ch09_rlocus_gain_dep');

%% ------------------------------------------------------------------------
function two_panel(L, corners, names, poles, zeros_, slim, llim, sticks, lticks, arrows, ...
                   offS, offL, Larrows, name, S)
% Closed polygonal contour in the s-plane and its image under L.
n = 800; s = [];
for k = 1:numel(corners)
    a = corners(k); b = corners(mod(k, numel(corners)) + 1);
    t = (0:n-1)/n; s = [s, a + (b - a)*t]; %#ok<AGROW>
end
s = [s, corners(1)]; Ls = L(s);
fig = me3600_figure(S.W, 2.85);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');
a1 = nexttile(tl); a2 = nexttile(tl);
set(a1, 'XLim', slim(1,:), 'YLim', slim(2,:), 'DataAspectRatio', [1 1 1]);
set(a2, 'XLim', llim(1,:), 'YLim', llim(2,:), 'DataAspectRatio', [1 1 1]);
for a = [a1 a2]
    xline(a, 0, 'k', 'LineWidth', 0.6); yline(a, 0, 'k', 'LineWidth', 0.6);
end
if ~isempty(sticks{1}), set(a1, 'XTick', sticks{1}, 'YTick', sticks{2}); end
if ~isempty(lticks{1}), set(a2, 'XTick', lticks{1}, 'YTick', lticks{2}); end
plot(a1, real(s), imag(s), 'Color', S.blue, 'LineWidth', 1.4);
plot(a2, real(Ls), imag(Ls), 'Color', S.blue, 'LineWidth', 1.4);
me3600_pz(a1, poles, zeros_, 7);
for k = 1:numel(corners)
    c = corners(k); Lc = L(c);
    plot(a1, real(c), imag(c), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3);
    plot(a2, real(Lc), imag(Lc), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3);
    me3600_offtext(a1, [real(c) imag(c)], offS(k,:), names(k), 'HorizontalAlignment', 'center');
    me3600_offtext(a2, [real(Lc) imag(Lc)], offL(k,:), names(k), 'HorizontalAlignment', 'center');
    if arrows
        seg = (k-1)*n + (1:n+1);
        me3600_patharrow(a1, real(s(seg)), imag(s(seg)), 0.55, S.blue, false, 6);
        for f = Larrows{k}
            me3600_patharrow(a2, real(Ls(seg)), imag(Ls(seg)), f, S.blue, false, 6);
        end
    end
end
xlabel(a1, '$\sigma$'); ylabel(a1, '$\omega$');
xlabel(a2, '$L_x$'); ylabel(a2, '$L_y$');
title(a1, '$s=\sigma+j\omega$'); title(a2, '$L(s)=L_x+jL_y$');
me3600_save(fig, name);
end

function note(ax, txt, xy, xytext, varargin)
% text at XYTEXT (left aligned, vertically centred) with an arrow to XY
me3600_annotate(ax, txt, xy, xytext, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', varargin{:});
end

function dir_arrow(ax, p0, p1, txt, lpos)
me3600_arrow(ax, p0, p1, 'LineWidth', 0.7);
text(ax, lpos(1), lpos(2), txt, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
end

function lab(ax, xy, txt, off, ha, va, arrow, fs)
% text offset by OFF points from XY, optionally with an arrow back to XY
if nargin < 5 || isempty(ha), ha = 'left'; end
if nargin < 6 || isempty(va), va = 'middle'; end
if nargin < 7 || isempty(arrow), arrow = false; end
if nargin < 8 || isempty(fs), fs = 9; end
if ~isreal(xy) || isscalar(xy), xy = [real(xy) imag(xy)]; end
me3600_offtext(ax, xy, off, txt, 'HorizontalAlignment', ha, 'VerticalAlignment', va, 'FontSize', fs);
if arrow
    [fw, bw] = me3600_axmap(ax);
    q = fw(xy); d = off/norm(off);
    me3600_arrow(ax, bw(q + off - 1*d), bw(q + 2*d), 'LineWidth', 0.6);
end
end

function z = compress(z, r0, R)
% radial compression: identity for |z| <= r0, saturating to radius R
r = abs(z);
g = r; big = r > r0;
g(big) = r0 + (R - r0)*(1 - exp(-(r(big) - r0)/(R - r0)));
z(r > 0) = z(r > 0).*g(r > 0)./r(r > 0);
end

function out = nyq(ax, L, nOrigin, r0, R, arrows, lw, color)
% compressed Nyquist plot of L over the (indented) Nyquist contour
eps_ = 1e-4; W = 1e4;
lo = 1e-6; if nOrigin, lo = eps_; end
w = logspace(log10(lo), log10(W), 3000);
seg.pos = 1i*w; seg.neg = -1i*fliplr(w);
if nOrigin, seg.eps = eps_*exp(1i*linspace(-pi/2, pi/2, 600)); end
out = struct();
for nm = fieldnames(seg).'
    z = compress(L(seg.(nm{1})), r0, R);
    out.(nm{1}) = z;
    plot(ax, real(z), imag(z), 'Color', color, 'LineWidth', lw);
    if isfield(arrows, nm{1})
        for f = arrows.(nm{1}), me3600_patharrow(ax, real(z), imag(z), f, color, false, 8); end
    end
end
end

function radius_inf(ax, R, angdeg, off, label)
a = angdeg*pi/180;
me3600_arrow(ax, [0 0], [R*cos(a) R*sin(a)], 'LineWidth', 0.6, 'LineStyle', '--');
if label
    me3600_offtext(ax, 0.6*R*[cos(a) sin(a)], off, '$\infty$', 'FontSize', 11, 'VerticalAlignment', 'top');
end
end

function draw_contour(ax, R, indent, C)
% schematic clockwise Nyquist contour in the s-plane
lw = 1.7;
if indent
    plot(ax, [0 0], [indent R], 'Color', C, 'LineWidth', lw);
    plot(ax, [0 0], [-R -indent], 'Color', C, 'LineWidth', lw);
    th = linspace(-pi/2, pi/2, 200);
    plot(ax, indent*cos(th), indent*sin(th), 'Color', C, 'LineWidth', lw);
    me3600_patharrow(ax, indent*cos(th), indent*sin(th), 0.6, C, false, 6);
else
    plot(ax, [0 0], [-R R], 'Color', C, 'LineWidth', lw);
end
me3600_patharrow(ax, [0 0], [indent R], 0.45, C, false, 8);
me3600_patharrow(ax, [0 0], [-R -indent], 0.55, C, false, 8);
th = linspace(pi/2, -pi/2, 400);
plot(ax, R*cos(th), R*sin(th), 'Color', C, 'LineWidth', lw);
me3600_patharrow(ax, R*cos(th), R*sin(th), 0.2, C, false, 8);
me3600_patharrow(ax, R*cos(th), R*sin(th), 0.8, C, false, 8);
end

function minus_one(ax, dy, fs)
if nargin < 3, fs = 9; end
plot(ax, -1, 0, 'x', 'Color', [192 57 43]/255, 'MarkerSize', 7, 'LineWidth', 1.6);
text(ax, -1, dy, '$-1$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', fs);
end
