%CH06_FIGURES  Chapter 6 (root locus) figures.
%   ch06_rl_secondorder  K/(s(s+2));  ch06_rl_anglecond  angle-condition sketch
%   ch06_rl_thirdorder   K/(s(s+1)(s+2));  ch06_rl_zero  K(s+2)/(s(s+1))
%   ch06_rl_constr_a1..4 construction (Rules 1-5) of K(s+1)(s+2)/(s^2+2s+4)
%   ch06_rl_constr_b1..4 construction (Rules 1-5) of K(s+2)/(s^2+2s+4)
%   ch06_rl_msd_{P,PI,PD,PID}, ch06_step_msd   mass-spring-damper
%       G = 1/(s^2+8.8s+40) with P, PI, PD and PID control
%   ch06_rl_pend_{P,PD01,PD02}  frictionless inverted pendulum
%       G = 1/(s^2-g/L), g = 9.8, L = 1, with P and PD control
%   ch06_rl_cartpend1..3 inverted pendulum on a cart, C = 1, 1/s and
%       (s^2+20s+200)/(s(s+100))
S = me3600_plotstyle();
light = @(c) 1 - 0.5*(1 - c);            % lighter shade for highlights

%% L(s) = K/(s(s+2))
[fig, ax] = rlaxes(4.2, 3.2, [-3.5 1.5], [-3 3], true);
[~, R] = me3600_rlbranches(1, [1 2 0], 1e3, [], [], 1);
me3600_rlplot(ax, R, 'ArrowFrac', [0.12 0.6]);
me3600_pz(ax, [0 -2]);
dot(ax, -1, 0);
me3600_annotate(ax, '$K=1$', [-1 0], [-1.9 -0.8], 'Head', 'none');
me3600_save(fig, 'ch06_rl_secondorder');

%% Angle-condition sketch for the same example
fig = me3600_figure(3.0, 3.2); ax = axes(fig);
set(ax, 'XLim', [-2.8 1.0], 'YLim', [-1.9 2.3], 'DataAspectRatio', [1 1 1], 'Visible', 'off');
me3600_arrow(ax, [-2.75 0], [0.95 0], 'LineWidth', 0.7);
me3600_arrow(ax, [0 -1.85], [0 2.25], 'LineWidth', 0.7);
text(ax, 0.95, -0.12, '$\mathrm{Re}$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
text(ax, 0.08, 2.2, '$\mathrm{Im}$', 'VerticalAlignment', 'top');
plot(ax, [-2 0], [0 0], 'Color', S.blue, 'LineWidth', 1.8);
me3600_arrow(ax, [-1 0], [-1 2.05], 'Color', S.blue, 'LineWidth', 1.8, 'HeadLength', 7, 'HeadWidth', 5);
me3600_arrow(ax, [-1 0], [-1 -1.75], 'Color', S.blue, 'LineWidth', 1.8, 'HeadLength', 7, 'HeadWidth', 5);
s = -1 + 1.5i;
for p = [0 -2]
    me3600_arrow(ax, [p 0], [real(s) imag(s)] - 0.05*[real(s) - p, imag(s)]/abs(s - p), 'LineWidth', 0.9);
end
plot(ax, real(s), imag(s), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 4);
text(ax, real(s) + 0.08, imag(s) + 0.12, '$s$', 'VerticalAlignment', 'bottom');
arc(ax, 0, 0.35, 0, angle(s), S.red);
arc(ax, -2, 0.45, 0, angle(s + 2), S.red);
text(ax, 0.42, 0.42, '$\theta_{p_1}$', 'Color', S.red);
text(ax, -1.5, 0.15, '$\theta_{p_2}$', 'Color', S.red);
me3600_pz(ax, [0 -2]);
text(ax, 0.05, -0.12, '$p_1$', 'VerticalAlignment', 'top');
text(ax, -2.0, -0.12, '$p_2$', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
me3600_save(fig, 'ch06_rl_anglecond');

%% L(s) = K/(s(s+1)(s+2))
[fig, ax] = rlaxes(4.2, 3.2, [-4 2], [-3.5 3.5], true);
for a = [pi/3 -pi/3]
    plot(ax, [-1, -1 + 6*cos(a)], [0, 6*sin(a)], '--', 'Color', S.gray, 'LineWidth', 0.8);
end
[~, R] = me3600_rlbranches(1, [1 3 2 0], 1e4, [], [], 2*sqrt(3)/9);
me3600_rlplot(ax, R, 'ArrowFrac', [0.04 0.5]);
me3600_pz(ax, [0 -1 -2]);
dot(ax, [0 0], [sqrt(2) -sqrt(2)]);
me3600_annotate(ax, '$\pm j\sqrt{2},\ K=6$', [0 sqrt(2)], [-3.8 2.6], 'Head', 'none');
me3600_save(fig, 'ch06_rl_thirdorder');

%% L(s) = K(s+2)/(s(s+1))
[fig, ax] = rlaxes(4.2, 3.2, [-6 1], [-2.5 2.5], true);
[~, R] = me3600_rlbranches([1 2], [1 1 0], 1e4, [], [], [3 - 2*sqrt(2), 3 + 2*sqrt(2)]);
me3600_rlplot(ax, R, 'ArrowFrac', [0.06 0.45]);
me3600_pz(ax, [0 -1], -2);
dot(ax, [-2 + sqrt(2), -2 - sqrt(2)], [0 0]);
me3600_annotate(ax, '$-2-\sqrt{2}$', [-2 - sqrt(2) 0], [-5.6 -1.2], 'Head', 'none');
me3600_annotate(ax, '$-2+\sqrt{2}$', [-2 + sqrt(2) 0], [-0.3 -1.2], 'Head', 'none');
me3600_save(fig, 'ch06_rl_zero');

%% Step-by-step construction (Rules 1-5)
r3 = sqrt(3); P = [-1 + 1i*r3, -1 - 1i*r3]; DEN = [1 2 4];
C = struct('name', {'ch06_rl_constr_a', 'ch06_rl_constr_b'}, 'num', {[1 3 2], [1 2]}, ...
           'zeros', {[-1 -2], -2}, 'xl', {[-3 1], [-6.5 1]}, 'yl', {[-2.5 2.5], [-3.2 3.2]}, ...
           'seg', {[-2 -1], [-6.5 -2]}, 'extra', {[], 6}, 'frac', {0.3, [0.3 0.75]});
for e = 1:2
    c = C(e);
    [~, R] = me3600_rlbranches(c.num, DEN, 1e4, [], [], c.extra);
    for i = 1:4
        [fig, ax] = rlaxes(2.7, 2.6, c.xl, c.yl, true);
        if i >= 2
            plot(ax, c.seg, [0 0], 'Color', light(S.green), 'LineWidth', 4);
        end
        if i >= 3, me3600_rlplot(ax, R, 'ArrowFrac', c.frac); end
        if i == 4
            if e == 1
                point(ax, 2 - 2*r3, '$-1.46$', [-2.4 -0.9]);
                departure(ax, P(1), -2*pi/3, '$-\frac{2\pi}{3}$', 0.9, 0.45, [-0.25 1.15], S);
                departure(ax, P(2), 2*pi/3, '$\frac{2\pi}{3}$', 0.9, 0.45, [-0.25 -1.15], S);
            else
                point(ax, -4, '$-4$', [-3.6 -0.9]);
                departure(ax, P(1), 5*pi/6, '$\frac{5\pi}{6}$', 1.0, 0.4, [-0.25 2.35], S);
                departure(ax, P(2), -5*pi/6, '$-\frac{5\pi}{6}$', 1.0, 0.4, [-0.2 -2.35], S);
            end
        end
        me3600_pz(ax, P, c.zeros);
        me3600_save(fig, sprintf('%s%d', c.name, i));
    end
end

%% Mass-spring-damper, G = 1/(s^2+8.8s+40)
DEN = [1 8.8 40]; PG = roots(DEN).';
W = S.W*0.85;
msd = {'ch06_rl_msd_P',   1,          DEN,            [],       [],  [-8 1],   [-20 20], 0.5,         1e4
       'ch06_rl_msd_PI',  [1 3],      conv([1 0], DEN), -3,     0,   [-6 0.5], [-25 25], [0.3 0.6],   1e5
       'ch06_rl_msd_PD',  [1 10],     DEN,            -10,      [],  [-40 2],  [-10 10], [0.15 0.55], 1e4
       'ch06_rl_msd_PID', [1 15 50],  conv([1 0], DEN), [-5 -10], 0, [-40 2],  [-10 10], [0.2 0.5],   1e4};
for c = 1:size(msd, 1)
    [name, num, den, z, pe, xl, yl, frac, kmax] = msd{c, :};
    [fig, ax] = rlaxes(W, 3.0, xl, yl, false);
    [~, R] = me3600_rlbranches(num, den, kmax);
    me3600_rlplot(ax, R, 'ArrowFrac', frac);
    me3600_pz(ax, [PG pe], z);
    me3600_save(fig, name);
end
% closed-loop step responses with the gains of the MATLAB listings
s = tf('s'); G = 1/(s^2 + 8.8*s + 40);
ctrl = {'P', 15; 'PI', (s + 3)/s; 'PD', s + 10; 'PID', (s^2 + 15*s + 50)/s};
t = linspace(0, 140, 14001);
fig = me3600_figure(S.W, S.H); ax = axes(fig);
ax.Position = [0.11 0.15 0.86 0.80];
ins = axes(fig, 'Position', [0.11 + 0.33*0.86, 0.15 + 0.38*0.80, 0.33*0.86, 0.42*0.80], ...
           'FontSize', 8);
h = gobjects(1, 4);
for k = 1:4
    y = step(feedback(ctrl{k, 2}*G, 1), t);
    h(k) = plot(ax, t, y); plot(ins, t, y);
end
set(ax, 'XLim', [0 140], 'YLim', [0 1.1]);
xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
legend(ax, h, ctrl(:, 1), 'Location', 'east');
set(ins, 'XLim', [0 2], 'YLim', [0 1.1]);
title(ins, 'first 2 s', 'FontSize', 8);
me3600_save(fig, 'ch06_step_msd');

%% Frictionless inverted pendulum, G = 1/(s^2 - g/L)
wn2 = 9.8; wn = sqrt(wn2); DEN = [1 0 -wn2];
% P controller: breakaway at s = 0 for k_p = g/L
[fig, ax] = rlaxes(S.W*0.85, 3.2, [-6 6], [-5 5], true);
[~, R] = me3600_rlbranches(1, DEN, 1e3, [], [], wn2);
me3600_rlplot(ax, R, 'ArrowFrac', [0.2 0.7]);
me3600_pz(ax, [-wn wn]);
point(ax, 0, '$k_p=g/L=9.8$', [1.8 -1.6]);
me3600_save(fig, 'ch06_rl_pend_P');
% PD controller, alpha_d = 2 (zero between the poles)
a = 2;
[fig, ax] = rlaxes(S.W*0.85, 2.4, [-16 8], [-4 4], false);
[~, R] = me3600_rlbranches([1 a]/a, DEN, 1e4);
me3600_rlplot(ax, R, 'ArrowFrac', 0.3);
me3600_pz(ax, [-wn wn], -a);
point(ax, 0, '$k_p=g/L$', [2.2 2.0]);
me3600_save(fig, 'ch06_rl_pend_PD01');
% PD controller, alpha_d = 6 (zero to the left of the stable pole)
a = 6; num = [1 a]/a;
bp = real(roots([1 2*a wn2])).';                 % double roots
kb = abs(polyval(DEN, bp) ./ polyval(num, bp));
kd = 8; kp = 48;                                 % design: alpha_d = kp/kd = 6
[fig, ax] = rlaxes(S.W*0.85, 3.2, [-26 8], [-10 10], true);
[~, R] = me3600_rlbranches(num, DEN, 1e4, [], [], [kp kb]);
me3600_rlplot(ax, R, 'ArrowFrac', [0.25 0.6]);
me3600_pz(ax, [-wn wn], -a);
for k = 1:2
    off = [6 -6]; if bp(k) < -a, off = [-6 -6]; end
    point(ax, bp(k), {sprintf('$s=%.2f$', bp(k)), sprintf('$k_p=%.2f$', kb(k))}, [bp(k) + off(1), off(2)]);
end
cl = roots([1 kd kp - wn2]);
plot(ax, real(cl), imag(cl), 'ks', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
me3600_annotate(ax, '$k_p=48$', [real(cl(1)) abs(imag(cl(1)))], [-12 7], 'Head', 'none');
me3600_save(fig, 'ch06_rl_pend_PD02');
fprintf('pendulum break points %s, gains %s, design poles %s\n', mat2str(bp, 4), mat2str(kb, 4), mat2str(cl.', 4));

%% Inverted pendulum on a cart (M=0.5, m=0.5, l=0.3, I=0.006, mu=0.1)
M = 0.5; m = 0.5; l = 0.3; I = 0.006; mu = 0.1; g = 9.81;
q = (M + m)*(I + m*l^2) - (m*l)^2;
numG = [m*l/q 0];
denG = [1, mu*(I + m*l^2)/q, -(M + m)*m*g*l/q, -mu*m*g*l/q];
pG = roots(denG).';
W = S.W*0.85;
% C = 1
[fig, ax] = rlaxes(W, 3.2, [-12 12], [-6 6], false);
[~, R] = me3600_rlbranches(numG, denG, 1e4, [], 8000);
me3600_rlplot(ax, R, 'ArrowFrac', [0.3 0.7]);
me3600_pz(ax, pG, 0);
me3600_save(fig, 'ch06_rl_cartpend1');
% C = 1/s (the zero at the origin cancels)
[fig, ax] = rlaxes(W, 3.2, [-30 30], [-30 30], false);
[~, R] = me3600_rlbranches(numG(1), denG, 1e5, [], 8000);
me3600_rlplot(ax, R, 'ArrowFrac', [0.2 0.6]);
me3600_pz(ax, pG);
me3600_save(fig, 'ch06_rl_cartpend2');
% C = (s^2+20s+200)/(s(s+100))
num3 = numG(1)*[1 20 200]; den3 = conv(denG, [1 100]);
[fig, ax] = rlaxes(W, 3.2, [-110 15], [-60 60], false);
[~, R] = me3600_rlbranches(num3, den3, 1e5, [], 8000);
me3600_rlplot(ax, R, 'ArrowFrac', [0.15 0.5]);
me3600_pz(ax, [pG -100], [-10+10i -10-10i]);
mr = @(K) max(real(roots(den3 + K*[zeros(1, numel(den3) - numel(num3)) num3])));
Ks = linspace(1, 2000, 2000); v = arrayfun(mr, Ks);
i = find(v < 0, 1);
Kc = fzero(mr, Ks([i-1 i]));
r = roots(den3 + Kc*[zeros(1, numel(den3) - numel(num3)) num3]);
[~, j] = max(real(r)); w = abs(imag(r(j)));
fprintf('cart pendulum: stable for K > %.1f, crossing at +-j%.2f\n', Kc, w);
dot(ax, [0 0], [w -w]);
me3600_annotate(ax, sprintf('$K\\approx%.0f$, $s\\approx\\pm%.1fj$', Kc, w), [0 w], [-60 45], 'Head', 'none');
me3600_save(fig, 'ch06_rl_cartpend3');

%% ------------------------------------------------------------------------
function [fig, ax] = rlaxes(w, h, xl, yl, equal)
fig = me3600_figure(w, h); ax = axes(fig);
set(ax, 'XLim', xl, 'YLim', yl);
if equal, ax.DataAspectRatio = [1 1 1]; end
me3600_splane(ax);
end

function dot(ax, x, y)
plot(ax, x, y, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 3.5);
end

function point(ax, x, lab, xytext)
dot(ax, x, 0);
va = 'top'; if xytext(2) > 0, va = 'bottom'; end
me3600_annotate(ax, lab, [x 0], xytext, 'Head', 'none', 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', va);
end

function arc(ax, c, r, t1, t2, color)
th = linspace(min(t1, t2), max(t1, t2), 60);
plot(ax, real(c) + r*cos(th), imag(c) + r*sin(th), 'Color', color, 'LineWidth', 1.0);
end

function departure(ax, p, theta, lab, r, rarc, lpos, S)
% dashed reference ray, dashed departure direction, angle arc and label
plot(ax, real(p) + [0 r], imag(p)*[1 1], '--', 'Color', S.gray, 'LineWidth', 0.8);
plot(ax, real(p) + [0 r*cos(theta)], imag(p) + [0 r*sin(theta)], '--', 'Color', S.red, 'LineWidth', 1.0);
arc(ax, p, rarc, 0, theta, S.red);
text(ax, lpos(1), lpos(2), lab, 'Color', S.red, 'FontSize', 10, 'HorizontalAlignment', 'center');
end
