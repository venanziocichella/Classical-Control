%CH08_FIGURES  Chapter 8 (Bode plots and loop shaping) figures.
%   Single factors with asymptotic sketches:
%     ch08_ex2a/b (10, 100), ch08_ex3a/b (1/s, 100/s), ch08_zero_origin (s),
%     ch08_ex4a 10/(s+10), ch08_ex4b s+0.1, ch08_ex4c (10s+100)/(s+0.1),
%     ch08_ex5a/b 49/(s^2+2 zeta 7 s+49), zeta = 0.1, 0.9,
%     ch08_zero_secondorder s^2+1.4s+49
%   ch08_bode_total  factors of (10/3)(s+1)(s^2+0.1s+1)/(s(s/3+1)(s+1)^2)
%   Compensator shapes: ch08_lead_bode, ch08_lag_bode, ch08_varying_alpha,
%     ch08_varying_T_lead, ch08_varying_beta, ch08_varying_T_lag
%   Design procedures (schematic): ch08_lead_design, ch08_lag_design
%   Design examples:
%     lead  G = 4/(s(s+2)), Kc = 10:  ch08_lead_{KcG,Gc,L,CL}
%     lag   G = 1/(s(s+1)(0.5s+1)), Kc = 5:  ch08_lag_{KcG,Gc,L,pzmap_CL,step,ramp}
%     lead-lag, same G, Kc = 10:  ch08_LL_{KcG,leadonly,lagonly,Gc,L}
%   Noise amplification: ch08_noise_LL (the three lead-lag example compensators),
%     ch08_noise_rolloff (lead example with a roll-off pole at 187 rad/s)
%   Step-by-step sketches (one straight-line factor per step, then the sum):
%     ch08_buildA_1..4  G = (s+0.1)/(s+100),  ch08_buildB_1..5  G = (s+1)/((s+0.03)(s+20))
%   Running examples of Chapter 1 (same designs as Bode Plots/<system>/*_Control_Design.m):
%     DC motor, lead     G = 1.53/(s(0.0248s+1)), Kc = 65.4:  ch08_dcm_{KcG,L,step}
%       lead vs lag (noise at the input): ch08_dcm_{C,lagstep,noise}
%     mass-spring-damper, lag  G = 1/(s^2+8.8s+40), Kc = 760:  ch08_msd_{KcG,L,step}
%     hanging pendulum, lead-lag  G = 1/(s^2+s+9.8), Kc = 196:  ch08_pen_{KcG,attempts,L,step}
%   Problems: ch08_hw_a..d, ch08_p7bode, ch08_blank_bode
S = me3600_plotstyle();
s = tf('s');
warning('off', 'Control:analysis:MarginUnstable');   % uncompensated loops are unstable

%% Single factors
one = @(x) ones(size(x));
B = {
 'ch08_ex2a', @(x) 10*one(x),  [1e-2 1e2], [0 60 10],   [-90 90 45],  [], [], [], 'best'
 'ch08_ex2b', @(x) 100*one(x), [1e-2 1e2], [0 60 10],   [-90 90 45],  [], [], [], 'best'
 'ch08_ex3a', @(x) 1./x,       [1e-2 1e2], [-40 40 20], [-180 0 45],  [], [], [], 'best'
 'ch08_ex3b', @(x) 100./x,     [1e-2 1e2], [0 80 20],   [-180 0 45],  [], [], [], 'best'
 'ch08_zero_origin', @(x) x,   [1e-2 1e2], [-40 40 20], [0 180 45],   [], [], [], 'best'
 'ch08_ex4a', tf(10, [1 10]),  [1e-1 1e3], [-40 5 10],  [-90 0 45],   struct('real', [10 -1]), [], [], 'northeast'
 'ch08_ex4b', tf([1 0.1], 1),  [1e-3 1e1], [-25 25 10], [0 90 45],    struct('k', 0.1, 'real', [0.1 1]), [], [], 'northwest'
 'ch08_ex4c', tf([10 100], [1 0.1]), [1e-3 1e3], [15 65 10], [-90 0 30], struct('k', 1000, 'real', [0.1 -1; 10 1]), [], [], 'northeast'
 'ch08_ex5a', tf(49, [1 1.4 49]),  [1e-1 1e3], [-100 20 20], [-180 0 45], struct('cplx', [7 -1]), [], [7, -20*log10(0.2)], 'southwest'
 'ch08_ex5b', tf(49, [1 12.6 49]), [1e-1 1e3], [-100 20 20], [-180 0 45], struct('cplx', [7 -1]), [], [7, -20*log10(1.8)], 'southwest'
 'ch08_zero_secondorder', tf([1 1.4 49], 1), [1e-1 1e3], [0 140 20], [0 180 45], struct('k', 49, 'cplx', [7 1]), 0, [], 'northwest'};
for c = 1:size(B, 1)
    [name, H, wl, ml, pl, sk, p0, mk, loc] = B{c, :};
    w = logspace(log10(wl(1)), log10(wl(2)), 2000);
    [m, p] = me3600_fresp(H, w, p0);
    [fig, am, ap] = me3600_bodeaxes(4.0);
    h1 = plot(am, w, m, 'Color', S.blue); plot(ap, w, p, 'Color', S.blue);
    am.XLim = wl; me3600_yticks(am, ml(1), ml(2), ml(3)); me3600_yticks(ap, pl(1), pl(2), pl(3));
    if ~isempty(sk)
        [ma, pa] = asymptotes(w, sk);
        h2 = plot(am, w, ma, 'Color', S.red, 'LineWidth', 1.3); plot(ap, w, pa, 'Color', S.red, 'LineWidth', 1.3);
        if strcmp(loc, 'best'), loc = 'northeast'; end
        legend(am, [h1 h2], {'Exact', 'Asymptotic sketch'}, 'Location', loc);
    end
    if ~isempty(mk)   % magnitude at the natural frequency
        plot(am, [mk(1) mk(1)], [0 mk(2)], 'Color', S.red, 'LineWidth', 1.3);
        plot(am, mk(1), mk(2), 'o', 'Color', S.red, 'MarkerFaceColor', S.red, 'MarkerSize', 4);
        str = sprintf('$-20\\log(2\\zeta)=%.1f$ dB', mk(2));
        if mk(2) > 0
            me3600_offtext(am, mk, [8 -3], str, 'Color', S.red);
        else
            me3600_offtext(am, mk, [-6 -10], str, 'Color', S.red, 'HorizontalAlignment', 'right');
        end
    end
    me3600_save(fig, name);
end

%% Bode plot of a product of factors
w = logspace(-2, 2, 3000);
F = {'$K=10/3$', @(x) 10/3*one(x), 0, S.orange
     '$s+1$', tf([1 1], 1), 0, S.green
     '$s^2+0.1s+1$', tf([1 0.1 1], 1), 0, S.purple
     '$1/s$', @(x) 1./x, -90, S.gray
     '$1/(s/3+1)$', tf(1, [1/3 1]), 0, [23 162 184]/255
     '$1/(s+1)^2$', tf(1, [1 2 1]), 0, S.red};
[fig, am, ap] = me3600_bodeaxes(4.6);
h = gobjects(1, 7);
for k = 1:6
    [m, p] = me3600_fresp(F{k, 2}, w, F{k, 3});
    h(k) = plot(am, w, m, 'Color', F{k, 4}, 'LineWidth', 1.0); plot(ap, w, p, 'Color', F{k, 4}, 'LineWidth', 1.0);
end
[m, p] = me3600_fresp(tf([10 11 11 10], [1 5 7 3 0]), w, -90);
h(7) = plot(am, w, m, 'Color', S.blue, 'LineWidth', 2.2); plot(ap, w, p, 'Color', S.blue, 'LineWidth', 2.2);
am.XLim = w([1 end]); me3600_yticks(am, -40, 60, 20); me3600_yticks(ap, -180, 180, 90);
lg = legend(am, h, [F(:, 1); {'$G(s)$'}]);
lg.Layout.Tile = 'east';
me3600_save(fig, 'ch08_bode_total');

%% Lead and lag compensator shapes
generic('ch08_lead_bode', 1, 0.1, true, S);
generic('ch08_lag_bode', 1, 10, false, S);
family('ch08_varying_alpha', [1 0.1; 1 0.01; 1 0.001], {'$\alpha=0.1$', '$\alpha=0.01$', '$\alpha=0.001$'}, ...
       [1e-2 1e5], [0 60 20], [0 90 45], 'northwest', S);
family('ch08_varying_T_lead', [1 0.1; 10 0.1; 100 0.1], {'$T=1$', '$T=10$', '$T=100$'}, ...
       [1e-4 1e3], [0 20 5], [0 60 15], 'northwest', S);
family('ch08_varying_beta', [1 10; 1 100; 1 1000], {'$\beta=10$', '$\beta=100$', '$\beta=1000$'}, ...
       [1e-5 1e2], [-60 0 20], [-90 0 45], 'southwest', S);
family('ch08_varying_T_lag', [1 10; 10 10; 100 10], {'$T=1$', '$T=10$', '$T=100$'}, ...
       [1e-5 1e2], [-20 0 5], [-60 0 15], 'southwest', S);

%% Design procedures (schematic shapes, no numbers)
design_lead(S);
design_lag(S);

%% Lead design example: G = 4/(s(s+2)), Kc = 10
UNC = {S.gray, '--'}; CMP = {S.blue, '-'};
G = 4/(s*(s + 2)); Kc = 10;
Cd = (s/4.1825 + 1)/(s/20.9123 + 1); L = Kc*Cd*G;
wl = [1e-1 1e3];
bodefig('ch08_lead_KcG', {Kc*G, '', S.blue, '-'}, wl, [-100 50 50], [-180 -90 45], Kc*G, '', -90, S);
bodefig('ch08_lead_Gc', {Cd, '', S.blue, '-'}, wl, [0 15 5], [0 50 10], [], '', 0, S);
bodefig('ch08_lead_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, wl, [-100 50 50], ...
        [-180 -90 45], L, 'northeast', -90, S);
bodefig('ch08_lead_CL', {feedback(Kc*G, 1), '$T_{uncomp}(s)$', UNC{:}; feedback(L, 1), '$T_{comp}(s)$', CMP{:}}, ...
        wl, [-80 20 20], [-180 0 45], [], 'southwest', 0, S);

%% Lag design example: G = 1/(s(s+1)(0.5s+1)), Kc = 5
G = 1/(s*(s + 1)*(0.5*s + 1)); Kc = 5;
Cd = (s/0.09 + 1)/(s/0.0104 + 1); L = Kc*Cd*G;
wl = [1e-3 1e2];
bodefig('ch08_lag_KcG', {Kc*G, '', S.blue, '-'}, wl, [-150 100 50], [-270 -90 45], Kc*G, '', -90, S);
bodefig('ch08_lag_Gc', {Cd, '', S.blue, '-'}, wl, [-20 0 5], [-60 0 10], [], '', 0, S);
bodefig('ch08_lag_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, wl, [-150 100 50], ...
        [-270 -90 45], L, 'southwest', -90, S);
Tu = feedback(Kc*G, 1); Tc = feedback(L, 1);
% closed-loop pole-zero map with a zoom on the compensator pole/zero pair
fig = me3600_figure(S.W, S.H + 0.4); ax = axes(fig);
set(ax, 'XLim', [-3.5 0.5], 'YLim', [-2 2]);
me3600_splane(ax);
h1 = pzm(ax, Tu, S.blue, 8); h2 = pzm(ax, Tc, S.orange, 8);
legend(ax, [h1 h2], {'$T_{uncomp}(s)$', '$T_{comp}(s)$'}, 'Location', 'southwest');
drawnow;
ip = ax.InnerPosition; fr = [0.05 0.60 0.36 0.34];
ins = axes(fig, 'Position', [ip(1) + fr(1)*ip(3), ip(2) + fr(2)*ip(4), fr(3)*ip(3), fr(4)*ip(4)], ...
           'FontSize', 8, 'Color', 'w', 'XGrid', 'off', 'YGrid', 'off');
set(ins, 'XLim', [-0.12 -0.075], 'YLim', [-0.01 0.01], 'XTick', [-0.105 -0.09], 'YTick', []);
yline(ins, 0, 'k', 'LineWidth', 0.6);
pzm(ins, Tc, S.orange, 7);
% zoom indicator: rectangle around the region and lines to the inset corners
xl = ax.XLim; yl = ax.YLim; X = @(f) xl(1) + f*diff(xl); Y = @(f) yl(1) + f*diff(yl);
rx = [-0.12 -0.075]; ry = [-0.05 0.05];
plot(ax, rx([1 2 2 1 1]), ry([1 1 2 2 1]), 'Color', [0.53 0.53 0.53], 'LineWidth', 0.6);
plot(ax, [rx(1) X(fr(1))], [ry(2) Y(fr(2))], 'Color', [0.53 0.53 0.53], 'LineWidth', 0.5);
plot(ax, [rx(2) X(fr(1) + fr(3))], [ry(2) Y(fr(2))], 'Color', [0.53 0.53 0.53], 'LineWidth', 0.5);
me3600_save(fig, 'ch08_lag_pzmap_CL');
% time responses: uncompensated without gain adjustment (Kc = 1)
Tu1 = feedback(G, 1);
t = linspace(0, 50, 3000);
fig = me3600_figure(); ax = axes(fig);
yline(ax, 1, 'k:', 'LineWidth', 0.8);
h1 = plot(ax, t, step(Tu1, t), '--', 'Color', S.gray);
h2 = plot(ax, t, step(Tc, t), 'Color', S.blue);
set(ax, 'XLim', [0 50], 'YLim', [0 1.4]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
legend(ax, [h1 h2], {'uncompensated', 'compensated'}, 'Location', 'southeast');
me3600_save(fig, 'ch08_lag_step');
t = linspace(0, 20, 2000);
fig = me3600_figure(); ax = axes(fig);
h0 = plot(ax, t, t, 'k', 'LineWidth', 1.0);
h1 = plot(ax, t, lsim(Tu1, t, t), '--', 'Color', S.gray);
h2 = plot(ax, t, lsim(Tc, t, t), 'Color', S.blue);
set(ax, 'XLim', [0 20], 'YLim', [0 20]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
legend(ax, [h0 h1 h2], {'reference $r(t)=t$', 'uncompensated', 'compensated'}, 'Location', 'northwest');
me3600_save(fig, 'ch08_lag_ramp');

%% Lead-lag design example: G = 1/(s(s+1)(0.5s+1)), Kc = 10
Kc = 10;
Clead = 10*(2.4339*s + 1)/(0.009*s + 1);
Clag = 10*(18.84*s + 1)/(399.51*s + 1);
Cd = (2.1082*s + 1)/(0.2108*s + 1)*(7.6923*s + 1)/(69.2308*s + 1);
L = Kc*Cd*G;
bodefig('ch08_LL_KcG', {Kc*G, '', S.blue, '-'}, [1e-2 1e2], [-100 100 50], [-270 -90 45], Kc*G, '', -90, S);
bodefig('ch08_LL_leadonly', {Kc*G, '$K_cG(s)$', UNC{:}; Clead*G, '$C_{lead}(s)G(s)$', CMP{:}}, ...
        [1e-4 1e3], [-100 100 50], [-270 -45 45], Clead*G, 'southwest', -90, S);
bodefig('ch08_LL_lagonly', {Kc*G, '$K_cG(s)$', UNC{:}; Clag*G, '$C_{lag}(s)G(s)$', CMP{:}}, ...
        [1e-4 1e3], [-150 100 50], [-270 -90 45], Clag*G, 'southwest', -90, S);
bodefig('ch08_LL_Gc', {Cd, '', S.blue, '-'}, [1e-3 1e3], [-20 5 5], [-60 60 20], [], '', 0, S);
bodefig('ch08_LL_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, [1e-3 1e3], [-200 100 50], ...
        [-270 -90 45], L, 'southwest', -90, S);

%% Noise amplification: |C(jw)| above crossover = gain from sensor noise to the input
bodefig('ch08_noise_LL', {Clead, 'lead only', S.orange, '-'; Clag, 'lag only', S.green, '-'
                          Kc*Cd, 'lead-lag', S.blue, '-'}, [1e-4 1e4], [-40 80 20], [-90 90 45], [], 'southeast', 0, S, ...
        false, [100 1000*pi]);   % sensor-noise band: 100 rad/s to Nyquist (1 kHz sampling)
Cl = 10*(s/4.1825 + 1)/(s/20.9123 + 1);   % lead design example, w_g = 9.35 rad/s
bodefig('ch08_noise_rolloff', {Cl, '$C(s)$', S.blue, '-'; Cl/(s/187 + 1), '$C(s)/(s/187+1)$', S.orange, '-'}, ...
        [1e-1 1e4], [-20 40 20], [-90 60 30], [], 'southwest', 0, S, false, [100 1000*pi]);

%% Step-by-step Bode sketches
buildup('ch08_buildA', {'$1/(s/100+1)$', S.red, struct('real', [100 -1])
                        '$s/0.1+1$', S.green, struct('real', [0.1 1])
                        '$K=0.001$', S.orange, struct('k', 0.001)}, ...
        [1e-3 1e4], [-80 100 20], [-90 90 45], tf([1 0.1], [1 100]), S);
buildup('ch08_buildB', {'$1/(s/0.03+1)$', S.red, struct('real', [0.03 -1])
                        '$s+1$', S.green, struct('real', [1 1])
                        '$1/(s/20+1)$', S.purple, struct('real', [20 -1])
                        '$K=1/0.6$', S.orange, struct('k', 1/0.6)}, ...
        [1e-3 1e3], [-100 80 20], [-180 90 45], tf([1 1], conv([1 0.03], [1 20])), S);

%% Running examples: DC motor, lead (Kv = 100, PM >= 50 deg)
lead = @(T, a) (T*s + 1)/(a*T*s + 1);
G = 1.53/(s*(0.0248*s + 1)); Kc = 65.4;
L = Kc*lead(0.0211, 0.4)*G;
bodefig('ch08_dcm_KcG', {Kc*G, '', S.blue, '-'}, [1 1e4], [-100 60 20], [-180 -90 30], Kc*G, '', -90, S);
bodefig('ch08_dcm_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, [1 1e4], [-100 60 20], ...
        [-180 -90 30], L, 'northeast', -90, S);
stepfig('ch08_dcm_step', {feedback(Kc*G, 1), 'uncompensated, $K_cG(s)$', UNC{:}
                          feedback(L, 1), 'compensated, $C(s)G(s)$', CMP{:}}, 0.15, [0 1.5], 'southeast');
% Same specs met with a lag (Delta phi = 5 deg, w_c = 28 rad/s): less noise at the input, slower
Clead = Kc*lead(0.0211, 0.4); Clag = Kc*lead(0.357, 2.94);
bodefig('ch08_dcm_C', {Clead, 'lead', S.orange, '-'; Clag, 'lag', S.green, '-'}, [1e-1 1e4], [10 50 10], ...
        [-30 30 15], [], 'southeast', 0, S, false, [100 1000*pi]);
stepfig('ch08_dcm_lagstep', {feedback(Clead*G, 1), 'lead', S.orange, '-'
                             feedback(Clag*G, 1), 'lag', S.green, '-'}, 0.6, [0 1.5], 'southeast');
noisefig('ch08_dcm_noise', G, {Clead, 'lead', S.orange; Clag, 'lag', S.green}, pi/180, 10);

%% Running examples: mass-spring-damper, lag (Kp = 19, PM >= 50 deg)
G = 1/(s^2 + 8.8*s + 40); Kc = 760;
L = Kc*lead(1, 7.14)*G;
bodefig('ch08_msd_KcG', {Kc*G, '', S.blue, '-'}, [1e-2 1e3], [-40 40 20], [-180 0 45], Kc*G, '', 0, S);
bodefig('ch08_msd_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, [1e-2 1e3], [-40 40 20], ...
        [-180 0 45], L, 'northeast', 0, S);
stepfig('ch08_msd_step', {feedback(Kc*G, 1), 'uncompensated, $K_cG(s)$', UNC{:}
                          feedback(L, 1), 'compensated, $C(s)G(s)$', CMP{:}}, 5, [0 1.7], 'northeast');

%% Running examples: hanging pendulum, lead-lag (Kp = 20, PM >= 45 deg, 5 <= w_gc <= 10)
G = 1/(s^2 + s + 9.8); Kc = 196;
L = Kc*lead(1/0.6, 7.29)*lead(0.2683, 0.2)*G;
bodefig('ch08_pen_KcG', {Kc*G, '', S.blue, '-'}, [1e-2 1e3], [-60 60 20], [-180 0 45], Kc*G, '', 0, S);
bodefig('ch08_pen_attempts', {Kc*G, '$K_cG(s)$', UNC{:}
                              Kc*lead(0.1187, 0.1267)*G, '$C_{lead}(s)G(s)$', S.orange, '-'
                              Kc*lead(1/0.350, 45.87)*G, '$C_{lag}(s)G(s)$', S.green, '-'}, ...
        [1e-2 1e3], [-60 60 20], [-180 0 45], [], 'southwest', 0, S, true);
bodefig('ch08_pen_L', {Kc*G, '$K_cG(s)$', UNC{:}; L, '$C(s)G(s)$', CMP{:}}, [1e-2 1e3], [-60 60 20], ...
        [-180 0 45], L, 'northeast', 0, S);
stepfig('ch08_pen_step', {feedback(Kc*G, 1), 'uncompensated, $K_cG(s)$', UNC{:}
                          feedback(L, 1), 'compensated, $C(s)G(s)$', CMP{:}}, 10, [0 2.0], 'northeast');

%% Problems
hw = {'ch08_hw_a', tf(1, [1 1]),       [-40 0 10],  [-90 0 45],   []
      'ch08_hw_b', tf(1, [1 1.2 1]),   [-80 0 20],  [-180 0 45],  []
      'ch08_hw_c', tf(1, [1 1.2 1 0]), [-100 50 50], [-270 -90 45], -90
      'ch08_hw_d', tf([1 0], [1 1.2 1]), [-50 0 10], [-90 90 45],  90};
w = logspace(-2, 2, 2000);
for c = 1:4
    [m, p] = me3600_fresp(hw{c, 2}, w, hw{c, 5});
    [fig, am, ap] = me3600_bodeaxes(2.7, 2.7, '$\omega$ (rad/s)');
    plot(am, w, m, 'Color', S.blue); plot(ap, w, p, 'Color', S.blue);
    am.XLim = w([1 end]);
    ml = hw{c, 3}; pl = hw{c, 4};
    me3600_yticks(am, ml(1), ml(2), ml(3)); me3600_yticks(ap, pl(1), pl(2), pl(3));
    am.XTick = 10.^(-2:2); ap.XTick = 10.^(-2:2);
    me3600_save(fig, hw{c, 1});
end
w = logspace(-1, 3, 3000);
[m, p] = me3600_fresp(tf([1 10], [1 0.5 1]), w, 0);
[fig, am, ap] = me3600_bodeaxes(4.0);
plot(am, w, m, 'Color', S.blue); plot(ap, w, p, 'Color', S.blue);
am.XLim = w([1 end]); me3600_yticks(am, -60, 40, 20); me3600_yticks(ap, -180, 0, 45);
me3600_save(fig, 'ch08_p7bode');
% blank Bode sheet (4 decades, no numbers)
[fig, am, ap] = me3600_bodeaxes(6.0);
am.XLim = [1 1e4];
for a = [am ap]
    set(a, 'YTickLabel', [], 'XTickLabel', [], 'GridColor', [0.6 0.6 0.6], 'MinorGridColor', [0.78 0.78 0.78]);
end
set(am, 'YLim', [0 8], 'YTick', 0:8); set(ap, 'YLim', [0 6], 'YTick', 0:6);
me3600_save(fig, 'ch08_blank_bode');

%% ------------------------------------------------------------------------
function [mag, ph] = asymptotes(w, sk)
% Straight-line Bode sketch: gain k, real factors [wb sign], complex [wn sign]
k = 1; N = 0; re = zeros(0, 2); cx = zeros(0, 2);
if isfield(sk, 'k'), k = sk.k; end
if isfield(sk, 'real'), re = sk.real; end
if isfield(sk, 'cplx'), cx = sk.cplx; end
lw = log10(w);
mag = 20*log10(abs(k)) + 20*N*lw;
ph = (90*N + 180*(k < 0))*ones(size(w));
for i = 1:size(re, 1)
    mag = mag + re(i,2)*20*max(lw - log10(re(i,1)), 0);
    ph = ph + re(i,2)*45*min(max(lw - log10(re(i,1)) + 1, 0), 2);
end
for i = 1:size(cx, 1)
    mag = mag + cx(i,2)*40*max(lw - log10(cx(i,1)), 0);
    ph = ph + cx(i,2)*90*min(max(lw - log10(cx(i,1)) + 1, 0), 2);
end
end

function bodefig(name, curves, wl, ml, pl, Lm, loc, phase0, S, refl, band)
% curves: rows {system, label, color, linestyle}; Lm: loop whose margins are marked;
% refl: draw the 0 dB and -180 deg lines even when no margins are marked;
% band: [w_g w_N] shades the sensor-noise band (crossover to Nyquist frequency)
w = logspace(log10(wl(1)), log10(wl(2)), 3000);
[fig, am, ap] = me3600_bodeaxes(4.0);
h = gobjects(1, size(curves, 1));
for k = 1:size(curves, 1)
    [m, p] = me3600_fresp(curves{k, 1}, w, phase0);
    h(k) = plot(am, w, m, 'Color', curves{k, 3}, 'LineStyle', curves{k, 4});
    plot(ap, w, p, 'Color', curves{k, 3}, 'LineStyle', curves{k, 4});
end
am.XLim = wl; me3600_yticks(am, ml(1), ml(2), ml(3)); me3600_yticks(ap, pl(1), pl(2), pl(3));
if nargin > 10 && ~isempty(band)
    for a = [am ap]
        yl = a.YLim;
        pt = patch(a, band([1 2 2 1]), yl([1 1 2 2]), S.gray, 'FaceAlpha', 0.12, 'EdgeColor', 'none', ...
                   'HandleVisibility', 'off');
        uistack(pt, 'bottom');
        xline(a, band(2), ':', 'Color', S.gray, 'LineWidth', 0.8);
        a.YLim = yl;
    end
    text(am, sqrt(band(1)*band(2)), am.YLim(1) + 0.03*diff(am.YLim), 'sensor-noise band', ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'Color', S.gray);
    text(am, band(2), am.YLim(1) + 0.13*diff(am.YLim), ' $\omega_N$', ...
         'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'Color', S.gray);
end
if ~isempty(Lm)
    margin_marks(am, ap, Lm, S);
elseif nargin > 9 && refl
    yline(am, 0, 'k', 'LineWidth', 0.6); yline(ap, -180, 'k', 'LineWidth', 0.6);
end
if ~isempty(loc)
    legend(ap, h, curves(:, 2), 'Location', loc);
end
me3600_save(fig, name);
end

function stepfig(name, curves, tmax, yl, loc)
% Unit step responses; curves: rows {system, label, color, linestyle}
t = linspace(0, tmax, 3000);
fig = me3600_figure(); ax = axes(fig);
yline(ax, 1, 'k:', 'LineWidth', 0.8);
h = gobjects(1, size(curves, 1));
for k = 1:size(curves, 1)
    h(k) = plot(ax, t, step(curves{k, 1}, t), 'Color', curves{k, 3}, 'LineStyle', curves{k, 4});
end
set(ax, 'XLim', [0 tmax], 'YLim', yl);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
legend(ax, h, curves(:, 2), 'Location', loc);
me3600_save(fig, name);
end

function noisefig(name, G, curves, sigma, ulim)
% Input u(t) produced by measurement noise alone (r = 0): Gaussian noise of standard
% deviation sigma held for 1 ms (1 kHz sensor, as in the course simulation),
% u = -C/(1 + CG) n. curves: rows {controller, label, color}; ulim: input limit
dt = 1e-3; t = (0:dt:0.5)'; rng(0); n = sigma*randn(size(t));
fig = me3600_figure(); ax = axes(fig);
yline(ax, [-ulim ulim], 'k:', 'LineWidth', 0.8);
h = gobjects(1, size(curves, 1)); labels = cell(1, size(curves, 1));
for k = 1:size(curves, 1)
    u = lsim(c2d(-feedback(curves{k, 1}, G), dt, 'zoh'), n, t);
    h(k) = plot(ax, t, u, 'Color', curves{k, 3}, 'LineWidth', 0.8);
    labels{k} = sprintf('%s (rms %.2f V)', curves{k, 2}, rms(u));
end
set(ax, 'XLim', [0 t(end)], 'YLim', 1.3*[-ulim ulim]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Input $v(t)$ (V)');
legend(ax, h, labels, 'Location', 'northoutside', 'Orientation', 'horizontal');
me3600_save(fig, name);
end

function buildup(prefix, F, wl, ml, pl, G, S)
% One figure per straight-line factor in F (rows {label, color, asymptotes spec}),
% then one with the sum and the exact Bode plot of G. Axes and legend box have
% fixed positions so that all steps align.
w = logspace(log10(wl(1)), log10(wl(2)), 3000);
n = size(F, 1); M = zeros(n, numel(w)); P = M;
for k = 1:n, [M(k, :), P(k, :)] = asymptotes(w, F{k, 3}); end
for st = 1:n + 1
    fig = me3600_figure(S.W, 4.0);
    am = axes(fig, 'Position', [0.11 0.565 0.62 0.415]);
    ap = axes(fig, 'Position', [0.11 0.11 0.62 0.415]);
    for a = [am ap]
        set(a, 'XScale', 'log', 'XMinorGrid', 'on', 'XMinorTick', 'on', 'XLim', wl, ...
            'XTick', 10.^(log10(wl(1)):log10(wl(2))));
    end
    am.XTickLabel = [];
    ylabel(am, 'Magnitude (dB)'); ylabel(ap, 'Phase (deg)'); xlabel(ap, 'Frequency $\omega$ (rad/s)');
    lw = 1.5 - 0.5*(st > n);
    m = min(st, n); h = gobjects(1, m); lab = F(1:m, 1).';
    for k = 1:m
        h(k) = plot(am, w, M(k, :), 'Color', F{k, 2}, 'LineWidth', lw);
        plot(ap, w, P(k, :), 'Color', F{k, 2}, 'LineWidth', lw);
    end
    if st > n
        h(end + 1) = plot(am, w, sum(M, 1), 'Color', S.blue, 'LineWidth', 2.2);
        plot(ap, w, sum(P, 1), 'Color', S.blue, 'LineWidth', 2.2);
        [me, pe] = me3600_fresp(G, w, 0);
        h(end + 1) = plot(am, w, me, 'k--', 'LineWidth', 1.0);
        plot(ap, w, pe, 'k--', 'LineWidth', 1.0);
        lab = [lab, {'Sketch of $G$', 'Exact $G$'}]; %#ok<AGROW>
    end
    me3600_yticks(am, ml(1), ml(2), ml(3)); me3600_yticks(ap, pl(1), pl(2), pl(3));
    lg = legend(am, h, lab);
    drawnow;
    lg.Units = 'normalized'; hl = lg.Position(4);
    if st == 1, wleg = legwidth(F(:, 1)); end
    lg.Position = [0.745 0.93 - hl wleg hl];
    me3600_save(fig, sprintf('%s_%d', prefix, st));
end
end

function wl = legwidth(labels)
% Normalized width of the legend of the last build-up step (the widest one).
fig = me3600_figure(5.5, 4.0); ax = axes(fig);
h = plot(ax, nan(2, numel(labels) + 2));
lg = legend(ax, h, [labels(:).', {'Sketch of $G$', 'Exact $G$'}]);
drawnow; lg.Units = 'normalized'; wl = lg.Position(3);
close(fig);
end

function margin_marks(am, ap, L, S)
% Mark gain/phase crossover frequencies and the margins of L.
[gm, pm, wpc, wgc] = margin(L);
yline(am, 0, 'k', 'LineWidth', 0.6); yline(ap, -180, 'k', 'LineWidth', 0.6);
if isfinite(wgc) && ~isnan(wgc)
    for a = [am ap], xline(a, wgc, '--', 'Color', S.gray, 'LineWidth', 0.8); end
    me3600_arrow(ap, [wgc -180], [wgc -180 + pm], 'Color', S.red, 'LineWidth', 1.2, 'Head', 'both');
    me3600_offtext(ap, [wgc -180 + pm/2], [5 0], sprintf('$\\phi_m=%.1f^\\circ$', pm), ...
                   'Color', S.red, 'BackgroundColor', 'w', 'Margin', 1);
end
if isfinite(wpc) && isfinite(gm) && ~isnan(wpc)
    gdb = 20*log10(gm);
    for a = [am ap], xline(a, wpc, ':', 'Color', S.gray, 'LineWidth', 0.8); end
    me3600_arrow(am, [wpc -gdb], [wpc 0], 'Color', S.red, 'LineWidth', 1.2, 'Head', 'both');
    me3600_offtext(am, [wpc -gdb/2], [5 0], sprintf('$g_m=%.1f$ dB', gdb), ...
                   'Color', S.red, 'BackgroundColor', 'w', 'Margin', 1);
end
end

function h = pzm(ax, T, c, ms)
[p, z] = pzmap(T);
h = plot(ax, real(p), imag(p), 'x', 'Color', c, 'MarkerSize', ms, 'LineWidth', 1.4);
if ~isempty(z)
    plot(ax, real(z), imag(z), 'o', 'Color', c, 'MarkerFaceColor', 'w', 'MarkerSize', ms - 1, 'LineWidth', 1.2);
end
end

function generic(name, T, a, lead, S)
% Annotated Bode plot of (Ts+1)/(aTs+1), centred on the geometric mean.
w = logspace(-2.5, 2.5, 2000)/(T*sqrt(a));
[mag, ph] = me3600_fresp(tf([T 1], [a*T 1]), w);
[fig, am, ap] = me3600_bodeaxes(3.8);
set([am ap], 'XGrid', 'off', 'YGrid', 'off', 'XMinorGrid', 'off', 'XMinorTick', 'off');
plot(am, w, mag, 'Color', S.blue); plot(ap, w, ph, 'Color', S.blue);
w1 = 1/T; w2 = 1/(a*T); wm = sqrt(w1*w2); D = 20*log10(1/a);
if lead
    phm = asind((1 - a)/(1 + a));
    xt = [w1 wm w2]; xl = {'$1/T$', '$\omega_m$', '$1/(\alpha T)$'};
    ytm = [0 D/2 D]; ylm = {'$0$', '$10\log(1/\alpha)$', '$20\log(1/\alpha)$'};
    ytp = [0 phm]; ylp = {'$0$', '$\phi_{cm}$'};
else
    phm = -asind((1 - 1/a)/(1 + 1/a));
    xt = [w2 w1]; xl = {'$1/(\beta T)$', '$1/T$'};
    ytm = [0 D]; ylm = {'$0$', '$-20\log\beta$'};
    ytp = 0; ylp = {'$0$'};
end
for x = xt, xline(am, x, 'k:', 'LineWidth', 0.8); xline(ap, x, 'k:', 'LineWidth', 0.8); end
for y = ytm, yline(am, y, 'k:', 'LineWidth', 0.8); end
for y = ytp, yline(ap, y, 'k:', 'LineWidth', 0.8); end
[ytm, i] = sort(ytm); ylm = ylm(i); [ytp, i] = sort(ytp); ylp = ylp(i);
set(am, 'XTick', xt, 'XTickLabel', [], 'YTick', ytm, 'YTickLabel', ylm);
set(ap, 'XTick', xt, 'XTickLabel', xl, 'YTick', ytp, 'YTickLabel', ylp);
pad = 0.12*abs(D); am.YLim = [min(0, D) - pad, max(0, D) + pad];
pp = 0.12*abs(phm); ap.YLim = [min(0, phm) - pp, max(0, phm) + pp];
am.XLim = w([1 end]);
me3600_save(fig, name);
end

function family(name, params, labels, wl, ml, pl, loc, S)
w = logspace(log10(wl(1)), log10(wl(2)), 2000);
[fig, am, ap] = me3600_bodeaxes(4.0);
cols = [S.blue; S.green; S.red]; h = gobjects(1, 3);
for k = 1:3
    T = params(k, 1); a = params(k, 2);
    [m, p] = me3600_fresp(tf([T 1], [a*T 1]), w);
    h(k) = plot(am, w, m, 'Color', cols(k, :)); plot(ap, w, p, 'Color', cols(k, :));
end
am.XLim = wl; me3600_yticks(am, ml(1), ml(2), ml(3)); me3600_yticks(ap, pl(1), pl(2), pl(3));
legend(am, h, labels, 'Location', loc);
me3600_save(fig, name);
end

% ---- design-procedure sketches ----------------------------------------------
function [m, p] = resp(H, w)
[m, p] = me3600_fresp(H, w);
end

function [m, p] = at(H, x)
[m, p] = me3600_fresp(H, logspace(-3, log10(x), 400));
m = m(end); p = p(end);
end

function x = wgc(H), x = fzero(@(x) at1(H, x), [1e-2 1e2]); end
function v = at1(H, x), [v, ~] = at(H, x); end
function x = wpc(H), x = fzero(@(x) at2(H, x) + 180, [1e-2 1e2]); end
function v = at2(H, x), [~, v] = at(H, x); end

function [fig, axs] = dsetup(w, labels)
fig = me3600_figure(5.0, 7.6);
tl = tiledlayout(fig, 29, 1, 'TileSpacing', 'none', 'Padding', 'compact');
tl.OuterPosition = [0.07 0 0.93 1];         % room for the row-group labels
axs = gobjects(1, 6); r = 1;
for i = 1:6
    span = 5 - (mod(i, 2) == 0);           % magnitude 5 rows, phase 4 rows
    axs(i) = nexttile(tl, r, [span 1]); r = r + span;
    if mod(i, 2) == 0 && i < 6, r = r + 1; end   % gap between pairs
    set(axs(i), 'XScale', 'log', 'XLim', w([1 end]), 'XGrid', 'off', 'YGrid', 'off', ...
        'XTick', [], 'YTick', [], 'TickLength', [0 0]);
end
for i = 1:3
    ylabel(axs(2*i - 1), 'Mag.'); ylabel(axs(2*i), 'Phase');
    text(axs(2*i - 1), -0.15, -0.05, labels{i}, 'Units', 'normalized', 'Rotation', 90, ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 10);
end
xlabel(axs(6), 'Frequency $\omega$ (log scale)');
end

function ref(ax, y, lab)
ls = '-'; if contains(lab, '180'), ls = '--'; end
yline(ax, y, 'k', 'LineStyle', ls, 'LineWidth', 0.7);
set(ax, 'YTick', y, 'YTickLabel', {lab});
end

function bar(ax, x, y0, y1, lab, side, color)
plot(ax, [x x], [y0 y1], 'Color', color, 'LineWidth', 2.2);
if strcmp(side, 'right')
    text(ax, x*1.12, (y0 + y1)/2, lab, 'Color', color);
else
    text(ax, x/1.12, (y0 + y1)/2, lab, 'Color', color, 'HorizontalAlignment', 'right');
end
end

function vl(axs, x, lab, labax, S)
for a = axs, xline(a, x, ':', 'Color', S.gray, 'LineWidth', 0.9); end
if nargin > 2 && ~isempty(lab)
    yl = labax.YLim;
    text(labax, x, yl(1) + 0.04*diff(yl), lab, 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'bottom', 'BackgroundColor', 'w', 'Margin', 1);
end
end

function design_lead(S)
w = logspace(-1.5, 2.5, 2000);
P = @(x) 20./((x + 1).*(x/3 + 1).*(x/30 + 1));
a = 0.1;
wm = fzero(@(x) at1(P, x) + 10*log10(1/a), [0.1 100]);
T = 1/(wm*sqrt(a));
D = @(x) (T*x + 1)./(a*T*x + 1);
L = @(x) D(x).*P(x);
[fig, axs] = dsetup(w, {'$K_cG(j\omega)$', '$\frac{Ts+1}{\alpha Ts+1}$', '$C(j\omega)G(j\omega)$'});
lims = [-50 35; -255 10; -3 23; -8 65; -50 35; -255 10];
for i = 1:6, axs(i).YLim = lims(i, :); end
[m0, p0] = resp(P, w); [md, pd] = resp(D, w); [m1, p1] = resp(L, w);
plot(axs(1), w, m0, 'Color', S.blue); plot(axs(2), w, p0, 'Color', S.blue);
ref(axs(1), 0, '0 dB'); ref(axs(2), -180, '$-180^\circ$');
wp = wpc(P); wg = wgc(P);
bar(axs(1), wp, 0, at1(P, wp), '$g_m$', 'left', S.red);
bar(axs(2), wg, -180, at2(P, wg), '$\phi_m$', 'right', S.red);
vl(axs(1:2), wp, '', [], S); vl(axs(1:2), wg, '', [], S);
text(axs(2), wp*1.04, axs(2).YLim(2), '$\omega_\phi$', 'VerticalAlignment', 'bottom');
text(axs(2), wg/1.04, axs(2).YLim(2), '$\omega_g$', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right');
plot(axs(3), w, md, 'Color', S.blue); plot(axs(4), w, pd, 'Color', S.blue);
ref(axs(3), 0, '0 dB'); ref(axs(4), 0, '$0^\circ$');
phm = asind((1 - a)/(1 + a));
plot(axs(4), wm, phm, 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 3);
me3600_offtext(axs(4), [wm phm], [8 -2], '$\phi_{cm}$', 'VerticalAlignment', 'top');
h1 = plot(axs(5), w, m0, '--', 'Color', S.gray); h2 = plot(axs(5), w, m1, 'Color', S.blue);
plot(axs(6), w, p0, '--', 'Color', S.gray); plot(axs(6), w, p1, 'Color', S.blue);
ref(axs(5), 0, '0 dB'); ref(axs(6), -180, '$-180^\circ$');
wc = wgc(L); wp1 = wpc(L);
bar(axs(6), wc, -180, at2(L, wc), '$\phi_m$', 'left', S.red);
bar(axs(5), wp1, 0, at1(L, wp1), '$g_m$', 'right', S.red);
vl(axs(5:6), wp1, '', [], S);
legend(axs(5), [h1 h2], {'uncompensated', 'compensated'}, 'Location', 'southwest');
X = [1/T, wm, 1/(a*T)]; Lb = {'$\omega_1$', '$\omega_m=\omega_c$', '$\omega_2$'};
for k = 1:3, vl(axs(3:6), X(k), Lb{k}, axs(4), S); end
me3600_save(fig, 'ch08_lead_design');
end

function design_lag(S)
w = logspace(-2, 1.5, 2000);
P = @(x) 16./(x + 1).^3;
pmd = 40; dphi = 10;
wc = fzero(@(x) at2(P, x) - (pmd - 180 + dphi), [0.05 10]);
beta = 10^(at1(P, wc)/20);
T = 10/wc;
D = @(x) (T*x + 1)./(beta*T*x + 1);
L = @(x) D(x).*P(x);
[fig, axs] = dsetup(w, {'$K_cG(j\omega)$', '$\frac{Ts+1}{\beta Ts+1}$', '$C(j\omega)G(j\omega)$'});
lims = [-45 30; -290 15; -20 4; -50 8; -55 30; -290 15];
for i = 1:6, axs(i).YLim = lims(i, :); end
[m0, p0] = resp(P, w); [md, pd] = resp(D, w); [m1, p1] = resp(L, w);
plot(axs(1), w, m0, 'Color', S.blue); plot(axs(2), w, p0, 'Color', S.blue);
ref(axs(1), 0, '0 dB'); ref(axs(2), -180, '$-180^\circ$');
wp = wpc(P); wg = wgc(P);
bar(axs(1), wc, 0, at1(P, wc), '$20\log\beta$', 'left', S.green);
bar(axs(2), wc, -180, at2(P, wc), '$\phi_m^d+\Delta\phi$', 'left', S.green);
bar(axs(1), wp, 0, at1(P, wp), '$g_m$', 'right', S.red);
bar(axs(2), wg, -180, at2(P, wg), '$\phi_m$', 'right', S.red);
vl(axs(1:2), wp, '', [], S); vl(axs(1:2), wg, '', [], S);
plot(axs(3), w, md, 'Color', S.blue); plot(axs(4), w, pd, 'Color', S.blue);
ref(axs(3), 0, '0 dB'); ref(axs(4), 0, '$0^\circ$');
me3600_arrow(axs(3), [3 0], [3 -20*log10(beta)], 'LineWidth', 0.9, 'Head', 'both');
text(axs(3), 3.3, -10*log10(beta), '$-20\log\beta$');
h1 = plot(axs(5), w, m0, '--', 'Color', S.gray); h2 = plot(axs(5), w, m1, 'Color', S.blue);
plot(axs(6), w, p0, '--', 'Color', S.gray); plot(axs(6), w, p1, 'Color', S.blue);
ref(axs(5), 0, '0 dB'); ref(axs(6), -180, '$-180^\circ$');
wp1 = wpc(L);
bar(axs(6), wc, -180, at2(L, wc), '$\phi_m$', 'left', S.red);
bar(axs(5), wp1, 0, at1(L, wp1), '$g_m$', 'right', S.red);
vl(axs(5:6), wp1, '', [], S);
legend(axs(5), [h1 h2], {'uncompensated', 'compensated'}, 'Location', 'southwest');
X = [1/(beta*T), 1/T]; Lb = {'$\omega_2$', '$\omega_1$'};
for k = 1:2, vl(axs(3:6), X(k), Lb{k}, axs(4), S); end
vl(axs, wc, '$\omega_c$', axs(2), S);
me3600_save(fig, 'ch08_lag_design');
end
