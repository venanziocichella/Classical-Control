/* figures.js - the analysis figures: pole-zero map, root locus, Bode, Nyquist,
 * time responses. Each factory returns a LabPlot.Figure whose spec has
 * set(...) to load new data. Click = data tip (shift-click adds one),
 * drag = pan, click the plot then scroll = zoom, double-click = reset.
 */
(function () {
  'use strict';
  const M = window.LabMath, LP = window.LabPlot, { C, fmt, fmtC } = M;
  const MARGIN = { l: 66, r: 18, t: 34, b: 48 };
  const DEG = 180 / Math.PI;

  function boundsOf(pts, padFrac = 0.15, minHalf = 1) {
    let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
    for (const [x, y] of pts) {
      if (!Number.isFinite(x) || !Number.isFinite(y)) continue;
      x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y);
    }
    if (!Number.isFinite(x0)) { x0 = -1; x1 = 1; y0 = -1; y1 = 1; }
    const span = Math.max(x1 - x0, y1 - y0, 2 * minHalf * 0.5);
    const p = span * padFrac + 1e-9;
    return { xlim: [x0 - p, x1 + p], ylim: [Math.min(y0 - p, -minHalf * 0.5), Math.max(y1 + p, minHalf * 0.5)] };
  }
  const symY = b => { const m = Math.max(Math.abs(b.ylim[0]), Math.abs(b.ylim[1])); return { xlim: b.xlim, ylim: [-m, m] }; };
  function rootInfo(r) {
    const wn = C.abs(r), z = wn ? -r[0] / wn : NaN;
    const os = z > 0 && z < 1 ? 100 * Math.exp(-z * Math.PI / Math.sqrt(1 - z * z)) : 0;
    return { wn, z, os };
  }
  function plainAxes(W, H, view, o = {}) {
    view = view || { xlim: [-1, 1], ylim: [-1, 1] };
    return new LP.Axes(Object.assign({ x: MARGIN.l, y: MARGIN.t, w: Math.max(50, W - MARGIN.l - MARGIN.r), h: Math.max(50, H - MARGIN.t - MARGIN.b),
      xlim: view.xlim.slice(), ylim: view.ylim.slice() }, o));
  }
  // zoom / pan helpers that keep a {xlim, ylim} view object
  function viewOps(spec, getAxes, opts = {}) {
    spec.wheel = (x, y, f, shift) => {
      const ax = getAxes(x, y); if (!ax) return;
      ax.zoom(x, y, f, opts.equal ? 'xy' : shift ? 'y' : opts.wheel || 'xy');
      opts.save(ax);
    };
    spec.drag = (dx, dy, x, y) => {
      const ax = getAxes(x, y); if (!ax) return;
      ax.pan(dx, dy, opts.pan || 'xy');
      opts.save(ax);
    };
  }

  // ------------------------------------------------------------ pole-zero map
  function pzMap(name, file) {
    const spec = { name, file, height: 300 };
    let data = { poles: [], zeros: [] }, view = null, home = null, tips = [];
    let ax = null;
    spec.set = (d) => {
      data = d; tips = [];
      const pts = d.poles.concat(d.zeros).concat(...(d.sets || []).map(st => st.home === false ? [] : st.pts)).map(r => [r[0], r[1]]).concat([[0, 0]]);
      const m = Math.max(1, ...pts.map(p => Math.hypot(p[0], p[1])));
      home = symY(boundsOf(pts, 0.25, m * 0.5));
      view = JSON.parse(JSON.stringify(home));
    };
    spec.reset = () => { view = JSON.parse(JSON.stringify(home)); };
    spec.clear = () => { tips = []; };
    spec.draw = (P, pal, W, H) => {
      ax = plainAxes(W, H, view, { equal: true, title: d0(data.title, 'Pole-zero map'), xlabel: 'Real axis σ', ylabel: 'Imaginary axis jω' });
      ax.drawFrame(P, pal, { shadeRight: true, zeroLines: true });
      P.clip(ax.x, ax.y, ax.w, ax.h);
      if (data.grid) drawDampingGrid(P, pal, ax);
      for (const z of data.zeros) P.omark(ax.X(z[0]), ax.Y(z[1]), 5, pal.zero, 1.8);
      for (const p of data.poles) P.xmark(ax.X(p[0]), ax.Y(p[1]), 5, data.poleColor ? pal[data.poleColor] : pal.pole, 2);
      for (const set of data.sets || []) {
        const col = pal[set.color] || set.color;
        for (const p of set.pts) {
          const X = ax.X(p[0]), Y = ax.Y(p[1]);
          if (set.marker === 'x') P.xmark(X, Y, 5, col, 2);
          else if (set.marker === 'o') P.omark(X, Y, 5, col, 1.8);
          else if (set.marker === 's') P.rect(X - 4.5, Y - 4.5, 9, 9, { fill: col, stroke: pal.bg, width: 1 });
          else P.circle(X, Y, 1.6, { fill: col });
        }
      }
      for (const t of tips) LP.tip(P, pal, ax, ax.X(t.s[0]), ax.Y(t.s[1]), t.lines);
      P.unclip();
      ax.drawBox(P, pal);
      if (data.sets) LP.legend(P, pal, ax, data.sets.filter(st => st.label).map(st => ({ label: st.label, color: pal[st.color] || st.color, marker: st.marker === 's' ? undefined : st.marker, width: 6 })), 'nw');
      else if (data.poles.length || data.zeros.length)
        LP.legend(P, pal, ax, [{ label: 'pole', color: pal.pole, marker: 'x' }, { label: 'zero', color: pal.zero, marker: 'o' }].filter((_, k) => k === 0 ? data.poles.length : data.zeros.length), 'nw');
    };
    spec.click = (x, y, add) => {
      if (!ax) return;
      let best = null, bd = 14;
      for (const [kind, list] of [['pole', data.poles], ['zero', data.zeros]].concat((data.sets || []).map(st => [st.kind || st.label || 'point', st.pts]))) for (const r of list) {
        const d = Math.hypot(ax.X(r[0]) - x, ax.Y(r[1]) - y);
        if (d < bd) { bd = d; best = { kind, r }; }
      }
      let t;
      if (best) {
        const { wn, z, os } = rootInfo(best.r);
        t = { s: best.r, lines: [`${best.kind}: ${fmtC(best.r)}`, `ζ = ${fmt(z, 3)}`, `ωn = ${fmt(wn)} rad/s`].concat(best.r[1] !== 0 && z > 0 && z < 1 ? [`overshoot = ${fmt(os, 3)} %`] : []) };
      } else {
        const s = [ax.ix(x), ax.iy(y)];
        const { wn, z } = rootInfo(s);
        t = { s, lines: [`s = ${fmtC(s, 3)}`, `ζ = ${fmt(z, 3)}`, `ωn = ${fmt(wn, 3)} rad/s`] };
      }
      tips = add ? tips.concat([t]) : [t];
    };
    viewOps(spec, (x, y) => ax, { equal: true, save: a => { view = { xlim: a.xlim, ylim: a.ylim }; } });
    const fig = new LP.Figure(spec);
    return fig;
  }
  const d0 = (a, b) => (a === undefined ? b : a);
  function drawDampingGrid(P, pal, ax) {
    // light zeta lines (0.2 ... 0.8) through the origin, left half plane
    for (const z of [0.2, 0.4, 0.6, 0.8]) {
      const th = Math.acos(z), R = 1e3 * Math.max(Math.abs(ax.xlim[0]), Math.abs(ax.ylim[1]));
      for (const sg of [1, -1]) P.line(ax.X(0), ax.Y(0), ax.X(-R * Math.cos(th)), ax.Y(sg * R * Math.sin(th)), { stroke: pal.grid, width: 1, dash: [3, 3] });
    }
  }

  // ---------------------------------------------------------------- root locus
  function rootLocus(onK) {
    const spec = { name: 'Root locus', file: 'root_locus', height: 440 };
    let G = null, rl = null, view = null, home = null, tips = [], selK = null, clPoles = [], ax = null;
    spec.opts = { asymptotes: true, grid: false };
    spec.set = (g) => {
      G = g; tips = []; selK = null; clPoles = [];
      rl = M.rlocus(G);
      const pts = rl.poles.concat(rl.zeros).concat(rl.breaks.map(b => b.s)).concat(rl.crossings.flatMap(c => [[0, c.w], [0, -c.w]])).map(r => [r[0], r[1]]);
      if (rl.asym) pts.push([rl.asym.sigma, 0]);
      pts.push([0, 0]);
      const b = boundsOf(pts, 0.35, 1);
      home = symY(b);
      view = JSON.parse(JSON.stringify(home));
      spec.stable = stableRanges(G, rl);
    };
    spec.reset = () => { view = JSON.parse(JSON.stringify(home)); };
    spec.clear = () => { tips = []; selK = null; clPoles = []; if (onK) onK(null); };
    spec.setK = K => {
      selK = K; tips = [];
      clPoles = Number.isFinite(K) && K >= 0 ? M.roots(M.padd(rl.den, M.pscale(rl.num, K))) : [];
    };
    spec.draw = (P, pal, W, H) => {
      ax = plainAxes(W, H, view, { equal: true, title: 'Root locus', xlabel: 'Real axis σ', ylabel: 'Imaginary axis jω' });
      ax.drawFrame(P, pal, { shadeRight: true, zeroLines: true });
      if (!rl) return;
      P.clip(ax.x, ax.y, ax.w, ax.h);
      if (spec.opts.grid) drawDampingGrid(P, pal, ax);
      if (spec.opts.asymptotes && rl.asym) {
        const R = 1e4 * Math.max(1, rl.R0);
        for (const a of rl.asym.angles) {
          const th = a / DEG;
          P.line(ax.X(rl.asym.sigma), ax.Y(0), ax.X(rl.asym.sigma + R * Math.cos(th)), ax.Y(R * Math.sin(th)), { stroke: pal.muted, width: 1, dash: [6, 4] });
        }
        P.circle(ax.X(rl.asym.sigma), ax.Y(0), 3, { fill: pal.muted });
      }
      const cols = [pal.c1, pal.c2, pal.c3, pal.c4, pal.c6, pal.c5];
      rl.branches.forEach((br, i) => ax.plot(P, br.map(p => p.s[0]), br.map(p => p.s[1]), { stroke: cols[i % cols.length], width: 2 }));
      for (const z of rl.zeros) P.omark(ax.X(z[0]), ax.Y(z[1]), 5.5, pal.fg, 1.8);
      for (const p of rl.poles) P.xmark(ax.X(p[0]), ax.Y(p[1]), 5.5, pal.fg, 2);
      for (const b of rl.breaks) P.circle(ax.X(b.s[0]), ax.Y(b.s[1]), 3.2, { fill: pal.bg, stroke: pal.fg, width: 1.3 });
      for (const p of clPoles) { const X = ax.X(p[0]), Y = ax.Y(p[1]); P.rect(X - 4, Y - 4, 8, 8, { fill: pal.c5, stroke: pal.bg, width: 1 }); }
      for (const t of tips) LP.tip(P, pal, ax, ax.X(t.s[0]), ax.Y(t.s[1]), t.lines, t.on ? pal.c5 : pal.muted);
      P.unclip();
      ax.drawBox(P, pal);
    };
    spec.click = (x, y, add) => {
      if (!ax || !rl) return;
      // nearest point of the locus (pixels), interpolated on the segment
      let best = null, bd = 12;
      for (const br of rl.branches) {
        for (let k = 1; k < br.length; k++) {
          const a = br[k - 1], b = br[k];
          if (!Number.isFinite(a.s[0]) || !Number.isFinite(b.s[0])) continue;
          const ax0 = ax.X(a.s[0]), ay0 = ax.Y(a.s[1]), bx = ax.X(b.s[0]), by = ax.Y(b.s[1]);
          const dx = bx - ax0, dy = by - ay0, L2 = dx * dx + dy * dy;
          let u = L2 ? ((x - ax0) * dx + (y - ay0) * dy) / L2 : 0;
          u = Math.max(0, Math.min(1, u));
          const d = Math.hypot(ax0 + u * dx - x, ay0 + u * dy - y);
          if (d < bd) { bd = d; best = { a, b, u }; }
        }
      }
      let t;
      if (best) {
        const { a, b, u } = best;
        const s0 = [a.s[0] + u * (b.s[0] - a.s[0]), a.s[1] + u * (b.s[1] - a.s[1])];
        // gain from the magnitude condition at the snapped point, then the exact pole
        const Kc = C.div(M.pval(rl.den, s0), M.pval(rl.num, s0));
        let K = Math.max(0, -Kc[0]);
        if (!Number.isFinite(K)) K = b.K;
        const rs = M.roots(M.padd(rl.den, M.pscale(rl.num, K)));
        let s = rs.reduce((p, q) => (Math.hypot(q[0] - s0[0], q[1] - s0[1]) < Math.hypot(p[0] - s0[0], p[1] - s0[1]) ? q : p), rs[0] || s0);
        const { wn, z, os } = rootInfo(s);
        const L = C.div(M.pval(rl.num, s), M.pval(rl.den, s));
        t = { s, on: true, lines: [`Gain K = ${fmt(K)}`, `Pole: ${fmtC(s)}`, `Damping ζ = ${fmt(z, 3)}`, `Overshoot = ${fmt(os, 3)} %`,
          `Frequency ωn = ${fmt(wn)} rad/s`, `∠G(s) = ${fmt(C.arg(L) * DEG, 4)}°`] };
        selK = K; clPoles = rs;
        if (onK) onK(K, rs);
      } else {
        const s = [ax.ix(x), ax.iy(y)];
        const L = C.div(M.pval(rl.num, s), M.pval(rl.den, s));
        const ang = C.arg(L) * DEG;
        t = { s, on: false, lines: [`s = ${fmtC(s, 3)}`, `∠G(s) = ${fmt(ang, 4)}°`, `not on the locus:`, `angle condition needs ±180°`, `1/|G(s)| = ${fmt(1 / C.abs(L), 3)}`] };
      }
      tips = add ? tips.concat([t]) : [t];
    };
    viewOps(spec, () => ax, { equal: true, save: a => { view = { xlim: a.xlim, ylim: a.ylim }; } });
    return new LP.Figure(spec);
  }
  // ranges of K > 0 with a stable closed loop (negative feedback)
  function stableRanges(G, rl) {
    const ks = [...new Set(rl.crossings.map(c => c.K).filter(k => k > 0 && Number.isFinite(k)))].sort((a, b) => a - b);
    const stableAt = K => M.roots(M.padd(rl.den, M.pscale(rl.num, K))).every(r => r[0] < -1e-9 * Math.max(1, C.abs(r)));
    const edges = [0].concat(ks).concat([Infinity]), out = [];
    for (let i = 0; i < edges.length - 1; i++) {
      const a = edges[i], b = edges[i + 1];
      const mid = b === Infinity ? (a ? a * 10 : 1) : a === 0 ? b / 10 : Math.sqrt(a * b);
      if (stableAt(mid)) {
        if (out.length && out[out.length - 1][1] === a) out[out.length - 1][1] = b; else out.push([a, b]);
      }
    }
    return out;
  }

  // ------------------------------------------------------------------- Bode
  function bodePlot() {
    const spec = { name: 'Bode plot', file: 'bode', height: 520 };
    spec.opts = { margins: false, asymptotes: false };
    let G = null, bd = null, mg = null, asy = null, xv = null, home = null, yv = [null, null], yhome = [null, null], tips = [], axs = [];
    spec.set = (g) => {
      G = g; tips = [];
      bd = M.bode(G); mg = M.margins(G); asy = M.bodeAsymptotes(G);
      xv = bd.range.slice(); home = xv.slice();
      const fin = a => a.filter(Number.isFinite);
      const mm = fin(bd.mag), pp = fin(bd.phase);
      const lo = Math.min(...mm), hi = Math.max(...mm);
      const m0 = Math.floor(Math.max(lo, hi - 200) / 20) * 20 - (lo % 20 === 0 ? 0 : 0), m1 = Math.ceil(hi / 20) * 20;
      yhome[0] = [Math.min(m0, -20), Math.max(m1, 20)].map((v, k) => v + (k ? 5 : -5));
      const p0 = Math.floor(Math.min(...pp) / 45) * 45, p1 = Math.ceil(Math.max(...pp) / 45) * 45;
      yhome[1] = [Math.min(p0, Math.max(...pp) - 90, -180) - 10, Math.max(p1, Math.min(...pp) + 90) + 10];
      yv = yhome.map(v => v.slice());
      spec.margins = mg;
    };
    spec.reset = () => { xv = home.slice(); yv = yhome.map(v => v.slice()); };
    spec.clear = () => { tips = []; };
    const phaseTicks = (lo, hi) => {
      const span = hi - lo, st = span > 720 ? 180 : span > 360 ? 90 : span > 135 ? 45 : span > 60 ? 15 : null;
      if (!st) return null;
      const out = [];
      for (let v = Math.ceil(lo / st) * st; v <= hi; v += st) out.push(v);
      return out;
    };
    spec.draw = (P, pal, W, H) => {
      if (!xv) return;
      const gap = 26, top = MARGIN.t + (spec.opts.margins ? 12 : 0);
      const h = (H - top - MARGIN.b - gap) / 2, w = W - MARGIN.l - MARGIN.r;
      const am = new LP.Axes({ x: MARGIN.l, y: top, w, h, xlog: true, xlim: xv.slice(), ylim: yv[0].slice(), ylabel: 'Magnitude (dB)', title: 'Bode plot' });
      const ap = new LP.Axes({ x: MARGIN.l, y: top + h + gap, w, h, xlog: true, xlim: xv.slice(), ylim: yv[1].slice(), ylabel: 'Phase (deg)', xlabel: 'Frequency ω (rad/s)' });
      axs = [am, ap];
      if (spec.opts.margins && mg) {
        const g = mg.GM ? `Gm = ${fmt(mg.GM.gmdB, 4)} dB (at ${fmt(mg.GM.w)} rad/s)` : 'Gm = ∞';
        const p = mg.PM ? `Pm = ${fmt(mg.PM.pm, 4)}° (at ${fmt(mg.PM.w)} rad/s)` : 'Pm = ∞';
        am.title = 'Bode plot';
        P.text(MARGIN.l + w / 2, top - 8, g + ',   ' + p, { size: 11, color: pal.fg, align: 'center', base: 'bottom' });
        P.text(MARGIN.l + w / 2, top - 24, 'Bode plot', { size: 12.5, color: pal.fg, align: 'center', base: 'bottom', bold: true });
        am.title = '';
      }
      am.drawFrame(P, pal, { noXLabels: true });
      ap.drawFrame(P, pal, { yticks: phaseTicks(yv[1][0], yv[1][1]) });
      if (!bd) return;
      // denser curve across the current view (zoom keeps detail)
      const ws = M.freqGrid(M.tfRoots(G).zeros, M.tfRoots(G).poles, [Math.min(xv[0], bd.range[0]), Math.max(xv[1], bd.range[1])], 900)
        .filter(x => x >= xv[0] / 1.01 && x <= xv[1] * 1.01);
      const mags = ws.map(x => 20 * Math.log10(C.abs(M.freqresp(G, x)))), phs = ws.map(bd.phaseAt);
      P.clip(am.x, am.y, am.w, am.h);
      if (spec.opts.margins) P.line(am.x, am.Y(0), am.x + am.w, am.Y(0), { stroke: pal.muted, width: 1, dash: [5, 4] });
      if (spec.opts.asymptotes) {
        const wa = [xv[0]].concat(asy.breaks.filter(b => b > xv[0] && b < xv[1])).concat([xv[1]]);
        am.plot(P, wa, wa.map(asy.mag), { stroke: pal.c2, width: 1.6, dash: [7, 4] });
      }
      am.plot(P, ws, mags, { stroke: pal.c1, width: 2 });
      P.unclip();
      P.clip(ap.x, ap.y, ap.w, ap.h);
      if (spec.opts.asymptotes) {
        const wa = M.logspace(xv[0], xv[1], 600);
        ap.plot(P, wa, wa.map(asy.phase), { stroke: pal.c2, width: 1.6, dash: [7, 4] });
      }
      ap.plot(P, ws, phs, { stroke: pal.c1, width: 2 });
      if (spec.opts.margins && mg) {
        // -180 + k 360 line nearest the phase at the gain crossover
        const ref = mg.PM ? mg.PM.phase : phs[Math.floor(phs.length / 2)];
        const l180 = -180 + 360 * Math.round((ref + 180) / 360);
        ap.plot(P, [xv[0], xv[1]], [l180, l180], { stroke: pal.muted, width: 1, dash: [5, 4] });
        for (const g of mg.gms) {
          if (!(g.w > 0)) continue;
          const X = am.X(g.w);
          P.unclip(); P.clip(am.x, am.y, am.w, am.h);
          P.line(X, am.Y(0), X, am.Y(-g.gmdB), { stroke: g === mg.GM ? pal.c5 : pal.muted, width: 1.6 });
          P.circle(X, am.Y(-g.gmdB), 3, { fill: g === mg.GM ? pal.c5 : pal.muted });
          P.unclip(); P.clip(ap.x, ap.y, ap.w, ap.h);
          P.line(X, ap.y, X, ap.y + ap.h, { stroke: pal.grid, width: 1, dash: [2, 3] });
          P.circle(X, ap.Y(g.phase), 3, { fill: g === mg.GM ? pal.c5 : pal.muted });
        }
        for (const p of mg.pms) {
          const X = ap.X(p.w), base = -180 + 360 * Math.round((p.phase + 180) / 360);
          P.line(X, ap.Y(base), X, ap.Y(p.phase), { stroke: p === mg.PM ? pal.c3 : pal.muted, width: 1.6 });
          P.circle(X, ap.Y(p.phase), 3, { fill: p === mg.PM ? pal.c3 : pal.muted });
          P.unclip(); P.clip(am.x, am.y, am.w, am.h);
          P.line(X, am.y, X, am.y + am.h, { stroke: pal.grid, width: 1, dash: [2, 3] });
          P.circle(X, am.Y(0), 3, { fill: p === mg.PM ? pal.c3 : pal.muted });
          P.unclip(); P.clip(ap.x, ap.y, ap.w, ap.h);
        }
      }
      P.unclip();
      for (const t of tips) {
        const mag = 20 * Math.log10(C.abs(M.freqresp(G, t.w))), ph = bd.phaseAt(t.w);
        for (const a of axs) {
          const X = a.X(t.w);
          if (X < a.x || X > a.x + a.w) continue;
          P.clip(a.x, a.y, a.w, a.h);
          P.line(X, a.y, X, a.y + a.h, { stroke: pal.muted, width: 0.8, dash: [3, 3] });
          P.unclip();
        }
        const a = axs[t.panel], v = t.panel ? ph : mag;
        P.clip(a.x, a.y, a.w, a.h);
        LP.tip(P, pal, a, a.X(t.w), a.Y(v), [`ω = ${fmt(t.w)} rad/s`, `|G| = ${fmt(mag, 4)} dB (${fmt(Math.pow(10, mag / 20), 4)})`, `∠G = ${fmt(ph, 4)}°`]);
        P.unclip();
      }
      am.drawBox(P, pal); ap.drawBox(P, pal);
      if (spec.opts.asymptotes) LP.legend(P, pal, am, [{ label: 'exact', color: pal.c1 }, { label: 'asymptotes', color: pal.c2, dash: [7, 4] }], 'sw');
    };
    spec.click = (x, y, add) => {
      const k = axs.findIndex(a => a.contains(x, y));
      if (k < 0 || !G) return;
      const t = { w: axs[k].ix(x), panel: k };
      tips = add ? tips.concat([t]) : [t];
    };
    spec.wheel = (x, y, f, shift) => {
      const k = axs.findIndex(a => a.contains(x, y)); if (k < 0) return;
      const a = axs[k];
      if (shift) { a.zoom(x, y, f, 'y'); yv[k] = a.ylim; } else { a.zoom(x, y, f, 'x'); xv = a.xlim; }
    };
    spec.drag = (dx, dy, x, y) => {
      const k = axs.findIndex(a => a.contains(x, y)); if (k < 0) return;
      const a = axs[k];
      a.pan(dx, dy, 'xy'); xv = a.xlim; yv[k] = a.ylim;
      axs.forEach(b => { b.xlim = xv.slice(); });
    };
    return new LP.Figure(spec);
  }

  // ----------------------------------------------------------------- Nyquist
  function nyquistPlot() {
    const spec = { name: 'Nyquist plot', file: 'nyquist', height: 480 };
    spec.opts = { margins: false, mirror: true };
    let G = null, pos = [], neg = [], arcs = [], mg = null, view = null, home = null, tips = [], ax = null, ph = null;
    spec.set = (g) => {
      G = g; tips = [];
      const { zeros: zs, poles: ps } = M.tfRoots(G);
      ph = M.phaseFn(G, zs, ps);
      const [a, b] = M.freqRange(zs, ps);
      const ws = M.freqGrid(zs, ps, [a / 100, b * 100], 2500);
      const jw = ps.filter(p => Math.abs(p[0]) <= 1e-9 * Math.max(1, C.abs(p)) && p[1] >= 0);
      const finite0 = !jw.some(p => p[1] === 0);
      const w = (finite0 ? [0] : []).concat(ws.filter(x => !jw.some(p => Math.abs(x - p[1]) < 1e-9 * Math.max(1, p[1]))));
      pos = w.map(x => ({ w: x, L: M.freqresp(G, x) }));
      // add the point at infinity
      const Linf = M.relDeg(G) > 0 ? [0, 0] : M.relDeg(G) === 0 ? [M.strip(G.num)[0] / M.strip(G.den)[0], 0] : null;
      if (Linf) pos.push({ w: Infinity, L: Linf });
      neg = pos.map(p => ({ w: -p.w, L: [p.L[0], -p.L[1]] }));
      // arcs at infinity for poles on the imaginary axis (clockwise, q x 180 deg)
      arcs = [];
      const mult = {};
      for (const p of ps) if (Math.abs(p[0]) <= 1e-9 * Math.max(1, C.abs(p)) && p[1] >= 0) { const k = p[1].toPrecision(8); mult[k] = (mult[k] || 0) + 1; }
      for (const k in mult) {
        const w0 = +k, q = mult[k], eps = 1e-6 * Math.max(1, w0);
        const thA = w0 === 0 ? -ph(eps) / DEG : C.arg(M.freqresp(G, w0 - eps));
        arcs.push({ w0, q, th0: thA, th1: thA - q * Math.PI });
        if (w0 > 0) { const thB = -C.arg(M.freqresp(G, w0 + eps)); arcs.push({ w0: -w0, q, th0: thB, th1: thB - q * Math.PI }); }
      }
      mg = M.margins(G);
      // view: the curve, -1 and the origin; with poles on the jw axis, cut the huge part
      const absL = pos.map(p => C.abs(p.L)).filter(Number.isFinite).sort((x, y) => x - y);
      const cap = arcs.length ? Math.max(2, absL[Math.floor(absL.length * 0.7)] || 2) : Infinity;
      const pts = pos.concat(neg).filter(p => C.abs(p.L) <= cap).map(p => p.L).concat([[-1, 0], [0, 0]]);
      home = symY(boundsOf(pts, 0.12, 1));
      view = JSON.parse(JSON.stringify(home));
      // Nyquist count
      const P0 = M.rhpCount(ps);
      const cl = M.roots(M.clPoly(G, 1, -1));
      const Z = M.rhpCount(cl), onAxis = M.jwCount(cl);
      let dmin = Infinity, wmin = 0;
      for (const p of pos) { const d = Math.hypot(p.L[0] + 1, p.L[1]); if (d < dmin) { dmin = d; wmin = p.w; } }
      spec.count = { P: P0, Z, N: Z - P0, onAxis, jw: jw.length, dmin, wmin, cl };
      spec.margins = mg;
    };
    spec.reset = () => { view = JSON.parse(JSON.stringify(home)); };
    spec.clear = () => { tips = []; };
    spec.draw = (P, pal, W, H) => {
      ax = plainAxes(W, H, view, { equal: true, title: 'Nyquist plot', xlabel: 'Real axis', ylabel: 'Imaginary axis' });
      ax.drawFrame(P, pal, { zeroLines: true });
      if (!G) return;
      P.clip(ax.x, ax.y, ax.w, ax.h);
      if (spec.opts.disk) {   // |1 + L| < 1: the LQR loop never enters this disk (Kalman inequality)
        const dpts = Array.from({ length: 181 }, (_, k) => [ax.X(-1 + Math.cos(k * Math.PI / 90)), ax.Y(Math.sin(k * Math.PI / 90))]);
        P.path(dpts, { fill: pal.shade, stroke: pal.muted, width: 0.8, close: true });
      }
      if (spec.opts.margins) {
        const cpts = Array.from({ length: 181 }, (_, k) => [ax.X(Math.cos(k * Math.PI / 90)), ax.Y(Math.sin(k * Math.PI / 90))]);
        P.path(cpts, { stroke: pal.muted, width: 1, dash: [4, 4] });
      }
      // arcs at infinity: drawn near the edge of the view (schematic)
      const Rarc = 0.94 * Math.min(Math.max(Math.abs(ax.xlim[0]), Math.abs(ax.xlim[1])), Math.max(Math.abs(ax.ylim[0]), Math.abs(ax.ylim[1])));
      for (const a of arcs) {
        if (a.w0 < 0 && !spec.opts.mirror) continue;
        const n = 60, pts = [];
        for (let k = 0; k <= n; k++) { const th = a.th0 + (a.th1 - a.th0) * k / n; pts.push([ax.X(Rarc * Math.cos(th)), ax.Y(Rarc * Math.sin(th))]); }
        P.path(pts, { stroke: pal.c4, width: 1.4, dash: [2, 4] });
        const mid = pts[Math.floor(n / 2)], nx = pts[Math.floor(n / 2) + 1];
        P.arrow(mid[0], mid[1], Math.atan2(nx[1] - mid[1], nx[0] - mid[0]), 6, pal.c4);
      }
      if (spec.opts.mirror) ax.plot(P, neg.map(p => p.L[0]), neg.map(p => p.L[1]), { stroke: pal.c2, width: 1.7, dash: [6, 4] });
      ax.plot(P, pos.map(p => p.L[0]), pos.map(p => p.L[1]), { stroke: pal.c1, width: 2 });
      // arrows along the visible part (direction of increasing omega)
      const arrowsOn = (list, color, rev) => {
        const vis = [];
        for (let k = 0; k < list.length; k++) {
          const X = ax.X(list[k].L[0]), Y = ax.Y(list[k].L[1]);
          if (ax.contains(X, Y)) vis.push([X, Y, k]);
        }
        if (vis.length < 6) return;
        let len = 0; const cum = [0];
        for (let k = 1; k < vis.length; k++) { len += Math.hypot(vis[k][0] - vis[k - 1][0], vis[k][1] - vis[k - 1][1]); cum.push(len); }
        for (const f of [0.2, 0.5, 0.8]) {
          const target = f * len, k = Math.max(1, cum.findIndex(c => c >= target));
          const a = vis[k - 1], b = vis[k];
          if (!b || Math.hypot(b[0] - a[0], b[1] - a[1]) < 0.01) continue;
          let ang = Math.atan2(b[1] - a[1], b[0] - a[0]);
          if (rev) ang += Math.PI;
          P.arrow(b[0], b[1], ang, 7, color);
        }
      };
      arrowsOn(pos, pal.c1, false);
      if (spec.opts.mirror) arrowsOn(neg, pal.c2, true);
      // critical point
      const cx = ax.X(-1), cy = ax.Y(0);
      P.line(cx - 7, cy, cx + 7, cy, { stroke: pal.c5, width: 2.2 }); P.line(cx, cy - 7, cx, cy + 7, { stroke: pal.c5, width: 2.2 });
      P.text(cx - 6, cy + 14, '−1', { size: 10.5, color: pal.c5, align: 'right' });
      if (spec.opts.margins && mg) {
        for (const g of mg.gms) {
          const L = M.freqresp(G, g.w), X = ax.X(L[0]), Y = ax.Y(L[1]);
          P.circle(X, Y, 4, { fill: g === mg.GM ? pal.c5 : pal.muted });
          if (g === mg.GM) P.text(X + 6, Y - 9, `−1/GM = ${fmt(L[0], 3)}`, { size: 10.5, color: pal.c5 });
        }
        for (const p of mg.pms) {
          const L = M.freqresp(G, p.w), X = ax.X(L[0]), Y = ax.Y(L[1]);
          P.line(ax.X(0), ax.Y(0), X, Y, { stroke: p === mg.PM ? pal.c3 : pal.muted, width: 1.4 });
          P.circle(X, Y, 4, { fill: p === mg.PM ? pal.c3 : pal.muted });
          if (p === mg.PM) P.text(X + 6, Y + 12, `PM = ${fmt(p.pm, 3)}°`, { size: 10.5, color: pal.c3 });
        }
        // distance to -1
        const c = spec.count, L = M.freqresp(G, c.wmin);
        if (Number.isFinite(c.dmin) && c.dmin > 0) P.line(cx, cy, ax.X(L[0]), ax.Y(L[1]), { stroke: pal.c6, width: 1.2, dash: [3, 3] });
      }
      for (const t of tips) {
        const L = t.mirror ? [t.L[0], -t.L[1]] : t.L;
        LP.tip(P, pal, ax, ax.X(L[0]), ax.Y(L[1]), [`ω = ${fmt(t.mirror ? -t.w : t.w)} rad/s`, `G(jω) = ${fmtC(L, 4)}`, `|G| = ${fmt(C.abs(L), 4)}, ∠G = ${fmt(C.arg(L) * DEG, 4)}°`,
          `distance to −1: ${fmt(Math.hypot(L[0] + 1, L[1]), 4)}`]);
      }
      P.unclip();
      ax.drawBox(P, pal);
      LP.legend(P, pal, ax, [{ label: 'ω > 0', color: pal.c1 }].concat(spec.opts.mirror ? [{ label: 'ω < 0 (mirror)', color: pal.c2, dash: [6, 4] }] : [])
        .concat(arcs.length ? [{ label: 'arc at ∞ (jω-axis pole)', color: pal.c4, dash: [2, 4] }] : []), 'ne');
    };
    spec.click = (x, y, add) => {
      if (!ax || !G) return;
      let best = null, bd = 14;
      const scan = (list, mirror) => list.forEach((p, k) => {
        if (!Number.isFinite(p.w) || k === 0 && false) return;
        const d = Math.hypot(ax.X(p.L[0]) - x, ax.Y(p.L[1]) - y);
        if (d < bd) { bd = d; best = { w: Math.abs(p.w), L: pos[k].L, mirror }; }
      });
      scan(pos, false);
      if (spec.opts.mirror) scan(neg, true);
      if (!best) return;
      // refine omega by a golden search on the distance to the click
      tips = add ? tips.concat([best]) : [best];
    };
    viewOps(spec, () => ax, { equal: true, save: a => { view = { xlim: a.xlim, ylim: a.ylim }; } });
    return new LP.Figure(spec);
  }

  // ---------------------------------------------------------- time responses
  // series: [{t, y, color, label, dash, width}], extras(P, pal, ax): markers
  function timePlot(name, file, height = 300) {
    const spec = { name, file, height };
    let series = [], extras = null, view = null, home = null, tips = [], ax = null, ylabel = '', title = name, impulses = [];
    spec.set = (o) => {
      series = o.series; extras = o.extras || null; ylabel = o.ylabel || 'Amplitude'; title = o.title || name; impulses = o.impulses || [];
      if (!o.keepTips) tips = [];
      const t1 = Math.max(...series.map(s => s.t[s.t.length - 1]));
      let lo = Infinity, hi = -Infinity;
      for (const s of series) for (const v of s.y) if (Number.isFinite(v)) { lo = Math.min(lo, v); hi = Math.max(hi, v); }
      if (!Number.isFinite(lo)) { lo = -1; hi = 1; }
      if (o.includeZero !== false) { lo = Math.min(lo, 0); hi = Math.max(hi, 0); }
      if (hi - lo < 1e-12) { lo -= 1; hi += 1; }
      const pad = 0.08 * (hi - lo);
      home = { xlim: [0, t1], ylim: [lo - pad, hi + pad] };
      if (!o.keepView || !view) view = JSON.parse(JSON.stringify(home));
    };
    spec.reset = () => { view = JSON.parse(JSON.stringify(home)); };
    spec.clear = () => { tips = []; };
    spec.draw = (P, pal, W, H) => {
      ax = plainAxes(W, H, view || { xlim: [0, 1], ylim: [-1, 1] }, { title, xlabel: 'Time t (s)', ylabel });
      ax.drawFrame(P, pal, { zeroLines: true });
      P.clip(ax.x, ax.y, ax.w, ax.h);
      for (const s of series) ax.plot(P, s.t, s.y, { stroke: pal[s.color] || s.color, width: s.width || 2, dash: s.dash });
      for (const im of impulses) {   // impulse at t = 0 drawn as an arrow
        const X = ax.X(0) + 2, Y0 = ax.Y(0), Y1 = ax.y + 14 + (im.k || 0) * 12;
        P.line(X, Y0, X, Y1, { stroke: pal[im.color] || im.color, width: 2 });
        P.arrow(X, Y1, -Math.PI / 2, 6, pal[im.color] || im.color);
        P.text(X + 8, Y1 + 4, im.label, { size: 10.5, color: pal[im.color] || im.color });
      }
      if (extras) extras(P, pal, ax);
      for (const t of tips) LP.tip(P, pal, ax, ax.X(t.t), ax.Y(t.y), t.lines, pal[t.color] || t.color);
      P.unclip();
      ax.drawBox(P, pal);
      const leg = series.filter(s => s.label);
      if (leg.length > 1) LP.legend(P, pal, ax, leg.map(s => ({ label: s.label, color: pal[s.color] || s.color, dash: s.dash })), spec.legendAt || 'se');
    };
    spec.click = (x, y, add) => {
      if (!ax || !series.length) return;
      let best = null, bd = Infinity;
      for (const s of series) {
        const tt = ax.ix(x), n = s.t.length, t1 = s.t[n - 1];
        if (tt < 0 || tt > t1) continue;
        const k = Math.round(tt / t1 * (n - 1));
        for (let j = Math.max(0, k - 3); j <= Math.min(n - 1, k + 3); j++) {
          const d = Math.hypot(ax.X(s.t[j]) - x, ax.Y(s.y[j]) - y);
          if (d < bd) { bd = d; best = { s, j }; }
        }
      }
      if (!best || bd > 40) {
        const t = { t: ax.ix(x), y: ax.iy(y), color: 'muted', lines: [`t = ${fmt(ax.ix(x))} s`, `value = ${fmt(ax.iy(y))}`] };
        tips = add ? tips.concat([t]) : [t];
        return;
      }
      const { s, j } = best;
      const t = { t: s.t[j], y: s.y[j], color: s.color, lines: [(s.label ? s.label + ':  ' : '') + `t = ${fmt(s.t[j])} s`, `value = ${fmt(s.y[j])}`] };
      tips = add ? tips.concat([t]) : [t];
    };
    viewOps(spec, () => ax, { save: a => { view = { xlim: a.xlim, ylim: a.ylim }; } });
    return new LP.Figure(spec);
  }

  window.LabFigures = { pzMap, rootLocus, bodePlot, nyquistPlot, timePlot, rootInfo };
})();
