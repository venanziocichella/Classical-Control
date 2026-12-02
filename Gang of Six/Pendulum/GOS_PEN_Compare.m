%% GOS_PEN_Compare.m - Gang of Six (Chapter 11): Damped pendulum, push and sensor noise
% Two controllers, CA(s) and CB(s), on the same nonlinear plant, with the
% same input disturbance d and the same sensor noise n (white, 1 kHz).
% Top: output y and input u of both loops (time). Bottom: magnitude of
%   S_G = G/(1+CG)  (disturbance d -> output y) and
%   S_C = C/(1+CG)  (sensor noise n -> plant input u).
% Browser version: https://venanziocichella.github.io/Classical-Control/Web/gang-of-six/pendulum.html
% Requires the Control System Toolbox (tf, bode).
clear; close all; clc

%% Plant
k = 1; g0 = 9.8; L = 1;            % damping [1/s], gravity [m/s^2], length [m]
G = tf(1, [1 k g0/L]);             % linearized hanging down; output: angle [rad]
x0 = [0; 0]; yOut = @(x) x(1); uLim = [-50 50];
s = tf('s');

%% Controllers: edit these two lines (any proper or improper C(s))
CLL   = 196*(0.268*s+1)/(0.0537*s+1)*(1.667*s+1)/(12.15*s+1);  % lead-lag of Chapter 8, PM 46.2 deg
Clead = 196*(0.119*s+1)/(0.0151*s+1);                         % lead only of Chapter 8, PM 53.2 deg
CLPI  = 16.13*(0.268*s+1)/(0.0537*s+1)*(1.667*s+1)/s;         % lead + PI (lag with beta -> infinity), PM 45.6 deg
CLPI2 = 25*(0.268*s+1)/(0.0537*s+1)*(s+1)/s;                  % lead + faster PI (zero at 1 rad/s), PM 43.0 deg
CA = Clead;
CB = CLL;

%% Disturbance and noise
dType  = 'steps';      % 'off', 'steps' (on/off every Tsw s), 'const' or 'sine'
dAmp   = 10;       % amplitude [1/s^2]
Tsw    = 8;        % load steps: on for Tsw s, off for Tsw s
wd     = 3;         % frequency of the sinusoidal disturbance [rad/s]
sigma  = 1;      % standard deviation of the sensor noise [deg] (0 = no noise)
Tend   = 32;       % simulated time [s]

%% Simulation: fixed-step RK4, 1 ms (the same as the browser version)
h = 1e-3; N = round(Tend/h); t = (0:N)'*h;
switch dType
    case 'off',   d = zeros(size(t));
    case 'steps', d = dAmp*(mod(t, 2*Tsw) >= Tsw/2 & mod(t, 2*Tsw) < 3*Tsw/2);
    case 'const', d = dAmp*ones(size(t));
    case 'sine',  d = dAmp*sin(wd*t);
end
rng(1); n = sigma*pi/180*randn(size(t));        % same noise samples for both loops
r = zeros(size(t));                                % regulation: r = 0
[yA, uA] = localSim(CA, @plant, x0, yOut, uLim, t, r, d, n);
[yB, uB] = localSim(CB, @plant, x0, yOut, uLim, t, r, d, n);

figure('Name', 'Damped pendulum, push and sensor noise', 'Color', 'w', 'Position', [100 60 900 820]);
subplot(4,1,1); plot(t, yA*180/pi, 'b', t, yB*180/pi, 'r--', 'LineWidth', 1.2); grid on
ylabel('\theta [deg]'); legend('C_A', 'C_B', 'Location', 'best'); title('Output y (r = 0)')
subplot(4,1,2); plot(t, uA, 'b', t, uB, 'r--', 'LineWidth', 1); hold on
yline(uLim, 'k:'); grid on; ylabel('u'); title('Plant input u (limits dotted)')
subplot(4,1,3); plot(t, d, 'k', 'LineWidth', 1.2); grid on; ylabel('d [1/s^2]'); xlabel('time [s]')
title('Disturbance d (the plant sees u + d)')
subplot(4,2,7); localMag({feedback(G, CA), feedback(G, CB)}, 'S_G = G/(1+CG): d \rightarrow y')
subplot(4,2,8); localMag({feedback(CA, G), feedback(CB, G)}, 'S_C = C/(1+CG): n \rightarrow u')
fprintf('rms(y):  A %.4g   B %.4g   [%s]\n', sqrt(mean(yA.^2))*180/pi, sqrt(mean(yB.^2))*180/pi, 'deg');
fprintf('rms(u):  A %.4g   B %.4g\n', sqrt(mean(uA.^2)), sqrt(mean(uB.^2)));

%% Local functions
function dx = plant(x, u)
% Nonlinear pendulum, x = [theta; theta dot], u = input + disturbance
k = 1; g0 = 9.8; L = 1;
dx = [x(2); u - k*x(2) - g0/L*sin(x(1))];
end

function [y, u] = localSim(C, f, x0, yOut, uLim, t, r, d, n)
% Closed loop with the controller in state space, RK4 with zero-order hold on r, d, n.
[Ac, Bc, Cc, Dc] = ssdata(ss(localProper(C)));
h = t(2) - t(1); x = x0(:); xc = zeros(size(Ac,1), 1);
y = zeros(size(t)); u = zeros(size(t));
for k = 1:numel(t)
    e = r(k) - yOut(x) - n(k);
    uk = min(max(Cc*xc + Dc*e, uLim(1)), uLim(2));
    y(k) = yOut(x); u(k) = uk;
    if k == numel(t), break, end
    F = @(x, xc) deal(f(x, min(max(Cc*xc + Dc*(r(k) - yOut(x) - n(k)), uLim(1)), uLim(2)) + d(k)), ...
                      Ac*xc + Bc*(r(k) - yOut(x) - n(k)));
    [k1, c1] = F(x, xc);
    [k2, c2] = F(x + h/2*k1, xc + h/2*c1);
    [k3, c3] = F(x + h/2*k2, xc + h/2*c2);
    [k4, c4] = F(x + h*k3, xc + h*c3);
    x = x + h/6*(k1 + 2*k2 + 2*k3 + k4); xc = xc + h/6*(c1 + 2*c2 + 2*c3 + c4);
end
end

function C = localProper(C)
% An improper C(s) gets roll-off poles at 100 rad/s, as in the browser version.
[num, den] = tfdata(C, 'v'); num = num(find(num, 1):end); den = den(find(den, 1):end);
for k = 1:numel(num) - numel(den), C = C/(tf('s')/100 + 1); end
end

function localMag(H, ttl)
w = logspace(-2, 4, 600);
for k = 1:2
    m = squeeze(bode(H{k}, w));
    if k == 1, semilogx(w, 20*log10(m), 'b', 'LineWidth', 1.2); hold on
    else, semilogx(w, 20*log10(m), 'r--', 'LineWidth', 1.2); end
end
yl = ylim; patch([100 pi*1000 pi*1000 100], yl([1 1 2 2]), [0.9 0.5 0.4], ...
    'FaceAlpha', 0.12, 'EdgeColor', 'none'); ylim(yl)
grid on; xlabel('\omega [rad/s]'); ylabel('dB'); title(ttl); legend('C_A', 'C_B', 'Location', 'best')
end
