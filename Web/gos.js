/* gos.js - Gang of Six demos (Chapter 11): two controllers, same plant, same
 * disturbance and same sensor noise, side by side.
 *
 * A page calls GangSim.run(config). Controllers A and B each drive their own
 * copy of the (nonlinear) plant; both copies get the same reference r, the same
 * input disturbance d (added to the plant input, after the saturation) and the
 * same measurement-noise samples n (added to the measured output, 1 kHz).
 * Plots: output y, input u, and the magnitude of one gang-of-six transfer
 * function (S_G = G/(1+CG): d -> y, S_C = C/(1+CG): n -> u, S, T) for A and B.
 *
 * config: G {num, den, text} (descending powers), plant(x, u), x0, y(x),
 *   linear {plant, y?, note?} (optional: adds a Nonlinear / Linear G(s) switch),
 *   yScale, yLabel, uLim, uLabel, r(t) (reference steps), presets [{name, C}],
 *   A0, B0 (preset index of each controller), dist {unit, max, step, value,
 *   digits, period, wMin, wMax, w0, text}, noise {max, step, unit, digits},
 *   drawScene, bounds, sceneLabel, window [s], wRange [rad/s].
 * Needs engine.js (ControlSim helpers). Plain JavaScript, no libraries.
 */
(function () {
  'use strict';
  const CS = window.ControlSim;
  const { el, parseC, tf2ss, roots, tfParts, fmt, setupCanvas, drawWorld, drawTimePlot, colorsNow, niceTicks, isTyping, speedSelect, dpr } = CS;

  const NOISE_TS = 1e-3;   // sensor sample time [s] (1 kHz)
  const NH = 1000;         // samples in the plot window
  const WN = Math.PI / NOISE_TS;   // Nyquist frequency of the sensor [rad/s]

  function gauss() {
    let a = 0;
    while (a === 0) a = Math.random();
    return Math.sqrt(-2 * Math.log(a)) * Math.cos(2 * Math.PI * Math.random());
  }
  function token(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }

  // Complex helpers for the frequency plot. Polynomials in descending powers.
  function cpoly(p, w) {   // p(jw) as [re, im]
    let re = 0, im = 0;
    for (const c of p) { const r2 = -im * w, i2 = re * w; re = r2 + c; im = i2; }
    return [re, im];
  }
  const cmul = (a, b) => [a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0]];
  const cdiv = (a, b) => { const q = b[0] * b[0] + b[1] * b[1]; return [(a[0] * b[0] + a[1] * b[1]) / q, (a[1] * b[0] - a[0] * b[1]) / q]; };
  const cabs = a => Math.hypot(a[0], a[1]);
  function convDesc(a, b) {
    const out = new Array(a.length + b.length - 1).fill(0);
    a.forEach((x, i) => b.forEach((y, j) => { out[i + j] += x * y; }));
    return out;
  }
  function addDesc(a, b) {
    const n = Math.max(a.length, b.length), pa = new Array(n - a.length).fill(0).concat(a), pb = new Array(n - b.length).fill(0).concat(b);
    return pa.map((v, k) => v + pb[k]);
  }

  const FUNCS = {
    SG: { label: '|S_G| = |G/(1+CG)|: disturbance d → output y', f: (C, G) => cdiv(G, [1 + cmul(C, G)[0], cmul(C, G)[1]]) },
    SC: { label: '|S_C| = |C/(1+CG)|: noise n → input u', f: (C, G) => cdiv(C, [1 + cmul(C, G)[0], cmul(C, G)[1]]) },
    S: { label: '|S| = |1/(1+CG)|: sensitivity', f: (C, G) => cdiv([1, 0], [1 + cmul(C, G)[0], cmul(C, G)[1]]) },
    T: { label: '|T| = |CG/(1+CG)|: noise n → output y', f: (C, G) => { const L = cmul(C, G); return cdiv(L, [1 + L[0], L[1]]); } },
    C: { label: '|C|: the controller alone', f: (C) => C },
  };

  // One controller: text box + presets, realization, closed-loop poles.
  function controller(cfg, tag, idx, colorVar, onApply) {
    const self = { tag, colorVar };
    const input = el('input', { class: 'cs-input', type: 'text', spellcheck: 'false', autocomplete: 'off', 'aria-label': 'Controller ' + tag });
    const sel = el('select', { class: 'cs-select', 'aria-label': 'Preset for controller ' + tag,
      onchange: e => { if (e.target.value !== '') { input.value = cfg.presets[+e.target.value].C; apply(); } } },
      [el('option', { value: '', text: 'Presets…' })].concat(cfg.presets.map((p, k) => el('option', { value: k, text: p.name }))));
    const err = el('div', { class: 'cs-err', role: 'alert', hidden: '' });
    const badge = el('span', { class: 'cs-badge' });
    const name = el('p', { class: 'cs-note gs-name' });
    const form = el('form', { class: 'cs-cform', onsubmit: e => { e.preventDefault(); apply(); } }, [
      el('label', { class: 'cs-lhs gs-tag', style: 'color: var(' + colorVar + ')', text: 'C' + tag + '(s) =' }), input,
      el('button', { type: 'submit', class: 'cs-btn cs-primary' }, ['Apply'])]);
    self.section = el('section', { class: 'cs-sec' }, [
      el('h2', {}, ['Controller ' + tag + ' ', badge]), form, err, el('div', { class: 'cs-row cs-mid' }, [sel, name])]);
    function set(str) {
      const c = parseC(str);
      const ss = tf2ss(c.num, c.den);
      const a = convDesc(ss.den, cfg.G.den), b = convDesc(ss.num, cfg.G.num);
      ss.poles = roots(addDesc(a, b));
      ss.cnum = ss.num; ss.cden = ss.den;   // realized C(s) (with the roll-off of an improper C)
      self.ctrl = ss; self.str = str;
      const p = cfg.presets.find(q => q.C.replace(/\s/g, '') === str.replace(/\s/g, ''));
      name.textContent = p ? p.name : 'your controller';
      const maxRe = Math.max(-Infinity, ...ss.poles.map(q => q[0]));
      const stable = ss.poles.length === 0 || maxRe < -1e-9, marginal = !stable && maxRe < 1e-9;
      badge.textContent = stable ? 'stable' : marginal ? 'marginal' : 'unstable';
      badge.className = 'cs-badge ' + (stable ? 'ok' : marginal ? 'warn' : 'bad');
    }
    function apply() {
      try { set(input.value); } catch (e) {
        err.textContent = e.message + ' The previous C' + tag + '(s) is still in use.'; err.hidden = false; return;
      }
      err.hidden = true; sel.value = ''; onApply();
    }
    input.value = cfg.presets[idx].C;
    set(input.value);
    return self;
  }

  function run(cfg) {
    const root = document.getElementById(cfg.mount || 'app');
    const win = cfg.window || 10;
    const dc = cfg.dist, nc = cfg.noise;
    let t = 0, r = 0, d = 0, nz = 0, nzNext = 0, kick = 0, kickUntil = -1;
    let paused = false, speed = 1, dt = 1e-3, refMode = 'zero', dMode = dc.mode0 || 'steps';
    let dAmp = dc.value, dW = dc.w0 || 1, sigma = 0, fKey = 'SG';
    const sims = [{}, {}];
    let hist;

    // ---------- panel
    const ctrls = [controller(cfg, 'A', cfg.A0 ?? 0, '--gs-a', () => { reset(); freq(); }),
                   controller(cfg, 'B', cfg.B0 ?? 1, '--gs-b', () => { reset(); freq(); })];
    const gBox = el('div', { class: 'cs-tf' }, [el('span', { class: 'cs-lhs', text: 'G(s) =' }), fracEl(tfParts(cfg.G.num, cfg.G.den))]);

    const dLbl = el('span', { class: 'fr-val' }), wLbl = el('span', { class: 'fr-val' });
    const dDigits = dc.digits ?? 1;
    const dSl = el('input', { class: 'cs-range', type: 'range', min: 0, max: dc.max, step: dc.step, value: dAmp,
      'aria-label': 'Disturbance amplitude', oninput: () => { dAmp = +dSl.value; showD(); } });
    const lw = [Math.log10(dc.wMin || 0.1), Math.log10(dc.wMax || 100)];
    const wSl = el('input', { class: 'cs-range', type: 'range', min: lw[0], max: lw[1], step: 0.01, value: Math.log10(dW),
      'aria-label': 'Disturbance frequency', oninput: () => { dW = Math.pow(10, +wSl.value); showD(); } });
    const wRow = el('div', { class: 'gs-wrow' }, [wSl, wLbl]);
    const dSel = el('select', { class: 'cs-select', 'aria-label': 'Disturbance type', onchange: e => { dMode = e.target.value; showD(); } },
      [['off', 'Off'], ['steps', 'Load steps (on/off every ' + dc.period / 2 + ' s)'], ['const', 'Constant load'], ['sine', 'Sinusoid']]
        .map(([v, txt]) => el('option', { value: v, text: txt })));
    dSel.value = dMode;
    function showD() {
      dLbl.textContent = 'amplitude ' + (+dAmp).toFixed(dDigits) + ' ' + dc.unit;
      wLbl.textContent = 'ω = ' + fmt(dW) + ' rad/s';
      wRow.hidden = dMode !== 'sine';
    }
    showD();

    const nLbl = el('span', { class: 'fr-val' }), nDigits = nc.digits ?? 1;
    const nSl = el('input', { class: 'cs-range', type: 'range', min: 0, max: nc.max, step: nc.step, value: 0,
      'aria-label': 'Measurement noise standard deviation', oninput: () => setNoise(+nSl.value) });
    function setNoise(v) { sigma = v; nSl.value = String(v); nLbl.textContent = v > 0 ? 'σ = ' + v.toFixed(nDigits) + nc.unit : 'off'; }
    setNoise(nc.value || 0);

    const refSel = el('select', { class: 'cs-select', 'aria-label': 'Reference', onchange: e => { refMode = e.target.value; } },
      [['zero', 'r = 0 (regulation)'], ['steps', 'r: steps']].map(([v, txt]) => el('option', { value: v, text: txt })));
    const btnPause = el('button', { type: 'button', class: 'cs-btn', onclick: () => togglePause() }, ['Pause']);
    const tLbl = el('span', { class: 'cs-time', text: 't = 0.0 s' });

    const panel = el('aside', { class: 'cs-panel' }, [
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Plant' }), gBox, el('p', { class: 'cs-note', text: cfg.G.text })]
        .concat(cfg.linear ? [modelToggle()] : [])),
      ctrls[0].section, ctrls[1].section,
      el('section', { class: 'cs-sec' }, [
        el('h2', { text: 'Disturbance d (plant input)' }), dSel, dSl, el('div', { class: 'cs-row cs-mid' }, [dLbl]), wRow,
        el('div', { class: 'cs-row' }, [el('button', { type: 'button', class: 'cs-btn', onclick: () => doKick(-1) }, ['← Kick']),
                                        el('button', { type: 'button', class: 'cs-btn', onclick: () => doKick(1) }, ['Kick →'])]),
        el('p', { class: 'cs-note', text: dc.text })]),
      el('section', { class: 'cs-sec' }, [
        el('h2', { text: 'Measurement noise n' }), nSl,
        el('div', { class: 'cs-row cs-mid' }, [el('button', { type: 'button', class: 'cs-btn', onclick: () => setNoise(0) }, ['No noise']), nLbl]),
        el('p', { class: 'cs-note', text: 'White sensor noise, 1 kHz, standard deviation σ. Both controllers see the same samples: e = r − (y + n).' })]),
      el('section', { class: 'cs-sec' }, [
        el('h2', { text: 'Run' }), refSel,
        el('div', { class: 'cs-row' }, [el('button', { type: 'button', class: 'cs-btn', onclick: () => reset() }, ['Reset']), btnPause,
          speedSelect([0.25, 0.5, 1, 2, 5, 10], 1, v => { speed = v; dt = 1e-3 * Math.max(1, speed / 2); })]),
        tLbl, el('p', { class: 'cs-note', text: 'Keys: ← / → kick, R reset, Space pause.' })])
    ]);

    // Nonlinear / linear model selector (same buttons as engine.js), shown only
    // when the page gives cfg.linear = { plant(x, u), y?(x), note? }.
    function modelToggle() {
      cfg.model = 'nonlinear';
      const btnN = el('button', { type: 'button', class: 'cs-btn cs-toggle', 'aria-pressed': 'true', onclick: () => set('nonlinear') }, ['Nonlinear (real)']);
      const btnL = el('button', { type: 'button', class: 'cs-btn cs-toggle', 'aria-pressed': 'false', onclick: () => set('linear') }, ['Linear G(s)']);
      function set(m) {
        if (cfg.model === m) return;
        cfg.model = m;
        btnN.setAttribute('aria-pressed', String(m === 'nonlinear'));
        btnL.setAttribute('aria-pressed', String(m === 'linear'));
        reset();
      }
      return el('div', { class: 'cs-model' }, [
        el('div', { class: 'cs-row', role: 'group', 'aria-label': 'Simulated model' }, [btnN, btnL]),
        el('p', { class: 'cs-note', text: cfg.linear.note ||
          'Both loops simulate the real nonlinear system or its linearization G(s). Design C(s) on G(s), then check it on the nonlinear model.' })]);
    }
    const plantOf = () => (cfg.model === 'linear' ? cfg.linear.plant : cfg.plant);
    const outOf = x => (cfg.model === 'linear' && cfg.linear.y ? cfg.linear.y(x) : cfg.y(x));

    // ---------- main area
    const scenes = ctrls.map(c => el('canvas', { class: 'cs-scene gs-scene', 'aria-label': (cfg.sceneLabel || 'animation') + ', controller ' + c.tag }));
    const msgs = ctrls.map(c => el('div', { class: 'cs-msg gs-msg', style: 'color: var(' + c.colorVar + ')' }));
    const plotY = el('canvas', { class: 'cs-plot', 'aria-label': 'outputs vs time' });
    const plotU = el('canvas', { class: 'cs-plot cs-uplot', 'aria-label': 'inputs vs time' });
    const plotD = el('canvas', { class: 'cs-plot gs-dplot', 'aria-label': 'disturbance vs time' });
    const fSel = el('select', { class: 'cs-select', 'aria-label': 'Transfer function', onchange: e => { fKey = e.target.value; freq(); } },
      Object.entries(FUNCS).map(([k, v]) => el('option', { value: k, text: v.label })));
    const plotF = el('canvas', { class: 'gs-fplot', 'aria-label': 'magnitude of a gang-of-six transfer function' });
    const stats = el('div', { class: 'gs-stats' });
    const main = el('div', { class: 'cs-main' }, [
      el('div', { class: 'gs-scenes' }, scenes.map((cv, k) => el('div', { class: 'cs-stage' }, [cv, msgs[k]]))),
      el('div', { class: 'cs-plotwrap' }, [plotY, plotU, plotD]),
      stats,
      el('div', { class: 'cs-plotwrap gs-fwrap' }, [el('div', { class: 'cs-row cs-mid gs-fhead' }, [fSel]), plotF,
        el('p', { class: 'cs-note gs-fnote', text: 'Shaded: sensor-noise band, 100 rad/s to the Nyquist frequency ' + Math.round(WN) + ' rad/s. Vertical line: frequency of the sinusoidal disturbance.' })])
    ]);
    root.append(el('div', { class: 'cs-grid' }, [main, panel]));
    const sctx = scenes.map(setupCanvas), yctx = setupCanvas(plotY), uctx = setupCanvas(plotU), dctx = setupCanvas(plotD), fctx = setupCanvas(plotF);

    // ---------- simulation
    function dist(tt) {
      let v = 0;
      if (dMode === 'steps') { const ph = (tt % dc.period) / dc.period; v = ph >= 0.25 && ph < 0.75 ? dAmp : 0; }
      else if (dMode === 'const') v = dAmp;
      else if (dMode === 'sine') v = dAmp * Math.sin(dW * tt);
      return v + (tt < kickUntil ? kick : 0);
    }
    function deriv(c, x, xc) {
      const k = c.ctrl, e = r - outOf(x) - nz;
      let uc = k.D * e;
      for (let i = 0; i < k.n; i++) uc += k.C[i] * xc[i];
      const us = Math.min(Math.max(uc, cfg.uLim[0]), cfg.uLim[1]);
      const dxc = k.A.map((row, i) => row.reduce((s, a, j) => s + a * xc[j], 0) + k.B[i] * e);
      return [plantOf()(x, us + d), dxc, us];
    }
    const axpy = (v, h, k) => v.map((vi, i) => vi + h * k[i]);
    function stepOne(c, s, h) {
      if (s.dead) return;
      const [k1, c1] = deriv(c, s.x, s.xc);
      const [k2, c2] = deriv(c, axpy(s.x, h / 2, k1), axpy(s.xc, h / 2, c1));
      const [k3, c3] = deriv(c, axpy(s.x, h / 2, k2), axpy(s.xc, h / 2, c2));
      const [k4, c4] = deriv(c, axpy(s.x, h, k3), axpy(s.xc, h, c3));
      s.x = s.x.map((v, i) => v + h / 6 * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]));
      s.xc = s.xc.map((v, i) => v + h / 6 * (c1[i] + 2 * c2[i] + 2 * c3[i] + c4[i]));
      s.u = deriv(c, s.x, s.xc)[2];
      if (!s.x.every(Number.isFinite) || !s.xc.every(Number.isFinite) || (cfg.failed && cfg.failed(s.x))) s.dead = true;
    }
    function step(h) {
      r = refMode === 'steps' ? cfg.r(t) : 0;
      d = dist(t);
      if (sigma > 0) { if (t >= nzNext) { nz = sigma / cfg.yScale * gauss(); nzNext = t + NOISE_TS; } } else nz = 0;
      ctrls.forEach((c, k) => stepOne(c, sims[k], h));
      t += h;
    }
    function reset() {
      t = 0; r = 0; d = 0; nz = 0; nzNext = 0; kick = 0; kickUntil = -1;
      ctrls.forEach((c, k) => { sims[k] = { x: cfg.x0.slice(), xc: new Array(c.ctrl.n).fill(0), u: 0, dead: false }; });
      hist = { t: [], r: [], d: [], y: [[], []], u: [[], []] };
    }
    function doKick(dir) { kick = dir * (dc.kick || dc.max); kickUntil = t + (dc.kickTime || 0.3); }
    function togglePause() { paused = !paused; btnPause.textContent = paused ? 'Resume' : 'Pause'; }
    document.addEventListener('keydown', e => {
      if (isTyping(e)) return;
      if (e.key === 'ArrowLeft') doKick(-1);
      else if (e.key === 'ArrowRight') doKick(1);
      else if (e.key === 'r' || e.key === 'R') reset();
      else if (e.key === ' ') { e.preventDefault(); togglePause(); }
    });

    // ---------- frequency plot (recomputed on controller or function change)
    const wr = cfg.wRange || [0.01, 1e4];
    const NW = 400, W = Array.from({ length: NW }, (_, k) => Math.pow(10, Math.log10(wr[0]) + (Math.log10(wr[1]) - Math.log10(wr[0])) * k / (NW - 1)));
    let fdata = [[], []];
    function freq() {
      fdata = ctrls.map(c => W.map(w => {
        const C = cdiv(cpoly(c.ctrl.cnum, w), cpoly(c.ctrl.cden, w)), G = cdiv(cpoly(cfg.G.num, w), cpoly(cfg.G.den, w));
        return 20 * Math.log10(cabs(FUNCS[fKey].f(C, G)));
      }));
    }
    freq();
    function drawFreq(colors, ca, cb) {
      const cv = plotF, ctx = fctx, Wd = cv.width, Hh = cv.height;
      ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.clearRect(0, 0, Wd, Hh); ctx.scale(dpr(), dpr());
      const w = Wd / dpr(), h = Hh / dpr(), L = 56, Rm = 12, T = 10, B = 30;
      let lo = Infinity, hi = -Infinity;
      fdata.forEach(a => a.forEach(v => { if (Number.isFinite(v)) { lo = Math.min(lo, v); hi = Math.max(hi, v); } }));
      if (!(hi > lo)) { lo = -20; hi = 20; }
      lo = Math.max(lo, hi - 160);
      const pad = 0.08 * (hi - lo); lo -= pad; hi += pad;
      const lx = Math.log10, X = om => L + (lx(om) - lx(wr[0])) / (lx(wr[1]) - lx(wr[0])) * (w - L - Rm), Y = v => T + (hi - v) / (hi - lo) * (h - T - B);
      ctx.fillStyle = colors.unstableBg; ctx.fillRect(X(100), T, X(Math.min(WN, wr[1])) - X(100), h - T - B);
      ctx.font = '11px ' + colors.mono; ctx.fillStyle = colors.muted; ctx.strokeStyle = colors.grid; ctx.lineWidth = 1;
      ctx.textAlign = 'right'; ctx.textBaseline = 'middle';
      niceTicks(lo, hi, 5).forEach(v => { ctx.beginPath(); ctx.moveTo(L, Y(v)); ctx.lineTo(w - Rm, Y(v)); ctx.stroke(); ctx.fillText(fmt(v), L - 6, Y(v)); });
      ctx.textAlign = 'center'; ctx.textBaseline = 'top';
      for (let e = Math.ceil(lx(wr[0])); e <= lx(wr[1]); e++) {
        const xx = X(Math.pow(10, e)); ctx.beginPath(); ctx.moveTo(xx, T); ctx.lineTo(xx, h - B); ctx.stroke();
        ctx.fillText(e >= 0 && e <= 4 ? String(Math.pow(10, e)) : '1e' + e, xx, h - B + 5);
      }
      ctx.textAlign = 'right'; ctx.fillText('ω [rad/s]', w - Rm, h - 13);
      ctx.save(); ctx.translate(12, T + (h - T - B) / 2); ctx.rotate(-Math.PI / 2); ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
      ctx.fillText('magnitude [dB]', 0, 0); ctx.restore();
      ctx.save(); ctx.beginPath(); ctx.rect(L, T, w - L - Rm, h - T - B); ctx.clip();
      if (dMode === 'sine') {
        ctx.strokeStyle = colors.alert; ctx.setLineDash([4, 4]); ctx.beginPath(); ctx.moveTo(X(dW), T); ctx.lineTo(X(dW), h - B); ctx.stroke(); ctx.setLineDash([]);
      }
      [[fdata[1], cb, [7, 4]], [fdata[0], ca, []]].forEach(([a, col, dash]) => {
        ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.setLineDash(dash); ctx.beginPath();
        let pen = false;
        a.forEach((v, k) => { if (!Number.isFinite(v)) { pen = false; return; } pen ? ctx.lineTo(X(W[k]), Y(v)) : ctx.moveTo(X(W[k]), Y(v)); pen = true; });
        ctx.stroke(); ctx.setLineDash([]);
      });
      ctx.restore();
      ctx.font = '12px ' + colors.body; ctx.textBaseline = 'middle'; ctx.textAlign = 'left';
      [['A', ca, []], ['B', cb, [7, 4]]].forEach(([tg, col, dash], k) => {
        const x0 = L + 10 + k * 46;
        ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.setLineDash(dash); ctx.beginPath(); ctx.moveTo(x0, T + 10); ctx.lineTo(x0 + 18, T + 10); ctx.stroke(); ctx.setLineDash([]);
        ctx.fillStyle = colors.muted; ctx.fillText(tg, x0 + 22, T + 10);
      });
    }

    // ---------- statistics over the plot window
    function rms(a) { let s = 0, n = 0; a.forEach(v => { if (Number.isFinite(v)) { s += v * v; n++; } }); return n ? Math.sqrt(s / n) : NaN; }
    function maxAbs(a) { let m = 0; a.forEach(v => { if (Number.isFinite(v)) m = Math.max(m, Math.abs(v)); }); return m; }
    function showStats() {
      const yu = cfg.yLabel.match(/\[(.*)\]/), uu = cfg.uLabel.match(/\[(.*)\]/);
      const yUnit = yu ? ' ' + yu[1] : '', uUnit = uu ? ' ' + uu[1] : '';
      const rows = ctrls.map((c, k) => {
        const e = hist.y[k].map((v, i) => v - hist.r[i]);
        return el('tr', {}, [el('th', { style: 'color: var(' + c.colorVar + ')', text: c.tag }),
          el('td', { text: fmt(rms(e)) + yUnit }), el('td', { text: fmt(maxAbs(e)) + yUnit }),
          el('td', { text: fmt(rms(hist.u[k])) + uUnit }), el('td', { text: sims[k].dead ? 'diverged' : fmt(maxAbs(hist.u[k])) + uUnit })]);
      });
      stats.replaceChildren(el('table', {}, [
        el('caption', { text: 'Last ' + win + ' s of the run' }),
        el('thead', {}, [el('tr', {}, ['', 'rms error r − y', 'max |r − y|', 'rms input u', 'max |u|'].map(s => el('th', { text: s })))]),
        el('tbody', {}, rows)]));
    }

    // ---------- loop
    reset();
    let last = performance.now(), carry = 0, sample = 0, statT = 0;
    function frame(now) {
      const wall = Math.min((now - last) / 1000, 0.05);
      last = now;
      if (!paused) {
        carry += wall * speed;
        while (carry >= dt) {
          step(dt); carry -= dt; sample += dt;
          if (sample >= win / NH) {
            sample = 0;
            hist.t.push(t); hist.r.push(r * cfg.yScale); hist.d.push(d);
            sims.forEach((s, k) => { hist.y[k].push(s.dead ? NaN : outOf(s.x) * cfg.yScale); hist.u[k].push(s.dead ? NaN : s.u); });
            if (hist.t.length > NH) { hist.t.shift(); hist.r.shift(); hist.d.shift(); hist.y.forEach(a => a.shift()); hist.u.forEach(a => a.shift()); }
          }
        }
      } else carry = 0;
      const colors = colorsNow(), ca = token('--gs-a'), cb = token('--gs-b');
      sims.forEach((s, k) => {
        const col = k ? cb : ca;
        const state = { x: s.x, r, d, u: s.u, t, colors: Object.assign({}, colors, { part: col }) };
        const b = typeof cfg.bounds === 'function' ? cfg.bounds(state) : cfg.bounds;
        drawWorld(scenes[k], sctx[k], b, cfg.drawScene, state);
        msgs[k].textContent = s.dead ? 'Controller ' + ctrls[k].tag + ': diverged. Press R.' : 'Controller ' + ctrls[k].tag + (paused ? ' (paused)' : '');
      });
      const t1 = Math.max(win, t), tl = [t1 - win, t1];
      drawTimePlot(plotY, yctx, { tLim: tl, yLabel: cfg.yLabel, traces: [
        { t: hist.t, v: hist.r, color: colors.ref, dash: [6, 4], width: 1.5, label: 'reference r' },
        { t: hist.t, v: hist.y[1], color: cb, width: 2, dash: [7, 4], label: 'y with B' },
        { t: hist.t, v: hist.y[0], color: ca, width: 2, label: 'y with A' }] }, colors);
      const [u0, u1] = cfg.uLim, pad = 0.1 * (u1 - u0);
      drawTimePlot(plotU, uctx, { tLim: tl, yLabel: cfg.uLabel, yLim: [u0 - pad, u1 + 3.5 * pad], traces: [
        { t: hist.t, v: hist.u[1], color: cb, width: 1.2, label: 'u with B' },
        { t: hist.t, v: hist.u[0], color: ca, width: 1.2, label: 'u with A (limits dotted)' }],
        overlay: (ctx, X, Y) => {
          ctx.strokeStyle = colors.muted; ctx.lineWidth = 1; ctx.setLineDash([3, 4]);
          [u0, u1].forEach(v => { ctx.beginPath(); ctx.moveTo(X(tl[0]), Y(v)); ctx.lineTo(X(tl[1]), Y(v)); ctx.stroke(); });
          ctx.setLineDash([]);
        } }, colors);
      const dm = Math.max(dc.max, dc.kick || 0), dp = 0.15 * dm;
      drawTimePlot(plotD, dctx, { tLim: tl, yLabel: 'd [' + dc.unit + ']', yLim: [-dm - dp, dm + 3 * dp], traces: [
        { t: hist.t, v: hist.d, color: colors.alert, width: 1.5, label: 'disturbance d (same for A and B)' }] }, colors);
      drawFreq(colors, ca, cb);
      if (now - statT > 250) { showStats(); statT = now; }
      tLbl.textContent = 't = ' + t.toFixed(1) + ' s';
      requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
  }

  function fracEl(parts) {
    if (!parts.den) return el('span', { class: 'cs-poly', text: parts.num });
    return el('span', { class: 'cs-frac' }, [el('span', { class: 'cs-num', text: parts.num }), el('span', { class: 'cs-den', text: parts.den })]);
  }

  window.GangSim = { run };
})();
