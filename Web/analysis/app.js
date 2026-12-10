/* app.js - pages of the control analysis tool:
 *   Laplace domain > Open-loop analysis | Closed-loop analysis
 *   State space domain
 */
(function () {
  'use strict';
  const M = window.LabMath, F = window.LabFigures, { fmt, fmtC, C } = M;

  // ------------------------------------------------------------------ helpers
  function el(tag, attrs = {}, kids = []) {
    const e = document.createElement(tag);
    for (const k in attrs) {
      const v = attrs[k];
      if (v === undefined || v === null || v === false) continue;
      if (k === 'text') e.textContent = v;
      else if (k === 'html') e.innerHTML = v;
      else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
      else e.setAttribute(k, v === true ? '' : v);
    }
    for (const c of [].concat(kids)) if (c !== null && c !== undefined && c !== false) e.append(c);
    return e;
  }
  const debounce = (f, ms) => { let h; return (...a) => { clearTimeout(h); h = setTimeout(() => f(...a), ms); }; };
  function fracEl(num, den, v = 's') {
    const n = M.polyString(num, v), d = M.polyString(den, v);
    if (M.strip(den).length === 1 && Math.abs(M.strip(den)[0] - 1) < 1e-15) return el('span', { class: 'cs-poly', text: n });
    return el('span', { class: 'cs-frac' }, [el('span', { class: 'cs-num', text: n }), el('span', { class: 'cs-den', text: d })]);
  }
  function zpkText(G) {
    const { zeros: zs, poles: ps } = M.tfRoots(G);
    const k = M.strip(G.num)[0] / M.strip(G.den)[0];
    const fac = rs => {
      const out = [];
      for (const r of rs) {
        if (r[1] < 0) continue;
        if (r[1] > 0) { out.push(`(s² ${r[0] > 0 ? '−' : '+'} ${fmt(Math.abs(2 * r[0])).replace('−', '')}s + ${fmt(r[0] * r[0] + r[1] * r[1])})`.replace(' + 0s', '').replace(' − 0s', '')); continue; }
        out.push(r[0] === 0 ? 's' : `(s ${r[0] > 0 ? '−' : '+'} ${fmt(Math.abs(r[0]))})`);
      }
      return out;
    };
    const group = list => { const c = {}; list.forEach(x => { c[x] = (c[x] || 0) + 1; }); return Object.entries(c).map(([x, n]) => n > 1 ? x + M.sup(n) : x).join(''); };
    const nz = group(fac(zs)), dp = group(fac(ps));
    return { k, num: nz, den: dp };
  }
  function rootsList(rs) {
    const shown = rs.filter(r => r[1] >= 0);
    if (!shown.length) return 'none';
    return shown.map(r => (r[1] > 0 ? fmt(r[0]) + ' ± ' + fmt(r[1]) + 'j' : fmt(r[0]))).join(',  ');
  }
  function badge(rs) {
    const maxRe = Math.max(-Infinity, ...rs.map(r => r[0]));
    const tol = 1e-9 * Math.max(1, ...rs.map(C.abs));
    const s = rs.length === 0 || maxRe < -tol ? ['stable', 'ok'] : maxRe <= tol ? ['marginally stable', 'warn'] : ['unstable', 'bad'];
    return el('span', { class: 'cs-badge ' + s[1], text: s[0] });
  }
  function check(label, checked, onchange, title) {
    const i = el('input', { type: 'checkbox' });
    i.checked = !!checked;
    i.addEventListener('change', () => onchange(i.checked));
    return el('label', { class: 'an-check', title }, [i, ' ' + label]);
  }
  function numInput(value, onchange, attrs = {}) {
    const i = el('input', Object.assign({ class: 'cs-input an-num', type: 'text', inputmode: 'decimal', value: String(value), spellcheck: 'false' }, attrs));
    i.addEventListener('change', () => onchange(i.value));
    return i;
  }
  const readNum = (s, def) => { const v = Number(String(s).replace('−', '-')); return Number.isFinite(v) ? v : def; };

  // transfer-function input with live preview
  function tfField(label, init, onChange, opts = {}) {
    const input = el('input', { class: 'cs-input', type: 'text', spellcheck: 'false', autocomplete: 'off', 'aria-label': label });
    input.value = init;
    const err = el('div', { class: 'cs-err', role: 'alert', hidden: true });
    const show = el('div', { class: 'cs-tf an-tfshow' });
    const self = { G: null, input };
    function parse(fire) {
      try {
        const G = M.parseTF(input.value);
        if (M.isZeroPoly(G.num) && !opts.allowZero) throw new Error('The transfer function is zero.');
        self.G = G;
        err.hidden = true;
        input.classList.remove('an-bad');
        show.replaceChildren(el('span', { class: 'cs-lhs', text: label + ' =' }), fracEl(G.num, G.den));
        if (fire) onChange(G);
      } catch (e) {
        err.textContent = e.message;
        err.hidden = false;
        input.classList.add('an-bad');
      }
    }
    const live = debounce(() => parse(true), 350);
    input.addEventListener('input', live);
    input.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); parse(true); } });
    self.set = (str, fire = true) => { input.value = str; parse(fire); };
    self.root = el('div', { class: 'an-tf' }, [
      el('label', { class: 'cs-cform an-cform' }, [el('span', { class: 'cs-lhs', text: label + ' =' }), input]),
      err, show]);
    parse(false);
    return self;
  }

  // ------------------------------------------------------------- open loop
  const OL_EXAMPLES = [
    ['1/(s*(s+1)*(s+2))', 'Type 1, third order'],
    ['1.53/(s*(0.0248*s+1))', 'DC motor (Ch. 8)'],
    ['49/(s^2+1.4*s+49)', 'Second order, ζ = 0.1, ωn = 7'],
    ['1/((s-1)*(s+5)*(s+10))', 'Unstable pole (root locus demo)'],
    ['(s+2)/(s*(s+1)*(s+10))', 'Pole-zero, type 1'],
    ['10*(s+1)/(s^2*(s+10))', 'Type 2'],
    ['(1-s)/((s+1)*(s+2))', 'Non-minimum phase zero (Ch. 12)'],
    ['1/(s^2+1)', 'Undamped (poles on the jω axis)'],
  ];
  function openLoop(root) {
    const pz = F.pzMap('Pole-zero map (s-plane)', 'pole_zero_map');
    const rl = F.rootLocus((K) => { kIn.value = K === null ? '' : fmt(K, 5).replace('−', '-'); rlInfo(); });
    const bd = F.bodePlot(), ny = F.nyquistPlot();
    const resp = {
      impulse: F.timePlot('Impulse response', 'impulse_response'),
      step: F.timePlot('Step response', 'step_response'),
      ramp: F.timePlot('Ramp response', 'ramp_response'),
      sin: F.timePlot('Sinusoidal response', 'sin_response'),
    };
    const state = { show: { rl: true, bode: true, nyq: false, impulse: false, step: true, ramp: false, sin: false }, tf: null, w: 1, A: 1, stepChar: true };
    let G = null;

    // --- panel
    const tf = tfField('G(s)', OL_EXAMPLES[0][0], g => { G = g; update(); });
    const exSel = el('select', { class: 'cs-select', 'aria-label': 'Examples' }, [el('option', { value: '', text: 'Examples…' })].concat(
      OL_EXAMPLES.map(([v, t]) => el('option', { value: v, text: t + ':  ' + v }))));
    exSel.addEventListener('change', () => { if (exSel.value) tf.set(exSel.value); exSel.value = ''; });
    const facts = el('div', { class: 'an-facts' });
    const figs = el('div', { class: 'an-figs' });
    const tfInput = el('input', { class: 'cs-input an-num', type: 'text', placeholder: 'auto' });
    tfInput.addEventListener('change', () => { state.tf = readNum(tfInput.value, null) > 0 ? readNum(tfInput.value, null) : null; updateResponses(); });
    const wIn = numInput(state.w, v => { state.w = Math.max(1e-6, readNum(v, 1)); updateResponses(); });
    const AIn = numInput(state.A, v => { state.A = readNum(v, 1); updateResponses(); });
    const kIn = el('input', { class: 'cs-input an-num', type: 'text', placeholder: 'click the locus' });
    kIn.addEventListener('change', () => { const K = readNum(kIn.value, NaN); rl.spec.setK(Number.isFinite(K) && K >= 0 ? K : NaN); rl.render(); rlInfo(); });

    const box = (k, label) => check(label, state.show[k], v => { state.show[k] = v; layout(); });
    const panel = el('aside', { class: 'cs-panel an-panel' }, [
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Open-loop transfer function' }), tf.root, exSel,
        el('p', { class: 'cs-note', text: 'Numbers, s, + − * / ^ and parentheses, e.g. 10*(s+2)/(s*(s+5)^2). 2s and (s+1)(s+2) work too. The plots update as you type.' }), facts]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Analysis' }),
        el('div', { class: 'an-checks' }, [box('rl', 'Root locus'), box('bode', 'Bode plot'), box('nyq', 'Nyquist plot')]),
        el('p', { class: 'cs-note', text: 'Root locus and Nyquist plot assume the negative-feedback loop 1 + K G(s) = 0 (K = 1 for Nyquist and the margins).' })]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Response' }),
        el('div', { class: 'an-checks' }, [box('impulse', 'Impulse'), box('step', 'Step'), box('ramp', 'Ramp'), box('sin', 'Sinusoid')]),
        el('div', { class: 'an-params' }, [
          el('label', {}, ['Amplitude A ', AIn]), el('label', {}, ['Sinusoid ω (rad/s) ', wIn]), el('label', {}, ['Final time (s) ', tfInput])]),
        el('p', { class: 'cs-note', text: 'Open-loop responses of y = G(s) u. Inputs: A δ(t), A·1(t), A t, A sin(ωt).' })]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Using the plots' }),
        el('p', { class: 'cs-note', text: 'Click a curve for its values (shift-click keeps the previous marks). Drag to pan. Click a plot, then scroll to zoom (shift-scroll: vertical only on Bode and time plots). Double-click resets the view. Download… saves the figure as PNG, JPEG, PDF, EPS or SVG.' })]),
    ]);
    // per-figure options
    rl.tools.append(
      check('Asymptotes', true, v => { rl.spec.opts.asymptotes = v; rl.render(); }),
      check('ζ grid', false, v => { rl.spec.opts.grid = v; rl.render(); }),
      el('label', { class: 'an-check' }, ['K = ', kIn]));
    bd.tools.append(
      check('Margins & crossovers', false, v => { bd.spec.opts.margins = v; bd.render(); bdInfo(); }),
      check('Asymptotes', false, v => { bd.spec.opts.asymptotes = v; bd.render(); }));
    ny.tools.append(
      check('Margins & unit circle', false, v => { ny.spec.opts.margins = v; ny.render(); }),
      check('ω < 0 branch', true, v => { ny.spec.opts.mirror = v; ny.render(); }));
    resp.step.tools.append(check('Characteristics', true, v => { state.stepChar = v; updateResponses(); }, 'Peak, rise time, settling time, steady state (MATLAB stepinfo)'));

    root.append(el('div', { class: 'an-grid' }, [panel, figs]));

    function layout() {
      const order = [pz, state.show.rl && rl, state.show.bode && bd, state.show.nyq && ny,
        state.show.impulse && resp.impulse, state.show.step && resp.step, state.show.ramp && resp.ramp, state.show.sin && resp.sin].filter(Boolean);
      figs.replaceChildren(...order.map(f => f.root));
      order.forEach(f => f.render());
    }
    function update() {
      if (!G) return;
      const { zeros: zs, poles: ps } = M.tfRoots(G);
      // facts
      const z = zpkText(G), { KB, type } = M.bodeGain(G), dc = M.dcGain(G);
      const cl = M.roots(M.clPoly(G, 1, -1));
      facts.replaceChildren(
        el('div', { class: 'cs-tf' }, [el('span', { class: 'cs-lhs', text: 'zpk:' }),
          el('span', { class: 'cs-poly', text: fmt(z.k) + (z.num ? ' ' + z.num : '') }), el('span', { text: '/' }), el('span', { class: 'cs-poly', text: z.den || '1' })]),
        el('dl', { class: 'an-dl' }, [
          el('dt', { text: 'Poles' }), el('dd', { text: rootsList(ps) }),
          el('dt', { text: 'Zeros' }), el('dd', { text: rootsList(zs) }),
          el('dt', { text: 'Open loop' }), el('dd', {}, [badge(ps), ` order ${ps.length}, type ${type}, relative degree ${M.relDeg(G)}`]),
          el('dt', { text: 'DC gain' }), el('dd', { text: Number.isFinite(dc) ? fmt(dc) : '∞ (pole at s = 0)' + `; Bode gain ${fmt(KB)}` }),
          el('dt', { text: 'Closed loop' }), el('dd', {}, [badge(cl), ' 1 + G(s) = 0: ' + rootsList(cl)]),
        ]));
      pz.spec.set({ poles: ps, zeros: zs, title: 'Pole-zero map of G(s)' });
      pz.render();
      try { rl.spec.set(G); } catch (e) { console.error(e); }
      kIn.value = '';
      rlInfo();
      bd.spec.set(G); bdInfo();
      ny.spec.set(G); nyInfo();
      layout();
      updateResponses();
    }
    function rlInfo() {
      const s = rl.spec;
      if (!G || !s.stable) return;
      const r = M.rlocus(G);
      const parts = [];
      if (r.asym) parts.push(`Asymptotes: centroid σa = ${fmt(r.asym.sigma)}, angles ${r.asym.angles.map(a => fmt(a, 4) + '°').join(', ')}`);
      if (r.breaks.length) parts.push('Breakaway / break-in: ' + r.breaks.map(b => `s = ${fmtC(b.s)} (K = ${fmt(b.K)})`).join(';  '));
      if (r.crossings.length) parts.push('jω-axis crossings: ' + r.crossings.map(c => `ω = ${fmt(c.w)} rad/s at K = ${fmt(c.K)}`).join(';  '));
      const st = s.stable.map(([a, b]) => (b === Infinity ? `K > ${fmt(a)}` : a === 0 ? `0 < K < ${fmt(b)}` : `${fmt(a)} < K < ${fmt(b)}`));
      parts.push('Closed loop stable for ' + (st.length ? st.join(' and ') : 'no K > 0'));
      rl.info.replaceChildren(...parts.map(p => el('div', { text: p })));
    }
    function bdInfo() {
      const mg = bd.spec.margins;
      if (!mg) return;
      const rows = [];
      rows.push(el('div', { text: mg.GM ? `Gain margin ${fmt(mg.GM.gmdB, 4)} dB (×${fmt(mg.GM.gm, 4)}) at the phase crossover ωpc = ${fmt(mg.GM.w)} rad/s` : 'Gain margin: ∞ (the phase never crosses −180°)' }));
      rows.push(el('div', { text: mg.PM ? `Phase margin ${fmt(mg.PM.pm, 4)}° at the gain crossover ωgc = ${fmt(mg.PM.w)} rad/s` : 'Phase margin: ∞ (|G| never crosses 0 dB)' }));
      if (mg.gms.length > 1 || mg.pms.length > 1)
        rows.push(el('div', { class: 'cs-note', text: 'All crossovers: ' + mg.pms.map(p => `PM ${fmt(p.pm, 4)}° at ${fmt(p.w)}`).concat(mg.gms.map(g => `GM ${fmt(g.gmdB, 4)} dB at ${fmt(g.w)}`)).join(';  ') }));
      const P = M.rhpCount(M.roots(G.den));
      if (P) rows.push(el('div', { class: 'cs-note', text: `G(s) has ${P} pole(s) in the right half plane: the margins alone do not decide stability; use the Nyquist criterion.` }));
      bd.info.replaceChildren(...rows);
    }
    function nyInfo() {
      const c = ny.spec.count;
      if (!c) return;
      const stable = c.Z === 0 && c.onAxis === 0;
      const rows = [
        el('div', {}, [el('strong', { text: 'Nyquist criterion  Z = N + P:  ' }), `P = ${c.P} open-loop pole(s) in the RHP, N = ${c.N} clockwise encirclement(s) of −1, so Z = ${c.Z} closed-loop pole(s) in the RHP: `, badge(c.cl)]),
      ];
      if (c.onAxis) rows.push(el('div', { class: 'cs-note', text: 'The closed loop has poles on the jω axis: the curve passes through −1.' }));
      if (c.jw) rows.push(el('div', { class: 'cs-note', text: 'G(s) has poles on the jω axis: the contour goes around them on small semicircles, which map to the dotted arcs at infinity (clockwise, 180° per pole).' }));
      if (Number.isFinite(c.dmin)) rows.push(el('div', { class: 'cs-note', text: `Closest approach to −1: ${fmt(c.dmin, 4)} at ω = ${fmt(c.wmin)} rad/s (the stability margin, 1/max|S(jω)|).` }));
      ny.info.replaceChildren(...rows);
    }
    function updateResponses() {
      if (!G) return;
      const { poles: ps } = M.tfRoots(G);
      const any = ['impulse', 'step', 'ramp', 'sin'].some(k => state.show[k]);
      if (!any && !resp.step.root.isConnected) return;
      const T = state.tf || M.autoHorizon(ps, state.show.sin ? state.w : 0);
      tfInput.placeholder = 'auto ' + fmt(T);
      const t = M.timeGrid(T), A = state.A, w = state.w;
      const mk = (R, input) => {   // y = G R via the impulse response of G(s) R(s)
        const GR = { num: M.pmul(G.num, R.num), den: M.pmul(G.den, R.den) };
        const s = M.simulate(GR, t, null, 'impulse');
        return s;
      };
      const notes = (fig, list) => { fig.info.replaceChildren(...list.map(n => el('div', { class: 'cs-note', text: n }))); };
      // impulse
      const yi = mk({ num: [A], den: [1] });
      resp.impulse.spec.set({ series: [{ t, y: yi.y, color: 'c1', label: 'y(t)' }], ylabel: 'y(t)', title: `Impulse response, u = ${fmt(A)} δ(t)` });
      notes(resp.impulse, yi.notes);
      // step
      const ys = mk({ num: [A], den: [1, 0] });
      const yfin = A * M.dcGain(G), stable = ps.every(p => p[0] < -1e-9 * Math.max(1, C.abs(p)));
      const info = stable && Number.isFinite(yfin) ? M.stepinfo(t, ys.y, yfin) : null;
      resp.step.spec.set({
        series: [{ t, y: t.map(() => A), color: 'c3', label: 'u(t)', dash: [6, 4], width: 1.5 }, { t, y: ys.y, color: 'c1', label: 'y(t)' }],
        ylabel: 'y(t)', title: `Step response, u = ${fmt(A)}·1(t)`,
        extras: state.stepChar && info ? (P, pal, ax) => {
          P.line(ax.x, ax.Y(info.final), ax.x + ax.w, ax.Y(info.final), { stroke: pal.muted, width: 1, dash: [4, 4] });
          if (info.overshoot > 0.05) { P.line(ax.X(info.peakTime), ax.Y(info.peakValue), ax.X(info.peakTime), ax.y + ax.h, { stroke: pal.c2, width: 1, dash: [2, 3] }); P.circle(ax.X(info.peakTime), ax.Y(info.peakValue), 4, { fill: pal.c2 }); }
          if (Number.isFinite(info.settlingTime)) { P.line(ax.X(info.settlingTime), ax.y, ax.X(info.settlingTime), ax.y + ax.h, { stroke: pal.c4, width: 1, dash: [2, 3] }); P.circle(ax.X(info.settlingTime), ax.Y(ys.y[Math.round(info.settlingTime / T * (t.length - 1))]), 4, { fill: pal.c4 }); }
          if (Number.isFinite(info.t90)) { P.circle(ax.X(info.t10), ax.Y(info.final * 0.1 + ys.y[0] * 0.9), 3.5, { fill: pal.c3 }); P.circle(ax.X(info.t90), ax.Y(info.final * 0.9 + ys.y[0] * 0.1), 3.5, { fill: pal.c3 }); }
        } : null,
      });
      notes(resp.step, (info ? [`Steady state ${fmt(info.final)},  overshoot ${fmt(info.overshoot, 3)} % (peak ${fmt(info.peakValue)} at t = ${fmt(info.peakTime)} s),  rise time (10–90 %) ${fmt(info.riseTime)} s,  settling time (2 %) ${fmt(info.settlingTime)} s.`]
        : [stable ? '' : 'G(s) is not asymptotically stable: no steady state, no step characteristics.']).concat(ys.notes).filter(Boolean));
      // ramp
      const yr = mk({ num: [A], den: [1, 0, 0] });
      resp.ramp.spec.set({ series: [{ t, y: t.map(x => A * x), color: 'c3', label: 'u(t)', dash: [6, 4], width: 1.5 }, { t, y: yr.y, color: 'c1', label: 'y(t)' }], ylabel: 'y(t)', title: `Ramp response, u = ${fmt(A)} t` });
      notes(resp.ramp, yr.notes);
      // sinusoid
      const ysn = mk({ num: [A * w], den: [1, 0, w * w] });
      const Gw = M.freqresp(G, w);
      resp.sin.spec.set({ series: [{ t, y: t.map(x => A * Math.sin(w * x)), color: 'c3', label: 'u(t)', dash: [6, 4], width: 1.5 }, { t, y: ysn.y, color: 'c1', label: 'y(t)' }], ylabel: 'y(t)', title: `Sinusoidal response, u = ${fmt(A)} sin(${fmt(w)} t)` });
      notes(resp.sin, [`|G(j${fmt(w)})| = ${fmt(C.abs(Gw), 4)} (${fmt(20 * Math.log10(C.abs(Gw)), 4)} dB), ∠G(j${fmt(w)}) = ${fmt(C.arg(Gw) * 180 / Math.PI, 4)}°: if G(s) is stable, y(t) → ${fmt(A * C.abs(Gw), 4)} sin(${fmt(w)} t ${C.arg(Gw) < 0 ? '−' : '+'} ${fmt(Math.abs(C.arg(Gw)), 4)}).`].concat(ysn.notes));
      Object.values(resp).forEach(f => f.render());
    }
    G = tf.G;
    return { setG(str) { tf.set(str); }, start() { update(); }, figs: { pz, rl, bd, ny, resp }, get G() { return G; } };
  }

  // -------------------------------------------------------------- closed loop
  // diagrams: sign -1 negative, +1 positive; H: sensor in the feedback path; dn: disturbance + noise
  const DIAGRAMS = [
    { id: 'neg', name: 'Negative feedback', sign: -1, H: false, dn: false, eq: 'Y/R = CG / (1 + CG)' },
    { id: 'pos', name: 'Positive feedback', sign: +1, H: false, dn: false, eq: 'Y/R = CG / (1 − CG)' },
    { id: 'negH', name: 'Negative feedback, sensor H(s)', sign: -1, H: true, dn: false, eq: 'Y/R = CG / (1 + CGH)' },
    { id: 'posH', name: 'Positive feedback, H(s) in the feedback path', sign: +1, H: true, dn: false, eq: 'Y/R = CG / (1 − CGH)' },
    { id: 'dn', name: 'Disturbance d and noise n', sign: -1, H: false, dn: true, eq: 'Y = T F R + G S D − T N' },
  ];
  // SVG block diagram
  function diagramSVG(d, small) {
    const W = d.dn ? 640 : 560, H = d.H ? 170 : 150;
    const s = [];
    const box = (x, y, t) => s.push(`<rect x="${x - 26}" y="${y - 17}" width="52" height="34" rx="3" class="bx"/><text x="${x}" y="${y + 5}" class="bt">${t}</text>`);
    const arrow = (pts, lab) => {
      s.push(`<polyline points="${pts.map(p => p.join(',')).join(' ')}" class="ln" marker-end="url(#ah)"/>`);
      if (lab) s.push(`<text x="${lab[0]}" y="${lab[1]}" class="lb">${lab[2]}</text>`);
    };
    const sum = (x, y, signs) => {
      s.push(`<circle cx="${x}" cy="${y}" r="10" class="bx"/>`);
      for (const [dx, dy, t] of signs) s.push(`<text x="${x + dx}" y="${y + dy}" class="sg">${t}</text>`);
    };
    const yM = 60, fb = d.sign < 0 ? '−' : '+';
    if (!d.dn) {
      sum(90, yM, [[-22, -8, '+'], [8, 28, fb]]);
      arrow([[20, yM], [78, yM]], [30, yM - 8, 'r']);
      arrow([[100, yM], [170, yM]], [130, yM - 8, 'e']);
      box(196, yM, 'C(s)');
      arrow([[222, yM], [300, yM]], [258, yM - 8, 'u']);
      box(326, yM, 'G(s)');
      arrow([[352, yM], [500, yM]], [470, yM - 8, 'y']);
      if (d.H) {
        box(326, 130, 'H(s)');
        arrow([[420, yM], [420, 130], [354, 130]]);
        arrow([[298, 130], [90, 130], [90, yM + 12]]);
      } else {
        arrow([[420, yM], [420, 118], [90, 118], [90, yM + 12]]);
      }
    } else {
      arrow([[14, yM], [56, yM]], [22, yM - 8, 'r']);
      box(82, yM, 'F(s)');
      sum(160, yM, [[-22, -8, '+'], [8, 28, '−']]);
      arrow([[108, yM], [148, yM]]);
      arrow([[170, yM], [222, yM]], [190, yM - 8, 'e']);
      box(248, yM, 'C(s)');
      arrow([[274, yM], [328, yM]], [296, yM - 8, 'u']);
      sum(340, yM, [[-22, -8, '+'], [8, -16, '+']]);
      arrow([[340, 12], [340, yM - 12]], [348, 22, 'd']);
      arrow([[350, yM], [404, yM]]);
      box(430, yM, 'G(s)');
      arrow([[456, yM], [600, yM]], [585, yM - 8, 'y']);
      sum(520, 120, [[14, -8, '+'], [8, 28, '+']]);
      arrow([[520, yM], [520, 108]]);
      arrow([[600, 120], [532, 120]], [585, 112, 'n']);
      arrow([[508, 120], [160, 120], [160, yM + 12]]);
    }
    return `<svg class="an-bd" viewBox="0 0 ${W} ${H}" ${small ? 'width="100%"' : ''} role="img" aria-label="${d.name}">
<defs><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" class="ah"/></marker></defs>
${s.join('\n')}</svg>`;
  }

  const SIGNALS = [['step', 'Step A·1(t)'], ['impulse', 'Impulse A δ(t)'], ['ramp', 'Ramp A t'], ['sin', 'Sinusoid A sin(ωt)'], ['noise', 'White noise, σ = A'],
    ['zero', 'Zero'], ['ft', 'Custom f(t)'], ['fs', 'Custom F(s)']];
  function signalField(name, init) {
    const st = Object.assign({ kind: 'step', A: 1, w: 1, ft: 'sin(2*t) + 0.5*step(t-3)', fs: '1/(s*(s+1))' }, init);
    const sel = el('select', { class: 'cs-select', 'aria-label': name + ' signal' }, SIGNALS.map(([v, t]) => el('option', { value: v, text: t })));
    sel.value = st.kind;
    const A = numInput(st.A, v => { st.A = readNum(v, 1); self.onchange(); });
    const w = numInput(st.w, v => { st.w = Math.max(1e-9, readNum(v, 1)); self.onchange(); });
    const txt = el('input', { class: 'cs-input', type: 'text', spellcheck: 'false' });
    const err = el('div', { class: 'cs-err', hidden: true });
    const lA = el('label', {}, ['A ', A]), lw = el('label', {}, ['ω ', w]);
    const self = { st, onchange: () => {} };
    function vis() {
      const k = st.kind;
      lA.hidden = k === 'zero' || k === 'ft' || k === 'fs';
      lw.hidden = k !== 'sin';
      txt.hidden = !(k === 'ft' || k === 'fs');
      txt.value = k === 'ft' ? st.ft : st.fs;
      txt.placeholder = k === 'ft' ? 'function of t, e.g. sin(2t)*exp(-t)' : 'function of s, e.g. 1/(s*(s+1))';
      err.hidden = true;
    }
    sel.addEventListener('change', () => { st.kind = sel.value; vis(); self.onchange(); });
    txt.addEventListener('change', () => { if (st.kind === 'ft') st.ft = txt.value; else st.fs = txt.value; self.onchange(); });
    txt.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); txt.dispatchEvent(new Event('change')); } });
    self.root = el('div', { class: 'an-sig' }, [el('div', { class: 'an-sigrow' }, [el('span', { class: 'cs-lhs', text: name + ' :' }), sel]),
      el('div', { class: 'an-params' }, [lA, lw]), txt, err]);
    self.error = m => { err.textContent = m; err.hidden = !m; };
    vis();
    // {s: rational R(s)} or {f: samples-function} ; null for zero
    self.value = () => {
      const k = st.kind, a = st.A;
      if (k === 'zero') return null;
      if (k === 'impulse') return { s: { num: [a], den: [1] }, label: `${fmt(a)} δ(t)`, impulse: a };
      if (k === 'step') return { s: { num: [a], den: [1, 0] }, label: `${fmt(a)}·1(t)` };
      if (k === 'ramp') return { s: { num: [a], den: [1, 0, 0] }, label: `${fmt(a)} t` };
      if (k === 'sin') return { s: { num: [a * st.w], den: [1, 0, st.w * st.w] }, label: `${fmt(a)} sin(${fmt(st.w)} t)`, w: st.w };
      if (k === 'noise') return { noise: a, label: `white noise σ = ${fmt(a)}` };
      if (k === 'ft') return { f: M.parseTimeFn(st.ft), label: st.ft };
      if (k === 'fs') { const R = M.parseTF(st.fs); return { s: R, label: `L⁻¹{${st.fs}}`, improper: M.relDeg(R) <= 0 }; }
    };
    return self;
  }
  function rng(seed) {   // mulberry32 + Box-Muller
    let a = seed >>> 0;
    const u = () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
    return () => Math.sqrt(-2 * Math.log(u() + 1e-300)) * Math.cos(2 * Math.PI * u());
  }

  function closedLoop(root, toOpenLoop) {
    let dg = DIAGRAMS[0];
    const st = { tf: null, seed: 1 };
    const fC = tfField('C(s)', '10*(s+1)/(s+10)', () => run());
    const fG = tfField('G(s)', '1/(s*(s+2))', () => run());
    const fH = tfField('H(s)', '5/(s+5)', () => run());
    const fF = tfField('F(s)', '1', () => run());
    const sR = signalField('r', { kind: 'step' }), sD = signalField('d', { kind: 'zero' }), sN = signalField('n', { kind: 'zero', A: 0.05 });
    [sR, sD, sN].forEach(s => { s.onchange = () => run(); });
    const tIn = el('input', { class: 'cs-input an-num', type: 'text', placeholder: 'auto' });
    tIn.addEventListener('change', () => { const v = readNum(tIn.value, null); st.tf = v > 0 ? v : null; run(); });
    const newNoise = el('button', { type: 'button', class: 'cs-btn an-small', text: 'New noise' });
    newNoise.addEventListener('click', () => { st.seed++; run(); });

    const choose = el('div', { class: 'an-diagrams', role: 'radiogroup', 'aria-label': 'Block diagram' });
    DIAGRAMS.forEach(d => {
      const b = el('button', { type: 'button', class: 'an-dgbtn', role: 'radio', 'aria-checked': String(d === dg), html: diagramSVG(d, true) + `<span>${d.name}</span>` });
      b.addEventListener('click', () => { dg = d; choose.querySelectorAll('.an-dgbtn').forEach(x => x.setAttribute('aria-checked', 'false')); b.setAttribute('aria-checked', 'true'); vis(); run(); });
      choose.append(b);
    });
    const big = el('div', { class: 'an-bigdiagram' });
    const summary = el('div', { class: 'an-summary' });
    const toOL = el('button', { type: 'button', class: 'cs-btn', text: 'Analyze the loop L(s) in Open-loop analysis' });
    const secH = el('div', {}, [fH.root]), secF = el('div', {}, [fF.root]);
    const sigD = el('div', {}, [sD.root]), sigN = el('div', {}, [sN.root]);
    const panel = el('aside', { class: 'cs-panel an-panel' }, [
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Block diagram' }), choose]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Transfer functions' }), fC.root, fG.root, secH, secF,
        el('p', { class: 'cs-note', text: 'Typed as in Open-loop analysis; plots update as you type.' })]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Inputs' }), sR.root, sigD, sigN,
        el('div', { class: 'an-params' }, [el('label', {}, ['Final time (s) ', tIn]), newNoise]),
        el('p', { class: 'cs-note', text: 'Custom f(t): numbers, t, + − * / ^, sin cos exp sqrt abs step(t−a) ramp(t) square(ωt), pi. Custom F(s): a Laplace transform, e.g. 2/(s+1) is 2e^{−t}.' })]),
    ]);
    const figR = F.timePlot('Inputs', 'cl_inputs', 230), figE = F.timePlot('Error e(t)', 'cl_error', 230),
      figU = F.timePlot('Control input u(t)', 'cl_control', 230), figY = F.timePlot('Output y(t)', 'cl_output', 280);
    const figP = F.pzMap('Closed-loop poles', 'cl_poles');
    const plots = el('div', { class: 'an-figs an-figs2' }, [figY.root, figE.root, figU.root, figR.root]);
    toOL.addEventListener('click', () => {
      try {
        const L = loopTF();
        toOpenLoop(L.str);
      } catch (e) { /* inputs invalid */ }
    });
    root.append(el('div', { class: 'an-grid' }, [panel, el('div', { class: 'an-figs' }, [
      el('section', { class: 'an-card an-dcard' }, [big, summary, el('div', { class: 'cs-row' }, [toOL])]), plots, figP.root])]));

    function vis() {
      secH.hidden = !dg.H; secF.hidden = !dg.dn; sigD.hidden = !dg.dn; sigN.hidden = !dg.dn; newNoise.hidden = false;
      big.innerHTML = diagramSVG(dg, false);
    }
    const polyStr = p => '(' + M.strip(p).map(v => String(+v.toPrecision(12))).reduce((acc, c, k, arr) => {
      const e = arr.length - 1 - k; const term = (Math.abs(c) === 1 && e ? (c < 0 ? '-' : '') : c) + (e ? (Math.abs(c) === 1 ? '' : '*') + 's' + (e > 1 ? '^' + e : '') : '');
      return acc + (k && c >= 0 ? '+' : '') + term;
    }, '') + ')';
    function loopTF() {
      const Cc = fC.G, Gg = fG.G, Hh = dg.H ? fH.G : { num: [1], den: [1] };
      let num = M.pmul(M.pmul(Cc.num, Gg.num), Hh.num), den = M.pmul(M.pmul(Cc.den, Gg.den), Hh.den);
      if (dg.sign > 0) num = M.pscale(num, -1);   // positive feedback: 1 - CGH = 1 + (-CGH)
      return { num, den, str: polyStr(num) + '/' + polyStr(den) };
    }
    function run() {
      if (!fC.G || !fG.G || (dg.H && !fH.G) || (dg.dn && !fF.G)) return;
      const Cc = fC.G, Gg = fG.G, Hh = dg.H ? fH.G : { num: [1], den: [1] }, Ff = dg.dn ? fF.G : { num: [1], den: [1] };
      const mul = (...ps) => ps.reduce((a, b) => M.pmul(a, b), [1]);
      const NcNg = mul(Cc.num, Gg.num), DcDg = mul(Cc.den, Gg.den);
      // characteristic polynomial
      const Delta = M.padd(mul(DcDg, Hh.den), M.pscale(mul(NcNg, Hh.num), -dg.sign));
      if (M.isZeroPoly(Delta)) { summary.replaceChildren(el('div', { class: 'cs-err', text: 'The loop is ill-posed: 1 ∓ C G H is identically zero.' })); return; }
      const T = (num, extra = { num: [1], den: [1] }) => M.simplifyTF({ num: M.pmul(num, extra.num), den: M.pmul(Delta, extra.den) });
      // transfer functions from each input to e, u, y
      const tr = {};
      if (!dg.dn) {
        tr.r = { y: T(mul(NcNg, Hh.den)), e: T(mul(DcDg, Hh.den)), u: T(mul(Cc.num, Gg.den, Hh.den)) };
      } else {
        tr.r = { y: T(NcNg, Ff), e: T(DcDg, Ff), u: T(mul(Cc.num, Gg.den), Ff) };
        tr.d = { y: T(mul(Gg.num, Cc.den)), e: T(M.pscale(mul(Gg.num, Cc.den), -1)), u: T(M.pscale(NcNg, -1)) };
        tr.n = { y: T(M.pscale(NcNg, -1)), e: T(M.pscale(DcDg, -1)), u: T(M.pscale(mul(Cc.num, Gg.den), -1)) };
      }
      const clp = M.roots(Delta).concat(dg.dn && M.degree(Ff.den) > 0 ? M.roots(Ff.den) : []);
      // inputs
      const sigs = { r: sR, d: sD, n: sN }, vals = {};
      for (const k of Object.keys(tr)) {
        try { vals[k] = sigs[k].value(); sigs[k].error(''); } catch (e) { sigs[k].error(e.message); return; }
      }
      const wf = Math.max(0, ...Object.values(vals).filter(Boolean).map(v => v.w || 0));
      const Tf = st.tf || M.autoHorizon(clp, wf);
      tIn.placeholder = 'auto ' + fmt(Tf);
      const t = M.timeGrid(Tf), N = t.length;
      const out = { y: new Array(N).fill(0), e: new Array(N).fill(0), u: new Array(N).fill(0) };
      const notes = new Set(), sigPlots = [], impulses = [];
      const rand = rng(1234 + st.seed * 7919);
      Object.keys(tr).forEach((k, ki) => {
        const v = vals[k];
        if (!v) { sigPlots.push({ k, y: new Array(N).fill(0) }); return; }
        let samples = null;
        if (v.noise !== undefined) samples = t.map(() => v.noise * rand());
        else if (v.f) samples = t.map(x => v.f(x));
        if (samples && samples.some(x => !Number.isFinite(x))) { sigs[k].error('f(t) is not finite somewhere on [0, ' + fmt(Tf) + '].'); samples = samples.map(x => (Number.isFinite(x) ? x : 0)); }
        // the input itself
        let sy;
        if (samples) sy = samples;
        else {
          const r = M.simulate(v.s, t, null, 'impulse');
          sy = r.y;
          if (r.impulseArea) impulses.push({ label: `${k}: ${fmt(r.impulseArea)} δ(t)`, color: ['c3', 'c2', 'c4'][ki], k: ki });
        }
        sigPlots.push({ k, y: sy, label: v.label });
        for (const z of ['y', 'e', 'u']) {
          let res;
          if (samples) res = M.simulate(tr[k][z], t, samples, v.noise !== undefined ? 'zoh' : 'foh');
          else res = M.simulate({ num: M.pmul(tr[k][z].num, v.s.num), den: M.pmul(tr[k][z].den, v.s.den) }, t, null, 'impulse');
          res.notes.forEach(n => notes.add(`${z} from ${k}: ${n}`));
          for (let i = 0; i < N; i++) out[z][i] += res.y[i];
        }
      });
      const rPlot = sigPlots.find(p => p.k === 'r');
      const colorOf = { r: 'c3', d: 'c2', n: 'c4' };
      figR.spec.set({ series: sigPlots.filter(p => p.k === 'r' || vals[p.k]).map(p => ({ t, y: p.y, color: colorOf[p.k], label: p.k + '(t)', width: 1.6 })), ylabel: dg.dn ? 'r, d, n' : 'r(t)', title: dg.dn ? 'Inputs r(t), d(t), n(t)' : 'Reference r(t)', impulses });
      figE.spec.set({ series: [{ t, y: out.e, color: 'c2', label: 'e(t)' }], ylabel: 'e(t)', title: 'Error e(t)' });
      figU.spec.set({ series: [{ t, y: out.u, color: 'c4', label: 'u(t)' }], ylabel: 'u(t)', title: dg.dn ? 'Control input u(t) (controller output)' : 'Control input u(t)' });
      figY.spec.set({ series: [{ t, y: rPlot.y, color: 'c3', label: 'r(t)', dash: [6, 4], width: 1.5 }, { t, y: out.y, color: 'c1', label: 'y(t)' }], ylabel: 'y(t)', title: 'Output y(t)' });
      [figR, figE, figU, figY].forEach(f => f.render());
      figY.info.replaceChildren(...[...notes].map(n => el('div', { class: 'cs-note', text: n })));
      figP.spec.set({ poles: clp, zeros: tr.r.y.num.length > 1 ? M.roots(tr.r.y.num) : [], title: 'Closed-loop poles and zeros of Y/R' });
      figP.render();
      // summary
      const Ty = tr.r.y;
      const dc = M.dcGain(Ty);
      const stable = clp.every(p => p[0] < -1e-9 * Math.max(1, C.abs(p)));
      const ess = stable && vals.r && vals.r.s && !dg.dn ? finalValue(tr.r.e, vals.r.s) : null;
      summary.replaceChildren(
        el('div', { class: 'cs-tf' }, [el('span', { class: 'cs-lhs', text: 'Y(s)/R(s) =' }), fracEl(Ty.num, Ty.den)]),
        el('dl', { class: 'an-dl' }, [
          el('dt', { text: 'Closed loop' }), el('dd', {}, [badge(clp), ' poles: ' + rootsList(clp)]),
          el('dt', { text: 'Characteristic' }), el('dd', { text: M.polyString(Delta) + ' = 0' }),
          el('dt', { text: 'DC gain Y/R' }), el('dd', { text: Number.isFinite(dc) ? fmt(dc) : '∞' }),
        ].concat(ess !== null ? [el('dt', { text: 'Steady-state e' }), el('dd', { text: ess })] : [])));
    }
    // final value theorem for E(s) = T_e(s) R(s)
    function finalValue(Te, R) {
      const E = { num: M.pmul(Te.num, R.num), den: M.pmul(Te.den, R.den) };
      const sE = M.simplifyTF({ num: M.pmul(E.num, [1, 0]), den: E.den });
      const v = M.dcGain(sE);
      const rs = M.roots(sE.den);
      if (rs.some(r => r[0] >= -1e-9 * Math.max(1, C.abs(r)) && C.abs(r) > 1e-12)) return 'no limit (the input does not settle)';
      return Number.isFinite(v) ? fmt(v) + ' (final value theorem)' : '∞ (grows without bound)';
    }
    vis();
    return { start: run };
  }

  // -------------------------------------------------------------- state space
  function stateSpace(root, toOpenLoop) {
    const ta = (v, label, rows = 3) => { const t = el('textarea', { class: 'cs-input an-mat', rows, spellcheck: 'false', 'aria-label': label }); t.value = v; return t; };
    const A = ta('[0 1; -2 -3]', 'A'), B = ta('[0; 1]', 'B', 2), Cm = ta('[1 0]', 'C', 1), D = ta('0', 'D', 1), X0 = ta('[1; 0]', 'x0', 2);
    const err = el('div', { class: 'cs-err', hidden: true });
    const facts = el('div', { class: 'an-facts' });
    const sel = el('select', { class: 'cs-select' }, [['none', 'No input (free response from x0)'], ['step', 'Step u = 1(t)'], ['impulse', 'Impulse u = δ(t)'], ['ramp', 'Ramp u = t'], ['sin', 'Sinusoid u = sin(ωt)']].map(([v, t]) => el('option', { value: v, text: t })));
    sel.value = 'step';
    const wIn = numInput(1, () => run());
    const tIn = el('input', { class: 'cs-input an-num', type: 'text', placeholder: 'auto' });
    const toOL = el('button', { type: 'button', class: 'cs-btn', text: 'Analyze G(s) in the Laplace domain' });
    const pz = F.pzMap('Eigenvalues of A (poles)', 'ss_eigenvalues');
    const fx = F.timePlot('States x(t)', 'ss_states', 280), fy = F.timePlot('Output y(t)', 'ss_output', 260);
    const EX = [['Mass-spring-damper m=1, b=3, k=2', '[0 1; -2 -3]', '[0; 1]', '[1 0]', '0', '[1; 0]'],
      ['DC motor (θ, ω), τ = 0.0248 s, K = 1.53', '[0 1; 0 -40.32]', '[0; 61.69]', '[1 0]', '0', '[0; 0]'],
      ['Inverted pendulum (linearized)', '[0 1; 9.81 0]', '[0; 1]', '[1 0]', '0', '[0.1; 0]'],
      ['Undamped oscillator', '[0 1; -4 0]', '[0; 1]', '[1 0]', '0', '[1; 0]']];
    const exSel = el('select', { class: 'cs-select' }, [el('option', { value: '', text: 'Examples…' })].concat(EX.map((e, k) => el('option', { value: k, text: e[0] }))));
    exSel.addEventListener('change', () => { const e = EX[+exSel.value]; if (e) { [A.value, B.value, Cm.value, D.value, X0.value] = e.slice(1); run(); } exSel.value = ''; });
    [A, B, Cm, D, X0].forEach(t => t.addEventListener('input', debounce(run, 400)));
    sel.addEventListener('change', run);
    tIn.addEventListener('change', run);
    const row = (l, t) => el('label', { class: 'an-matrow' }, [el('span', { class: 'cs-lhs', text: l }), t]);
    const panel = el('aside', { class: 'cs-panel an-panel' }, [
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'State-space model' }),
        el('p', { class: 'cs-note', text: 'ẋ = A x + B u,  y = C x + D u  (single input, single output). MATLAB syntax: [0 1; -2 -3].' }),
        row('A =', A), row('B =', B), row('C =', Cm), row('D =', D), row('x(0) =', X0), exSel, err, facts, toOL]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Response' }), sel,
        el('div', { class: 'an-params' }, [el('label', {}, ['ω (rad/s) ', wIn]), el('label', {}, ['Final time (s) ', tIn])])]),
    ]);
    root.append(el('div', { class: 'an-grid' }, [panel, el('div', { class: 'an-figs' }, [pz.root, fx.root, fy.root])]));
    let tfStr = null;
    toOL.addEventListener('click', () => { if (tfStr) toOpenLoop(tfStr); });
    function run() {
      let sys;
      try {
        const a = M.parseMatrix(A.value), b = M.parseMatrix(B.value), c = M.parseMatrix(Cm.value), d = M.parseMatrix(D.value);
        let x0 = M.parseMatrix(X0.value || '0');
        const n = a.length;
        if (!n || a.some(r => r.length !== n)) throw new Error('A must be square.');
        if (b.length !== n || b[0].length !== 1) throw new Error(`B must be ${n} × 1.`);
        if (c.length !== 1 || c[0].length !== n) throw new Error(`C must be 1 × ${n}.`);
        if (d.length !== 1 || d[0].length !== 1) throw new Error('D must be a number.');
        if (x0.length === 1 && x0[0].length === n) x0 = x0[0].map(v => [v]);
        if (x0.length === 1 && x0[0].length === 1 && n > 1 && x0[0][0] === 0) x0 = Array.from({ length: n }, () => [0]);
        if (x0.length !== n) throw new Error(`x(0) must have ${n} entries.`);
        sys = { A: a, B: b, C: c, D: d[0][0], x0: x0.map(r => r[0]) };
        err.hidden = true;
      } catch (e) { err.textContent = e.message; err.hidden = false; return; }
      const n = sys.A.length;
      const ev = M.eig(sys.A);
      const G = M.ss2tf(sys.A, sys.B, sys.C, sys.D);
      // controllability / observability
      const Ctrb = [], Obsv = [];
      let v = sys.B.map(r => r[0]), w = sys.C[0].slice();
      for (let k = 0; k < n; k++) {
        Ctrb.push(v); Obsv.push(w);
        v = sys.A.map(r => r.reduce((s, x, j) => s + x * v[j], 0));
        w = sys.A[0].map((_, j) => w.reduce((s, x, i) => s + x * sys.A[i][j], 0));
      }
      const rc = M.rank(Ctrb), ro = M.rank(Obsv);
      const polyS = p => '(' + M.strip(p).map(x => String(+x.toPrecision(12))).map((c, k, arr) => { const e = arr.length - 1 - k; return (k && +c >= 0 ? '+' : '') + c + (e ? '*s' + (e > 1 ? '^' + e : '') : ''); }).join('') + ')';
      tfStr = polyS(G.num) + '/' + polyS(G.den);
      facts.replaceChildren(
        el('div', { class: 'cs-tf' }, [el('span', { class: 'cs-lhs', text: 'G(s) = C(sI−A)⁻¹B + D =' }), fracEl(G.num, G.den)]),
        el('dl', { class: 'an-dl' }, [
          el('dt', { text: 'Eigenvalues' }), el('dd', {}, [badge(ev), ' ' + rootsList(ev)]),
          el('dt', { text: 'det(sI − A)' }), el('dd', { text: M.polyString(M.charPoly(sys.A)) }),
          el('dt', { text: 'Controllable' }), el('dd', { text: rc === n ? `yes (rank [B AB …] = ${rc})` : `no (rank ${rc} < ${n})` }),
          el('dt', { text: 'Observable' }), el('dd', { text: ro === n ? `yes (rank [C; CA; …] = ${ro})` : `no (rank ${ro} < ${n})` }),
        ]));
      pz.spec.set({ poles: ev, zeros: M.isZeroPoly(G.num) ? [] : M.roots(G.num), title: 'Eigenvalues of A (×) and zeros of G(s) (○)' });
      pz.render();
      const kind = sel.value, wv = Math.max(1e-9, readNum(wIn.value, 1));
      const Tf = readNum(tIn.value, 0) > 0 ? readNum(tIn.value, 0) : M.autoHorizon(ev, kind === 'sin' ? wv : 0);
      tIn.placeholder = 'auto ' + fmt(Tf);
      const t = M.timeGrid(Tf);
      const u = kind === 'none' || kind === 'impulse' ? null : t.map(x => (kind === 'step' ? 1 : kind === 'ramp' ? x : Math.sin(wv * x)));
      const r = M.simulateSS(sys, t, u, sys.x0, kind === 'impulse' ? 'impulse' : 'foh');
      const cols = ['c1', 'c2', 'c3', 'c4', 'c6', 'c5'];
      fx.spec.set({ series: r.X.map((x, i) => ({ t, y: x, color: cols[i % cols.length], label: `x${i + 1}(t)` })), ylabel: 'x(t)', title: 'States x(t)' });
      fy.spec.set({ series: (u ? [{ t, y: u, color: 'c3', label: 'u(t)', dash: [6, 4], width: 1.5 }] : []).concat([{ t, y: r.Y, color: 'c1', label: 'y(t)' }]), ylabel: 'y(t)', title: 'Output y(t)' });
      fx.render(); fy.render();
    }
    return { start: run };
  }

  // -------------------------------------------------------------------- shell
  function start() {
    const app = document.getElementById('app');
    const tabs = (items, onPick, cls) => {
      const bar = el('div', { class: 'an-tabs ' + (cls || ''), role: 'tablist' });
      const btns = items.map(([id, label]) => {
        const b = el('button', { type: 'button', role: 'tab', class: 'an-tab', 'aria-selected': 'false', text: label });
        b.addEventListener('click', () => pick(id));
        bar.append(b);
        return [id, b];
      });
      function pick(id) { btns.forEach(([i, b]) => b.setAttribute('aria-selected', String(i === id))); onPick(id); }
      return { bar, pick };
    };
    const olRoot = el('div', { class: 'an-page' }), clRoot = el('div', { class: 'an-page' }), ssRoot = el('div', { class: 'an-page' });
    const lapRoot = el('div', {});
    const sub = tabs([['ol', 'Open-loop analysis'], ['cl', 'Closed-loop analysis']], id => {
      olRoot.hidden = id !== 'ol'; clRoot.hidden = id !== 'cl';
      if (id === 'cl' && !started.cl) { started.cl = true; cl.start(); }
      setHash(id);
      if (id === 'ol') relayout(olRoot);
    }, 'an-subtabs');
    lapRoot.append(sub.bar, olRoot, clRoot);
    const top = tabs([['lap', 'Laplace domain'], ['ss', 'State space domain']], id => {
      lapRoot.hidden = id !== 'lap'; ssRoot.hidden = id !== 'ss';
      if (id === 'ss') { if (!started.ss) { started.ss = true; ss.start(); } setHash('ss'); }
      else sub.pick(location.hash === '#cl' ? 'cl' : 'ol');
    }, 'an-toptabs');
    app.append(top.bar, lapRoot, ssRoot);
    const started = { cl: false, ss: false };
    const ol = openLoop(olRoot);
    const toOpenLoop = str => { top.pick('lap'); sub.pick('ol'); ol.setG(str); window.scrollTo({ top: 0, behavior: 'smooth' }); };
    const cl = closedLoop(clRoot, toOpenLoop);
    const ss = stateSpace(ssRoot, toOpenLoop);
    function setHash(id) { history.replaceState(null, '', location.pathname + location.search + '#' + id); }
    function relayout(r) { r.querySelectorAll('canvas').forEach(() => {}); }
    // ?G=... presets the open-loop transfer function
    const q = new URLSearchParams(location.search);
    if (q.get('G')) ol.setG(q.get('G').replace(/ /g, '+')); else ol.start();
    const h = location.hash.replace('#', '');
    if (h === 'ss') top.pick('ss'); else { top.pick('lap'); sub.pick(h === 'cl' ? 'cl' : 'ol'); }
    window.LabApp = { ol, cl, ss, top, sub };
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
