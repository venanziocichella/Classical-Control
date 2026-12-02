%CH07_FIGURES  Chapter 7 (frequency response) figures.
%   ch07_example1        Bode plot of G(s) = 1/(s+1)
%   ch07_bodefirstorder  1/(tau s+1), tau = 0.1, 1, 10, 100
%   ch07_bodehighpass    tau s/(tau s+1) (zero at the origin), tau = 0.1, 1, 10, 100
%   ch07_bodesecondorder wn^2/(s^2+2 zeta wn s+wn^2), wn = 1,
%                        zeta = 0.1, 0.25, 0.5, 0.75, 0.9
%   ch07_rlocus_RL1      root locus of K/(s(s+1)^2), crossing at s = +-j, K = 2
%   ch07_GMPMBode        instability gain/phase read from open-loop Bode
%                        plots of a stable and an unstable closed loop
%   ch07_SOMr            |T_cl(jw)| of the standard second-order system and
%                        the locus of the resonant peaks (w_r, M_r)
%   ch07_phm             phase margin phi_m(zeta) and phi_m = 100 zeta
S = me3600_plotstyle();
db  = @(G) 20*log10(abs(G));
deg = @(G) unwrap(angle(G))*180/pi;
frs = @(num, den, w) polyval(num, 1i*w) ./ polyval(den, 1i*w);

%% Example 1: G(s) = 1/(s+1)
w = logspace(-2, 2, 800);
[fig, am, ap] = me3600_bodeaxes(3.8);
G = frs(1, [1 1], w);
plot(am, w, db(G)); plot(ap, w, deg(G));
set(am, 'YLim', [-40 2], 'YTick', -40:10:0);
set(ap, 'YLim', [-92 2], 'YTick', [-90 -45 0], 'XLim', [1e-2 1e2]);
me3600_save(fig, 'ch07_example1');

%% First-order systems
w = logspace(-4, 3, 1200);
[fig, am, ap] = me3600_bodeaxes();
T = [0.1 1 10 100]; h = gobjects(size(T));
for k = 1:numel(T)
    G = frs(1, [T(k) 1], w);
    h(k) = plot(am, w, db(G)); plot(ap, w, deg(G));
end
set(am, 'YLim', [-100 5], 'YTick', -100:20:0);
set(ap, 'YLim', [-92 2], 'YTick', [-90 -45 0], 'XLim', [1e-4 1e3]);
legend(h, compose('$\\tau=%g$', T), 'Location', 'southwest');
me3600_save(fig, 'ch07_bodefirstorder');

%% First-order systems with a zero at the origin (high-pass)
w = logspace(-4, 3, 1200);
[fig, am, ap] = me3600_bodeaxes();
h = gobjects(size(T));
for k = 1:numel(T)
    G = frs([T(k) 0], [T(k) 1], w);
    h(k) = plot(am, w, db(G)); plot(ap, w, deg(G));
end
set(am, 'YLim', [-100 5], 'YTick', -100:20:0);
set(ap, 'YLim', [-2 92], 'YTick', [0 45 90], 'XLim', [1e-4 1e3]);
legend(h, compose('$\\tau=%g$', T), 'Location', 'southeast');
me3600_save(fig, 'ch07_bodehighpass');

%% Second-order systems
w = logspace(-2, 2, 2000);
[fig, am, ap] = me3600_bodeaxes();
Z = [0.1 0.25 0.5 0.75 0.9]; h = gobjects(size(Z));
for k = 1:numel(Z)
    G = frs(1, [1 2*Z(k) 1], w);
    h(k) = plot(am, w, db(G)); plot(ap, w, deg(G));
end
set(am, 'YLim', [-80 20], 'YTick', -80:20:20);
set(ap, 'YLim', [-182 2], 'YTick', -180:45:0, 'XLim', [1e-2 1e2]);
legend(h, compose('$\\zeta=%g$', Z), 'Location', 'southwest');
me3600_save(fig, 'ch07_bodesecondorder');

%% Root locus of K/(s(s+1)^2)
fig = me3600_figure(S.W, 3.6); ax = axes(fig);
set(ax, 'XLim', [-5 2], 'YLim', [-3 3]);
me3600_splane(ax);
[~, R] = me3600_rlbranches(1, [1 2 1 0], 1e3, 1e-4, 4000, 2);
me3600_rlplot(ax, R);
me3600_pz(ax, [0 -1 -1]);
plot(ax, [0 0], [1 -1], 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 4);
me3600_annotate(ax, '$K=2$, $s=\pm j$', [0.03 1.03], [0.6 0.55]);
me3600_save(fig, 'ch07_rlocus_RL1');

%% Gain and phase margins from the open-loop Bode plot
% L(s) = K/(s(s+1)(s+5)): phase crossover at w_phi = sqrt(5) for every K;
% K = 10 gives a stable closed loop, K = 100 an unstable one.
w = logspace(-1, log10(30), 1000);
wp = sqrt(5);
fig = me3600_figure(S.W, 4.3);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
Ks = [10 100]; ttl = {'Stable closed loop', 'Unstable closed loop'};
for c = 1:2
    G = frs(Ks(c), [1 6 5 0], w);
    m = db(G); p = deg(G);
    wg = interp1(fliplr(m), fliplr(w), 0);          % gain crossover
    mp = db(frs(Ks(c), [1 6 5 0], wp));               % |L(j w_phi)| in dB
    pg = angle(frs(Ks(c), [1 6 5 0], wg))*180/pi;     % phase at w_g
    if pg > 0, pg = pg - 360; end
    am = nexttile(tl, c); ap = nexttile(tl, c + 2);
    for a = [am ap], set(a, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', w([1 end])); end
    plot(am, w, m, 'Color', S.blue); plot(ap, w, p, 'Color', S.blue);
    set(am, 'YLim', [-60 40], 'YTick', -60:20:40, 'XTickLabel', []);
    set(ap, 'YLim', [-270 -90], 'YTick', -270:45:-90);
    yline(am, 0, 'k', 'LineWidth', 0.8); yline(ap, -180, 'k', 'LineWidth', 0.8);
    title(am, ttl{c});
    if c == 1
        ylabel(am, '$|L(j\omega)|$ (dB)'); ylabel(ap, '$\angle L(j\omega)$ (deg)');
    end
    xlabel(ap, '$\omega$ (rad/s)');
    % crossover frequencies
    for a = [am ap]
        xline(a, wg, '--', 'Color', S.gray, 'LineWidth', 0.8);
        xline(a, wp, '--', 'Color', S.gray, 'LineWidth', 0.8);
    end
    plot(am, wg, 0, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 3.5);
    plot(ap, wp, -180, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 3.5);
    % instability gain g_i (at w_phi) and instability phase phi_i (at w_g)
    me3600_arrow(am, [wp mp], [wp 0], 'Color', S.red, 'LineWidth', 1, 'Head', 'both');
    me3600_arrow(ap, [wg pg], [wg -180], 'Color', S.red, 'LineWidth', 1, 'Head', 'both');
    if c == 1
        text(am, wp*1.2, mp/2, '$g_i>0$', 'Color', S.red);
        text(ap, wg*0.9, (pg - 180)/2, '$\phi_i>0$', 'Color', S.red, 'HorizontalAlignment', 'right');
        text(ap, wg/1.04, -262, '$\omega_g$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
        text(ap, wp*1.04, -262, '$\omega_\phi$', 'VerticalAlignment', 'bottom');
    else
        text(am, wp*0.9, mp/2, '$g_i<0$', 'Color', S.red, 'HorizontalAlignment', 'right');
        text(ap, wg*1.1, -165, '$\phi_i<0$', 'Color', S.red);
        text(ap, wg*1.04, -262, '$\omega_g$', 'VerticalAlignment', 'bottom');
        text(ap, wp/1.04, -262, '$\omega_\phi$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
    end
end
me3600_save(fig, 'ch07_GMPMBode');

%% Resonant peak of the standard second-order closed loop
u = logspace(-1, 1, 2000);                 % w / w_n
fig = me3600_figure(); ax = axes(fig);
for z = [0.05 0.2 0.4 0.6 0.8 1.0]
    mag = 1 ./ sqrt((1 - u.^2).^2 + (2*z*u).^2);
    plot(ax, u, 20*log10(mag), 'Color', S.blue, 'LineWidth', 1.2);
end
zr = linspace(0.05, 1/sqrt(2) - 1e-4, 300);
wr = sqrt(1 - 2*zr.^2); Mr = 1 ./ (2*zr.*sqrt(1 - zr.^2));
h = plot(ax, wr, 20*log10(Mr), '--', 'Color', S.red);
set(ax, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', [0.1 10], 'YLim', [-50 30]);
text(ax, 1.25, 17, '$\zeta=0.05$');
me3600_annotate(ax, '$\zeta=1$', [1.0 -6.0], [0.45 -20]);
xlabel(ax, 'Normalized frequency $\omega/\omega_n$');
ylabel(ax, '$|T_{cl}(j\omega)|$ (dB)');
legend(h, '$(\omega_r/\omega_n,\ M_r)$', 'Location', 'northeast');
me3600_save(fig, 'ch07_SOMr');

%% Phase margin versus damping ratio
z = linspace(1e-4, 1, 500);
pm = atand(2*z ./ sqrt(sqrt(1 + 4*z.^4) - 2*z.^2));
fig = me3600_figure(); ax = axes(fig);
h1 = plot(ax, z, pm, 'Color', S.blue);
h2 = plot(ax, [0 0.6], [0 60], '--', 'Color', S.red);
set(ax, 'XLim', [0 1], 'YLim', [0 90], 'YTick', 0:10:90);
xlabel(ax, 'Damping ratio $\zeta$');
ylabel(ax, 'Phase margin $\phi_m$ (deg)');
legend([h1 h2], {'$\phi_m(\zeta)$', '$\phi_m = 100\,\zeta$'}, 'Location', 'southeast');
me3600_save(fig, 'ch07_phm');
