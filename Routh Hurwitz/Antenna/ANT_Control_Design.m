%% Antenna azimuth drive - Routh-Hurwitz Control Design
% A field-controlled DC motor turns an antenna in azimuth. The input is the
% field voltage v_f and the output is the azimuth angle theta. Field time
% constant tau_f = 0.5 s, mechanical time constant tau_m = 1 s, gain 1
% rad/(V s) (the antenna drive of the Chapter 8 lead-lag example).

clear all
close all

Km = 1; tauM = 1; tauF = 0.5;
s = tf('s');

G = Km/(s*(tauM*s + 1)*(tauF*s + 1));    % = 1/(s(s+1)(0.5s+1))
%% P controller
% With C(s) = K the characteristic equation is s(s+1)(0.5s+1) + K = 0, i.e.,
%
% $$P(s) = 0.5 s^3 + 1.5 s^2 + s + K$$
%
% Routh table:
%
%   s^3 | 0.5              1
%   s^2 | 1.5              K
%   s^1 | (1.5 - 0.5 K)/1.5  0
%   s^0 | K
%
% The closed loop is stable for 0 < K < 3. At K = 3 two poles sit on the
% imaginary axis at s = +-j sqrt(2) (from 1.5 s^2 + 3 = 0).

K = 1;
C = K;
pole(feedback(C*G, 1))
step(feedback(C*G, 1), 30);
%%
% K = 3 is the stability limit: the response oscillates at sqrt(2) rad/s.

pole(feedback(3*G, 1))
