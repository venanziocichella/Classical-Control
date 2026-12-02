%% Antenna azimuth drive - Root Locus Control Design
% A field-controlled DC motor turns an antenna in azimuth. The input is the
% field voltage v_f and the output is the azimuth angle theta. Field time
% constant tau_f = 0.5 s, mechanical time constant tau_m = 1 s, gain 1
% rad/(V s) (the antenna drive of the Chapter 8 lead-lag example).

clear all
close all

Km = 1; tauM = 1; tauF = 0.5;
s = tf('s');

G = Km/(s*(tauM*s + 1)*(tauF*s + 1));    % = 1/(s(s+1)(0.5s+1)) = 2/(s(s+1)(s+2))
%% Root locus of C(s) = K
% Open-loop poles at 0, -1, -2, no zeros: three asymptotes at 60, 180 and
% -60 deg, centroid at -1. The breakaway point between 0 and -1 is at
% s = -0.42, and the locus crosses the imaginary axis at s = +-j sqrt(2)
% for K = 3.

rlocus(G); grid on
%% P controller for a damping ratio of about 0.5
% K = 0.5 puts the dominant poles at about -0.34 +- 0.56j (zeta about 0.5).

K = 0.5;
C = K;
pole(feedback(C*G, 1))
step(feedback(C*G, 1), 30);
%%
% A P controller gives K_v = K = 0.5 1/s. The Chapter 8 lead-lag design
% reaches K_v = 10 1/s with a 45 deg phase margin.
