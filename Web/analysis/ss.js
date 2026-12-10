/* ss.js - State space domain of ControlScope (Linear Controls notes, Ch. 12-21).
 * One model (A, B, C, D, x0) shared by four pages:
 *   Model & stability        (Ch. 12, 16)  modes, response, phase portrait, Lyapunov, ZOH
 *   Controllability & observability (Ch. 13-15)  ranks, PBH, Gramians, minimum energy, canonical forms
 *   State feedback & LQR     (Ch. 17-18)  Ackermann, LQR, reference gain, symmetric root locus, Nyquist
 *   Observers & Kalman filter (Ch. 19-21) observer poles or LQE, observer-based control, C_ob(s)
 */
(function () {
  'use strict';
  const M = window.LabMath, S = window.LabSS, F = window.LabFigures, LP = window.LabPlot, { fmt, fmtC, C } = M;

  // book examples (equation / example numbers of the Linear Controls notes)
  const HW = (() => { const Ia = 111.25, c = (75 * 2 / 2 + 5 * 1.5) * 9.8, J = 10.4; return { Ia, c, J }; })();
  const EXAMPLES = [
    { name: 'Upright pendulum (12.6)', A: '[0 1; 9.8 -1]', B: '[0; 1]', C: '[1 0]', D: '0', x0: '[0.3; 0]',
      K: '-4.2±4.285j', L: '-15, -20', Q: 'diag(100, 1)', R: '0.0004', E: '[0; 1]', W: '1', V: '1e-4' },
    { name: 'Mass-spring-damper (12.4)', A: '[0 1; -40 -8.8]', B: '[0; 1]', C: '[1 0]', D: '0', x0: '[0.1; 0]',
      K: '-8±8.16j', L: '-15±10j', Q: 'diag(1e4, 100)', R: '0.04', E: '[0; 1]', W: '0.02', V: '1e-9' },
    { name: 'Hanging pendulum (12.6)', A: '[0 1; -9.8 -1]', B: '[0; 1]', C: '[1 0]', D: '0', x0: '[0.3; 0]',
      K: '-5±5j', L: '-20, -25', Q: 'diag(100, 1)', R: '0.01', E: '[0; 1]', W: '1', V: '1e-4' },
    { name: 'Highwire artist (12.7), body tilt measured', A: `[0 0 1 0; 0 0 0 1; ${+(HW.c / HW.Ia).toPrecision(8)} 0 0 0; 0 0 0 0]`,
      B: `[0; 0; ${+(1 / HW.Ia).toPrecision(8)}; ${+(-1 / HW.J).toPrecision(8)}]`, C: '[1 0 0 0]', D: '0', x0: '[0.05; 0; 0; 0]',
      K: '-3±2j, -2±1j', L: '-12±4j, -8±2j', Q: 'eye(4)', R: '1e-4', E: '[0; 0; 1; 0]', W: '1', V: '1e-4' },
    { name: 'Double integrator', A: '[0 1; 0 0]', B: '[0; 1]', C: '[1 0]', D: '0', x0: '[1; 0]',
      K: '-1±1j', L: '-10, -10', Q: 'diag(1, 0)', R: '1', E: '[0; 1]', W: '1', V: '0.01' },
    { name: 'Twin oscillators, one force (Ch. 13)', A: '[0 1 0 0; -1 -0.2 0 0; 0 0 0 1; 0 0 -1 -0.2]', B: '[0; 1; 0; 1]', C: '[1 0 0 0]', D: '0', x0: '[0.5; 0; 0; 0]',
      K: '-1, -2, -3, -4', L: '-2, -3, -4, -5', Q: 'eye(4)', R: '1', E: '[0; 1; 0; 1]', W: '1', V: '0.01' },
    { name: 'Hidden unstable mode (Ch. 15)', A: '[0 1; 1 0]', B: '[0; 1]', C: '[-1 1]', D: '0', x0: '[0; 0]',
      K: '-2, -3', L: '-4, -5', Q: 'eye(2)', R: '1', E: '[0; 1]', W: '1', V: '0.01' },
    { name: 'Exercise 13.5 (uncontrollable mode)', A: '[-1 1 0; 0 -2 0; 0 0 1]', B: '[0; 1; 0]', C: '[1 0 1]', D: '0', x0: '[1; 0; 0.1]',
      K: '-2, -3, -4', L: '-5, -6, -7', Q: 'eye(3)', R: '1', E: '[0; 1; 0]', W: '1', V: '0.01' },
    { name: 'Exercise 17.2', A: '[1 2; 3 4]', B: '[0; 1]', C: '[1 0]', D: '0', x0: '[0.1; 0]',
      K: '-2, -3', L: '-8, -9', Q: 'eye(2)', R: '1', E: '[0; 1]', W: '1', V: '0.01' },
  ];

  // matrices: MATLAB syntax plus diag(...) and eye(n)
  function parseMat(str) {
    const s = str.trim();
    let m;
    if ((m = /^diag\s*\(\s*\[?([^\])]*)\]?\s*\)$/i.exec(s))) {
      const v = m[1].split(/[\s,;]+/).filter(Boolean).map(x => M.parseTimeFn(x)(0));
      return v.map((x, i) => v.map((_, j) => (i === j ? x : 0)));
    }
    if ((m = /^eye\s*\(\s*(\d+)\s*\)$/i.exec(s))) return M.eye(+m[1]);
    return M.parseMatrix(s);
  }
  // matrix as a small bracketed grid
  function matEl(A, p = 4) {
    const { el } = window.LabUI;
    if (!A.length) return el('span', { text: '[ ]' });
    const g = el('span', { class: 'an-matshow', style: `grid-template-columns: repeat(${A[0].length}, auto)` });
    for (const r of A) for (const v of r) g.append(el('span', { text: fmt(Math.abs(v) < 1e-12 * Math.max(1, ...A.flat().map(Math.abs)) ? 0 : v, p) }));
    return g;
  }
  const vecStr = v => '[' + v.map(x => fmt(x)).join(', ') + ']';
  function tfString(G) {   // text that parseTF reads back
    const ps = p => '(' + M.strip(p).map(x => String(+x.toPrecision(10))).map((c, k, arr) => {
      const e = arr.length - 1 - k; return (k && +c >= 0 ? '+' : '') + c + (e ? '*s' + (e > 1 ? '^' + e : '') : '');
    }).join('') + ')';
    return ps(G.num) + '/' + ps(G.den);
  }

  function mount(root, toOpenLoop) {
    const U = window.LabUI, { el } = U;
    const ex0 = EXAMPLES[0];
    const ta = (v, label, rows) => { const t = el('textarea', { class: 'cs-input an-mat', rows, spellcheck: 'false', 'aria-label': label }); t.value = v; return t; };
    const fA = ta(ex0.A, 'A', 2), fB = ta(ex0.B, 'B', 2), fC = ta(ex0.C, 'C', 1), fD = ta(ex0.D, 'D', 1), fX = ta(ex0.x0, 'x(0)', 1);
    const err = el('div', { class: 'cs-err', role: 'alert', hidden: true });
    const summary = el('div', { class: 'an-facts' });
    const exSel = el('select', { class: 'cs-select', 'aria-label': 'Examples from the notes' }, [el('option', { value: '', text: 'Examples from the notes…' })]
      .concat(EXAMPLES.map((e, k) => el('option', { value: k, text: e.name }))));
    const toLap = el('button', { type: 'button', class: 'cs-btn', text: 'Open G(s) in the Laplace domain' });
    const row = (l, t) => el('label', { class: 'an-matrow' }, [el('span', { class: 'cs-lhs', text: l }), t]);
    const panel = el('aside', { class: 'cs-panel an-panel' }, [
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'State-space model' }),
        el('p', { class: 'cs-note', text: 'ẋ = A x + B u,  y = C x + D u (one input, one output). MATLAB syntax: [0 1; -2 -3]; diag(…) and eye(n) work for Q.' }),
        exSel, row('A =', fA), row('B =', fB), row('C =', fC), row('D =', fD), row('x(0) =', fX), err]),
      el('section', { class: 'cs-sec' }, [el('h2', { text: 'Model' }), summary, toLap]),
    ]);
    const main = el('div', { class: 'an-figs' });
    root.append(el('div', { class: 'an-grid' }, [panel, main]));

    // pages
    const pages = {};
    const tabBar = el('div', { class: 'an-tabs an-subtabs', role: 'tablist' });
    const PAGES = [['model', 'Model & stability'], ['co', 'Controllability & observability'], ['sf', 'State feedback & LQR'], ['ob', 'Observers & Kalman filter']];
    let current = 'model';
    PAGES.forEach(([id, label]) => {
      const b = el('button', { type: 'button', role: 'tab', class: 'an-tab', 'aria-selected': String(id === current), text: label });
      b.addEventListener('click', () => { current = id; tabBar.querySelectorAll('.an-tab').forEach(x => x.setAttribute('aria-selected', String(x === b))); show(); });
      tabBar.append(b);
      pages[id] = el('div', { class: 'an-figs', hidden: id !== current });
    });
    main.append(tabBar, ...Object.values(pages));
    function show() { for (const id in pages) pages[id].hidden = id !== current; refresh(); }

    let sys = null, ex = ex0;
    const design = { K: null, L: null };

    // --------------------------------------------------------------- model
    function readModel() {
      const a = parseMat(fA.value), b = parseMat(fB.value), c = parseMat(fC.value), d = parseMat(fD.value || '0');
      let x0 = parseMat(fX.value || '0');
      const n = a.length;
      if (!n || a.some(r => r.length !== n)) throw new Error('A must be square.');
      if (b.length !== n || b[0].length !== 1) throw new Error(`B must be ${n} × 1 (one input).`);
      if (c.length !== 1 || c[0].length !== n) throw new Error(`C must be 1 × ${n} (one output).`);
      if (d.length !== 1 || d[0].length !== 1) throw new Error('D must be a number.');
      if (x0.length === 1 && x0[0].length === n) x0 = x0[0].map(v => [v]);
      if (x0.length === 1 && x0[0].length === 1 && n > 1 && x0[0][0] === 0) x0 = Array.from({ length: n }, () => [0]);
      if (x0.length !== n) throw new Error(`x(0) must have ${n} entries.`);
      return { A: a, B: b, C: c, D: d[0][0], x0: x0.map(r => r[0]), n };
    }
    function update() {
      try { sys = readModel(); err.hidden = true; } catch (e) { err.textContent = e.message; err.hidden = false; return; }
      sys.ev = M.eig(sys.A);
      sys.G = M.ss2tf(sys.A, sys.B, sys.C, sys.D);
      sys.cls = S.classify(sys.A);
      const { fracEl, badge, rootsList } = U;
      summary.replaceChildren(
        el('div', { class: 'cs-tf' }, [el('span', { class: 'cs-lhs', text: 'G(s) =' }), fracEl(sys.G.num, sys.G.den)]),
        el('dl', { class: 'an-dl' }, [
          el('dt', { text: 'States' }), el('dd', { text: String(sys.n) }),
          el('dt', { text: 'Eigenvalues' }), el('dd', {}, [badge(sys.ev), ' ' + rootsList(sys.ev)]),
          el('dt', { text: 'det(sI − A)' }), el('dd', { text: M.polyString(M.charPoly(sys.A)) }),
        ]));
      Object.values(pageObjs).forEach(p => p.model());
      refresh();
    }
    function refresh() { if (sys) pageObjs[current].run(); }
    [fA, fB, fC, fD, fX].forEach(t => t.addEventListener('input', U.debounce(update, 400)));
    exSel.addEventListener('change', () => {
      const e = EXAMPLES[+exSel.value];
      if (e) { ex = e; fA.value = e.A; fB.value = e.B; fC.value = e.C; fD.value = e.D; fX.value = e.x0; Object.values(pageObjs).forEach(p => p.example && p.example(e)); update(); }
      exSel.value = '';
    });
    toLap.addEventListener('click', () => { if (sys) toOpenLoop(tfString(sys.G)); });

    const card = (title, kids) => el('section', { class: 'an-card an-dcard' }, [el('h3', { class: 'an-ctitle', text: title })].concat(kids));
    const params = kids => el('div', { class: 'an-params' }, kids);
    const label = (t, inp) => el('label', {}, [t + ' ', inp]);
    const txt = (v, w) => { const i = el('input', { class: 'cs-input an-num', type: 'text', spellcheck: 'false' }); i.value = v; if (w) i.style.width = w; return i; };
    const dl = items => el('dl', { class: 'an-dl' }, items.flatMap(([k, v]) => [el('dt', { text: k }), el('dd', {}, [].concat(v))]));
    const cols = ['c1', 'c2', 'c3', 'c4', 'c6', 'c5'];
    const horizon = (ev, given) => (given > 0 ? given : M.autoHorizon(ev));

    // ---------------------------------------------- page 1: model & stability
    const P1 = (() => {
      const sel = el('select', { class: 'cs-select' }, [['none', 'No input: free response from x(0)'], ['step', 'Step u = 1(t)'], ['impulse', 'Impulse u = δ(t)'], ['ramp', 'Ramp u = t'], ['sin', 'Sinusoid u = sin(ωt)']].map(([v, t]) => el('option', { value: v, text: t })));
      sel.value = 'none';
      const w = txt('1'), tf = txt(''), Ts = txt('0.1'), Q = txt('eye(n)', '9em');
      tf.placeholder = 'auto';
      [sel, w, tf, Ts, Q].forEach(i => i.addEventListener('change', () => run()));
      const info = el('div', { class: 'an-facts' }), lyapBox = el('div', { class: 'an-facts' }), zohBox = el('div', { class: 'an-facts' });
      const pz = F.pzMap('Eigenvalues of A', 'ss_eigenvalues');
      const fx = F.timePlot('States x(t)', 'ss_states', 280), fy = F.timePlot('Output y(t)', 'ss_output', 240);
      const pp = phasePortrait();
      pages.model.append(
        card('Response (Ch. 12)', [params([sel, label('ω (rad/s)', w), label('Final time (s)', tf)]), info]),
        pz.root, fx.root, fy.root, pp.root,
        card('Lyapunov equation (Ch. 16)', [params([label('AᵀP + PA = −Q with Q =', Q)]), lyapBox]),
        card('Zero-order-hold discretization (Ch. 12.4)', [params([label('Sample time T (s)', Ts)]), zohBox]));
      function run() {
        const { A, B, n } = sys;
        // modes
        const rows = S.distinctEig(sys.ev).map(({ l, m }) => {
          const wn = C.abs(l), z = wn ? -l[0] / wn : NaN;
          return el('tr', {}, [el('td', { text: l[1] ? fmt(l[0]) + ' ± ' + fmt(l[1]) + 'j' : fmt(l[0]) }), el('td', { text: String(m) }),
            el('td', { text: l[0] < 0 ? fmt(-1 / l[0]) + ' s' : l[0] > 0 ? 'grows' : '—' }), el('td', { text: l[1] ? fmt(z, 3) : '—' }), el('td', { text: l[1] ? fmt(wn) : '—' })]);
        });
        info.replaceChildren(
          el('div', {}, [el('strong', { text: sys.cls.kind[0].toUpperCase() + sys.cls.kind.slice(1) }), ': ' + sys.cls.why + '.']),
          el('table', { class: 'an-table' }, [el('thead', {}, [el('tr', {}, ['Eigenvalue λ', 'mult.', 'time const. 1/|Re λ|', 'ζ', 'ωn (rad/s)'].map(h => el('th', { text: h })))]), el('tbody', {}, rows)]));
        pz.spec.set({ poles: sys.ev, zeros: [], title: 'Eigenvalues of A' }); pz.render();
        const kind = sel.value, wv = Math.max(1e-9, U.readNum(w.value, 1));
        const T = horizon(sys.ev.concat(kind === 'sin' ? [[0, wv]] : []), U.readNum(tf.value, 0));
        tf.placeholder = 'auto ' + fmt(T);
        const t = M.timeGrid(T);
        const u = kind === 'none' || kind === 'impulse' ? null : t.map(x => (kind === 'step' ? 1 : kind === 'ramp' ? x : Math.sin(wv * x)));
        const r = M.simulateSS(sys, t, u, sys.x0, kind === 'impulse' ? 'impulse' : 'foh');
        fx.spec.set({ series: r.X.map((x, i) => ({ t, y: x, color: cols[i % 6], label: `x${i + 1}(t)` })), ylabel: 'x(t)', title: 'States x(t)' });
        fy.spec.set({ series: (u ? [{ t, y: u, color: 'c3', label: 'u(t)', dash: [6, 4], width: 1.5 }] : []).concat([{ t, y: r.Y, color: 'c1', label: 'y(t)' }]), ylabel: 'y(t)', title: 'Output y(t)' });
        fx.render(); fy.render();
        pp.root.hidden = n !== 2;
        if (n === 2) { pp.spec.set(A, sys.x0); pp.render(); }
        // Lyapunov
        try {
          const Qm = /eye\(n\)/.test(Q.value) ? M.eye(n) : parseMat(Q.value);
          if (Qm.length !== n || Qm[0].length !== n) throw new Error(`Q must be ${n} × ${n}.`);
          const P = S.lyap(A, Qm), pd = S.posDef(P), qpd = S.posDef(Qm);
          lyapBox.replaceChildren(el('div', { class: 'an-eq' }, ['P = ', matEl(P)]),
            el('div', {}, [pd && qpd ? 'P is positive definite, so V(x) = xᵀPx is a Lyapunov function: V̇ = −xᵀQx < 0 and the origin is asymptotically stable.'
              : pd ? 'P is positive definite (Q is only semidefinite: check observability of (A, Q) for asymptotic stability).'
              : 'P is not positive definite: A is not Hurwitz (an eigenvalue has Re λ ≥ 0).']));
        } catch (e) {
          lyapBox.replaceChildren(el('div', { class: 'cs-note', text: /Singular/.test(e.message) ? 'No unique solution: two eigenvalues of A satisfy λi + λj = 0 (e.g. an eigenvalue on the imaginary axis).' : e.message }));
        }
        // ZOH
        const Tsv = U.readNum(Ts.value, 0.1);
        if (Tsv > 0) {
          const { Ad, Bd } = S.c2d(A, B, Tsv);
          const evd = M.eig(Ad);
          zohBox.replaceChildren(el('div', { class: 'an-eq' }, ['A', el('sub', { text: 'd' }), ' = e', el('sup', { text: 'AT' }), ' = ', matEl(Ad), '   B', el('sub', { text: 'd' }), ' = ', matEl(Bd)]),
            el('div', { text: 'Eigenvalues of Ad = e^{λT}: ' + evd.map(l => fmtC(l)).join(', ') + '  (|·| = ' + evd.map(l => fmt(C.abs(l), 3)).join(', ') + '; stable discrete model iff all |·| < 1).' }));
        }
      }
      return { run, model() {} };
    })();

    // ----------------------------- page 2: controllability & observability
    const P2 = (() => {
      const tfI = txt('1');
      tfI.addEventListener('change', () => run());
      const facts = el('div', { class: 'an-facts' }), grams = el('div', { class: 'an-facts' }), canon = el('div', { class: 'an-facts' });
      const fu = F.timePlot('Minimum-energy input u(t)', 'min_energy_input', 240), fx = F.timePlot('States under the minimum-energy input', 'min_energy_states', 260);
      pages.co.append(card('Controllability, observability, minimal realization (Ch. 13–15)', [facts]),
        card('Gramians and the minimum-energy transfer x(0) → 0 (Ch. 13–14)', [params([label('Horizon t_f (s)', tfI)]), grams]), fu.root, fx.root,
        card('Canonical forms of G(s) (Ch. 13–15)', [canon]));
      function run() {
        const { A, B, C: Cm, n } = sys;
        const Cc = S.ctrb(A, B), Oo = S.obsv(A, Cm);
        const rc = M.rank(Cc), ro = M.rank(Oo);
        const pb = S.pbh(A, B, Cm);
        const unc = pb.filter(o => !o.controllable), uno = pb.filter(o => !o.observable);
        const stab = unc.every(o => o.l[0] < 0), det = uno.every(o => o.l[0] < 0);
        const cancel = S.cancellations(sys.G), minOrder = M.degree(sys.G.den) - cancel;
        const lam = o => (o.l[1] ? fmt(o.l[0]) + ' ± ' + fmt(o.l[1]) + 'j' : fmt(o.l[0]));
        facts.replaceChildren(
          el('div', { class: 'an-eq' }, ['𝒞 = [B  AB  …  Aⁿ⁻¹B] = ', matEl(Cc), `   rank ${rc} of ${n}: `, el('strong', { text: rc === n ? 'controllable' : 'not controllable' })]),
          el('div', { class: 'an-eq' }, ['𝒪 = [C; CA; …; CAⁿ⁻¹] = ', matEl(Oo), `   rank ${ro} of ${n}: `, el('strong', { text: ro === n ? 'observable' : 'not observable' })]),
          el('table', { class: 'an-table' }, [el('thead', {}, [el('tr', {}, ['Eigenvalue λ', 'rank [λI − A, B] = n?', 'rank [λI − A; C] = n?'].map(h => el('th', { text: h })))]),
            el('tbody', {}, pb.map(o => el('tr', {}, [el('td', { text: lam(o) }), el('td', { text: o.controllable ? 'yes: controllable mode' : 'no: uncontrollable mode' }), el('td', { text: o.observable ? 'yes: observable mode' : 'no: unobservable mode' })])))]),
          el('div', { text: `PBH test: ${unc.length ? 'uncontrollable ' + unc.map(lam).join(', ') + (stab ? ' (stable, so (A, B) is stabilizable)' : ' (not stable: (A, B) is NOT stabilizable)') : 'every mode is controllable'}; ${uno.length ? 'unobservable ' + uno.map(lam).join(', ') + (det ? ' (stable, so (A, C) is detectable)' : ' (not stable: (A, C) is NOT detectable)') : 'every mode is observable'}.` }),
          el('div', { text: `Minimal realization: ${rc === n && ro === n ? 'yes' : 'no'}. G(s) has ${cancel} pole-zero cancellation${cancel === 1 ? '' : 's'}: minimal order ${minOrder}, this model has ${n} states.` }));
        // Gramians
        const tfv = Math.max(1e-6, U.readNum(tfI.value, 1));
        try {
          const { Wc, Wo } = S.gramians(A, B, Cm, tfv);
          const ec = M.eig(Wc).map(l => l[0]), eo = M.eig(Wo).map(l => l[0]);
          let energy = null, u = null, t = null;
          if (rc === n) {
            t = M.timeGrid(tfv, 1001);
            const c = M.solve(Wc, sys.x0.map(v => [v])).map(r => r[0]);
            energy = sys.x0.reduce((s, v, i) => s + v * c[i], 0);
            u = S.minEnergy(A, B, sys.x0, tfv, t, Wc);
          }
          grams.replaceChildren(
            el('div', { class: 'an-eq' }, ['W', el('sub', { text: 'c' }), `(${fmt(tfv)}) = ∫₀^tf e^{−Aτ}BBᵀe^{−Aᵀτ} dτ = `, matEl(Wc), '   eigenvalues ' + ec.map(v => fmt(v)).join(', ')]),
            el('div', { class: 'an-eq' }, ['W', el('sub', { text: 'o' }), `(${fmt(tfv)}) = ∫₀^tf e^{Aᵀτ}CᵀCe^{Aτ} dτ = `, matEl(Wo), '   eigenvalues ' + eo.map(v => fmt(v)).join(', ')]),
            el('div', { text: rc === n ? `u(t) = −Bᵀe^{−Aᵀt}W_c(t_f)⁻¹x(0) takes x(0) = ${vecStr(sys.x0)} to the origin at t_f with energy ∫u² dt = x(0)ᵀW_c⁻¹x(0) = ${fmt(energy)}. A shorter t_f costs more energy.` : 'W_c is singular (not controllable): x(0) can be steered to the origin only if it lies in the controllable subspace.' }));
          if (u) {
            const X = M.simulateSS({ A, B, C: Cm, D: 0 }, t, u, sys.x0, 'foh').X;
            fu.root.hidden = fx.root.hidden = false;
            fu.spec.set({ series: [{ t, y: u, color: 'c4', label: 'u(t)' }], ylabel: 'u(t)', title: `Minimum-energy input, t_f = ${fmt(tfv)} s` });
            fx.spec.set({ series: X.map((x, i) => ({ t, y: x, color: cols[i % 6], label: `x${i + 1}(t)` })), ylabel: 'x(t)', title: 'States: x(t_f) = ' + vecStr(X.map(x => x[x.length - 1])) });
            fu.render(); fx.render();
          } else fu.root.hidden = fx.root.hidden = true;
        } catch (e) { grams.replaceChildren(el('div', { class: 'cs-err', text: e.message })); }
        // canonical forms
        try {
          const cf = S.canonical(sys.G);
          canon.replaceChildren(
            el('div', { class: 'an-eq' }, ['Controller canonical form:  A', el('sub', { text: 'c' }), ' = ', matEl(cf.ccf.A), '  B', el('sub', { text: 'c' }), ' = ', matEl(cf.ccf.B), '  C', el('sub', { text: 'c' }), ' = ', matEl(cf.ccf.C), '  D = ' + fmt(cf.ccf.D)]),
            el('div', { class: 'an-eq' }, ['Observer canonical form:  A', el('sub', { text: 'o' }), ' = A', el('sub', { text: 'c' }), 'ᵀ = ', matEl(cf.ocf.A), '  B', el('sub', { text: 'o' }), ' = ', matEl(cf.ocf.B), '  C', el('sub', { text: 'o' }), ' = ', matEl(cf.ocf.C)]),
            el('div', { class: 'cs-note', text: `Both realize G(s) = C(sI − A)⁻¹B + D with ${M.degree(sys.G.den)} states. The CCF is always controllable and the OCF always observable; they are minimal only without pole-zero cancellations.` }));
        } catch (e) { canon.replaceChildren(el('div', { class: 'cs-err', text: e.message })); }
      }
      return { run, model() {} };
    })();

    // --------------------------------------------- page 3: state feedback & LQR
    const P3 = (() => {
      const meth = el('select', { class: 'cs-select' }, [['place', 'Pole placement (Ackermann)'], ['lqr', 'LQR'], ['manual', 'Type K']].map(([v, t]) => el('option', { value: v, text: t })));
      const poles = txt(ex0.K, '14em'), Q = txt(ex0.Q, '10em'), R = txt(ex0.R, '6em'), Kt = txt('', '14em'), r = txt('0'), tf = txt('');
      tf.placeholder = 'auto';
      const lP = label('Closed-loop eigenvalues', poles), lQ = label('Q =', Q), lR = label('R =', R), lK = label('K =', Kt);
      const facts = el('div', { class: 'an-facts' }), toL = el('button', { type: 'button', class: 'cs-btn', text: 'Open the loop K(sI − A)⁻¹B in the Laplace domain' });
      [meth, poles, Q, R, Kt, r, tf].forEach(i => i.addEventListener('change', () => { vis(); run(); }));
      const pz = F.pzMap('Eigenvalues: open loop and A − BK', 'sf_eigenvalues');
      const fx = F.timePlot('States x(t) with u = −Kx + N r', 'sf_states', 260), fu = F.timePlot('Input u(t)', 'sf_input', 220), fy = F.timePlot('Output y(t)', 'sf_output', 220);
      const srl = F.pzMap('LQR eigenvalues as R varies (symmetric root locus)', 'lqr_srl');
      const ny = F.nyquistPlot(); ny.spec.name = 'Nyquist of the LQR loop K(sI − A)⁻¹B'; ny.spec.file = 'lqr_nyquist'; ny.spec.opts.disk = true; ny.root.querySelector('h3').textContent = ny.spec.name;
      pages.sf.append(card('State feedback u = −Kx + N r (Ch. 17–18)', [params([meth, lP, lQ, lR, lK]), params([label('Reference step r =', r), label('Final time (s)', tf)]), facts, el('div', { class: 'cs-row' }, [toL])]),
        pz.root, fx.root, fu.root, fy.root, srl.root, ny.root);
      let Lk = null;
      toL.addEventListener('click', () => { if (Lk) toOpenLoop(tfString(Lk)); });
      function vis() { const m = meth.value; lP.hidden = m !== 'place'; lQ.hidden = lR.hidden = m !== 'lqr'; lK.hidden = m !== 'manual'; srl.root.hidden = ny.root.hidden = m !== 'lqr'; }
      function compute() {   // K from the current method (also used by the observer page)
        const { A, B, n } = sys;
        const m = meth.value;
        let K, P = null, Qm, Rm;
        if (m === 'place') K = S.place(A, B, S.parsePoles(poles.value));
        else if (m === 'lqr') {
          Qm = parseMat(Q.value.replace(/eye\(n\)/, `eye(${n})`)); Rm = parseMat(R.value);
          if (Qm.length !== n || Qm[0].length !== n) throw new Error(`Q must be ${n} × ${n}.`);
          const res = S.lqr(A, B, Qm, Rm); K = res.K; P = res.P;
        } else {
          K = parseMat(Kt.value);
          if (K.length !== 1 || K[0].length !== n) throw new Error(`K must be 1 × ${n}.`);
        }
        return { K, P, Qm, Rm };
      }
      function run() {
        const { A, B, C: Cm, n } = sys;
        let d;
        try { d = compute(); } catch (e) { facts.replaceChildren(el('div', { class: 'cs-err', text: e.message })); design.K = null; return; }
        const K = d.K, Acl = M.madd(A, M.mmul(B, K), -1), evc = M.eig(Acl);
        design.K = K;
        if (meth.value !== 'manual') Kt.value = '[' + K[0].map(v => String(+v.toPrecision(6))).join(' ') + ']';
        // reference gain N = -1 / (C (A - BK)^-1 B)
        let N = NaN;
        try { const x = M.solve(Acl, B); N = -1 / (Cm[0].reduce((s, c, i) => s + c * x[i][0], 0) + 0); } catch (e) { /* singular */ }
        const Gcl = M.ss2tf(Acl, B, Cm, sys.D);
        facts.replaceChildren(...(noK ? [el('div', { class: 'cs-note', text: 'No state feedback K for this model (see the State feedback & LQR page), so this run is estimation only with u = 0.' })] : []), dl([
          ['K', matEl(K)],
          ['eig(A − BK)', [U.badge(evc), ' ' + U.rootsList(evc)]],
          ['Reference gain', Number.isFinite(N) ? `N = −1/(C(A − BK)⁻¹B) = ${fmt(N)} (unit DC gain from r to y)` : 'N undefined: C(A − BK)⁻¹B = 0 (zero at s = 0)'],
          ['Y(s)/R(s)', Number.isFinite(N) ? [U.fracEl(M.pscale(Gcl.num, N), Gcl.den)] : '—'],
        ].concat(d.P ? [['Riccati P', matEl(d.P)], ['Cost', `J = ∫(xᵀQx + uᵀRu) dt; J* = x(0)ᵀPx(0) = ${fmt(sys.x0.reduce((s, v, i) => s + v * d.P[i].reduce((q, p, j) => q + p * sys.x0[j], 0), 0))}`]] : [])));
        pz.spec.set({ poles: [], zeros: [], title: 'Eigenvalues of A (×) and of A − BK (■)', sets: [{ label: 'open loop A', pts: sys.ev, color: 'pole', marker: 'x' }, { label: 'closed loop A − BK', pts: evc, color: 'c1', marker: 's' }] });
        pz.render();
        // response
        const rv = U.readNum(r.value, 0), Nn = Number.isFinite(N) ? N : 0;
        const T = horizon(evc, U.readNum(tf.value, 0));
        tf.placeholder = 'auto ' + fmt(T);
        const t = M.timeGrid(T);
        const res = M.simulateSS({ A: Acl, B: B.map(b => [b[0] * Nn]), C: Cm, D: 0 }, t, t.map(() => rv), sys.x0, 'foh');
        const u = t.map((_, k) => -K[0].reduce((s, kk, i) => s + kk * res.X[i][k], 0) + Nn * rv);
        fx.spec.set({ series: res.X.map((x, i) => ({ t, y: x, color: cols[i % 6], label: `x${i + 1}(t)` })), ylabel: 'x(t)', title: 'States x(t)' });
        fu.spec.set({ series: [{ t, y: u, color: 'c4', label: 'u(t)' }], ylabel: 'u(t)', title: 'Input u(t) = −Kx(t) + N r' });
        fy.spec.set({ series: (rv ? [{ t, y: t.map(() => rv), color: 'c3', label: 'r', dash: [6, 4], width: 1.5 }] : []).concat([{ t, y: res.Y.map((v, k) => v + sys.D * u[k]), color: 'c1', label: 'y(t)' }]), ylabel: 'y(t)', title: 'Output y(t)' });
        [fx, fu, fy].forEach(f => f.render());
        // the loop broken at the input: L(s) = K (sI - A)^-1 B
        Lk = M.ss2tf(A, B, K, 0);
        if (meth.value === 'lqr') {
          const pts = [];
          for (const f of M.logspace(1e-3, 1e3, 120)) {
            try { pts.push(...S.lqr(A, B, d.Qm, M.mscale(d.Rm, f)).eig); } catch (e) { /* skip */ }
          }
          srl.spec.set({ poles: [], zeros: [], title: 'LQR eigenvalues for R × 10⁻³ … 10³', sets: [
            { label: 'R × 10⁻³ … 10³', pts, color: 'c1', marker: '.', home: false },
            { label: 'open loop', pts: sys.ev, color: 'pole', marker: 'x' },
            { label: 'mirror of open loop', pts: sys.ev.map(l => [-Math.abs(l[0]), l[1]]), color: 'c2', marker: 'o' },
            { label: 'current R', pts: evc, color: 'c3', marker: 's' }] });
          srl.render();
          ny.spec.set(Lk); ny.render();
          const c = ny.spec.count;
          ny.info.replaceChildren(el('div', { text: `Closest approach to −1: ${fmt(c.dmin, 4)} (≥ 1 for LQR: the Kalman inequality |1 + L(jω)| ≥ 1 keeps the curve outside the shaded disk, so PM ≥ 60° and GM = ∞ toward higher gain).` }));
        }
      }
      vis();
      return { run, model() { try { design.K = compute().K; } catch (e) { design.K = null; } }, example(e) { poles.value = e.K; Q.value = e.Q; R.value = e.R; } };
    })();

    // ------------------------------------ page 4: observers & Kalman filter
    const P4 = (() => {
      const meth = el('select', { class: 'cs-select' }, [['place', 'Observer poles (Ackermann on Aᵀ, Cᵀ)'], ['lqe', 'Kalman filter (LQE)'], ['manual', 'Type L']].map(([v, t]) => el('option', { value: v, text: t })));
      const poles = txt(ex0.L, '14em'), E = txt(ex0.E, '9em'), W = txt(ex0.W, '6em'), V = txt(ex0.V, '6em'), Lt = txt('', '12em');
      const ctl = el('select', { class: 'cs-select' }, [['fb', 'u = −K x̂ (observer-based control, K from State feedback)'], ['zero', 'u = 0 (estimation only)'], ['step', 'u = 1(t)']].map(([v, t]) => el('option', { value: v, text: t })));
      const xh0 = txt('0', '9em'), Wsim = txt('0', '6em'), Vsim = txt('0', '6em'), tf = txt('');
      tf.placeholder = 'auto';
      const newNoise = el('button', { type: 'button', class: 'cs-btn an-small', text: 'New noise' });
      let seed = 3;
      newNoise.addEventListener('click', () => { seed++; run(); });
      const lP = label('Error eigenvalues', poles), lE = label('E =', E), lW = label('W =', W), lV = label('V =', V), lL = label('L =', Lt);
      [meth, poles, E, W, V, Lt, ctl, xh0, Wsim, Vsim, tf].forEach(i => i.addEventListener('change', () => { vis(); run(); }));
      const facts = el('div', { class: 'an-facts' });
      const toL = el('button', { type: 'button', class: 'cs-btn', text: 'Open the loop C_ob(s)G(s) in the Laplace domain' });
      let Lloop = null;
      toL.addEventListener('click', () => { if (Lloop) toOpenLoop(tfString(Lloop)); });
      const pz = F.pzMap('Closed-loop eigenvalues (separation principle)', 'ob_eigenvalues');
      const fx = F.timePlot('States x (solid) and estimates x̂ (dashed)', 'ob_states', 280), fe = F.timePlot('Estimation error e = x − x̂', 'ob_error', 230);
      const fu = F.timePlot('Input u(t)', 'ob_input', 210), fy = F.timePlot('Measurement y and estimate Cx̂', 'ob_output', 230);
      pages.ob.append(card('Observer x̂̇ = Ax̂ + Bu + L(y − Cx̂) (Ch. 19–21)', [params([meth, lP, lE, lW, lV, lL]),
        params([ctl]), params([label('x̂(0) =', xh0), label('Simulated process noise W', Wsim), label('sensor noise V', Vsim), newNoise, label('Final time (s)', tf)]),
        el('p', { class: 'cs-note', text: 'Process noise enters as E w; white-noise intensities W, V (samples of variance W/Δt, V/Δt as in the Ch. 20 simulation). Set them to 0 for a noise-free run.' }),
        facts, el('div', { class: 'cs-row' }, [toL])]), pz.root, fx.root, fe.root, fu.root, fy.root);
      function vis() { const m = meth.value; lP.hidden = m !== 'place'; lE.hidden = lW.hidden = lV.hidden = m !== 'lqe'; lL.hidden = m !== 'manual'; }
      function run() {
        const { A, B, C: Cm, n } = sys;
        let L, Pk = null, Em;
        try {
          Em = parseMat(E.value);
          if (Em.length !== n || Em[0].length !== 1) throw new Error(`E must be ${n} × 1.`);
          if (meth.value === 'place') L = S.placeObs(A, Cm, S.parsePoles(poles.value));
          else if (meth.value === 'lqe') { const res = S.lqe(A, Em, Cm, parseMat(W.value), parseMat(V.value)); L = res.L; Pk = res.P; }
          else { L = parseMat(Lt.value); if (L.length === 1 && L[0].length === n) L = L[0].map(v => [v]); if (L.length !== n || L[0].length !== 1) throw new Error(`L must be ${n} × 1.`); }
        } catch (e) { facts.replaceChildren(el('div', { class: 'cs-err', text: e.message })); return; }
        if (meth.value !== 'manual') Lt.value = '[' + L.map(r => String(+r[0].toPrecision(6))).join('; ') + ']';
        const ALC = M.madd(A, M.mmul(L, Cm), -1), eve = M.eig(ALC);
        const noK = ctl.value === 'fb' && !design.K, mode = noK ? 'zero' : ctl.value, K = mode === 'fb' ? design.K : null;
        // augmented system z = [x; x̂], inputs [u_ext, w, v]
        const Z = M.zeros(2 * n, 2 * n), Bz = M.zeros(2 * n, 3);
        for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) {
          Z[i][j] = A[i][j];
          Z[n + i][j] = L[i][0] * Cm[0][j];
          Z[n + i][n + j] = ALC[i][j];
          if (K) { Z[i][n + j] -= B[i][0] * K[0][j]; Z[n + i][n + j] -= B[i][0] * K[0][j]; }
        }
        for (let i = 0; i < n; i++) { Bz[i][0] = B[i][0]; Bz[n + i][0] = B[i][0]; Bz[i][1] = Em[i][0]; Bz[n + i][2] = L[i][0]; }
        const evcl = M.eig(Z);
        let x0h;
        try { x0h = parseMat(xh0.value || '0'); x0h = x0h.length === 1 && x0h[0].length === n ? x0h[0] : x0h.length === n ? x0h.map(r => r[0]) : new Array(n).fill(x0h[0][0] || 0); } catch (e) { x0h = new Array(n).fill(0); }
        const T = horizon(evcl, U.readNum(tf.value, 0));
        tf.placeholder = 'auto ' + fmt(T);
        const t = M.timeGrid(T), Nt = t.length, dt = t[1] - t[0];
        const rnd = S.randn(1000 + seed * 7919);
        const Ws = Math.max(0, U.readNum(Wsim.value, 0)), Vs = Math.max(0, U.readNum(Vsim.value, 0));
        const w = t.map(() => Math.sqrt(Ws / dt) * rnd()), v = t.map(() => Math.sqrt(Vs / dt) * rnd());
        const uext = t.map(() => (mode === 'step' ? 1 : 0));
        const X = S.lsimZOH(Z, Bz, [uext, w, v], sys.x0.concat(x0h), t);
        const xs = X.slice(0, n), xh = X.slice(n);
        const u = t.map((_, k) => uext[k] - (K ? K[0].reduce((s, kk, i) => s + kk * xh[i][k], 0) : 0));
        const y = t.map((_, k) => Cm[0].reduce((s, c, i) => s + c * xs[i][k], 0) + sys.D * u[k] + v[k]);
        const yh = t.map((_, k) => Cm[0].reduce((s, c, i) => s + c * xh[i][k], 0) + sys.D * u[k]);
        // observer-based controller C_ob(s) = K (sI - A + BK + LC)^-1 L, loop C_ob G
        let Cob = null;
        if (K) {
          const Ac = M.madd(ALC, M.mmul(B, K), -1);
          Cob = M.ss2tf(Ac, L, K, 0);
          Lloop = { num: M.pmul(Cob.num, sys.G.num), den: M.pmul(Cob.den, sys.G.den) };
        } else Lloop = null;
        toL.hidden = !K;
        facts.replaceChildren(...(noK ? [el('div', { class: 'cs-note', text: 'No state feedback K for this model (see the State feedback & LQR page), so this run is estimation only with u = 0.' })] : []), dl([
          ['L', matEl(L)],
          ['eig(A − LC)', [U.badge(eve), ' ' + U.rootsList(eve)]],
        ].concat(Pk ? [['Error covariance P', matEl(Pk)], ['', 'L = PCᵀV⁻¹ with AP + PAᵀ − PCᵀV⁻¹CP + EWEᵀ = 0']] : [])
          .concat(K ? [['K (from page 3)', matEl(K)], ['Closed loop', [U.badge(evcl), ' eig = eig(A − BK) ∪ eig(A − LC): ' + U.rootsList(evcl)]],
            ['C_ob(s)', [U.fracEl(Cob.num, Cob.den), '  ', U.badge(M.roots(Cob.den)), ' controller poles: eig(A − BK − LC)']]] : [])));
        pz.spec.set({ poles: [], zeros: [], title: K ? 'eig(A − BK) (■) and eig(A − LC) (○)' : 'Open loop (×) and observer error eig(A − LC) (○)', sets: [
          { label: 'open loop A', pts: sys.ev, color: 'pole', marker: 'x' },
          { label: 'error A − LC', pts: eve, color: 'c2', marker: 'o' }].concat(K ? [{ label: 'A − BK', pts: M.eig(M.madd(A, M.mmul(B, K), -1)), color: 'c1', marker: 's' }] : []) });
        pz.render();
        fx.spec.set({ series: xs.flatMap((x, i) => [{ t, y: x, color: cols[i % 6], label: `x${i + 1}` }, { t, y: xh[i], color: cols[i % 6], label: `x̂${i + 1}`, dash: [6, 4], width: 1.6 }]), ylabel: 'x, x̂', title: 'States (solid) and estimates (dashed)' });
        fe.spec.set({ series: xs.map((x, i) => ({ t, y: x.map((vv, k) => vv - xh[i][k]), color: cols[i % 6], label: `e${i + 1}` })), ylabel: 'x − x̂', title: 'Estimation error e = x − x̂ (decays with eig(A − LC))' });
        fu.spec.set({ series: [{ t, y: u, color: 'c4', label: 'u(t)' }], ylabel: 'u(t)', title: K ? 'Input u = −K x̂' : 'Input u(t)' });
        fy.spec.set({ series: [{ t, y, color: 'muted', label: 'y (measured)', width: 1 }, { t, y: yh, color: 'c1', label: 'C x̂', width: 1.8 }], ylabel: 'y', title: 'Measurement y and estimate C x̂' });
        [fx, fe, fu, fy].forEach(f => f.render());
      }
      vis();
      return { run, model() {}, example(e) { poles.value = e.L; E.value = e.E; W.value = e.W; V.value = e.V; } };
    })();

    const pageObjs = { model: P1, co: P2, sf: P3, ob: P4 };
    return { start: update };
  }

  // ------------------------------------------------ phase portrait (n = 2)
  function phasePortrait() {
    const spec = { name: 'Phase portrait (x₁, x₂)', file: 'phase_portrait', height: 380 };
    let A = null, starts = [], home = null, view = null, ax = null, x0 = null, Phi = null, steps = 0;
    const traj = s => {
      const out = [s.slice()];
      let x = s.slice();
      const lim = 50 * Math.max(Math.abs(home.xlim[1] - home.xlim[0]), Math.abs(home.ylim[1] - home.ylim[0]));
      for (let k = 0; k < steps; k++) {
        x = [Phi[0][0] * x[0] + Phi[0][1] * x[1], Phi[1][0] * x[0] + Phi[1][1] * x[1]];
        out.push(x);
        if (Math.abs(x[0]) > lim || Math.abs(x[1]) > lim) break;
      }
      return out;
    };
    spec.set = (Am, x0in) => {
      A = Am; x0 = x0in.slice();
      const ev = M.eig(A);
      const T = M.autoHorizon(ev);
      steps = 600; Phi = M.expm(M.mscale(A, T / steps));
      let m0 = Math.max(Math.abs(x0[0]), 1e-3), m1 = Math.max(Math.abs(x0[1]), 1e-3);
      home = { xlim: [-m0, m0], ylim: [-m1, m1] };
      // size from the free response of x0 (stable part) or from x0
      const tr = traj(x0).slice(0, 400);
      for (const p of tr) { m0 = Math.max(m0, Math.abs(p[0])); m1 = Math.max(m1, Math.abs(p[1])); if (Math.abs(p[0]) > 3 * Math.abs(x0[0]) + 1e-3 && Math.abs(p[0]) > m0 * 0.99) break; }
      m0 = Math.min(m0, 3 * Math.max(Math.abs(x0[0]), Math.abs(x0[1]) * 0.3, 1e-3)) * 1.25 || 1;
      m1 = Math.min(m1, 3 * Math.max(Math.abs(x0[1]), Math.abs(x0[0]) * Math.max(1, C.abs(ev[0]))) * 1.25) || 1;
      home = { xlim: [-m0, m0], ylim: [-m1, m1] };
      view = JSON.parse(JSON.stringify(home));
      starts = [x0];
    };
    spec.reset = () => { view = JSON.parse(JSON.stringify(home)); };
    spec.clear = () => { starts = [x0]; };
    spec.draw = (P, pal, W, H) => {
      ax = new LP.Axes({ x: 66, y: 34, w: Math.max(50, W - 84), h: Math.max(50, H - 82), xlim: (view || { xlim: [-1, 1] }).xlim.slice(), ylim: (view || { ylim: [-1, 1] }).ylim.slice(),
        title: 'Phase portrait: click to start a trajectory', xlabel: 'x₁', ylabel: 'x₂' });
      ax.drawFrame(P, pal, { zeroLines: true });
      if (!A) return;
      P.clip(ax.x, ax.y, ax.w, ax.h);
      // direction field
      const nx = 17, ny = 11;
      for (let i = 0; i < nx; i++) for (let j = 0; j < ny; j++) {
        const px = ax.x + (i + 0.5) * ax.w / nx, py = ax.y + (j + 0.5) * ax.h / ny, x = [ax.ix(px), ax.iy(py)];
        const d = [A[0][0] * x[0] + A[0][1] * x[1], A[1][0] * x[0] + A[1][1] * x[1]];
        const dx = d[0] / (ax.xlim[1] - ax.xlim[0]) * ax.w, dy = -d[1] / (ax.ylim[1] - ax.ylim[0]) * ax.h, L = Math.hypot(dx, dy);
        if (!L) continue;
        const s = 9 / L;
        P.line(px - dx * s / 2, py - dy * s / 2, px + dx * s / 2, py + dy * s / 2, { stroke: pal.box, width: 0.9 });
        P.arrow(px + dx * s / 2, py + dy * s / 2, Math.atan2(dy, dx), 2.6, pal.box);
      }
      // real eigenvectors
      for (const { lam, v } of S.eigvec2(A)) {
        const R = 1e3 * Math.max(Math.abs(ax.xlim[1]), Math.abs(ax.ylim[1]));
        P.line(ax.X(-R * v[0]), ax.Y(-R * v[1]), ax.X(R * v[0]), ax.Y(R * v[1]), { stroke: lam < 0 ? pal.c3 : lam > 0 ? pal.c5 : pal.muted, width: 1.3, dash: [7, 4] });
      }
      starts.forEach((s, k) => {
        const tr = traj(s);
        ax.plot(P, tr.map(p => p[0]), tr.map(p => p[1]), { stroke: k ? pal.c2 : pal.c1, width: 1.8 });
        const m = Math.min(tr.length - 2, 40);
        if (m > 0) { const a = tr[m], b = tr[m + 1]; P.arrow(ax.X(b[0]), ax.Y(b[1]), Math.atan2(ax.Y(b[1]) - ax.Y(a[0] === b[0] && a[1] === b[1] ? b[1] : a[1]), ax.X(b[0]) - ax.X(a[0])), 6, k ? pal.c2 : pal.c1); }
        P.circle(ax.X(s[0]), ax.Y(s[1]), 3.5, { fill: k ? pal.c2 : pal.c1 });
      });
      P.unclip();
      ax.drawBox(P, pal);
      const items = [{ label: 'from x(0)', color: pal.c1 }];
      const evs = S.eigvec2(A);
      if (evs.some(e => e.lam < 0)) items.push({ label: 'eigenvector, λ < 0', color: pal.c3, dash: [7, 4] });
      if (evs.some(e => e.lam > 0)) items.push({ label: 'eigenvector, λ > 0', color: pal.c5, dash: [7, 4] });
      LP.legend(P, pal, ax, items, 'ne');
    };
    spec.click = (x, y, add) => { if (!ax || !A) return; starts.push([ax.ix(x), ax.iy(y)]); };
    spec.wheel = (x, y, f) => { if (!ax) return; ax.zoom(x, y, f, 'xy'); view = { xlim: ax.xlim, ylim: ax.ylim }; };
    spec.drag = (dx, dy) => { if (!ax) return; ax.pan(dx, dy, 'xy'); view = { xlim: ax.xlim, ylim: ax.ylim }; };
    return new LP.Figure(spec);
  }

  window.LabSSPage = { mount, EXAMPLES };
})();
