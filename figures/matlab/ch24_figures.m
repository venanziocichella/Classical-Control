%CH24_FIGURES  Chapter 24 (internal model control) figures.
%   ch24_ex1Bode1  Bode plot of G = 10/(s+10)
%   ch24_ex1Bode2  |T|, T = QG = 10/((s+10)(s+1)), Q = 1/(s+1)
%   ch24_ex1Bode3  |S|, S = 1 - QG
%   ch24_u1, ch24_y1  G1 = (s+1)/(s+10), Q1 = 1/G1
%   ch24_u2, ch24_y2  G2 = (s-1)/(s+10), Q2 = 1/G2
%       d = sin t, d_o = sin 2t, r = unit step:  U = Q(R - D_o) - D,  Y = R
S = me3600_plotstyle();
s = tf('s'); G = 10/(s + 10); Q = 1/(s + 1); T = Q*G; Sens = 1 - T;

%% Bode plot of G
w = logspace(-1, 3, 1000);
[m, p] = me3600_fresp(G, w);
[fig, am, ap] = me3600_bodeaxes(4.2);
plot(am, w, m, 'Color', S.blue); plot(ap, w, p, 'Color', S.blue);
am.YLim = [-42 3]; set(ap, 'YLim', [-95 5], 'YTick', [-90 -45 0], 'XLim', w([1 end]));
me3600_save(fig, 'ch24_ex1Bode1');

%% |T| and |S|
M = {'ch24_ex1Bode2', T, [1e-1 1e2], [-62 3], '$|T(j\omega)|$ (dB)'
     'ch24_ex1Bode3', Sens, [1e-1 1e1], [-20 5], '$|S(j\omega)|$ (dB)'};
for k = 1:2
    w = logspace(log10(M{k, 3}(1)), log10(M{k, 3}(2)), 1000);
    fig = me3600_figure(S.W, 3.0); ax = axes(fig);
    set(ax, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', M{k, 3}, 'YLim', M{k, 4});
    plot(ax, w, me3600_fresp(M{k, 2}, w), 'Color', S.blue);
    xlabel(ax, 'Frequency $\omega$ (rad/s)'); ylabel(ax, M{k, 5});
    me3600_save(fig, M{k, 1});
end

%% Plant inversion: minimum phase and nonminimum phase plants
t = linspace(0, 15, 6001); r = ones(size(t)); d = sin(t); do = sin(2*t);
Gs = {(s + 1)/(s + 10), (s - 1)/(s + 10)};
for k = 1:2
    Qk = 1/Gs{k};
    u = lsim(Qk, r - do, t).' - d;
    y = lsim(minreal(Qk*Gs{k}), r, t).';       % Y = R (1 - QG = 0)
    V = {sprintf('ch24_u%d', k), u, '$u(t)$'; sprintf('ch24_y%d', k), y, '$y(t)$'};
    for j = 1:2
        fig = me3600_figure(2.7, 2.2); ax = axes(fig);
        plot(ax, t, V{j, 2}, 'Color', S.blue); ax.XLim = [0 15];
        if j == 2, ax.YLim = [0 1.2]; end
        xlabel(ax, 'Time (s)'); ylabel(ax, V{j, 3});
        me3600_save(fig, V{j, 1});
    end
end
