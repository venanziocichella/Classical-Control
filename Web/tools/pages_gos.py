"""Page definitions of the Gang of Six demos (Chapter 11): two controllers on
the same plant, with the same input disturbance and the same sensor noise.

Each page loads ../engine.js and ../gos.js and calls GangSim.run(). The plant,
its linear model and the animation are those of the Bode pages
(pages_control.py); the presets are the designs of Chapters 8 and 11.
"""

GOS_PAGES = {}

# ---------------------------------------------------------------- DC motor
GOS_PAGES['dc-motor'] = dict(
    title='DC Motor: Disturbance and Noise', h1='DC motor servo: disturbance and noise',
    lead='Two controllers hold the same motor shaft against the same load torque and the same sensor noise. Lead, lag, integral action or a roll-off pole: compare what reaches the shaft and what reaches the amplifier.',
    matlab='Gang of Six/DC Motor/GOS_DCM_Compare.m',
    js=r"""
// DC motor from Chapter 1 with L_a = 0, as on the Bode page.
const K = 1.53, tau = 0.0248;                     // [rad/(V s)], [s]
const targets = [90, -90, 180, 0, 45, -135].map(a => a * Math.PI / 180);
GangSim.run({
  plant: (x, u) => [x[1], (K * u - x[1]) / tau],  // x = [theta, omega], u = voltage + load (equivalent voltage)
  x0: [0, 0], y: x => x[0],
  r: t => targets[Math.floor(t / 2) % targets.length],
  uLim: [-10, 10], uLabel: 'v [V]',
  G: { num: [K], den: [tau, 1, 0],
       text: 'G(s) = K/(s(τs + 1)), K = 1.53 rad/(V s), τ = 0.0248 s. Input: armature voltage v (±10 V). Output: shaft angle θ.' },
  yLabel: 'θ [deg]', yScale: 180 / Math.PI,
  presets: [
    { name: 'Lead (Ch. 8): Kv = 100, PM 53.7°', C: '65.4*(0.0211*s+1)/(0.00844*s+1)' },
    { name: 'Lag (Ch. 11): Kv = 100, PM 51.4°', C: '65.4*(0.357*s+1)/(1.05*s+1)' },
    { name: 'Lead + integral action', C: '65.4*(0.0211*s+1)/(0.00844*s+1)*(s+7.5)/s' },
    { name: 'Lead + roll-off pole at 1500 rad/s', C: '65.4*(0.0211*s+1)/(0.00844*s+1)/(s/1500+1)' },
    { name: 'Gain only, Kc = 65.4 (PM 35.1°)', C: '65.4' },
  ], A0: 0, B0: 1,
  dist: { unit: 'V', max: 5, step: 0.1, value: 2, period: 4, wMin: 0.1, wMax: 1000, w0: 10, kick: 5,
          text: 'A load torque on the shaft, written as the armature voltage that would produce it: the motor sees v + d. Load steps switch it on and off.' },
  noise: { max: 5, step: 0.1, unit: '°' },
  wRange: [0.01, 1e4],
  sceneLabel: 'motor shaft seen from the front',
  bounds: [-1.5, 1.5, -1.3, 1.3],
  drawScene(g, s) {
    const c = s.colors, th = s.x[0];
    g.circle(0, 0, 1.15, c.panel, c.metal, 2);
    for (let a = 0; a < 360; a += 30) {
      const q = a * Math.PI / 180;
      g.line([[1.03 * Math.cos(q), 1.03 * Math.sin(q)], [1.15 * Math.cos(q), 1.15 * Math.sin(q)]], c.metal, 1.5);
    }
    g.line([[0, 0], [1.1 * Math.cos(s.r), 1.1 * Math.sin(s.r)]], c.ref, 3, [8, 6]);
    const ca = Math.cos(th), sa = Math.sin(th), R = (px, py) => [px * ca - py * sa, px * sa + py * ca];
    g.poly([R(0, -0.07), R(1, -0.07), R(1, 0.07), R(0, 0.07)], c.part, c.fg);
    g.circle(0, 0, 0.2, c.fg);
    if (Math.abs(s.d) > 1e-6) {   // curved arrow: direction of the load torque
      const dir = Math.sign(s.d), pts = [];
      for (let k = 0; k <= 15; k++) { const a = th + dir * (0.3 + 0.9 * k / 15); pts.push([0.6 * Math.cos(a), 0.6 * Math.sin(a)]); }
      const a2 = th + dir * 1.3;
      g.line(pts, c.alert, 5);
      g.arrow(pts[14][0], pts[14][1], 0.6 * Math.cos(a2), 0.6 * Math.sin(a2), c.alert, 5);
    }
  }
});
""")

# ---------------------------------------------------------------- Mass spring damper
GOS_PAGES['mass-spring-damper'] = dict(
    title='Mass-Spring-Damper: Disturbance and Noise', h1='Mass-spring-damper: disturbance and noise',
    lead='Two controllers hold the same mass against the same external force and the same sensor noise. Gain, lag or PI: compare the position error and the force they ask for.',
    matlab='Gang of Six/Mass Spring Damper/GOS_MSD_Compare.m',
    js=r"""
// Mass-spring-damper, same values as the Bode page.
const m = 1, b = 8.8, k = 40;   // [kg], [N s/m], [N/m]
const targets = [0.6, -0.4, 1, 0, -0.8, 0.3];
GangSim.run({
  plant: (x, u) => [x[1], (u - b * x[1] - k * x[0]) / m],
  x0: [0, 0], y: x => x[0],
  r: t => targets[Math.floor(t / 4) % targets.length],
  uLim: [-300, 300], uLabel: 'u [N]',
  G: { num: [1], den: [m, b, k],
       text: 'G(s) = 1/(m s² + b s + k), m = 1 kg, b = 8.8 N s/m, k = 40 N/m. Input: force u (±300 N). Output: position x.' },
  yLabel: 'position [m]', yScale: 1,
  presets: [
    { name: 'Lag (Ch. 8): Kp = 19, PM 50.7°', C: '760*(s+1)/(7.14*s+1)' },
    { name: 'PI (lag with β → ∞), PM 49.9°', C: '106.4*(s+1)/s' },
    { name: 'Gain only, Kc = 760 (PM 18.6°)', C: '760' },
    { name: 'PI with a faster zero, PM 43.9°', C: '106.4*(s+2)/s' },
  ], A0: 0, B0: 1,
  dist: { unit: 'N', max: 60, step: 1, value: 30, period: 8, wMin: 0.1, wMax: 1000, w0: 3, kick: 60,
          text: 'An external force on the mass (a push, a load, a preloaded spring): the mass sees u + d.' },
  noise: { max: 0.05, step: 0.001, digits: 3, unit: ' m' },
  wRange: [0.01, 1e4],
  window: 16,
  sceneLabel: 'mass, spring and damper',
  bounds: [-2.1, 1.9, -0.6, 1.0],
  drawScene(g, s) {
    const c = s.colors, xw = -2, wB = 0.4, hB = 0.7, xl = s.x[0] - wB / 2;
    g.rect(-2.1, -0.25, 0.1, 1, c.metal);
    g.line([[xw, -0.25], [1.9, -0.25]], c.metal, 2);
    for (let xt = -1.5; xt <= 1.5001; xt += 0.5) { g.line([[xt, -0.25], [xt, -0.3]], c.muted, 1); g.text(String(+xt.toFixed(1)), xt, -0.4, { size: 11, color: c.muted }); }
    g.line([[s.r, -0.25], [s.r, 0.65]], c.ref, 2.5, [8, 6]);
    g.line(g.zigzag(xw, xl, 0.3, 0.08, 12), c.fg, 2);
    const gap = xl - xw, yd = 0.05, hc = 0.07, c0 = xw + 0.15 * gap, c1 = xw + 0.6 * gap, pp = xw + 0.45 * gap;
    g.line([[xw, yd], [c0, yd]], c.fg, 2);
    g.line([[c1, yd + hc], [c0, yd + hc], [c0, yd - hc], [c1, yd - hc]], c.fg, 2);
    g.line([[pp, yd - 0.8 * hc], [pp, yd + 0.8 * hc]], c.fg, 2);
    g.line([[pp, yd], [xl, yd]], c.fg, 2);
    g.rect(xl, -0.25, wB, hB, c.part, c.fg);
    if (Math.abs(s.d) > 1e-6) g.arrow(s.x[0] - Math.sign(s.d) * 0.55, 0.1, s.x[0] - Math.sign(s.d) * 0.25, 0.1, c.alert, 4);
  }
});
""")

# ---------------------------------------------------------------- Pendulum
GOS_PAGES['pendulum'] = dict(
    title='Pendulum: Disturbance and Noise', h1='Damped pendulum: disturbance and noise',
    lead='Two controllers hold the same pendulum against the same push and the same sensor noise. Lead only, lead-lag or lead with a PI: compare the angle error and the input they ask for.',
    matlab='Gang of Six/Pendulum/GOS_PEN_Compare.m',
    js=r"""
// Damped pendulum from Chapter 1 (nonlinear: sin(theta)), as on the Bode page.
const k = 1, g0 = 9.8, L = 1;   // damping [1/s], gravity [m/s^2], length [m]
const targets = [30, -30, 60, 0, -45, 15].map(a => a * Math.PI / 180);
GangSim.run({
  plant: (x, u) => [x[1], u - k * x[1] - g0 / L * Math.sin(x[0])],
  x0: [0, 0], y: x => x[0],
  linear: { plant: (x, u) => [x[1], u - k * x[1] - g0 / L * x[0]] },   // sin(theta) = theta
  r: t => targets[Math.floor(t / 4) % targets.length],
  uLim: [-50, 50], uLabel: 'u',
  G: { num: [1], den: [1, k, g0 / L],
       text: 'G(s) = 1/(s² + k s + g/L), k = 1 1/s, g/L = 9.8 1/s² (linearized hanging down). Input u (±50). Output: angle θ, 0 = hanging.' },
  yLabel: 'θ [deg]', yScale: 180 / Math.PI,
  presets: [
    { name: 'Lead-lag (Ch. 8): Kp = 20, PM 46.2°', C: '196*(0.268*s+1)/(0.0537*s+1)*(1.667*s+1)/(12.15*s+1)' },
    { name: 'Lead only (Ch. 8): PM 53.2°, ωg = 23.7', C: '196*(0.119*s+1)/(0.0151*s+1)' },
    { name: 'Lead + PI (lag with β → ∞), PM 45.6°', C: '16.13*(0.268*s+1)/(0.0537*s+1)*(1.667*s+1)/s' },
    { name: 'Lead + faster PI (zero at 1 rad/s), PM 43.0°', C: '25*(0.268*s+1)/(0.0537*s+1)*(s+1)/s' },
  ], A0: 1, B0: 0,
  dist: { unit: '1/s²', max: 20, step: 0.5, value: 10, period: 16, wMin: 0.1, wMax: 1000, w0: 3, kick: 20,
          text: 'A torque on the pendulum (wind, a push), divided by its inertia, in the same units as u: the pendulum sees u + d.' },
  noise: { max: 5, step: 0.1, unit: '°' },
  wRange: [0.01, 1e4],
  window: 16,
  sceneLabel: 'pendulum hanging from a pivot',
  bounds: [-1.4, 1.4, -1.3, 0.35],
  drawScene(g, s) {
    const c = s.colors, th = s.x[0], bx = L * Math.sin(th), by = -L * Math.cos(th);
    g.rect(-0.3, 0, 0.6, 0.1, c.metal);
    g.line([[0, 0], [1.2 * Math.sin(s.r), -1.2 * Math.cos(s.r)]], c.ref, 2.5, [8, 6]);
    g.line([[0, 0], [bx, by]], c.fg, 6);
    g.circle(bx, by, 0.08, c.part);
    g.circle(0, 0, 0.04, c.metal);
    if (Math.abs(s.d) > 1e-6) g.arrow(bx - Math.sign(s.d) * 0.4, by, bx - Math.sign(s.d) * 0.1, by, c.alert, 4);
  }
});
""")
