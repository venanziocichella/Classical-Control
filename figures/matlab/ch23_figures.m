%CH23_FIGURES  Chapter 23 (internal model principle) figures.
%   Unity feedback with input disturbance d and output disturbance d_o,
%   Y = T R + T_dy D + S D_o, G = 1/(s+1):
%   ch23_ex1, ch23_ex2a, ch23_ex2b, ch23_ex3, ch23_ex5  tracking/rejection
%   ch23_ex6a, ch23_ex6b   frequency mismatch, d_o = 0.2 cos(2.1t)
%   ch23_ex4a..d  G = 10/(s+10), C = 2/(s-1), d = e^t
%   ch23_rlocus1..4  root loci of G C_1, G C_2 (and with the 5 rad/s mode)
%   ch23_ex7a  pole-zero map of T; ch23_ex7b,c,d |S|, |T_dy|, |T|
%   ch23_ss_step, ch23_ss_sin   state-space output regulation (see the section below)
S = me3600_plotstyle();
s = tf('s'); G = 1/(s + 1);
C1 = 1/s;
C2 = 7*(s^2 + 0.2*s + 1.01)/(s*(s^2 + 4));
C3 = 35*(s^2 + 0.2*s + 1.01)*(s^2 + 0.3*s + 12.27)/(s*(s^2 + 4)*(s^2 + 25));

%% Tracking and disturbance rejection
sin5 = @(t) sin(5*t); one = @(t) ones(size(t)); zero = @(t) zeros(size(t));
do2 = @(t) 0.2*cos(2*t);
tracking('ch23_ex1',  C1, 12, sin5, one, zero, [-1.5 1.8], G, S);
tracking('ch23_ex2a', C1, 20, sin5, one, do2,  [-1.5 1.8], G, S);
tracking('ch23_ex2b', C2, 20, sin5, one, do2,  [-1.5 1.8], G, S);
tracking('ch23_ex3',  C3, 12, sin5, one, do2,  [-2 2.4], G, S);
tracking('ch23_ex5',  C3, 40, one, @(t) cos(2*t), sin5, [-1 3], G, S);

%% Frequency mismatch, d_o = 0.2 cos(2.1t), r = d = 0
t = linspace(0, 30, 6001); do21 = 0.2*cos(2.1*t);
Cs = {'ch23_ex6a', C1; 'ch23_ex6b', C2};
for k = 1:2
    y = output(Cs{k, 2}, G, t, 0*t, 0*t, do21);
    fig = me3600_figure(2.7, 2.2); ax = axes(fig);
    plot(ax, t, y, 'Color', S.blue);
    set(ax, 'XLim', [0 30], 'YLim', [-0.3 0.3]);
    xlabel(ax, 'Time (s)'); ylabel(ax, '$y(t)$');
    me3600_save(fig, Cs{k, 1});
end

%% Exponentially growing input disturbance, d = e^t
G4 = 10/(s + 10); C4 = 2/(s - 1);
t = linspace(0, 5, 2001); d = exp(t);
% closed-form responses (no simulation of the unstable controller)
Y4 = minreal(feedback(G4, C4)/(s - 1));            % 10/(s^2+9s+10)
U4 = minreal(feedback(1, C4*G4)/(s - 1));          % (s+10)/(s^2+9s+10)
y = impulse(Y4, t).'; uc = impulse(U4, t).'; u = uc - d;
V = {'ch23_ex4a', y, '$y(t)$'; 'ch23_ex4b', d, '$d(t)$'; 'ch23_ex4c', uc, '$u_c(t) = u(t)+d(t)$'; 'ch23_ex4d', u, '$u(t)$'};
for k = 1:4
    fig = me3600_figure(2.7, 2.2); ax = axes(fig);
    plot(ax, t, V{k, 2}, 'Color', S.blue); ax.XLim = [0 5];
    xlabel(ax, 'Time (s)'); ylabel(ax, V{k, 3});
    me3600_save(fig, V{k, 1});
end

%% Root loci
L1 = G/(s*(s^2 + 4));
locus('ch23_rlocus1', L1, [-5 4], [-6 6], 2e4, [], [], S);
L2 = G*(s^2 + 0.2*s + 1.01)/(s*(s^2 + 4));
cl = pole(feedback(7*L2, 1)); dom = cl(abs(cl) < 2);
locus('ch23_rlocus2', L2, [-1.6 0.4], [-4 4], 1e3, 7, dom, S);
L3 = G*C2*25/(s^2 + 25);
locus('ch23_rlocus3', L3, [-6 5], [-9 9], 1e4, [], [], S);
L4 = G*C2*25*(s^2 + 0.3*s + 12.27)/(s^2 + 25);
locus('ch23_rlocus4', L4, [-1.6 0.4], [-8 8], 1e3, [], [], S);

%% Closed loop with C3: pole-zero map and sensitivity magnitudes
L = C3*G;
H = minreal(feedback(L, 1)); Sens = minreal(feedback(1, L)); Tdy = minreal(feedback(G, C3));
[p, z] = pzmap(H);
fig = me3600_figure(S.W, 3.6); ax = axes(fig);
set(ax, 'XLim', [-0.25 0.02], 'YLim', [-8.5 8.5]);
me3600_splane(ax); me3600_pz(ax, p, z);
me3600_save(fig, 'ch23_ex7a');
magplot('ch23_ex7b', Sens, [1e-2 1e2], [-100 40], '$|S(j\omega)|$ (dB)', S);
magplot('ch23_ex7c', Tdy, [1e-1 1e2], [-100 20], '$|T_{dy}(j\omega)|$ (dB)', S);
magplot('ch23_ex7d', H, [1e-1 1e2], [-50 30], '$|T(j\omega)|$ (dB)', S);

%% ------------------------------------------------------------------------
%% State-space output regulation (mass-spring-damper, A = [0 1; -40 -8.8], B = [0; 1], C = [1 0])
%   ch23_ss_step  reference r = 0.01 m from t = 0 and input disturbance d = 0.5 N from t = 1 s,
%                 true stiffness 48 N/m (model 40): state feedback with static gain N versus
%                 state feedback with integral action (internal model of a constant)
%   ch23_ss_sin   input disturbance d = sin(3t): state feedback only versus state feedback
%                 with the internal model unit xi' = [0 3; -3 0] xi + [0; 1] y
A0 = [0 1; -40 -8.8]; Atrue = [0 1; -48 -8.8]; B = [0; 1]; Cy = [1 0];
K = place(A0, B, [-8+8i -8-8i]); N = -1/(Cy*((A0 - B*K)\B));
Aa = [A0, zeros(2, 1); Cy, 0]; Ba = [B; 0];
Ka = place(Aa, Ba, [-8+8i -8-8i -10]);
fprintf('K = [%.1f %.1f], N = %.1f, Ka = [%.1f %.2f %.1f]\n', K, N, Ka);
t = linspace(0, 4, 4001); r = 0.01*ones(size(t)); d = 0.5*(t >= 1);
sys1 = ss(Atrue - B*K, [B*N, B], Cy, 0);
y1 = lsim(sys1, [r; d]', t);
Acl2 = [Atrue - B*Ka(1:2), -B*Ka(3); Cy, 0];
sys2 = ss(Acl2, [zeros(2, 1), B; -1, 0], [Cy 0], 0);
y2 = lsim(sys2, [r; d]', t);
fig = me3600_figure(4.4, 2.6); ax = axes(fig);
plot(ax, t, 1e3*r, '--', 'Color', S.gray, 'LineWidth', 1);
h1 = plot(ax, t, 1e3*y1, 'Color', S.red); h2 = plot(ax, t, 1e3*y2, 'Color', S.blue);
set(ax, 'XLim', [0 4], 'YLim', [0 16]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Position $y$ (mm)');
legend([h1 h2], {'$u=-Kx+Nr$', 'with integral action'}, 'Location', 'southeast');
me3600_save(fig, 'ch23_ss_step');
w0 = 3; Phi = [0 w0; -w0 0]; Gm = [0; 1];
Ab = [A0, zeros(2); Gm*Cy, Phi]; Bb = [B; 0; 0];
Kb = place(Ab, Bb, [-8+8i -8-8i -10 -12]);
fprintf('Kb = [%s]\n', num2str(Kb, '%.1f '));
t = linspace(0, 8, 8001); d = sin(w0*t);
y3 = lsim(ss(A0 - B*K, B, Cy, 0), d, t);
Acl4 = [A0 - B*Kb(1:2), -B*Kb(3:4); Gm*Cy, Phi];
y4 = lsim(ss(Acl4, [B; 0; 0], [Cy 0 0], 0), d, t);
fig = me3600_figure(4.4, 2.6); ax = axes(fig);
h1 = plot(ax, t, 1e3*y3, 'Color', S.red); h2 = plot(ax, t, 1e3*y4, 'Color', S.blue);
set(ax, 'XLim', [0 8]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Position $y$ (mm)');
legend([h1 h2], {'state feedback only', 'with internal model unit'}, 'Location', 'northeast');
me3600_save(fig, 'ch23_ss_sin');

function y = output(C, G, t, r, d, do)
L = C*G;
y = lsim(feedback(L, 1), r, t) + lsim(feedback(G, C), d, t) + lsim(feedback(1, L), do, t);
end

function tracking(name, C, tmax, r, d, do, yl, G, S)
t = linspace(0, tmax, 6001);
rv = r(t); y = output(C, G, t, rv, d(t), do(t)); y0 = output(C, G, t, rv, 0*t, 0*t);
fig = me3600_figure(); ax = axes(fig);
h1 = plot(ax, t, rv, 'Color', S.blue, 'LineWidth', 1.2);
h2 = plot(ax, t, y, 'Color', S.red);
h3 = plot(ax, t, y0, '--', 'Color', S.green);
set(ax, 'XLim', [0 tmax], 'YLim', yl);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Amplitude');
legend(ax, [h1 h2 h3], {'$r(t)$', '$y(t)$', '$y_{d=0}(t)$'}, 'Location', 'northeast', 'NumColumns', 3);
me3600_save(fig, name);
end

function locus(name, L, xl, yl, kmax, K, pts, S)
[num, den] = tfdata(minreal(L, 1e-9), 'v');
k = find(num ~= 0, 1); num = num(k:end);
fig = me3600_figure(S.W, 3.6); ax = axes(fig);
set(ax, 'XLim', xl, 'YLim', yl);
me3600_splane(ax);
[~, R] = me3600_rlbranches(num, den, kmax, 1e-5, 4000);
me3600_rlplot(ax, R, 'LineWidth', 1.4);
me3600_pz(ax, roots(den), roots(num));
if ~isempty(K)
    plot(ax, real(pts), imag(pts), 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
    for p = pts(:).'
        off = [-38 4]; if imag(p) < 0, off = [-38 -12]; end
        me3600_offtext(ax, [real(p) imag(p)], off, sprintf('$K=%d$', K));
    end
end
me3600_save(fig, name);
end

function magplot(name, sys, wl, yl, lab, S)
% include the notch frequencies exactly so the dips reach the bottom
w = unique([logspace(log10(wl(1)), log10(wl(2)), 4000), 2, 5]);
m = me3600_fresp(sys, w); m = max(m, yl(1) - 50);
fig = me3600_figure(S.W, 3.0); ax = axes(fig);
set(ax, 'XScale', 'log', 'XMinorGrid', 'on', 'XLim', wl, 'YLim', yl);
plot(ax, w, m, 'Color', S.blue);
xlabel(ax, 'Frequency $\omega$ (rad/s)'); ylabel(ax, lab);
me3600_save(fig, name);
end
