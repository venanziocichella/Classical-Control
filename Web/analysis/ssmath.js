/* ssmath.js - state-space numerics for ControlScope (Linear Controls notes, Ch. 12-21).
 * Matrices are arrays of rows. Single input, single output unless noted.
 *   ctrb/obsv, PBH tests, stability classification, Lyapunov equation,
 *   Gramians and minimum-energy input, ZOH discretization, canonical forms,
 *   Ackermann pole placement, LQR/LQE (algebraic Riccati equation by the
 *   matrix sign function), multi-input simulation with zero-order hold.
 */
(function () {
  'use strict';
  const M = window.LabMath, { C } = M;

  const T = A => (A.length ? A[0].map((_, j) => A.map(r => r[j])) : []);
  const inv = A => M.solve(A, M.eye(A.length));
  const mv = (A, x) => A.map(r => r.reduce((s, a, j) => s + a * x[j], 0));
  const colv = v => v.map(x => [x]);
  const hstack = (...Ms) => Ms[0].map((_, i) => [].concat(...Ms.map(m => m[i])));
  const vstack = (...Ms) => [].concat(...Ms.map(m => m.map(r => r.slice())));
  const sym = P => P.map((r, i) => r.map((v, j) => 0.5 * (v + P[j][i])));
  const nrm1 = A => Math.max(0, ...A[0].map((_, j) => A.reduce((s, r) => s + Math.abs(r[j]), 0)));

  function ctrb(A, B) {
    const n = A.length, blocks = [B];
    let P = B;
    for (let k = 1; k < n; k++) { P = M.mmul(A, P); blocks.push(P); }
    return hstack(...blocks);
  }
  function obsv(A, Cm) {
    const n = A.length, blocks = [Cm];
    let P = Cm;
    for (let k = 1; k < n; k++) { P = M.mmul(P, A); blocks.push(P); }
    return vstack(...blocks);
  }

  // rank of a complex matrix (entries [re, im])
  function crank(Z) {
    const a = Z.map(r => r.map(z => [z[0], z[1]])), rows = a.length, cols = rows ? a[0].length : 0;
    const scale = Math.max(1e-300, ...a.flat().map(C.abs));
    const tol = 1e-8 * scale * Math.max(rows, cols);
    let r = 0;
    for (let c = 0; c < cols && r < rows; c++) {
      let p = r;
      for (let i = r + 1; i < rows; i++) if (C.abs(a[i][c]) > C.abs(a[p][c])) p = i;
      if (C.abs(a[p][c]) <= tol) continue;
      [a[r], a[p]] = [a[p], a[r]];
      for (let i = r + 1; i < rows; i++) {
        const f = C.div(a[i][c], a[r][c]);
        for (let j = c; j < cols; j++) a[i][j] = C.sub(a[i][j], C.mul(f, a[r][j]));
      }
      r++;
    }
    return r;
  }
  const toC = A => A.map(r => r.map(v => [v, 0]));
  // lambda I - A as a complex matrix
  const lamIA = (A, lam) => A.map((r, i) => r.map((v, j) => [(i === j ? lam[0] : 0) - v, i === j ? lam[1] : 0]));
  // distinct eigenvalues (upper half plane) with multiplicities
  function distinctEig(ev) {
    const out = [];
    for (const l of ev) {
      if (l[1] < 0) continue;
      const hit = out.find(o => Math.hypot(o.l[0] - l[0], o.l[1] - l[1]) < 1e-6 * Math.max(1, C.abs(l)));
      if (hit) hit.m++; else out.push({ l, m: 1 });
    }
    return out;
  }
  // PBH: which eigenvalues are uncontrollable / unobservable
  function pbh(A, B, Cm) {
    const n = A.length, ev = M.eig(A);
    return distinctEig(ev).map(({ l, m }) => {
      const L = lamIA(A, l);
      const rc = B ? crank(L.map((r, i) => r.concat(B[i].map(v => [v, 0])))) : n;
      const ro = Cm ? crank(L.concat(toC(Cm))) : n;
      return { l, m, controllable: rc === n, observable: ro === n, geo: n - crank(L) };
    });
  }
  // Ch. 16: asymptotically stable / marginally stable / unstable
  function classify(A) {
    const ev = M.eig(A), info = distinctEig(ev);
    const tol = l => 1e-9 * Math.max(1, C.abs(l));
    if (ev.some(l => l[0] > tol(l))) return { kind: 'unstable', why: 'an eigenvalue has positive real part' };
    const jw = info.filter(o => Math.abs(o.l[0]) <= tol(o.l));
    if (!jw.length) return { kind: 'asymptotically stable', why: 'every eigenvalue has negative real part' };
    const L = M.eig(A);
    for (const o of jw) {
      const geo = A.length - crank(lamIA(A, o.l));
      if (geo < o.m) return { kind: 'unstable', why: `the eigenvalue ${M.fmtC(o.l)} on the imaginary axis is repeated without enough eigenvectors (Jordan block: t·e^{λt} terms)` };
    }
    return { kind: 'marginally stable', why: 'eigenvalues on the imaginary axis are simple (or semisimple): bounded, non-decaying modes' };
  }

  // A'P + P A = -Q (Kronecker form)
  function lyap(A, Q) {
    const n = A.length, N = n * n, K = M.zeros(N, N), rhs = [];
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) {
      const row = i * n + j;
      for (let k = 0; k < n; k++) { K[row][k * n + j] += A[k][i]; K[row][i * n + k] += A[k][j]; }
      rhs.push([-Q[i][j]]);
    }
    const v = M.solve(K, rhs);
    const P = M.zeros(n, n);
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) P[i][j] = v[i * n + j][0];
    return sym(P);
  }
  const posDef = P => M.eig(P).every(l => l[0] > 1e-12 * Math.max(1, nrm1(P)));

  // Algebraic Riccati equation A'P + PA - P B R^-1 B' P + Q = 0 (stabilizing solution)
  function care(A, B, Q, R) {
    const n = A.length;
    const Ri = inv(R), S = M.mmul(M.mmul(B, Ri), T(B));
    const H = M.zeros(2 * n, 2 * n);
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) {
      H[i][j] = A[i][j]; H[i][j + n] = -S[i][j]; H[i + n][j] = -Q[i][j]; H[i + n][j + n] = -A[j][i];
    }
    // matrix sign function, determinant scaling
    let Z = H;
    for (let it = 0; it < 100; it++) {
      const Zi = inv(Z);
      const d = Math.abs(detOf(Z));
      const c = d > 0 && Number.isFinite(d) ? Math.pow(d, 1 / (2 * n)) : 1;
      const Zn = Z.map((r, i) => r.map((v, j) => 0.5 * (v / c + c * Zi[i][j])));
      const diff = nrm1(M.madd(Zn, Z, -1)), sz = nrm1(Zn);
      Z = Zn;
      if (diff <= 1e-13 * sz) break;
    }
    const W11 = Z.slice(0, n).map(r => r.slice(0, n)), W12 = Z.slice(0, n).map(r => r.slice(n));
    const W21 = Z.slice(n).map(r => r.slice(0, n)), W22 = Z.slice(n).map(r => r.slice(n));
    const Mm = vstack(W12, M.madd(W22, M.eye(n)));
    const Nn = vstack(M.madd(W11, M.eye(n)), W21);
    const MtM = M.mmul(T(Mm), Mm), MtN = M.mmul(T(Mm), Nn);
    const P = sym(M.mscale(M.solve(MtM, MtN), -1));
    // residual check
    const res = M.madd(M.madd(M.mmul(T(A), P), M.mmul(P, A)), M.madd(Q, M.mmul(M.mmul(P, S), P), -1));
    const r = nrm1(res) / Math.max(1, nrm1(P), nrm1(Q));
    if (!Number.isFinite(r) || r > 1e-6) throw new Error('No stabilizing Riccati solution: check that (A, B) is stabilizable and (A, Q) is detectable.');
    return P;
  }
  function detOf(A) {   // LU determinant
    const n = A.length, a = A.map(r => r.slice());
    let d = 1;
    for (let k = 0; k < n; k++) {
      let p = k;
      for (let i = k + 1; i < n; i++) if (Math.abs(a[i][k]) > Math.abs(a[p][k])) p = i;
      if (a[p][k] === 0) return 0;
      if (p !== k) { [a[k], a[p]] = [a[p], a[k]]; d = -d; }
      d *= a[k][k];
      for (let i = k + 1; i < n; i++) { const f = a[i][k] / a[k][k]; for (let j = k; j < n; j++) a[i][j] -= f * a[k][j]; }
    }
    return d;
  }
  function lqr(A, B, Q, R) {
    const P = care(A, B, Q, R);
    const K = M.mmul(M.mmul(inv(R), T(B)), P);
    return { K, P, eig: M.eig(M.madd(A, M.mmul(B, K), -1)) };
  }
  // Kalman filter: x' = Ax + Bu + E w, y = Cx + v, E[w w'] = W, E[v v'] = V
  function lqe(A, E, Cm, W, V) {
    const P = care(T(A), T(Cm), M.mmul(M.mmul(E, W), T(E)), V);
    const L = M.mmul(M.mmul(P, T(Cm)), inv(V));
    return { L, P, eig: M.eig(M.madd(A, M.mmul(L, Cm), -1)) };
  }

  // Ackermann: K = [0 ... 0 1] Ctrb^-1 phi(A), single input
  function place(A, B, poles) {
    const n = A.length;
    if (poles.length !== n) throw new Error(`Give ${n} eigenvalue${n > 1 ? 's' : ''} (one per state).`);
    const Cc = ctrb(A, B);
    if (M.rank(Cc) < n) throw new Error('(A, B) is not controllable: some eigenvalues cannot be moved (see the PBH test).');
    const phi = M.poly(poles);   // monic, descending
    let PhiA = M.zeros(n, n), Ak = M.eye(n);
    for (let k = n; k >= 0; k--) { PhiA = M.madd(PhiA, Ak, phi[k]); Ak = M.mmul(Ak, A); }
    const en = [new Array(n).fill(0)]; en[0][n - 1] = 1;
    const K = M.mmul(M.mmul(en, inv(Cc)), PhiA);
    return K;
  }
  function placeObs(A, Cm, poles) {
    const n = A.length;
    if (M.rank(obsv(A, Cm)) < n) throw new Error('(A, C) is not observable: some error eigenvalues cannot be moved (see the PBH test).');
    return T(place(T(A), T(Cm), poles));
  }
  // complex list "-3+2j, -3-2j, -5" (conjugates added if missing)
  function parsePoles(str) {
    const parts = str.split(/[,;]|\s{2,}/).map(s => s.trim()).filter(Boolean);
    const out = [];
    for (const p0 of parts) {
      const p = p0.replace(/\s+/g, '').replace(/−/g, '-').replace(/i/g, 'j');
      let m;
      if ((m = /^([-+]?[\d.]+(?:e[-+]?\d+)?)$/.exec(p))) out.push([+m[1], 0]);
      else if ((m = /^([-+]?[\d.]+(?:e[-+]?\d+)?)?([-+])(?:±)?([\d.]*(?:e[-+]?\d+)?)\*?j$/.exec(p))) out.push([m[1] ? +m[1] : 0, (m[2] === '-' ? -1 : 1) * (m[3] === '' ? 1 : +m[3])]);
      else if ((m = /^([-+]?[\d.]+(?:e[-+]?\d+)?)±([\d.]+(?:e[-+]?\d+)?)\*?j$/.exec(p))) { out.push([+m[1], +m[2]]); out.push([+m[1], -m[2]]); continue; }
      else if ((m = /^([-+]?[\d.]*)\*?j$/.exec(p))) out.push([0, m[1] === '' || m[1] === '+' ? 1 : m[1] === '-' ? -1 : +m[1]]);
      else throw new Error('Could not read the eigenvalue "' + p0 + '". Examples: -2, -3+4j, -1±2j.');
      if (out.some(z => !Number.isFinite(z[0]) || !Number.isFinite(z[1]))) throw new Error('Could not read "' + p0 + '".');
    }
    // add missing conjugates
    const res = [];
    for (const z of out) {
      res.push(z);
      if (z[1] !== 0 && !out.some(w => w !== z && Math.abs(w[0] - z[0]) < 1e-12 && Math.abs(w[1] + z[1]) < 1e-12)) res.push([z[0], -z[1]]);
    }
    return res;
  }

  // Gramians over [0, tf] (Simpson): Wc = int e^{-A t} B B' e^{-A' t}, Wo = int e^{A' t} C'C e^{A t}
  function gramians(A, B, Cm, tf, N = 400) {
    const n = A.length, h = tf / N;
    const Em = M.expm(M.mscale(A, -h)), Ep = M.expm(M.mscale(A, h));
    let Fm = M.eye(n), Fp = M.eye(n);
    let Wc = M.zeros(n, n), Wo = M.zeros(n, n);
    const BBt = M.mmul(B, T(B)), CtC = M.mmul(T(Cm), Cm);
    for (let k = 0; k <= N; k++) {
      const w = (k === 0 || k === N ? 1 : k % 2 ? 4 : 2) * h / 3;
      Wc = M.madd(Wc, M.mmul(M.mmul(Fm, BBt), T(Fm)), w);
      Wo = M.madd(Wo, M.mmul(M.mmul(T(Fp), CtC), Fp), w);
      Fm = M.mmul(Fm, Em); Fp = M.mmul(Fp, Ep);
    }
    return { Wc: sym(Wc), Wo: sym(Wo) };
  }
  // minimum-energy input that takes x0 to 0 at tf: u(t) = -B' e^{-A' t} Wc^-1 x0
  function minEnergy(A, B, x0, tf, t, Wc) {
    const c = M.solve(Wc, colv(x0)).map(r => r[0]);
    const n = A.length, dt = t[1] - t[0];
    const Em = M.expm(M.mscale(T(A), -dt));
    let v = c.slice();   // e^{-A' t} c
    const u = [];
    for (let k = 0; k < t.length; k++) {
      u.push(-B.reduce((s, r, i) => s + r[0] * v[i], 0));
      v = mv(Em, v);
    }
    return u;
  }

  // zero-order hold discretization
  function c2d(A, B, Ts) {
    const n = A.length, m = B[0].length, Mx = M.zeros(n + m, n + m);
    for (let i = 0; i < n; i++) { for (let j = 0; j < n; j++) Mx[i][j] = A[i][j] * Ts; for (let j = 0; j < m; j++) Mx[i][n + j] = B[i][j] * Ts; }
    const E = M.expm(Mx);
    return { Ad: E.slice(0, n).map(r => r.slice(0, n)), Bd: E.slice(0, n).map(r => r.slice(n)) };
  }
  // x' = A x + Bm u (m inputs), inputs held constant over each step (ZOH); U: m arrays of length N
  function lsimZOH(A, Bm, U, x0, t) {
    const n = A.length, N = t.length, dt = t[1] - t[0], m = Bm[0] ? Bm[0].length : 0;
    const { Ad, Bd } = m ? c2d(A, Bm, dt) : { Ad: M.expm(M.mscale(A, dt)), Bd: [] };
    const X = Array.from({ length: n }, () => new Array(N).fill(0));
    let x = x0.slice();
    for (let k = 0; k < N; k++) {
      for (let i = 0; i < n; i++) X[i][k] = x[i];
      if (k === N - 1) break;
      const xn = mv(Ad, x);
      for (let i = 0; i < n; i++) for (let j = 0; j < m; j++) xn[i] += Bd[i][j] * U[j][k];
      x = xn;
    }
    return X;
  }

  // canonical forms of G = num/den (proper)
  function canonical(G) {
    const num0 = M.strip(G.num), den0 = M.strip(G.den);
    const d0 = den0[0], den = den0.map(v => v / d0);
    let num = num0.map(v => v / d0);
    const n = den.length - 1;
    if (num.length > den.length) throw new Error('G(s) is improper.');
    num = new Array(n + 1 - num.length).fill(0).concat(num);
    const D = num[0], b = num.map((v, k) => v - D * den[k]);   // strictly proper part, descending
    const Ac = M.zeros(n, n);
    for (let i = 0; i < n - 1; i++) Ac[i][i + 1] = 1;
    for (let j = 0; j < n; j++) Ac[n - 1][j] = -den[n - j];
    const Bc = M.zeros(n, 1); if (n) Bc[n - 1][0] = 1;
    const Cc = [Array.from({ length: n }, (_, j) => b[n - j])];
    return { ccf: { A: Ac, B: Bc, C: Cc, D }, ocf: { A: T(Ac), B: T(Cc), C: T(Bc), D } };
  }
  // number of pole-zero cancellations of num/den (minimal order = n - k)
  function cancellations(G) {
    if (M.isZeroPoly(G.num)) return M.degree(G.den);
    const zs = M.roots(G.num), ps = M.roots(G.den).slice();
    let k = 0;
    for (const z of zs) {
      const i = ps.findIndex(p => Math.hypot(p[0] - z[0], p[1] - z[1]) < 1e-6 * Math.max(1, C.abs(z)));
      if (i >= 0) { ps.splice(i, 1); k++; }
    }
    return k;
  }
  // real eigenvectors of a 2 x 2 matrix (for the phase portrait)
  function eigvec2(A) {
    const ev = M.eig(A);
    return ev.filter(l => l[1] === 0).map(l => {
      const lam = l[0], a = A[0][0] - lam, b = A[0][1], c = A[1][0], d = A[1][1] - lam;
      let v = Math.hypot(a, b) > Math.hypot(c, d) ? [-b, a] : [-d, c];
      if (Math.hypot(v[0], v[1]) < 1e-14) v = [1, 0];
      const s = Math.hypot(v[0], v[1]);
      return { lam, v: [v[0] / s, v[1] / s] };
    });
  }
  // box-muller with a seed
  function randn(seed) {
    let a = seed >>> 0;
    const u = () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
    return () => Math.sqrt(-2 * Math.log(u() + 1e-300)) * Math.cos(2 * Math.PI * u());
  }

  window.LabSS = { T, inv, mv, colv, hstack, vstack, ctrb, obsv, crank, pbh, classify, lyap, posDef, care, lqr, lqe, place, placeObs, parsePoles,
    gramians, minEnergy, c2d, lsimZOH, canonical, cancellations, eigvec2, randn, detOf, distinctEig };
})();
