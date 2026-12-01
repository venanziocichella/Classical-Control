%% Antenna azimuth drive - Bode design: lead-lag compensator
% A field-controlled DC motor turns an antenna in azimuth. The input is the
% field voltage v_f and the output is the azimuth angle theta. The field
% winding has time constant tau_f = L_f/R_f = 0.5 s, the motor and antenna
% have mechanical time constant tau_m = J/b = 1 s, and the gain is 1
% rad/(V s). This is Example "Antenna azimuth drive: lead-lag compensation"
% of Chapter 8.
%
% Specifications: static velocity error constant K_v = 10 1/s, phase margin
% of at least 45 deg, gain margin of at least 10 dB. We use a lead-lag
% compensator
%
% $$C(s) = K_c\frac{T_1s+1}{\alpha T_1s+1}\frac{T_2s+1}{\beta T_2s+1}, \qquad 0 < \alpha < 1 < \beta$$

clear all
close all

Km = 1; tauM = 1; tauF = 0.5;
s = tf('s');

G = Km/(s*(tauM*s + 1)*(tauF*s + 1));     % = 1/(s(s+1)(0.5s+1))
%% Step 1: gain for the steady state specification
% $$K_v = \lim_{s\to 0} s C(s) G(s) = K_c$$

Kv = 10;
Kc = Kv
%% Step 2: margins of the uncompensated system Kc*G
% GM about -10.5 dB, PM about -28 deg: the closed loop is unstable. A lead
% alone would need more than 80 deg, a lag alone would make the loop very
% slow, so we use both.

margin(Kc*G);
[GM0, PM0, wphi0, wg0] = margin(Kc*G)
%% Step 3: lag portion
% Put the new phase crossover at the frequency where the phase of Kc*G is
% -180 deg (about 1.41 rad/s); the lag zero is a decade below (T2 = 7.6923),
% beta = 9.

beta = 9; T2 = 7.6923;
Clag = (T2*s + 1)/(beta*T2*s + 1);
%% Step 4: lead portion
% Phase lead needed at the new crossover: about 54.4 deg -> alpha = 0.1.
% w_m is where |Kc Clag G| = -10 dB, about 1.5 rad/s.

alpha = 0.1;
wm = fzero(@(w) 20*log10(abs(evalfr(Kc*Clag*G, 1j*w))) + 10*log10(1/alpha), [0.5 5])
T1 = 1/(wm*sqrt(alpha))                  % about 2.1082 with wm = 1.5
T1 = 2.1082;
Clead = (T1*s + 1)/(alpha*T1*s + 1);
%% Step 5: validate
% C(s) = 10 (2.1082 s + 1)/(0.2108 s + 1) (7.6923 s + 1)/(69.2308 s + 1)
% GM about 11.6 dB, PM about 45.6 deg at 1.55 rad/s.

C = Kc*Clead*Clag;
margin(C*G);
[GM, PM, wphi, wg] = margin(C*G)
%%
% Compare the Bode plots of Kc*G and C*G

bode(Kc*G, C*G); grid on
legend('K_c G(s)', 'C(s) G(s)');
%%
% and the closed-loop step response (the slow tail comes from the lag pole)

step(feedback(C*G, 1), 30);
