/* math.js - numerics of the control analysis tool (no libraries).
 *
 * Polynomials are arrays of real coefficients in DESCENDING powers, as in
 * MATLAB: [1 3 2] is s^2 + 3 s + 2. Complex numbers are [re, im].
 * Everything a MATLAB student would call: tf parsing, roots/eig, bode,
 * margin/allmargin, rlocus, nyquist, impulse/step/lsim (exact discretization
 * with the matrix exponential), stepinfo, ss2tf.
 */
(function () {
  'use strict';

  // ------------------------------------------------------------------ complex
  const C = {
    add: (a, b) => [a[0] + b[0], a[1] + b[1]],
    sub: (a, b) => [a[0] - b[0], a[1] - b[1]],
    mul: (a, b) => [a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0]],
    div(a, b) {
      const m = b[0] * b[0] + b[1] * b[1];
      return [(a[0] * b[0] + a[1] * b[1]) / m, (a[1] * b[0] - a[0] * b[1]) / m];
    },
    abs: a => Math.hypot(a[0], a[1]),
    arg: a => Math.atan2(a[1], a[0]),
  };

  // -------------------------------------------------------------- polynomials
  function strip(p) {   // drop leading zeros
    const k = p.findIndex(v => v !== 0);
    return k < 0 ? [0] : p.slice(k);
  }
  function padd(a, b) {
    const n = Math.max(a.length, b.length), r = new Array(n).fill(0);
    for (let i = 0; i < a.length; i++) r[n - a.length + i] += a[i];
    for (let i = 0; i < b.length; i++) r[n - b.length + i] += b[i];
    return strip(r);
  }
  function pmul(a, b) {
    const r = new Array(a.length + b.length - 1).fill(0);
    for (let i = 0; i < a.length; i++) for (let j = 0; j < b.length; j++) r[i + j] += a[i] * b[j];
    return strip(r);
  }
  const pscale = (a, c) => strip(a.map(v => v * c));
  const psub = (a, b) => padd(a, pscale(b, -1));
  const isZeroPoly = p => p.every(v => v === 0);
  const degree = p => strip(p).length - 1;
  function pder(p) {
    p = strip(p);
    const n = p.length - 1;
    if (n < 1) return [0];
    return p.slice(0, -1).map((a, k) => a * (n - k));
  }
  function pval(p, s) {   // complex s, Horner
    let re = 0, im = 0;
    for (const a of p) { const t = re * s[0] - im * s[1] + a; im = re * s[1] + im * s[0]; re = t; }
    return [re, im];
  }
  function pvalReal(p, x) { let v = 0; for (const a of p) v = v * x + a; return v; }
  function poly(rootsList) {   // monic polynomial with the given (complex, conjugate-closed) roots
    let p = [[1, 0]];
    for (const r of rootsList) {
      const q = new Array(p.length + 1).fill(0).map(() => [0, 0]);
      for (let i = 0; i < p.length; i++) {
        q[i] = C.add(q[i], p[i]);
        q[i + 1] = C.sub(q[i + 1], C.mul(p[i], r));
      }
      p = q;
    }
    return p.map(c => c[0]);
  }
  // polynomial in w of Re and Im of p(jw)
  function pjw(p) {
    p = strip(p);
    const n = p.length - 1, re = new Array(n + 1).fill(0), im = new Array(n + 1).fill(0);
    p.forEach((a, k) => {
      const e = n - k, sgn = [1, 1, -1, -1][e % 4];   // j^e = sgn * (1 or j)
      if (e % 2 === 0) re[k] = a * sgn; else im[k] = a * sgn;
    });
    return { re: strip(re), im: strip(im) };
  }

  // ------------------------------------------------------------ eigenvalues
  // balanc + elmhes + hqr (Numerical Recipes / EISPACK), 1-based internally.
  function eigHessenberg(a, n) {
    const wr = new Array(n + 1).fill(0), wi = new Array(n + 1).fill(0);
    let anorm = 0;
    for (let i = 1; i <= n; i++) for (let j = Math.max(i - 1, 1); j <= n; j++) anorm += Math.abs(a[i][j]);
    let nn = n, t = 0, l, m, x, y, z, w, p = 0, q = 0, r = 0, s, u, v;
    const sign = (aa, bb) => (bb >= 0 ? Math.abs(aa) : -Math.abs(aa));
    while (nn >= 1) {
      let its = 0;
      do {
        for (l = nn; l >= 2; l--) {
          s = Math.abs(a[l - 1][l - 1]) + Math.abs(a[l][l]);
          if (s === 0) s = anorm;
          if (Math.abs(a[l][l - 1]) + s === s) { a[l][l - 1] = 0; break; }
        }
        x = a[nn][nn];
        if (l === nn) {
          wr[nn] = x + t; wi[nn--] = 0;
        } else {
          y = a[nn - 1][nn - 1];
          w = a[nn][nn - 1] * a[nn - 1][nn];
          if (l === nn - 1) {
            p = 0.5 * (y - x);
            q = p * p + w;
            z = Math.sqrt(Math.abs(q));
            x += t;
            if (q >= 0) {
              z = p + sign(z, p);
              wr[nn - 1] = wr[nn] = x + z;
              if (z) wr[nn] = x - w / z;
              wi[nn - 1] = wi[nn] = 0;
            } else {
              wr[nn - 1] = wr[nn] = x + p;
              wi[nn - 1] = -(wi[nn] = z);
            }
            nn -= 2;
          } else {
            if (its === 60) throw new Error('Eigenvalue iteration did not converge.');
            if (its === 10 || its === 20 || its === 40) {
              t += x;
              for (let i = 1; i <= nn; i++) a[i][i] -= x;
              s = Math.abs(a[nn][nn - 1]) + Math.abs(a[nn - 1][nn - 2]);
              y = x = 0.75 * s;
              w = -0.4375 * s * s;
            }
            ++its;
            for (m = nn - 2; m >= l; m--) {
              z = a[m][m];
              r = x - z;
              s = y - z;
              p = (r * s - w) / a[m + 1][m] + a[m][m + 1];
              q = a[m + 1][m + 1] - z - r - s;
              r = a[m + 2][m + 1];
              s = Math.abs(p) + Math.abs(q) + Math.abs(r);
              p /= s; q /= s; r /= s;
              if (m === l) break;
              u = Math.abs(a[m][m - 1]) * (Math.abs(q) + Math.abs(r));
              v = Math.abs(p) * (Math.abs(a[m - 1][m - 1]) + Math.abs(z) + Math.abs(a[m + 1][m + 1]));
              if (u + v === v) break;
            }
            for (let i = m + 2; i <= nn; i++) {
              a[i][i - 2] = 0;
              if (i !== m + 2) a[i][i - 3] = 0;
            }
            for (let k = m; k <= nn - 1; k++) {
              if (k !== m) {
                p = a[k][k - 1];
                q = a[k + 1][k - 1];
                r = 0;
                if (k !== nn - 1) r = a[k + 2][k - 1];
                if ((x = Math.abs(p) + Math.abs(q) + Math.abs(r)) !== 0) { p /= x; q /= x; r /= x; }
              }
              if ((s = sign(Math.sqrt(p * p + q * q + r * r), p)) !== 0) {
                if (k === m) {
                  if (l !== m) a[k][k - 1] = -a[k][k - 1];
                } else a[k][k - 1] = -s * x;
                p += s;
                x = p / s; y = q / s; z = r / s; q /= p; r /= p;
                for (let j = k; j <= nn; j++) {
                  p = a[k][j] + q * a[k + 1][j];
                  if (k !== nn - 1) { p += r * a[k + 2][j]; a[k + 2][j] -= p * z; }
                  a[k + 1][j] -= p * y;
                  a[k][j] -= p * x;
                }
                const mmin = nn < k + 3 ? nn : k + 3;
                for (let i = l; i <= mmin; i++) {
                  p = x * a[i][k] + y * a[i][k + 1];
                  if (k !== nn - 1) { p += z * a[i][k + 2]; a[i][k + 2] -= p * r; }
                  a[i][k + 1] -= p * q;
                  a[i][k] -= p;
                }
              }
            }
          }
        }
      } while (l < nn - 1);
    }
    const out = [];
    for (let i = 1; i <= n; i++) out.push([wr[i], wi[i]]);
    return out;
  }
  function balance(a, n) {
    const RADIX = 2, sq = RADIX * RADIX;
    let last = false;
    while (!last) {
      last = true;
      for (let i = 1; i <= n; i++) {
        let r = 0, c = 0;
        for (let j = 1; j <= n; j++) if (j !== i) { c += Math.abs(a[j][i]); r += Math.abs(a[i][j]); }
        if (c && r) {
          let g = r / RADIX, f = 1;
          const s = c + r;
          while (c < g) { f *= RADIX; c *= sq; }
          g = r * RADIX;
          while (c > g) { f /= RADIX; c /= sq; }
          if ((c + r) / f < 0.95 * s) {
            last = false;
            g = 1 / f;
            for (let j = 1; j <= n; j++) a[i][j] *= g;
            for (let j = 1; j <= n; j++) a[j][i] *= f;
          }
        }
      }
    }
  }
  function hessenberg(a, n) {
    for (let m = 2; m < n; m++) {
      let x = 0, i = m;
      for (let j = m; j <= n; j++) if (Math.abs(a[j][m - 1]) > Math.abs(x)) { x = a[j][m - 1]; i = j; }
      if (i !== m) {
        for (let j = m - 1; j <= n; j++) { const t = a[i][j]; a[i][j] = a[m][j]; a[m][j] = t; }
        for (let j = 1; j <= n; j++) { const t = a[j][i]; a[j][i] = a[j][m]; a[j][m] = t; }
      }
      if (x) {
        for (i = m + 1; i <= n; i++) {
          let y = a[i][m - 1];
          if (y !== 0) {
            y /= x; a[i][m - 1] = y;
            for (let j = m; j <= n; j++) a[i][j] -= y * a[m][j];
            for (let j = 1; j <= n; j++) a[j][m] += y * a[j][i];
          }
        }
      }
    }
    for (let i = 3; i <= n; i++) for (let j = 1; j < i - 1; j++) a[i][j] = 0;
  }
  function eig(A) {
    const n = A.length;
    if (!n) return [];
    const a = [new Array(n + 1).fill(0)];
    for (let i = 0; i < n; i++) a.push([0].concat(A[i].slice()));
    balance(a, n);
    hessenberg(a, n);
    return cleanRoots(eigHessenberg(a, n));
  }
  function cleanRoots(rs) {   // tiny parts to 0 (repeated jw roots come out with re ~ 1e-8)
    const scale = Math.max(1e-300, ...rs.map(C.abs));
    rs = rs.map(([re, im]) => [Math.abs(re) < 1e-10 * scale || Math.abs(re) < 1e-7 * Math.hypot(re, im) ? 0 : re, Math.abs(im) < 1e-9 * Math.max(scale, 1e-12) ? 0 : im]);
    // exact conjugate pairs
    return rs.sort((p, q) => (q[0] - p[0]) || (q[1] - p[1]));
  }
  // Polynomial roots: eigenvalues of the balanced companion matrix (MATLAB's roots),
  // then a Newton polish that is kept only if it lowers |p|.
  function roots(p) {
    p = strip(p);
    // zeros at the origin are exact
    let nz = 0;
    while (p.length > 1 && p[p.length - 1] === 0) { p = p.slice(0, -1); nz++; }
    const n = p.length - 1, out = [];
    if (n >= 1) {
      const a = [new Array(n + 1).fill(0)];
      for (let i = 1; i <= n; i++) a.push(new Array(n + 1).fill(0));
      for (let j = 1; j <= n; j++) a[1][j] = -p[j] / p[0];
      for (let i = 2; i <= n; i++) a[i][i - 1] = 1;
      balance(a, n);
      let rs = eigHessenberg(a, n);
      const dp = pder(p);
      rs = rs.map(z => {
        let best = z, fb = C.abs(pval(p, z));
        for (let it = 0; it < 4; it++) {
          const d = pval(dp, best);
          if (!C.abs(d)) break;
          const zn = C.sub(best, C.div(pval(p, best), d)), fn = C.abs(pval(p, zn));
          if (fn < fb) { best = zn; fb = fn; } else break;
        }
        return best;
      });
      out.push(...rs);
    }
    for (let k = 0; k < nz; k++) out.push([0, 0]);
    return pairConj(cleanRoots(out));
  }
  // make complex roots exact conjugate pairs (real coefficients)
  function pairConj(rs) {
    const used = new Array(rs.length).fill(false), out = [];
    for (let i = 0; i < rs.length; i++) {
      if (used[i]) continue;
      used[i] = true;
      if (rs[i][1] === 0) { out.push(rs[i]); continue; }
      let jb = -1, db = Infinity;
      for (let j = 0; j < rs.length; j++) {
        if (used[j]) continue;
        const d = Math.hypot(rs[j][0] - rs[i][0], rs[j][1] + rs[i][1]);
        if (d < db) { db = d; jb = j; }
      }
      if (jb >= 0 && db < 1e-6 * Math.max(1, C.abs(rs[i]))) {
        used[jb] = true;
        const re = (rs[i][0] + rs[jb][0]) / 2, im = Math.abs(rs[i][1] - rs[jb][1]) / 2;
        out.push([re, im], [re, -im]);
      } else out.push(rs[i]);
    }
    return out;
  }
  // real roots of a real polynomial (used for crossover frequencies)
  function realRoots(p) {
    p = strip(p);
    if (p.length < 2) return [];
    return roots(p).filter(z => Math.abs(z[1]) <= 1e-6 * Math.max(1e-6, C.abs(z)))
      .map(z => {   // Newton polish on the real line
        let x = z[0];
        const dp = pder(p);
        for (let it = 0; it < 30; it++) {
          const f = pvalReal(p, x), d = pvalReal(dp, x);
          if (!d) break;
          const dx = f / d;
          x -= dx;
          if (Math.abs(dx) < 1e-15 * Math.max(1, Math.abs(x))) break;
        }
        return x;
      });
  }

  // ------------------------------------------------------------------ parser
  // Expressions with numbers, one variable (s or t), + - * / ^, parentheses,
  // implicit products (2s, (s+1)(s+2)) and, for time functions, sin cos exp ...
  const FUNCS = {
    sin: Math.sin, cos: Math.cos, tan: Math.tan, exp: Math.exp, log: Math.log, ln: Math.log, sqrt: Math.sqrt,
    abs: Math.abs, sign: Math.sign, atan: Math.atan, sinh: Math.sinh, cosh: Math.cosh, tanh: Math.tanh,
    floor: Math.floor, round: Math.round,
    step: x => (x >= 0 ? 1 : 0), heaviside: x => (x >= 0 ? 1 : 0), u: x => (x >= 0 ? 1 : 0),
    ramp: x => (x >= 0 ? x : 0), sat: x => Math.max(-1, Math.min(1, x)),
    square: x => (Math.sin(x) >= 0 ? 1 : -1),
    rect: x => (Math.abs(x) <= 0.5 ? 1 : 0),
  };
  const CONSTS = { pi: Math.PI, e: Math.E };

  function tokenize(str, v) {
    const toks = [], re = /\s*(?:(\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)|([A-Za-z_][A-Za-z_0-9]*)|(\.?[-+*/^()]|,))/y;
    let i = 0;
    str = str.trim();
    while (i < str.length) {
      re.lastIndex = i;
      const m = re.exec(str);
      if (!m) throw new Error('Unexpected character "' + str[i] + '".');
      if (m[1] !== undefined) toks.push({ t: 'num', v: parseFloat(m[1]) });
      else if (m[2] !== undefined) toks.push({ t: 'id', v: m[2] });
      else toks.push({ t: m[3].replace('.', '') });
      i = re.lastIndex;
      while (i < str.length && /\s/.test(str[i])) i++;
    }
    // implicit multiplication
    const out = [];
    toks.forEach((tk, k) => {
      const prev = out[out.length - 1];
      const endsValue = prev && (prev.t === 'num' || prev.t === ')' || (prev.t === 'id' && !(prev.v in FUNCS)));
      const startsValue = tk.t === 'num' || tk.t === 'id' || tk.t === '(';
      if (endsValue && startsValue) out.push({ t: '*' });
      out.push(tk);
    });
    return out;
  }
  function parseAST(str, v) {
    if (!str || !str.trim()) throw new Error('Empty expression.');
    const toks = tokenize(str, v);
    let i = 0;
    const peek = () => toks[i] && toks[i].t;
    const fail = msg => { throw new Error(msg || 'Could not read "' + str.trim() + '".'); };
    function expr() {
      let a = term();
      while (peek() === '+' || peek() === '-') { const op = toks[i++].t; a = { op, a, b: term() }; }
      return a;
    }
    function term() {
      let a = unary();
      while (peek() === '*' || peek() === '/') { const op = toks[i++].t; a = { op, a, b: unary() }; }
      return a;
    }
    function unary() {
      if (peek() === '-') { i++; return { op: 'neg', a: unary() }; }
      if (peek() === '+') { i++; return unary(); }
      return power();
    }
    function power() {
      const a = primary();
      if (peek() === '^') { i++; return { op: '^', a, b: unary() }; }
      return a;
    }
    function primary() {
      const tk = toks[i++];
      if (!tk) fail('The expression ends too early.');
      if (tk.t === 'num') return { op: 'num', v: tk.v };
      if (tk.t === 'id') {
        if (tk.v === v) return { op: 'var' };
        if (tk.v in CONSTS) return { op: 'num', v: CONSTS[tk.v] };
        if (tk.v in FUNCS) {
          if (peek() !== '(') fail(tk.v + ' needs parentheses, e.g. ' + tk.v + '(' + v + ').');
          i++;
          const a = expr();
          if (peek() !== ')') fail();
          i++;
          return { op: 'fn', f: tk.v, a };
        }
        fail('Unknown name "' + tk.v + '". Use ' + v + ' as the variable.');
      }
      if (tk.t === '(') {
        const a = expr();
        if (peek() !== ')') fail('Missing ")".');
        i++;
        return a;
      }
      fail();
    }
    const r = expr();
    if (i < toks.length) fail();
    return r;
  }
  // rational function {n, d} (descending) from an AST in s
  function ratOf(ast) {
    const norm = r => {
      const d = strip(r.d), n = strip(r.n);
      if (isZeroPoly(d)) throw new Error('Division by zero.');
      return { n, d };
    };
    switch (ast.op) {
      case 'num': return { n: [ast.v], d: [1] };
      case 'var': return { n: [1, 0], d: [1] };
      case 'neg': { const a = ratOf(ast.a); return { n: pscale(a.n, -1), d: a.d }; }
      case '+': case '-': {
        const a = ratOf(ast.a), b = ratOf(ast.b), sg = ast.op === '+' ? 1 : -1;
        if (a.d.length === b.d.length && a.d.every((x, k) => x === b.d[k])) return norm({ n: padd(a.n, pscale(b.n, sg)), d: a.d });
        return norm({ n: padd(pmul(a.n, b.d), pscale(pmul(b.n, a.d), sg)), d: pmul(a.d, b.d) });
      }
      case '*': { const a = ratOf(ast.a), b = ratOf(ast.b); return norm({ n: pmul(a.n, b.n), d: pmul(a.d, b.d) }); }
      case '/': {
        const a = ratOf(ast.a), b = ratOf(ast.b);
        if (isZeroPoly(b.n)) throw new Error('Division by zero.');
        return norm({ n: pmul(a.n, b.d), d: pmul(a.d, b.n) });
      }
      case '^': {
        const e = ratOf(ast.b);
        if (e.n.length !== 1 || e.d.length !== 1) throw new Error('Exponents must be numbers, e.g. (s+1)^2.');
        let k = e.n[0] / e.d[0];
        if (!Number.isInteger(k)) throw new Error('Exponents must be whole numbers, e.g. (s+1)^2.');
        let a = ratOf(ast.a);
        if (k < 0) { if (isZeroPoly(a.n)) throw new Error('Division by zero.'); a = { n: a.d, d: a.n }; k = -k; }
        let r = { n: [1], d: [1] };
        for (let q = 0; q < k; q++) r = { n: pmul(r.n, a.n), d: pmul(r.d, a.d) };
        return norm(r);
      }
      case 'fn': throw new Error(ast.f + '() is not allowed in a transfer function: use only numbers and s.');
    }
    throw new Error('Could not read the expression.');
  }
  // Transfer function from text. Returns {num, den} with den monic-free (as typed),
  // common leading scale normalized so den has leading coefficient 1.
  function parseTF(str, v = 's') {
    const r = ratOf(parseAST(str, v));
    const d0 = r.d[0];
    let num = r.n.map(x => x / d0), den = r.d.map(x => x / d0);
    return simplifyTF({ num, den });
  }
  // cancel exact common roots at the origin only (s/s); other cancellations are left, as in tf()
  function simplifyTF(G) {
    let num = strip(G.num), den = strip(G.den);
    while (num.length > 1 && den.length > 1 && num[num.length - 1] === 0 && den[den.length - 1] === 0) {
      num = num.slice(0, -1); den = den.slice(0, -1);
    }
    return { num, den };
  }
  function evalFn(ast, t) {
    switch (ast.op) {
      case 'num': return ast.v;
      case 'var': return t;
      case 'neg': return -evalFn(ast.a, t);
      case '+': return evalFn(ast.a, t) + evalFn(ast.b, t);
      case '-': return evalFn(ast.a, t) - evalFn(ast.b, t);
      case '*': return evalFn(ast.a, t) * evalFn(ast.b, t);
      case '/': return evalFn(ast.a, t) / evalFn(ast.b, t);
      case '^': return Math.pow(evalFn(ast.a, t), evalFn(ast.b, t));
      case 'fn': return FUNCS[ast.f](evalFn(ast.a, t));
    }
    return NaN;
  }
  function parseTimeFn(str) {
    const ast = parseAST(str, 't');
    const f = t => evalFn(ast, t);
    const y = f(0.37);
    if (typeof y !== 'number') throw new Error('Could not read the time function.');
    return f;
  }
  // MATLAB-style matrix: [0 1; -2 -3] or 0 1; -2 -3, commas allowed
  function parseMatrix(str) {
    const s = str.trim().replace(/^\[/, '').replace(/\]$/, '').trim();
    if (!s) return [];
    const rows = s.split(/;|\n/).map(r => r.trim()).filter(r => r.length);
    const M = rows.map(r => r.split(/[\s,]+/).filter(x => x.length).map(x => {
      const v = Number(x);
      if (!Number.isFinite(v)) {
        try { const f = parseTimeFn(x); return f(0); } catch (e) { throw new Error('Could not read the entry "' + x + '".'); }
      }
      return v;
    }));
    const n = M[0].length;
    if (M.some(r => r.length !== n)) throw new Error('All rows must have the same number of entries.');
    return M;
  }

  // ------------------------------------------------------------ linear algebra
  const zeros = (r, c) => Array.from({ length: r }, () => new Array(c).fill(0));
  const eye = n => { const I = zeros(n, n); for (let i = 0; i < n; i++) I[i][i] = 1; return I; };
  function mmul(A, B) {
    const r = A.length, c = B[0].length, k = B.length, M = zeros(r, c);
    for (let i = 0; i < r; i++) for (let q = 0; q < k; q++) { const a = A[i][q]; if (a) for (let j = 0; j < c; j++) M[i][j] += a * B[q][j]; }
    return M;
  }
  const madd = (A, B, b = 1) => A.map((row, i) => row.map((v, j) => v + b * B[i][j]));
  const mscale = (A, c) => A.map(row => row.map(v => v * c));
  function solve(A, B) {   // A X = B, partial pivoting
    const n = A.length, m = B[0].length;
    const a = A.map(r => r.slice()), b = B.map(r => r.slice());
    for (let k = 0; k < n; k++) {
      let p = k;
      for (let i = k + 1; i < n; i++) if (Math.abs(a[i][k]) > Math.abs(a[p][k])) p = i;
      if (a[p][k] === 0) throw new Error('Singular matrix.');
      [a[k], a[p]] = [a[p], a[k]]; [b[k], b[p]] = [b[p], b[k]];
      for (let i = k + 1; i < n; i++) {
        const f = a[i][k] / a[k][k];
        if (!f) continue;
        for (let j = k; j < n; j++) a[i][j] -= f * a[k][j];
        for (let j = 0; j < m; j++) b[i][j] -= f * b[k][j];
      }
    }
    for (let k = n - 1; k >= 0; k--) for (let j = 0; j < m; j++) {
      let v = b[k][j];
      for (let i = k + 1; i < n; i++) v -= a[k][i] * b[i][j];
      b[k][j] = v / a[k][k];
    }
    return b;
  }
  const norm1 = A => Math.max(0, ...A[0].map((_, j) => A.reduce((s, r) => s + Math.abs(r[j]), 0)));
  function expm(A) {   // Pade(6,6) with scaling and squaring
    const n = A.length;
    if (!n) return [];
    const nrm = norm1(A);
    const sExp = nrm > 0.5 ? Math.max(0, Math.ceil(Math.log2(nrm / 0.5))) : 0;
    const X = mscale(A, 1 / Math.pow(2, sExp));
    const q = 6;
    let c = 1, Xk = eye(n), N = eye(n), D = eye(n);
    for (let k = 1; k <= q; k++) {
      c = c * (q - k + 1) / (k * (2 * q - k + 1));
      Xk = mmul(Xk, X);
      N = madd(N, Xk, c);
      D = madd(D, Xk, (k % 2 ? -1 : 1) * c);
    }
    let E = solve(D, N);
    for (let k = 0; k < sExp; k++) E = mmul(E, E);
    return E;
  }
  function rank(A, tol) {
    const a = A.map(r => r.slice()), rows = a.length, cols = rows ? a[0].length : 0;
    const scale = Math.max(1e-300, ...a.flat().map(Math.abs));
    tol = tol || 1e-9 * scale * Math.max(rows, cols);
    let r = 0;
    for (let c = 0; c < cols && r < rows; c++) {
      let p = r;
      for (let i = r + 1; i < rows; i++) if (Math.abs(a[i][c]) > Math.abs(a[p][c])) p = i;
      if (Math.abs(a[p][c]) <= tol) continue;
      [a[r], a[p]] = [a[p], a[r]];
      for (let i = r + 1; i < rows; i++) {
        const f = a[i][c] / a[r][c];
        for (let j = c; j < cols; j++) a[i][j] -= f * a[r][j];
      }
      r++;
    }
    return r;
  }
  // characteristic polynomial det(sI - A) via the eigenvalues (balanced QR)
  const charPoly = A => (A.length ? poly(eig(A)) : [1]);

  // ---------------------------------------------------------- state space
  // Controllable canonical realization of num/den (proper). D = direct term.
  function tf2ss(num, den) {
    num = strip(num); den = strip(den);
    if (num.length > den.length) throw new Error('improper');
    const d0 = den[0];
    num = num.map(v => v / d0); den = den.map(v => v / d0);
    const n = den.length - 1;
    num = new Array(n + 1 - num.length).fill(0).concat(num);
    const D = num[0];
    const r = num.map((v, k) => v - D * den[k]);
    const A = zeros(n, n), B = zeros(n, 1), Cm = zeros(1, n);
    for (let i = 0; i < n - 1; i++) A[i][i + 1] = 1;
    for (let j = 0; j < n; j++) A[n - 1][j] = -den[n - j];
    if (n) B[n - 1][0] = 1;
    for (let j = 0; j < n; j++) Cm[0][j] = r[n - j];
    return { A, B, C: Cm, D, n };
  }
  // SISO ss2tf: G(s) = [det(sI-A+BC) - det(sI-A)] / det(sI-A) + D
  function ss2tf(A, B, Cm, D) {
    const n = A.length;
    if (!n) return { num: [D], den: [1] };
    const BC = mmul(B, Cm);
    const p1 = charPoly(madd(A, BC, -1)), p0 = charPoly(A);
    let num = psub(p1, p0);
    num = padd(num, pscale(p0, D));
    num = num.map(v => (Math.abs(v) < 1e-12 * Math.max(1, ...p0.map(Math.abs)) ? 0 : v));
    return { num: strip(num), den: p0 };
  }

  // ---------------------------------------------------------- tf helpers
  function tfRoots(G) {
    return { zeros: isZeroPoly(G.num) ? [] : roots(G.num), poles: roots(G.den) };
  }
  function relDeg(G) { return degree(G.den) - degree(G.num); }
  // number of poles (or zeros) at the origin
  function originCount(p) { p = strip(p); let k = 0; while (k < p.length - 1 && p[p.length - 1 - k] === 0) k++; return k; }
  // Bode gain K_B: L = K_B s^-type prod(1 - s/z)/prod(1 - s/p)
  function bodeGain(G) {
    const n = strip(G.num), d = strip(G.den);
    const zn = originCount(n), zd = originCount(d);
    return { KB: n[n.length - 1 - zn] / d[d.length - 1 - zd], type: zd - zn };
  }
  function dcGain(G) {
    const n = pvalReal(G.num, 0), d = pvalReal(G.den, 0);
    if (d === 0) return n === 0 ? NaN : Infinity;
    return n / d;
  }
  function freqresp(G, w) { return C.div(pval(G.num, [0, w]), pval(G.den, [0, w])); }

  // Continuous (unwrapped) phase in degrees from the factored form.
  function phaseFn(G, zs, ps) {
    const { KB, type } = bodeGain(G);
    const base = (KB < 0 ? -180 : 0) - 90 * type;
    const fac = (r, w) => {   // angle of (1 - jw/r), or of the pair (1-jw/r)(1-jw/conj r)
      if (r[1] === 0) return r[0] === 0 ? 0 : Math.atan2(-w / r[0], 1);
      const m2 = r[0] * r[0] + r[1] * r[1];
      const re = 1 - w * w / m2, im = -2 * w * r[0] / m2;
      if (r[0] === 0) return re >= 0 ? 0 : Math.PI;   // undamped pair: jumps by 180 at wn
      return Math.atan2(im, re) + (r[0] > 0 && im === 0 && re < 0 ? -2 * Math.PI : 0);
    };
    // conjugate pairs counted once (positive imaginary part)
    const zz = zs.filter(r => !(r[0] === 0 && r[1] === 0) && r[1] >= 0);
    const pp = ps.filter(r => !(r[0] === 0 && r[1] === 0) && r[1] >= 0);
    return w => {
      let ph = 0;
      for (const r of zz) ph += fac(r, w);
      for (const r of pp) ph -= fac(r, w);
      return base + ph * 180 / Math.PI;
    };
  }
  // frequency grid: two decades around the corner frequencies, plus the resonances
  function freqRange(zs, ps) {
    const corners = zs.concat(ps).map(C.abs).filter(v => v > 1e-12);
    if (!corners.length) return [0.1, 10];
    const lo = Math.min(...corners), hi = Math.max(...corners);
    return [Math.pow(10, Math.floor(Math.log10(lo)) - 1), Math.pow(10, Math.ceil(Math.log10(hi)) + 1)];
  }
  function logspace(a, b, n) {
    const la = Math.log10(a), lb = Math.log10(b), out = [];
    for (let k = 0; k < n; k++) out.push(Math.pow(10, la + (lb - la) * k / (n - 1)));
    return out;
  }
  function freqGrid(zs, ps, range, n = 800) {
    const [a, b] = range;
    const w = logspace(a, b, n);
    // refine near lightly damped roots
    for (const r of zs.concat(ps)) {
      const wn = C.abs(r);
      if (r[1] === 0 || wn < a || wn > b) continue;
      const z = Math.abs(r[0]) / wn, bw = Math.max(z, 1e-4) * wn;
      for (let k = -40; k <= 40; k++) { const v = wn + bw * k / 8; if (v > a && v < b) w.push(v); }
    }
    return [...new Set(w)].sort((x, y) => x - y);
  }
  function bode(G, range) {
    const { zeros: zs, poles: ps } = tfRoots(G);
    range = range || freqRange(zs, ps);
    const w = freqGrid(zs, ps, range);
    const ph = phaseFn(G, zs, ps);
    return {
      range, w,
      mag: w.map(x => 20 * Math.log10(C.abs(freqresp(G, x)))),
      phase: w.map(ph),
      phaseAt: ph,
    };
  }
  // straight-line (asymptotic) Bode approximation, as sketched in Ch. 8
  function bodeAsymptotes(G) {
    const { zeros: zs, poles: ps } = tfRoots(G);
    const { KB, type } = bodeGain(G);
    const nzz = zs.filter(r => r[0] || r[1]), npp = ps.filter(r => r[0] || r[1]);
    const base = (KB < 0 ? -180 : 0) - 90 * type;
    const mag = w => {
      let m = 20 * Math.log10(Math.abs(KB)) - 20 * type * Math.log10(w);
      for (const r of nzz) m += 20 * Math.log10(Math.max(1, w / C.abs(r)));
      for (const r of npp) m -= 20 * Math.log10(Math.max(1, w / C.abs(r)));
      return m;
    };
    // real root: +-90 deg spread over [wc/10, 10 wc]; complex pair: +-180 step at wn
    const realFac = (r, w) => {
      const wc = Math.abs(r[0]), x = Math.log10(w / wc);
      const f = x <= -1 ? 0 : x >= 1 ? 1 : (x + 1) / 2;
      return (r[0] < 0 ? 90 : -90) * f;
    };
    const pairFac = (r, w) => (w < C.abs(r) ? 0 : (r[0] < 0 ? 180 : r[0] > 0 ? -180 : 180));
    const phase = w => {
      let p = base;
      for (const r of nzz) p += r[1] === 0 ? realFac(r, w) : (r[1] > 0 ? pairFac(r, w) : 0);
      for (const r of npp) p -= r[1] === 0 ? realFac(r, w) : (r[1] > 0 ? pairFac(r, w) : 0);
      return p;
    };
    const breaks = [...new Set(nzz.concat(npp).map(r => C.abs(r)))].sort((a, b) => a - b);
    return { mag, phase, breaks, KB, type };
  }

  // gain/phase margins: every crossover (allmargin) and the smallest ones (margin)
  function margins(G) {
    const N = pjw(G.num), D = pjw(G.den);
    const sq = p => pmul(p, p);
    // |N(jw)|^2 - |D(jw)|^2 = 0
    const gpoly = psub(padd(sq(N.re), sq(N.im)), padd(sq(D.re), sq(D.im)));
    // Im(N conj(D)) = Ni Dr - Nr Di = 0
    const ppoly = psub(pmul(N.im, D.re), pmul(N.re, D.im));
    const { zeros: zs, poles: ps } = tfRoots(G);
    const ph = phaseFn(G, zs, ps);
    const uniq = arr => arr.sort((a, b) => a - b).filter((v, k, a) => !k || Math.abs(v - a[k - 1]) > 1e-9 * Math.max(1, v));
    const okW = w => w >= 0 && Number.isFinite(w) && Math.abs(C.abs(pval(G.den, [0, w]))) > 1e-14;
    let wgc = [], wpc = [];
    if (!isZeroPoly(gpoly)) wgc = uniq(realRoots(gpoly).filter(w => w > 0 && okW(w)));
    if (!isZeroPoly(ppoly)) wpc = uniq(realRoots(ppoly).filter(w => w >= 0 && okW(w)));
    wpc = wpc.filter(w => { const L = freqresp(G, w); return L[0] < 0 && Math.abs(L[1]) <= 1e-6 * Math.abs(L[0]) + 1e-12; });
    // w = 0 phase crossover when L(0) is finite, real and negative
    const L0 = dcGain(G);
    if (Number.isFinite(L0) && L0 < 0 && !wpc.includes(0)) wpc.unshift(0);
    const gms = wpc.map(w => {
      const L = freqresp(G, w), g = 1 / C.abs(L);
      return { w, gm: g, gmdB: 20 * Math.log10(g), phase: ph(Math.max(w, 1e-300)) };
    });
    const pms = wgc.map(w => {
      const p = ph(w);
      let pm = ((p + 180) % 360 + 360) % 360;   // in [0, 360)
      if (pm > 180) pm -= 360;
      return { w, pm, phase: p };
    });
    // MATLAB margin(): the smallest margins
    let GM = null, PM = null;
    if (gms.length) GM = gms.reduce((a, b) => (Math.abs(b.gmdB) < Math.abs(a.gmdB) ? b : a));
    if (pms.length) PM = pms.reduce((a, b) => (Math.abs(b.pm) < Math.abs(a.pm) ? b : a));
    return { gms, pms, GM, PM };
  }

  // closed loop 1 + K L = 0 (negative feedback) characteristic polynomial
  function clPoly(G, K = 1, sign = -1) {   // den - sign*K*num  (sign -1: negative feedback)
    return padd(G.den, pscale(G.num, -sign * K));
  }
  const rhpCount = rs => rs.filter(r => r[0] > 1e-9 * Math.max(1, C.abs(r))).length;
  const jwCount = rs => rs.filter(r => Math.abs(r[0]) <= 1e-9 * Math.max(1, C.abs(r))).length;

  // ------------------------------------------------------------- root locus
  function rlocus(G) {
    const num = strip(G.num), den = strip(G.den);
    const zs = roots(num), ps = roots(den);
    const n = ps.length, m = zs.length;
    const R0 = Math.max(1, ...zs.concat(ps).map(C.abs));
    const charAt = K => padd(den, pscale(num, K));
    // Kmax: far enough that the branches reach the zeros / the asymptotes
    const lead = Math.abs(den[0] / num[0]);
    const K0 = lead * Math.pow(R0, Math.max(0, n - m));
    const Ks = [0];
    const Kgrid = logspace(K0 * 1e-6, K0 * 1e6, 360);
    Ks.push(...Kgrid);
    let prev = ps.slice(), branches = ps.map(p => [{ s: p, K: 0 }]);
    const rootsAt = K => {
      const r = roots(charAt(K));
      while (r.length < n) r.push([NaN, NaN]);   // m == n: degree may drop if lead cancels
      return r.slice(0, n);
    };
    function push(K, rs) {
      const mt = match(prev, rs);
      mt.forEach((z, i) => branches[i].push({ s: z, K }));
      prev = mt;
    }
    const step = R0 * 0.04;
    for (let k = 1; k < Ks.length; k++) {
      const Ka = Ks[k - 1], Kb = Ks[k];
      // adaptive refinement: subdivide when a branch jumps too far
      const stack = [[Ka, Kb, 0]];
      while (stack.length) {
        const [a, b, depth] = stack.pop();
        const rs = rootsAt(b), mt = match(prev, rs);
        const jump = Math.max(...mt.map((z, i) => Math.hypot(z[0] - prev[i][0], z[1] - prev[i][1])));
        if (jump > step && depth < 10) {
          const mid = a === 0 ? b / 2 : Math.sqrt(a * b);
          stack.push([mid, b, depth + 1], [a, mid, depth + 1]);
          continue;
        }
        mt.forEach((z, i) => branches[i].push({ s: z, K: b }));
        prev = mt;
      }
    }
    // asymptotes
    let asym = null;
    if (n > m) {
      const sp = ps.reduce((s, p) => s + p[0], 0), sz = zs.reduce((s, z) => s + z[0], 0);
      const sigma = (sp - sz) / (n - m);
      asym = { sigma, angles: Array.from({ length: n - m }, (_, k) => (2 * k + 1) * 180 / (n - m)) };
    }
    // breakaway / break-in points: N'D - N D' = 0 with K = -D/N real positive
    const bpoly = psub(pmul(pder(num), den), pmul(num, pder(den)));
    const breaks = [];
    if (!isZeroPoly(bpoly) && bpoly.length > 1) {
      for (const s of roots(bpoly)) {
        const Ns = pval(num, s);
        if (C.abs(Ns) < 1e-14) continue;
        const Kc = C.div(pval(den, s), Ns);
        const K = -Kc[0];
        if (K > 0 && Math.abs(Kc[1]) < 1e-6 * Math.max(1, Math.abs(K))) breaks.push({ s, K });
      }
    }
    // j-omega axis crossings: K = 1/|L(jw)| where L(jw) is real negative
    const crossings = [];
    const mg = margins({ num, den });
    for (const g of mg.gms) crossings.push({ w: g.w, K: g.gm });
    return { zeros: zs, poles: ps, branches, asym, breaks, crossings, R0, num, den };
  }
  function match(a, b) {
    const n = a.length, out = new Array(n), ua = new Array(n).fill(false), ub = new Array(n).fill(false), pairs = [];
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) {
      const d = Math.hypot(a[i][0] - b[j][0], a[i][1] - b[j][1]);
      pairs.push([Number.isFinite(d) ? d : 1e300, i, j]);
    }
    pairs.sort((p, q) => p[0] - q[0]);
    for (const [, i, j] of pairs) if (!ua[i] && !ub[j]) { out[i] = b[j]; ua[i] = ub[j] = true; }
    return out;
  }

  // ------------------------------------------------------------- time responses
  // Simulation of y = G u on the uniform grid t (t[0] = 0).
  //  kind 'impulse': u = delta (returns the regular part; D*delta is reported)
  //  kind 'foh' / 'zoh': u given as samples
  function rollOff(G) {
    const extra = degree(G.num) - degree(G.den);
    if (extra <= 0) return { G, extra: 0, pf: 0 };
    const { zeros: zs, poles: ps } = tfRoots(G);
    const pf = 100 * Math.max(1, ...zs.concat(ps).map(C.abs));
    let den = G.den;
    for (let k = 0; k < extra; k++) den = pmul(den, [1 / pf, 1]);
    return { G: { num: G.num, den }, extra, pf };
  }
  function discretize(A, B, dt, foh) {
    const n = A.length;
    if (!foh) {
      const M = zeros(n + 1, n + 1);
      for (let i = 0; i < n; i++) { for (let j = 0; j < n; j++) M[i][j] = A[i][j] * dt; M[i][n] = B[i][0] * dt; }
      const E = expm(M);
      return { Phi: E.slice(0, n).map(r => r.slice(0, n)), G0: E.slice(0, n).map(r => r[n]), G1: null };
    }
    const M = zeros(n + 2, n + 2);
    for (let i = 0; i < n; i++) { for (let j = 0; j < n; j++) M[i][j] = A[i][j] * dt; M[i][n] = B[i][0] * dt; }
    M[n][n + 1] = 1;   // (1/dt) * dt
    const E = expm(M);
    return { Phi: E.slice(0, n).map(r => r.slice(0, n)), G0: E.slice(0, n).map(r => r[n]), G1: E.slice(0, n).map(r => r[n + 1]) };
  }
  function simulate(G, t, u, kind) {
    const notes = [];
    let ro = rollOff(G);
    if (ro.extra) notes.push(`improper: ${ro.extra} roll-off pole${ro.extra > 1 ? 's' : ''} at s = −${fmt(ro.pf)} added`);
    const ss = tf2ss(ro.G.num, ro.G.den);
    const n = ss.n, N = t.length, dt = t[1] - t[0], y = new Array(N).fill(0);
    if (kind === 'impulse') {
      if (ss.D) notes.push(`plus an impulse of area ${fmt(ss.D)} at t = 0 (not drawn)`);
      if (!n) return { y, notes, impulseArea: ss.D };
      const { Phi } = discretize(ss.A, ss.B, dt, false);
      let x = ss.B.map(r => r[0]);
      for (let k = 0; k < N; k++) {
        let v = 0; for (let i = 0; i < n; i++) v += ss.C[0][i] * x[i];
        y[k] = v;
        const xn = new Array(n).fill(0);
        for (let i = 0; i < n; i++) { let s = 0; for (let j = 0; j < n; j++) s += Phi[i][j] * x[j]; xn[i] = s; }
        x = xn;
      }
      return { y, notes, impulseArea: ss.D };
    }
    if (!n) return { y: u.map(v => ss.D * v), notes };
    const foh = kind !== 'zoh';
    const { Phi, G0, G1 } = discretize(ss.A, ss.B, dt, foh);
    let x = new Array(n).fill(0);
    for (let k = 0; k < N; k++) {
      let v = ss.D * u[k]; for (let i = 0; i < n; i++) v += ss.C[0][i] * x[i];
      y[k] = v;
      if (k === N - 1) break;
      const xn = new Array(n).fill(0), du = foh ? u[k + 1] - u[k] : 0;   // G1 already holds the 1/dt of the slope
      for (let i = 0; i < n; i++) {
        let s = G0[i] * u[k] + (foh ? G1[i] * du : 0);
        for (let j = 0; j < n; j++) s += Phi[i][j] * x[j];
        xn[i] = s;
      }
      x = xn;
    }
    return { y, notes };
  }
  // FOH: expm of [[A dt, B dt, 0], [0, 0, 1], [0, 0, 0]] gives G1 = int_0^dt e^{A(dt-tau)} B (tau/dt) dtau,
  // the state after an input ramp from 0 to 1 over one step: multiply by u[k+1] - u[k].

  // state-space simulation (states and output), from x0 and/or an input
  function simulateSS(sys, t, u, x0, kind) {
    const n = sys.A.length, N = t.length, dt = t[1] - t[0];
    const X = Array.from({ length: n }, () => new Array(N).fill(0)), Y = new Array(N).fill(0);
    let x = x0 ? x0.slice() : new Array(n).fill(0);
    if (kind === 'impulse') x = x.map((v, i) => v + sys.B[i][0]);
    const foh = kind !== 'zoh' && kind !== 'impulse';
    const { Phi, G0, G1 } = discretize(sys.A, sys.B, dt, foh);
    for (let k = 0; k < N; k++) {
      const uk = u ? u[k] : 0;
      let v = (kind === 'impulse' ? 0 : sys.D * uk);
      for (let i = 0; i < n; i++) { X[i][k] = x[i]; v += sys.C[0][i] * x[i]; }
      Y[k] = v;
      if (k === N - 1) break;
      const xn = new Array(n).fill(0), du = (foh && u) ? u[k + 1] - u[k] : 0;
      for (let i = 0; i < n; i++) {
        let s = (u && kind !== 'impulse' ? G0[i] * uk : 0) + (foh ? G1[i] * du : 0);
        for (let j = 0; j < n; j++) s += Phi[i][j] * x[j];
        xn[i] = s;
      }
      x = xn;
    }
    return { X, Y };
  }

  // time horizon from the poles (and a forcing frequency), rounded to a nice number
  function autoHorizon(poles, wf) {
    let tf = 0;
    const scale = Math.max(1e-9, ...poles.map(C.abs));
    for (const p of poles) {
      const re = p[0], im = Math.abs(p[1]), mag = C.abs(p);
      if (mag < 1e-9 * scale) continue;
      if (re < -1e-9 * mag) tf = Math.max(tf, 6 / -re);
      else if (re > 1e-9 * mag) tf = Math.max(tf, 4 / re);
      if (im > 0) tf = Math.max(tf, Math.min(6 / Math.max(-re, 1e-12), 8 * 2 * Math.PI / im));
    }
    if (wf) tf = Math.max(tf, 5 * 2 * Math.PI / wf);
    if (!tf) tf = 10;
    // cap at 1e4 and round up to 1, 2, 2.5, 5 x 10^k
    tf = Math.min(tf, 1e4);
    const e = Math.floor(Math.log10(tf)), m = tf / Math.pow(10, e);
    const nm = [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10].find(v => v >= m - 1e-12);
    return nm * Math.pow(10, e);
  }
  function timeGrid(tf, N = 2001) { return Array.from({ length: N }, (_, k) => tf * k / (N - 1)); }

  // MATLAB stepinfo (2 % settling, 10-90 % rise)
  function stepinfo(t, y, yfinal) {
    const N = y.length, y0 = y[0];
    if (!Number.isFinite(yfinal)) return null;
    const span = yfinal - y0;
    let ip = 0;
    for (let k = 1; k < N; k++) if ((y[k] - y0) * Math.sign(span || 1) > (y[ip] - y0) * Math.sign(span || 1)) ip = k;
    const interp = (lvl) => {
      for (let k = 1; k < N; k++) {
        const a = (y[k - 1] - y0) / span, b = (y[k] - y0) / span;
        if (a < lvl && b >= lvl) return t[k - 1] + (t[k] - t[k - 1]) * (lvl - a) / (b - a);
      }
      return NaN;
    };
    const tr = span ? interp(0.9) - interp(0.1) : NaN;
    let ts = 0;
    const tol = 0.02 * Math.abs(span || yfinal);
    for (let k = N - 1; k >= 0; k--) if (Math.abs(y[k] - yfinal) > tol) { ts = k < N - 1 ? t[k + 1] : NaN; break; }
    const os = span ? Math.max(0, 100 * (y[ip] - yfinal) / span) : 0;
    return { riseTime: tr, settlingTime: ts, overshoot: os, peak: Math.abs(y[ip]), peakTime: t[ip], peakValue: y[ip], final: yfinal,
      t10: span ? interp(0.1) : NaN, t90: span ? interp(0.9) : NaN };
  }

  // ------------------------------------------------------------- formatting
  function fmt(a, p = 4) {
    if (!Number.isFinite(a)) return a > 0 ? '∞' : a < 0 ? '−∞' : 'NaN';
    if (a === 0) return '0';
    const s = String(parseFloat(a.toPrecision(p)));
    return s.replace('-', '−').replace('e+', 'e');
  }
  function fmtC(z, p = 4) {
    const tol = 1e-9 * Math.max(1, C.abs(z));
    const re = Math.abs(z[0]) < tol ? 0 : z[0], im = Math.abs(z[1]) < tol ? 0 : z[1];
    if (im === 0) return fmt(re, p);
    const ims = fmt(Math.abs(im), p) + 'j';
    if (re === 0) return (im < 0 ? '−' : '') + ims;
    return fmt(re, p) + (im < 0 ? ' − ' : ' + ') + ims;
  }
  const sup = e => String(e).split('').map(c => '⁰¹²³⁴⁵⁶⁷⁸⁹'[+c]).join('');
  function polyString(p, v = 's') {
    p = strip(p);
    const n = p.length - 1;
    let str = '';
    p.forEach((a, k) => {
      const e = n - k;
      if (a === 0) return;
      if (!str) { if (a < 0) str = '−'; } else str += a < 0 ? ' − ' : ' + ';
      a = Math.abs(a);
      if (Math.abs(a - 1) > 1e-12 || e === 0) str += fmt(a).replace('−', '') + (e > 0 ? ' ' : '');
      if (e === 1) str += v; else if (e > 1) str += v + sup(e);
    });
    return str || '0';
  }

  window.LabMath = {
    C, strip, padd, psub, pmul, pscale, pder, pval, pvalReal, poly, degree, roots, eig, isZeroPoly,
    parseTF, parseTimeFn, parseMatrix, simplifyTF,
    zeros, eye, mmul, madd, mscale, solve, expm, rank, charPoly,
    tf2ss, ss2tf, tfRoots, relDeg, bodeGain, dcGain, freqresp, phaseFn, freqRange, freqGrid, logspace,
    bode, bodeAsymptotes, margins, clPoly, rhpCount, jwCount, rlocus, rollOff,
    simulate, simulateSS, autoHorizon, timeGrid, stepinfo,
    fmt, fmtC, polyString, sup,
  };
})();
