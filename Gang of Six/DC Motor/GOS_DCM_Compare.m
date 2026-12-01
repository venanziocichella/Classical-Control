%% GOS_DCM_Compare.m - Gang of Six (Chapter 11): DC motor servo, load torque and sensor noise
% Two controllers, CA(s) and CB(s), on the same nonlinear plant, with the
% same input disturbance d and the same sensor noise n (white, 1 kHz).
% Top: output y and input u of both loops (time). Bottom: magnitude of
%   S_G = G/(1+CG)  (disturbance d -> output y) and
%   S_C = C/(1+CG)  (sensor noise n -> plant input u).
% Browser version: https://venanziocichella.github.io/Classical-Control/Web/gang-of-six/dc-motor.html
% Requires the Control System Toolbox (tf, bode).
clear; close all; clc

%% Plant
K = 1.53; tau = 0.0248;           % [rad/(V s)], [s]
G = tf(K, [tau 1 0]);              % input: voltage v, output: angle theta [rad]
x0 = [0; 0]; yOut = @(x) x(1); uLim = [-10 10];
s = tf('s');

%% Controllers: edit these two lines (any proper or improper C(s))
Clead = 65.4*(0.0211*s+1)/(0.00844*s+1);   % lead of Chapter 8: Kv = 100, PM 53.7 deg
Clag  = 65.4*(0.357*s+1)/(1.05*s+1);       % lag of Chapter 11: Kv = 100, PM 51.4 deg
CleadI = Clead*(s+7.5)/s;                  % lead + integral action
Croll = Clead/(s/1500+1);                  % lead + roll-off pole at 1500 rad/s
CA = Clead;
CB = Clag;

%% Disturbance and noise
dType  = 'steps';      % 'off', 'steps' (on/off every Tsw s), 'const' or 'sine'
dAmp   = 2;       % amplitude [V]
Tsw    = 2;        % load steps: on for Tsw s, off for Tsw s
wd     = 10;         % frequency of the sinusoidal disturbance [rad/s]
sigma  = 1;      % standard deviation of the sensor noise [deg] (0 = no noise)
Tend   = 8;       % simulated time [s]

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

figure('Name', 'DC motor servo, load torque and sensor noise', 'Color', 'w', 'Position', [100 60 900 820]);
subplot(4,1,1); plot(t, yA*180/pi, 'b', t, yB*180/pi, 'r--', 'LineWidth', 1.2); grid on
ylabel('\theta [deg]'); legend('C_A', 'C_B', 'Location', 'best'); title('Output y (r = 0)')
subplot(4,1,2); plot(t, uA, 'b', t, uB, 'r--', 'LineWidth', 1); hold on
yline(uLim, 'k:'); grid on; ylabel('v [V]'); title('Plant input u (limits dotted)')
subplot(4,1,3); plot(t, d, 'k', 'LineWidth', 1.2); grid on; ylabel('d [V]'); xlabel('time [s]')
title('Disturbance d (the plant sees u + d)')
subplot(4,2,7); localMag({feedback(G, CA), feedback(G, CB)}, 'S_G = G/(1+CG): d \rightarrow y')
subplot(4,2,8); localMag({feedback(CA, G), feedback(CB, G)}, 'S_C = C/(1+CG): n \rightarrow u')
fprintf('rms(y):  A %.4g   B %.4g   [%s]\n', sqrt(mean(yA.^2))*180/pi, sqrt(mean(yB.^2))*180/pi, 'deg');
fprintf('rms(u):  A %.4g   B %.4g\n', sqrt(mean(uA.^2)), sqrt(mean(uB.^2)));

%% Local functions
function dx = plant(x, u)
% x = [theta; omega], u = voltage + load (as an equivalent voltage)
K = 1.53; tau = 0.0248;
dx = [x(2); (K*u - x(2))/tau];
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
