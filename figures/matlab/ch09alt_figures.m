%CH09ALT_FIGURES  Figures for the alternative Chapter 9 deck (Slides/09 Nyquist.tex).
%   The deck follows B. Douglas, "Nyquist Stability Criterion" Parts 1 and 2.
%   All figures are written to Figures/Gen/ch09alt_*.pdf with the shared
%   ME3600 style (me3600_plotstyle, me3600_save).
%   Run from FigureScripts/matlab:  ch09alt_figures
S = me3600_plotstyle();
figs = {@fig_pz_compare, @fig_bode_compare, @fig_nyq_shift, @fig_map_point, @fig_map_contour, ...
        @fig_phasor_zero, @fig_phasor_graph, @fig_demo_point, @fig_demo_contours, ...
        @fig_demo2, @fig_quiz, @fig_nyq_contour, @fig_shift_origin, ...
        @fig_p2_pointmap, @fig_p2_pieces, @fig_p2_arc, @fig_p2_fourpoints, @fig_p2_matlab, ...
        @fig_p2_integ_raw, @fig_p2_integ_right, @fig_p2_integ_left, @fig_p2_zero_axis, ...
        @fig_bicycle, @fig_ex_sketch, @fig_ex_unstable};
failed = {};
for k = 1:numel(figs)
    try
        figs{k}(S);
    catch err
        failed{end+1} = sprintf('%s: %s (line %d)', func2str(figs{k}), err.message, err.stack(1).line); %#ok<SAGROW>
    end
    close all;
end
if isempty(failed), disp('ch09alt: all figures written'); else, fprintf('ch09alt failed:\n%s\n', strjoin(failed, newline)); end

%% ======================= PART 1 =========================================
function CG = demo_sys()
% open-loop system CG used in the motivation slides; its Nyquist plot is a heart
CG = tf(25*[1 0 -10], [1 7 -1 -6 335]);
end

function fig_pz_compare(S)
CG = demo_sys(); OneCG = 1 + CG;
fig = me3600_figure(4.6, 2.3);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ttl = {'Poles/zeros of $CG$', 'Poles/zeros of $1+CG$'};
P = {pole(CG), pole(OneCG)}; Z = {zero(CG), zero(OneCG)};
for c = 1:2
    ax = nexttile(tl);
    set(ax, 'XLim', [-6.5 4.5], 'YLim', [-4.5 4.5]);
    me3600_splane(ax);
    me3600_pz(ax, P{c}, Z{c}, 8, S.cycle(c,:));
    title(ax, ttl{c});
end
me3600_save(fig, 'ch09alt_pz_compare');
end

function fig_bode_compare(S)
CG = demo_sys(); OneCG = 1 + CG;
w = logspace(-1, 2, 3000);
[m1, p1] = bode(CG, w); [m2, p2] = bode(OneCG, w);
m1 = squeeze(m1); p1 = squeeze(p1); m2 = squeeze(m2); p2 = squeeze(p2);
fig = me3600_figure(4.8, 2.6);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl);
h1 = semilogx(a1, w, 20*log10(m1), 'Color', S.blue);
h2 = semilogx(a1, w, 20*log10(m2), 'Color', S.orange);
ylabel(a1, 'Magnitude (dB)');
legend(a1, [h1 h2], {'$CG$', '$1+CG$'}, 'Location', 'southwest', 'Visible', 'on');
a2 = nexttile(tl);
semilogx(a2, w, p1, 'Color', S.blue); semilogx(a2, w, p2, 'Color', S.orange);
ylabel(a2, 'Phase (deg)'); xlabel(a2, 'Frequency (rad/s)');
set([a1 a2], 'XScale', 'log', 'XLim', w([1 end]));
me3600_save(fig, 'ch09alt_bode_compare');
end

function fig_nyq_shift(S)
CG = demo_sys();
w = logspace(-3, 3, 4000);
L = squeeze(freqresp(CG, w)).';
fig = me3600_figure(S.W, 2.5);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
F = {L, 1 + L}; ttl = {'Nyquist plot of $CG$', 'Nyquist plot of $1+CG$'};
for c = 1:2
    ax = nexttile(tl);
    z = F{c};
    plot(ax, real(z), imag(z), 'Color', S.blue);
    plot(ax, real(z), -imag(z), 'Color', S.blue);
    set(ax, 'XLim', [-1.2 1.2], 'YLim', [-0.65 0.65], 'DataAspectRatio', [1 1 1]);
    xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
    me3600_curvearrow(ax, z, S.blue, 0.4);
    me3600_curvearrow(ax, conj(fliplr(z)), S.blue, 0.4);
    plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.6);
    plot(ax, 0, 0, 'o', 'Color', S.red, 'MarkerSize', 5, 'LineWidth', 1.2);
    title(ax, ttl{c}); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
end
me3600_save(fig, 'ch09alt_nyq_shift');
end

function [a1, a2, fig] = two_planes(S, slim, wlim, h)
if nargin < 4, h = 2.3; end
fig = me3600_figure(4.6, h);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');
a1 = nexttile(tl); a2 = nexttile(tl);
set(a1, 'XLim', slim(1,:), 'YLim', slim(2,:), 'DataAspectRatio', [1 1 1]);
set(a2, 'XLim', wlim(1,:), 'YLim', wlim(2,:), 'DataAspectRatio', [1 1 1]);
for a = [a1 a2], xline(a, 0, 'k', 'LineWidth', 0.6); yline(a, 0, 'k', 'LineWidth', 0.6); end
xlabel(a1, '$\sigma$'); ylabel(a1, '$\omega$'); title(a1, '$s=\sigma+j\omega$');
xlabel(a2, '$L_x$'); ylabel(a2, '$L_y$'); title(a2, '$L(s)=L_x+jL_y$');
end

function fig_map_point(S)
F = @(s) (s + 2)./(s + 1);
s0 = -1 + 1i; w0 = F(s0);
[a1, a2, fig] = two_planes(S, [-3 1; -2 2], [-1 3; -2 2]);
me3600_pz(a1, -1, -2);
plot(a1, real(s0), imag(s0), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 5);
me3600_offtext(a1, [real(s0) imag(s0)], [-5 6], '$s=-1+j$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
plot(a2, real(w0), imag(w0), 'o', 'Color', S.orange, 'MarkerFaceColor', S.orange, 'MarkerSize', 5);
me3600_offtext(a2, [real(w0) imag(w0)], [6 -6], '$L=1-j$', 'VerticalAlignment', 'top');
title(a2, '$L(s)=\frac{s+2}{s+1}=L_x+jL_y$');
me3600_save(fig, 'ch09alt_map_point');
end

function fig_map_contour(S)
F = @(s) (s + 2)./(s + 1);
th = linspace(0, -2*pi, 600);              % clockwise
c = -0.6 + 1.1i + 0.35*exp(1i*th); w = F(c);
[a1, a2, fig] = two_planes(S, [-3 1; -2 2], [-1 3; -2 2]);
me3600_pz(a1, -1, -2);
plot(a1, real(c), imag(c), 'Color', S.blue, 'LineWidth', 1.4);
me3600_patharrow(a1, real(c), imag(c), 0.3, S.blue, false, 6);
plot(a2, real(w), imag(w), 'Color', S.orange, 'LineWidth', 1.4);
me3600_patharrow(a2, real(w), imag(w), 0.3, S.orange, false, 6);
text(a1, -0.6, 1.55, 'contour', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
text(a2, real(mean(w)), max(imag(w)) + 0.1, 'plot', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch09alt_map_contour');
end

function phasor(ax, from, to, color, lw)
if nargin < 5, lw = 1.1; end
me3600_arrow(ax, [real(from) imag(from)], [real(to) imag(to)], 'Color', color, 'LineWidth', lw);
end

function angle_arc(ax, c, ang, r, color)
% arc from the positive real direction to angle ANG (rad) around c
t = linspace(0, ang, 60);
plot(ax, real(c) + r*cos(t), imag(c) + r*sin(t), 'Color', color, 'LineWidth', 0.8, 'HandleVisibility', 'off');
end

function fig_phasor_zero(S)
s0 = -1 + 1i; w0 = s0 + 2;
[a1, a2, fig] = two_planes(S, [-3 1; -1.5 2], [-1 3; -1.5 2]);
me3600_pz(a1, [], -2);
plot(a1, real(s0), imag(s0), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 5);
phasor(a1, -2, s0, S.blue);
angle_arc(a1, -2, angle(s0 + 2), 0.45, S.blue);
me3600_offtext(a1, [real(s0) imag(s0)], [-5 6], '$s=-1+j$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
text(a1, -1.45, 0.12, '$45^\circ$', 'Color', S.blue);
phasor(a2, 0, w0, S.orange);
angle_arc(a2, 0, angle(w0), 0.45, S.orange);
plot(a2, real(w0), imag(w0), 'o', 'Color', S.orange, 'MarkerFaceColor', S.orange, 'MarkerSize', 5);
me3600_offtext(a2, [real(w0) imag(w0)], [6 6], '$L=1+j$', 'VerticalAlignment', 'bottom');
text(a2, 0.55, 0.12, '$45^\circ$', 'Color', S.orange);
title(a2, '$L(s)=s+2=L_x+jL_y$');
me3600_save(fig, 'ch09alt_phasor_zero');
end

function fig_phasor_graph(S)
p = [-3, -1 + 1.5i, -1 - 1.5i]; z = [-2, 0.5];
s0 = -0.3 + 0.9i;
F = @(s) prod(s - z)/prod(s - p);
w0 = F(s0);
[a1, a2, fig] = two_planes(S, [-3.6 1.2; -2 2], [-0.7 0.7; -0.3 0.7]);
me3600_pz(a1, p, z);
for k = 1:numel(z), phasor(a1, z(k), s0, S.blue); angle_arc(a1, z(k), angle(s0 - z(k)), 0.3, S.blue); end
for k = 1:numel(p)
    phasor(a1, p(k), s0, S.orange);
    a = angle(s0 - p(k)); angle_arc(a1, p(k), a, 0.25, S.orange);
end
plot(a1, real(s0), imag(s0), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 4);
me3600_offtext(a1, [real(s0) imag(s0)], [4 7], '$s_0$', 'VerticalAlignment', 'bottom');
phasor(a2, 0, w0, S.green, 1.4);
angle_arc(a2, 0, mod(angle(w0), 2*pi), 0.25, S.green);
plot(a2, real(w0), imag(w0), 'o', 'Color', S.green, 'MarkerFaceColor', S.green, 'MarkerSize', 4);
me3600_offtext(a2, [0 imag(w0)], [4 2], sprintf('$\\angle L=%.0f^\\circ$', rad2deg(angle(w0))), 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch09alt_phasor_graph');
end

function F = demo_F()
% two poles and one zero, as in the first Cauchy demo
F = @(s) (s + 1)./((s + 2).^2 + 1);
end

function fig_demo_point(S)
F = demo_F(); p = [-2 + 1i, -2 - 1i]; z = -1;
pts = [-2, -1 + 0.75i];
fig = me3600_figure(S.W, 4.6);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for r = 1:2
    s0 = pts(r); w0 = F(s0);
    a1 = nexttile(tl); a2 = nexttile(tl);
    set(a1, 'XLim', [-3.5 0.5], 'YLim', [-1.8 1.8], 'DataAspectRatio', [1 1 1]);
    set(a2, 'XLim', [-1.6 1.6], 'YLim', [-1.2 1.2], 'DataAspectRatio', [1 1 1]);
    for a = [a1 a2], xline(a, 0, 'k', 'LineWidth', 0.6); yline(a, 0, 'k', 'LineWidth', 0.6); end
    me3600_pz(a1, p, z);
    phasor(a1, z, s0, S.blue);
    for k = 1:2, phasor(a1, p(k), s0, S.orange); end
    plot(a1, real(s0), imag(s0), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 4);
    phasor(a2, 0, w0, S.green, 1.4);
    plot(a2, real(w0), imag(w0), 'o', 'Color', S.green, 'MarkerFaceColor', S.green, 'MarkerSize', 4);
    ph = rad2deg(angle(s0 - z)) - sum(rad2deg(angle(s0 - p)));
    title(a1, sprintf('$s_0=%s$', strrep(num2str(s0), 'i', 'j')));
    title(a2, sprintf('$\\angle L=%.0f^\\circ$', mod(ph, 360)));
end
me3600_save(fig, 'ch09alt_demo_point');
end

function rows_demo(S, F, p, z, contours, labels, slim, wlims, name)
n = numel(contours);
fig = me3600_figure(S.W, 3.7);
tl = tiledlayout(fig, 2, n, 'TileSpacing', 'compact', 'Padding', 'compact');
for r = 1:n
    c = contours{r}; w = F(c);
    a1 = nexttile(tl, r); a2 = nexttile(tl, n + r);
    set(a1, 'XLim', slim(1,:), 'YLim', slim(2,:), 'DataAspectRatio', [1 1 1]);
    wl = wlims{r};
    set(a2, 'XLim', wl(1,:), 'YLim', wl(2,:), 'DataAspectRatio', [1 1 1]);
    for a = [a1 a2], xline(a, 0, 'k', 'LineWidth', 0.6); yline(a, 0, 'k', 'LineWidth', 0.6); end
    me3600_pz(a1, p{r}, z{r});
    plot(a1, real(c), imag(c), 'Color', S.blue, 'LineWidth', 1.3);
    me3600_patharrow(a1, real(c), imag(c), 0.15, S.blue, false, 6);
    plot(a2, real(w), imag(w), 'Color', S.green, 'LineWidth', 1.3);
    me3600_patharrow(a2, real(w), imag(w), 0.15, S.green, false, 6);
    me3600_patharrow(a2, real(w), imag(w), 0.65, S.green, false, 6);
    plot(a2, 0, 0, 'k+', 'MarkerSize', 6);
    title(a1, labels{r, 1}); title(a2, labels{r, 2});
end
me3600_save(fig, name);
end

function fig_demo_contours(S)
F = demo_F(); p = [-2 + 1i, -2 - 1i]; z = -1;
th = linspace(0, -2*pi, 1500);  % clockwise
C = {-2 + 0.55*exp(1i*th), -1 + 0.5*exp(1i*th), (-2 + 1i) + 0.5*exp(1i*th)};
labels = {'Nothing inside', 'No encirclement'
          'Zero inside', '$+360^\circ$: 1 cw'
          'Pole inside', '$-360^\circ$: 1 ccw'};
wl = {[-1.8 0.3; -1.1 1.1], [-0.6 0.4; -0.45 0.45], [-2.0 1.5; -1.8 1.3]};
rows_demo(S, F, {p, p, p}, {z, z, z}, C, labels, [-3.2 0.2; -1.7 1.7], wl, 'ch09alt_demo_contours');
end

function fig_demo2(S)
th = linspace(0, -2*pi, 2000);  % clockwise
c = 1.6*exp(1i*th);
F1 = @(s) 1./(s + 0.5);
F2 = @(s) 1./((s + 0.5).*(s - 0.6 - 0.4i));
F3 = @(s) (s - 0.3 + 0.9i).*(s + 1)./((s + 0.5).*(s - 0.6 - 0.4i));
p = {-0.5, [-0.5, 0.6 + 0.4i], [-0.5, 0.6 + 0.4i]};
z = {[], [], [0.3 - 0.9i, -1]};
labels = {'One pole', '1 ccw'
          'Two poles', '2 ccw'
          'Two poles, two zeros', 'No encirclement'};
wl = {[-1.1 0.7; -0.85 0.85], [-0.8 0.8; -0.75 0.65], [-0.5 3.5; -2 2]};
F = @(s) s; %#ok<NASGU>
n = 3; FF = {F1, F2, F3};
fig = me3600_figure(S.W, 3.7);
tl = tiledlayout(fig, 2, n, 'TileSpacing', 'compact', 'Padding', 'compact');
for r = 1:n
    w = FF{r}(c);
    a1 = nexttile(tl, r); a2 = nexttile(tl, n + r);
    set(a1, 'XLim', [-2 2], 'YLim', [-1.8 1.8], 'DataAspectRatio', [1 1 1]);
    set(a2, 'XLim', wl{r}(1,:), 'YLim', wl{r}(2,:), 'DataAspectRatio', [1 1 1]);
    for a = [a1 a2], xline(a, 0, 'k', 'LineWidth', 0.6); yline(a, 0, 'k', 'LineWidth', 0.6); end
    me3600_pz(a1, p{r}, z{r});
    plot(a1, real(c), imag(c), 'Color', S.blue, 'LineWidth', 1.3);
    me3600_patharrow(a1, real(c), imag(c), 0.15, S.blue, false, 6);
    plot(a2, real(w), imag(w), 'Color', S.green, 'LineWidth', 1.3);
    me3600_patharrow(a2, real(w), imag(w), 0.2, S.green, false, 6);
    me3600_patharrow(a2, real(w), imag(w), 0.7, S.green, false, 6);
    plot(a2, 0, 0, 'k+', 'MarkerSize', 6);
    title(a1, labels{r, 1}); title(a2, labels{r, 2});
end
me3600_save(fig, 'ch09alt_demo2');
end

function fig_quiz(S)
th = linspace(0, -2*pi, 2000);
c = 0.3 + 1.4*exp(1i*th);
F1 = @(s) (s - 0.6).*(s + 0.4 - 0.5i).*(s + 0.4 + 0.5i)./((s + 0.2).*(s + 0.6));
F2 = @(s) (s + 0.5)./((s - 0.4).*(s + 0.1 - 0.6i).*(s + 0.1 + 0.6i));
fig = me3600_figure(S.W, 2.5);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
a0 = nexttile(tl);
set(a0, 'XLim', [-1.5 2], 'YLim', [-1.75 1.75], 'DataAspectRatio', [1 1 1]);
xline(a0, 0, 'k', 'LineWidth', 0.6); yline(a0, 0, 'k', 'LineWidth', 0.6);
plot(a0, real(c), imag(c), 'Color', S.blue, 'LineWidth', 1.3);
me3600_patharrow(a0, real(c), imag(c), 0.15, S.blue, false, 6);
text(a0, 0.3, 0, '?', 'FontSize', 16, 'HorizontalAlignment', 'center');
title(a0, 'Contour (clockwise)');
W = {F1(c), F2(c)}; ttl = {'Plot A', 'Plot B'};
for k = 1:2
    ax = nexttile(tl); w = W{k};
    plot(ax, real(w), imag(w), 'Color', S.green, 'LineWidth', 1.3);
    m = 1.15*max(abs(w));
    set(ax, 'XLim', [-m m], 'YLim', [-m m], 'DataAspectRatio', [1 1 1]);
    xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
    me3600_patharrow(ax, real(w), imag(w), 0.15, S.green, false, 6);
    me3600_patharrow(ax, real(w), imag(w), 0.6, S.green, false, 6);
    plot(ax, 0, 0, 'k+', 'MarkerSize', 6);
    title(ax, ttl{k});
end
me3600_save(fig, 'ch09alt_quiz');
end

function fig_nyq_contour(S)
C = S.red;
fig = me3600_figure(3.2, 2.8); ax = axes(fig);
me3600_sketchaxes(ax, [-0.9 1.55], [-1.3 1.3], '$\Re(s)$', '$\Im(s)$');
draw_contour(ax, 1, 0, C);
radius_inf(ax, 1, 35, [3 -2], true);
text(ax, 0.06, 1.12, '$+j\infty$', 'VerticalAlignment', 'bottom');
text(ax, 0.06, -1.12, '$-j\infty$', 'VerticalAlignment', 'top');
text(ax, 0.42, -0.5, {'entire', 'RHP'}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
me3600_save(fig, 'ch09alt_nyq_contour');
end

function fig_shift_origin(S)
CG = demo_sys();
w = logspace(-3, 3, 4000);
L = squeeze(freqresp(CG, w)).';
fig = me3600_figure(3.6, 2.8); ax = axes(fig);
plot(ax, real(L), imag(L), 'Color', S.blue);
plot(ax, real(L), -imag(L), 'Color', S.blue);
set(ax, 'XLim', [-1.45 0.25], 'YLim', [-0.65 0.65], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
xline(ax, -1, ':', 'Color', S.red, 'LineWidth', 0.8);
plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 9, 'LineWidth', 1.8);
me3600_offtext(ax, [-1 0], [-4 -8], {'$-1$: origin', 'of $1+CG$'}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'Color', S.red);
me3600_curvearrow(ax, L, S.blue, 0.4);
me3600_curvearrow(ax, conj(fliplr(L)), S.blue, 0.4);
title(ax, 'Plot $CG$, count encirclements of $-1$');
xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_shift_origin');
end

%% ======================= PART 2 =========================================
function fig_p2_pointmap(S)
G = @(s) 1./(s.^2 + 3*s + 2);
R = 3; s0 = 1.5i; w0 = G(s0);
[a1, a2, fig] = two_planes(S, [-3.5 3.5; -3.5 3.5], [-0.3 0.7; -0.5 0.5]);
th = linspace(pi/2, -pi/2, 400);
c = [1i*linspace(-R, R, 400), R*exp(1i*th)];
plot(a1, real(c), imag(c), 'Color', S.red, 'LineWidth', 1.3);
me3600_patharrow(a1, zeros(1, 400), linspace(-R, R, 400), 0.3, S.red, false, 6);
me3600_patharrow(a1, R*cos(th), R*sin(th), 0.5, S.red, false, 6);
me3600_pz(a1, [-1 -2]);
plot(a1, real(s0), imag(s0), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 5);
me3600_offtext(a1, [0 1.5], [-6 0], '$s=1.5j$', 'HorizontalAlignment', 'right');
plot(a2, real(w0), imag(w0), 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 5);
me3600_offtext(a2, [real(w0) imag(w0)], [6 -4], sprintf('$%.3f%+.3fj$', real(w0), imag(w0)), 'VerticalAlignment', 'top');
title(a2, '$L(s)=\frac{1}{s^2+3s+2}=L_x+jL_y$');
me3600_save(fig, 'ch09alt_p2_pointmap');
end

function fig_p2_pieces(S)
fig = me3600_figure(3.2, 2.8); ax = axes(fig);
me3600_sketchaxes(ax, [-0.9 1.55], [-1.3 1.3], '$\Re(s)$', '$\Im(s)$');
plot(ax, [0 0], [-1 1], 'Color', S.blue, 'LineWidth', 2.0);
me3600_patharrow(ax, [0 0], [0 1], 0.5, S.blue, false, 8);
me3600_patharrow(ax, [0 0], [-1 0], 0.5, S.blue, false, 8);
th = linspace(pi/2, -pi/2, 400);
plot(ax, cos(th), sin(th), 'Color', S.orange, 'LineWidth', 2.0);
me3600_patharrow(ax, cos(th), sin(th), 0.25, S.orange, false, 8);
me3600_patharrow(ax, cos(th), sin(th), 0.75, S.orange, false, 8);
text(ax, -0.08, 0.55, {'Piece 1', '$s=j\omega$'}, 'HorizontalAlignment', 'right', 'Color', S.blue);
text(ax, 0.82, 0.85, {'Piece 2', '$|s|\to\infty$'}, 'HorizontalAlignment', 'left', 'Color', S.orange);
me3600_save(fig, 'ch09alt_p2_pieces');
end

function fig_p2_arc(S)
Rbig = 200; th = linspace(pi/2, -pi/2, 400); arc = Rbig*exp(1i*th);
w = logspace(-3, 3, 3000);
G1 = @(s) 1./(s.^2 + 3*s + 2);
G2 = @(s) (s + 3)./(s + 1);
fig = me3600_figure(S.W, 2.6);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
GG = {G1, G2}; ttl = {'Strictly proper: $\frac{1}{s^2+3s+2}$', 'Proper: $\frac{s+3}{s+1}$'};
lims = {[-0.25 0.65; -0.45 0.45], [-0.3 3.3; -1.3 1.3]};
for k = 1:2
    ax = nexttile(tl); G = GG{k};
    z = G(1i*w);
    plot(ax, real(z), imag(z), 'Color', S.blue, 'LineWidth', 1.3);
    plot(ax, real(z), -imag(z), '--', 'Color', S.blue, 'LineWidth', 1.0);
    za = G(arc);
    plot(ax, real(za), imag(za), '.', 'Color', S.orange, 'MarkerSize', 12);
    set(ax, 'XLim', lims{k}(1,:), 'YLim', lims{k}(2,:), 'DataAspectRatio', [1 1 1]);
    xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
    me3600_curvearrow(ax, z, S.blue, 0.4);
    title(ax, ttl{k}); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
    p = mean(za);
    me3600_annotate(ax, 'piece 2 maps here', [real(p) imag(p)], [lims{k}(1,1) + 0.12*diff(lims{k}(1,:)), 0.85*lims{k}(2,2)], ...
        'Color', S.orange, 'HorizontalAlignment', 'left');
end
me3600_save(fig, 'ch09alt_p2_arc');
end

function fig_p2_fourpoints(S)
w = logspace(-3, 3, 3000);
z = 1./((1i*w).^2 + 3i*w + 2);
wi = sqrt(2); zi = 1/(3i*wi);
fig = me3600_figure(S.W, 2.6);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:2
    ax = nexttile(tl);
    set(ax, 'XLim', [-0.52 0.8], 'YLim', [-0.42 0.42], 'DataAspectRatio', [1 1 1]);
    xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
    if k == 2
        plot(ax, real(z), imag(z), 'Color', S.blue, 'LineWidth', 1.4);
        plot(ax, real(z), -imag(z), '--', 'Color', S.blue, 'LineWidth', 1.0);
        me3600_curvearrow(ax, z, S.blue, 0.3);
        me3600_curvearrow(ax, conj(fliplr(z)), S.blue, 0.6);
        title(ax, 'Connect the points, then reflect');
    else
        title(ax, 'The four points');
    end
    pts = [0.5, 0, zi];
    plot(ax, real(pts), imag(pts), 'o', 'Color', S.orange, 'MarkerFaceColor', S.orange, 'MarkerSize', 5);
    me3600_offtext(ax, [0.5 0], [5 5], '$\omega=0$: $\frac12$', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 8);
    me3600_offtext(ax, [0 0], [-14 5], '$\omega=\infty$: $0$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8);
    me3600_offtext(ax, [0 imag(zi)], [-6 0], sprintf('$\\omega=\\sqrt2$: $%.3fj$', imag(zi)), 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', 'FontSize', 8);
    xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
end
me3600_save(fig, 'ch09alt_p2_fourpoints');
end

function fig_p2_matlab(S)
G = tf(1, [1 3 2]);
fig = me3600_figure(3.6, 2.8); ax = axes(fig);
[re, im] = nyquist(G, logspace(-3, 3, 3000));
re = squeeze(re); im = squeeze(im);
plot(ax, re, im, 'Color', S.blue);
plot(ax, re, -im, '--', 'Color', S.blue);
plot(ax, -1, 0, '+', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.4);
set(ax, 'XLim', [-1.2 0.7], 'YLim', [-0.6 0.6], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_curvearrow(ax, re + 1i*im, S.blue, 0.3);
title(ax, '\texttt{nyquist(tf(1,[1 3 2]))}'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_p2_matlab');
end

function fig_p2_integ_raw(S)
% what nyquist() shows for 1/s: just the imaginary axis
G = tf(1, [1 0]);
[re, im] = nyquist(G, logspace(-2, 2, 2000));
re = squeeze(re); im = squeeze(im);
fig = me3600_figure(3.0, 2.8); ax = axes(fig);
plot(ax, re, im, 'Color', S.blue); plot(ax, re, -im, '--', 'Color', S.blue);
plot(ax, -1, 0, '+', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.4);
set(ax, 'XLim', [-2 2], 'YLim', [-6 6]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
title(ax, '\texttt{nyquist(tf(1,[1 0]))}'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_p2_integ_raw');
end

function integ_fig(S, side, name)
% 1/s with the indentation to the right (side=+1) or to the left (side=-1)
C = S.red; e = 0.25;
fig = me3600_figure(S.W, 2.9);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl); a2 = nexttile(tl);
me3600_sketchaxes(a1, [-1.2 1.55], [-1.3 1.3], '$\sigma$', '$\omega$', false);
plot(a1, [0 0], [e 1], 'Color', C, 'LineWidth', 1.7);
plot(a1, [0 0], [-1 -e], 'Color', C, 'LineWidth', 1.7);
me3600_patharrow(a1, [0 0], [e 1], 0.5, C, false, 8);
me3600_patharrow(a1, [0 0], [-1 -e], 0.5, C, false, 8);
if side > 0, th = linspace(-pi/2, pi/2, 200); else, th = linspace(-pi/2, -3*pi/2, 200); end
plot(a1, e*cos(th), e*sin(th), 'Color', C, 'LineWidth', 1.7);
me3600_patharrow(a1, e*cos(th), e*sin(th), 0.6, C, false, 6);
ta = linspace(pi/2, -pi/2, 300);
plot(a1, cos(ta), sin(ta), 'Color', C, 'LineWidth', 1.7);
me3600_patharrow(a1, cos(ta), sin(ta), 0.5, C, false, 8);
me3600_pz(a1, 0);
title(a1, 'Indented Nyquist contour'); a1.Title.Visible = 'on';
% image of the contour under 1/s, with |L| > r0 compressed radially
r0 = 1.6; Rr = 2.6; lim = Rr + 0.4;
me3600_sketchaxes(a2, [-lim lim + 0.7], [-lim lim], '$L_x$', '$L_y$', true, true);
L = @(s) 1./s;
wv = logspace(-4, 4, 3000);
pos = compress(L(1i*wv), r0, Rr); neg = compress(L(-1i*fliplr(wv)), r0, Rr);
ind = compress(L(1e-4*exp(1i*th)), r0, Rr);
for z = {pos, neg}
    plot(a2, real(z{1}), imag(z{1}), 'Color', C, 'LineWidth', 1.7);
    me3600_patharrow(a2, real(z{1}), imag(z{1}), 0.5, C, false, 8);
end
plot(a2, real(ind), imag(ind), 'Color', C, 'LineWidth', 1.7);
me3600_patharrow(a2, real(ind), imag(ind), 0.5, C, false, 8);
minus_one(a2, -0.15);
if side > 0
    title(a2, 'Arc through $+\infty$: $N=0$, $P=0$, $Z=0$');
else
    title(a2, 'Arc through $-\infty$: $N=-1$, $P=1$, $Z=0$');
end
a2.Title.Visible = 'on';
me3600_save(fig, name);
end

function fig_p2_integ_right(S), integ_fig(S, +1, 'ch09alt_p2_integ_right'); end
function fig_p2_integ_left(S),  integ_fig(S, -1, 'ch09alt_p2_integ_left');  end

function fig_p2_zero_axis(S)
% open-loop zero on the imaginary axis: s/(s+1)^2 passes through the origin
G = tf([1 0], [1 2 1]);
[re, im] = nyquist(G, logspace(-3, 3, 3000));
re = squeeze(re); im = squeeze(im);
fig = me3600_figure(3.2, 2.6); ax = axes(fig);
plot(ax, re, im, 'Color', S.blue); plot(ax, re, -im, '--', 'Color', S.blue);
plot(ax, -1, 0, '+', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.4);
set(ax, 'XLim', [-1.2 0.8], 'YLim', [-0.7 0.7], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_curvearrow(ax, re + 1i*im, S.blue, 0.3);
title(ax, '$L(s)=\frac{s}{(s+1)^2}$: zero at $s=0$'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_p2_zero_axis');
end

%% ======================= Bicycle example (Chapter 1 running example) =====
function [G, C] = bicycle_sys()
% rear-steered bicycle, Example chap01.ex:bicycle: steering angle -> lean angle
% h*phi'' - g*phi = (V^2/b)*delta - (a*V/b)*delta',  a=0.5, b=1, h=1, V=3
a = 0.5; b = 1; h = 1; g = 9.81; V = 3;
G = tf(a*V/(b*h)*[-1 V/a], [1 0 -g/h]);   % 1.5(6-s)/(s^2-9.81)
C = tf(9*[1 3], [1 20]);                  % lead controller 9(s+3)/(s+20)
end

function fig_bicycle(S)
[G, C] = bicycle_sys();
p = pole(G); z = zero(G);
% open-loop poles and zeros
fig = me3600_figure(3.6, 2.4); ax = axes(fig);
set(ax, 'XLim', [-4.5 7], 'YLim', [-2.5 2.5], 'DataAspectRatio', [1 1 1]);
me3600_splane(ax);
me3600_pz(ax, p, z);
title(ax, 'Bicycle: open-loop poles and zeros');
me3600_save(fig, 'ch09alt_bicycle_pz');
% Bode plot with margins
w = logspace(-2, 2, 3000);
[mag, ph] = bode(G, w); mag = squeeze(mag); ph = squeeze(ph);
[Gm, Pm, Wcg, Wcp] = margin(G);
fprintf('bicycle margin: Gm = %g (%g dB) at %g, Pm = %g at %g\n', Gm, 20*log10(Gm), Wcg, Pm, Wcp);
fprintf('bicycle phase at w=0.01: %g, at w=100: %g\n', ph(1), ph(end));
fig = me3600_figure(S.W, 3.2);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl); semilogx(a1, w, 20*log10(mag), 'Color', S.blue); yline(a1, 0, 'k--', 'LineWidth', 0.6);
ylabel(a1, 'Magnitude (dB)');
title(a1, sprintf('\\texttt{margin(G)}: GM $=%s$, PM $=%s$', margin_str(20*log10(Gm), '\,\mathrm{dB}'), margin_str(Pm, '^\circ')));
a2 = nexttile(tl); semilogx(a2, w, ph, 'Color', S.blue);
yline(a2, -180, 'k--', 'LineWidth', 0.6); yline(a2, 180, 'k--', 'LineWidth', 0.6);
ylabel(a2, 'Phase (deg)'); xlabel(a2, 'Frequency (rad/s)');
set([a1 a2], 'XScale', 'log', 'XLim', w([1 end]));
set(a1, 'YLim', [-40 10]); set(a2, 'YLim', [-280 280], 'YTick', -270:90:270);
if isfinite(Wcp) && Wcp > 0, xline(a1, Wcp, ':', 'Color', S.orange); xline(a2, Wcp, ':', 'Color', S.orange); end
if isfinite(Wcg) && Wcg > 0, xline(a1, Wcg, ':', 'Color', S.green); xline(a2, Wcg, ':', 'Color', S.green); end
me3600_save(fig, 'ch09alt_bicycle_bode');
% Nyquist plot of G
[re, im] = nyquist(G, logspace(-3, 3, 6000));
zz = squeeze(re) + 1i*squeeze(im);
fig = me3600_figure(3.6, 2.4); ax = axes(fig);
plot(ax, real(zz), imag(zz), 'Color', S.blue); plot(ax, real(zz), -imag(zz), '--', 'Color', S.blue);
plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.6);
set(ax, 'XLim', [-1.3 0.3], 'YLim', [-0.4 0.4], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_patharrow(ax, real(zz), imag(zz), 0.3, S.blue, false, 5);
me3600_patharrow(ax, real(zz), -imag(zz), 0.7, S.blue, true, 5);
title(ax, 'Nyquist plot of $G$ (bicycle)'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_bicycle_nyq');
pc = pole(feedback(G, 1));
fprintf('bicycle unity feedback: CL RHP poles = %d\n', sum(real(pc) > 0)); disp(pc.');
% lead controller: Nyquist of CG
L = C*G;
[re, im] = nyquist(L, logspace(-3, 3, 8000));
zp = squeeze(re) + 1i*squeeze(im);
fig = me3600_figure(4.2, 2.6); ax = axes(fig);
plot(ax, real(zp), imag(zp), 'Color', S.blue); plot(ax, real(zp), -imag(zp), '--', 'Color', S.blue);
plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.6);
set(ax, 'XLim', [-1.45 0.25], 'YLim', [-0.42 0.42], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_patharrow(ax, real(zp), imag(zp), 0.25, S.blue, false, 5);
me3600_patharrow(ax, real(zp), -imag(zp), 0.75, S.blue, true, 5);
title(ax, 'Nyquist plot of $CG$, $C(s)=9\frac{s+3}{s+20}$'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_bicycle_lead_nyq');
pc = pole(feedback(L, 1));
fprintf('bicycle with lead: CL RHP poles = %d\n', sum(real(pc) > 0)); disp(pc.');
[GmL, PmL, WcgL, WcpL] = margin(L);
fprintf('bicycle lead margin: Gm = %g at %g, Pm = %g at %g\n', GmL, WcgL, PmL, WcpL);
for K = [6 9 12]
    pc = pole(feedback(tf(K*[1 3], [1 20])*G, 1));
    fprintf('lead K = %d: max Re = %+.3f\n', K, max(real(pc))); disp(pc.');
end
end

%% ======================= Exercises =======================================
function fig_ex_sketch(S)
% Exercise: four-point sketch of 10/((s+1)(s+2)(s+3))
G = tf(10, poly([-1 -2 -3]));
[re, im] = nyquist(G, logspace(-3, 3, 4000));
z = squeeze(re) + 1i*squeeze(im);
fig = me3600_figure(3.6, 2.9); ax = axes(fig);
plot(ax, real(z), imag(z), 'Color', S.blue); plot(ax, real(z), -imag(z), '--', 'Color', S.blue);
plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.6);
pts = [10/6, 0, -1i, -1/6];
plot(ax, real(pts), imag(pts), 'o', 'Color', S.orange, 'MarkerFaceColor', S.orange, 'MarkerSize', 4);
set(ax, 'XLim', [-1.4 2.0], 'YLim', [-1.3 1.3], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_curvearrow(ax, z, S.blue, 0.3);
title(ax, '$L(s)=\frac{10}{(s+1)(s+2)(s+3)}$'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_ex_sketch');
end

function fig_ex_unstable(S)
% Exercise: open-loop unstable 4(s+2)/((s-1)(s+3))
G = tf(4*[1 2], conv([1 -1], [1 3]));
[re, im] = nyquist(G, logspace(-3, 3, 4000));
z = squeeze(re) + 1i*squeeze(im);
fig = me3600_figure(3.6, 2.9); ax = axes(fig);
plot(ax, real(z), imag(z), 'Color', S.blue); plot(ax, real(z), -imag(z), '--', 'Color', S.blue);
plot(ax, -1, 0, 'x', 'Color', S.red, 'MarkerSize', 8, 'LineWidth', 1.6);
set(ax, 'XLim', [-3.2 0.8], 'YLim', [-1.8 1.8], 'DataAspectRatio', [1 1 1]);
xline(ax, 0, 'k', 'LineWidth', 0.6); yline(ax, 0, 'k', 'LineWidth', 0.6);
me3600_curvearrow(ax, z, S.blue, 0.3);
me3600_curvearrow(ax, conj(flipud(z)), S.blue, 0.4);
title(ax, '$L(s)=\frac{4(s+2)}{(s-1)(s+3)}$'); xlabel(ax, 'Real'); ylabel(ax, 'Imaginary');
me3600_save(fig, 'ch09alt_ex_unstable');
end

%% ======================= helpers (as in ch09_figures) ====================
function t = margin_str(x, unit)
% finite margin with its unit, or the infinity symbol
if isfinite(x), t = sprintf('%.1f%s', x, unit); else, t = '\infty'; end
end

function z = compress(z, r0, R)
r = abs(z); g = r; big = r > r0;
g(big) = r0 + (R - r0)*(1 - exp(-(r(big) - r0)/(R - r0)));
z(r > 0) = z(r > 0).*g(r > 0)./r(r > 0);
end

function radius_inf(ax, R, angdeg, off, label)
a = angdeg*pi/180;
me3600_arrow(ax, [0 0], [R*cos(a) R*sin(a)], 'LineWidth', 0.6, 'LineStyle', '--');
if label
    me3600_offtext(ax, 0.6*R*[cos(a) sin(a)], off, '$\infty$', 'FontSize', 11, 'VerticalAlignment', 'top');
end
end

function draw_contour(ax, R, indent, C)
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
