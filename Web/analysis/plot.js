/* plot.js - figures of the control analysis tool: axes, interaction and export.
 *
 * Every figure is drawn into a display list (paths, circles, text) in CSS
 * pixels. The same list is rendered on the screen canvas, and exported as
 * PNG / JPEG (raster, 3x) or SVG / PDF / EPS (vector), so the downloads look
 * like the screen, with a white background and the light colors.
 */
(function () {
  'use strict';
  const M = window.LabMath;

  // ------------------------------------------------------------------ palette
  const LIGHT = {
    bg: '#ffffff', fg: '#17202a', muted: '#5a6673', grid: '#e3e8ec', gridMinor: '#f0f3f5', box: '#9aa5b0',
    c1: '#1d5fa8', c2: '#d0602a', c3: '#3f8f3a', c4: '#7b4fa0', c5: '#b4382a', c6: '#9a6b00',
    pole: '#b4382a', zero: '#1d5fa8', tipBg: '#ffffff', tipLine: '#5a6673', shade: '#fbecea', ok: '#2f7d32',
  };
  const DARK = {
    bg: '#192028', fg: '#e4e9ee', muted: '#94a0ac', grid: '#2c3640', gridMinor: '#222a33', box: '#5f6b77',
    c1: '#6ea8ec', c2: '#f08a52', c3: '#7cc474', c4: '#b58be0', c5: '#f07a68', c6: '#e2b44a',
    pole: '#f07a68', zero: '#6ea8ec', tipBg: '#11161b', tipLine: '#94a0ac', shade: '#2a2024', ok: '#7cc474',
  };
  function screenPalette() {
    const th = document.documentElement.getAttribute('data-theme');
    const dark = th ? th === 'dark' : window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
    return dark ? DARK : LIGHT;
  }
  const FONT = 'Helvetica, Arial, sans-serif';

  // ------------------------------------------------------------ text metrics
  let mctx = null;
  function measure(str, size, bold) {
    if (!mctx) mctx = document.createElement('canvas').getContext('2d');
    mctx.font = (bold ? 'bold ' : '') + size + 'px ' + FONT;
    return mctx.measureText(str).width;
  }
  // "10^{-3}" style superscripts -> runs [{s, x, dy, size}]
  function layout(str, size, bold) {
    const parts = [];
    const re = /\^\{([^}]*)\}/g;
    let last = 0, m;
    while ((m = re.exec(str))) {
      if (m.index > last) parts.push({ s: str.slice(last, m.index), sup: false });
      parts.push({ s: m[1], sup: true });
      last = re.lastIndex;
    }
    if (last < str.length) parts.push({ s: str.slice(last), sup: false });
    let x = 0;
    const runs = parts.map(p => {
      const sz = p.sup ? size * 0.72 : size;
      const r = { s: p.s, x, dy: p.sup ? -size * 0.38 : 0, size: sz, bold };
      x += measure(p.s, sz, bold);
      return r;
    });
    return { runs, width: x };
  }

  // ----------------------------------------------------------------- painter
  class Painter {
    constructor(W, H) { this.W = W; this.H = H; this.ops = []; }
    path(pts, o = {}) {
      if (pts.length < 2) return;
      this.ops.push({ op: 'path', pts, stroke: o.stroke, fill: o.fill, width: o.width || 1, dash: o.dash || null, close: !!o.close });
    }
    line(x1, y1, x2, y2, o) { this.path([[x1, y1], [x2, y2]], o); }
    rect(x, y, w, h, o) { this.path([[x, y], [x + w, y], [x + w, y + h], [x, y + h]], Object.assign({ close: true }, o)); }
    circle(x, y, r, o = {}) { this.ops.push({ op: 'circle', x, y, r, stroke: o.stroke, fill: o.fill, width: o.width || 1 }); }
    text(x, y, str, o = {}) {
      const size = o.size || 11;
      const L = layout(String(str), size, o.bold);
      this.ops.push({ op: 'text', x, y, L, color: o.color || '#000', align: o.align || 'left', base: o.base || 'middle', size, rot: o.rot || 0 });
      return L.width;
    }
    clip(x, y, w, h) { this.ops.push({ op: 'clip', x, y, w, h }); }
    unclip() { this.ops.push({ op: 'unclip' }); }
    xmark(x, y, s, color, width = 1.8) {
      this.line(x - s, y - s, x + s, y + s, { stroke: color, width });
      this.line(x - s, y + s, x + s, y - s, { stroke: color, width });
    }
    omark(x, y, s, color, width = 1.6) { this.circle(x, y, s, { stroke: color, width }); }
    arrow(x, y, ang, size, color) {   // filled triangle pointing along ang (screen radians)
      const c = Math.cos(ang), s = Math.sin(ang);
      const p = (a, b) => [x + a * c - b * s, y + a * s + b * c];
      this.path([p(size, 0), p(-size * 0.8, size * 0.6), p(-size * 0.8, -size * 0.6)], { fill: color, close: true });
    }
  }
  // text anchor offsets
  function anchor(t) {
    const w = t.L.width;
    const ax = t.align === 'center' ? -w / 2 : t.align === 'right' ? -w : 0;
    const ay = t.base === 'top' ? t.size * 0.78 : t.base === 'bottom' ? -t.size * 0.22 : t.base === 'alphabetic' ? 0 : t.size * 0.35;
    return [ax, ay];
  }

  // ------------------------------------------------------------- renderers
  function renderCanvas(ctx, ops, scale) {
    ctx.save();
    ctx.scale(scale, scale);
    ctx.lineJoin = 'round'; ctx.lineCap = 'round';
    for (const o of ops) {
      if (o.op === 'path') {
        ctx.beginPath();
        o.pts.forEach(([x, y], k) => (k ? ctx.lineTo(x, y) : ctx.moveTo(x, y)));
        if (o.close) ctx.closePath();
        if (o.fill) { ctx.fillStyle = o.fill; ctx.fill(); }
        if (o.stroke) { ctx.strokeStyle = o.stroke; ctx.lineWidth = o.width; ctx.setLineDash(o.dash || []); ctx.stroke(); ctx.setLineDash([]); }
      } else if (o.op === 'circle') {
        ctx.beginPath(); ctx.arc(o.x, o.y, o.r, 0, 2 * Math.PI);
        if (o.fill) { ctx.fillStyle = o.fill; ctx.fill(); }
        if (o.stroke) { ctx.strokeStyle = o.stroke; ctx.lineWidth = o.width; ctx.stroke(); }
      } else if (o.op === 'text') {
        ctx.save();
        ctx.translate(o.x, o.y);
        if (o.rot) ctx.rotate(o.rot * Math.PI / 180);
        const [ax, ay] = anchor(o);
        ctx.fillStyle = o.color; ctx.textBaseline = 'alphabetic'; ctx.textAlign = 'left';
        for (const r of o.L.runs) { ctx.font = (r.bold ? 'bold ' : '') + r.size + 'px ' + FONT; ctx.fillText(r.s, ax + r.x, ay + r.dy); }
        ctx.restore();
      } else if (o.op === 'clip') {
        ctx.save(); ctx.beginPath(); ctx.rect(o.x, o.y, o.w, o.h); ctx.clip();
      } else if (o.op === 'unclip') ctx.restore();
    }
    ctx.restore();
  }
  const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  const n2 = v => (Math.round(v * 100) / 100).toString();
  function renderSVG(ops, W, H, bg) {
    const out = [`<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" font-family="Helvetica, Arial, sans-serif">`,
      `<rect width="${W}" height="${H}" fill="${bg}"/>`];
    let clipN = 0, open = 0;
    for (const o of ops) {
      if (o.op === 'path') {
        const d = o.pts.map(([x, y], k) => (k ? 'L' : 'M') + n2(x) + ' ' + n2(y)).join('') + (o.close ? 'Z' : '');
        out.push(`<path d="${d}" fill="${o.fill || 'none'}"${o.stroke ? ` stroke="${o.stroke}" stroke-width="${o.width}" stroke-linejoin="round" stroke-linecap="round"` : ''}${o.dash ? ` stroke-dasharray="${o.dash.join(' ')}"` : ''}/>`);
      } else if (o.op === 'circle') {
        out.push(`<circle cx="${n2(o.x)}" cy="${n2(o.y)}" r="${n2(o.r)}" fill="${o.fill || 'none'}"${o.stroke ? ` stroke="${o.stroke}" stroke-width="${o.width}"` : ''}/>`);
      } else if (o.op === 'text') {
        const [ax, ay] = anchor(o);
        const tr = `translate(${n2(o.x)} ${n2(o.y)})` + (o.rot ? ` rotate(${o.rot})` : '');
        const spans = o.L.runs.map(r => `<tspan x="${n2(ax + r.x)}" y="${n2(ay + r.dy)}" font-size="${n2(r.size)}"${r.bold ? ' font-weight="bold"' : ''}>${esc(r.s)}</tspan>`).join('');
        out.push(`<text transform="${tr}" fill="${o.color}">${spans}</text>`);
      } else if (o.op === 'clip') {
        clipN++; open++;
        out.push(`<clipPath id="c${clipN}"><rect x="${n2(o.x)}" y="${n2(o.y)}" width="${n2(o.w)}" height="${n2(o.h)}"/></clipPath><g clip-path="url(#c${clipN})">`);
      } else if (o.op === 'unclip') { if (open) { out.push('</g>'); open--; } }
    }
    while (open--) out.push('</g>');
    out.push('</svg>');
    return out.join('\n');
  }

  // PDF / EPS text: Helvetica (Latin-1) runs and Symbol runs for Greek letters
  const SYMBOL = { 'ω': 'w', 'ζ': 'z', 'σ': 's', 'π': 'p', 'φ': 'f', 'θ': 'q', 'τ': 't', 'Δ': 'D', 'α': 'a', 'β': 'b', 'γ': 'g',
    'λ': 'l', 'μ': 'm', 'ε': 'e', 'ξ': 'x', 'ψ': 'y', 'Ω': 'W', '∞': '¥', '∠': 'Ð', '≈': '»', '≤': '£', '≥': '³', '→': '®' };
  const LATIN = { '−': '-', '–': '-', '—': '-', '’': "'", '·': '·', '°': '°', '±': '±', '×': '×', '²': '²', '³': '³', '¹': '¹',
    '⁰': '^0', '⁴': '^4', '⁵': '^5', '⁶': '^6', '⁷': '^7', '⁸': '^8', '⁹': '^9', '…': '...', ' ': ' ' };
  function fontRuns(s) {   // [{font: 'H'|'S', s}]
    const out = [];
    for (const ch of s) {
      let f = 'H', c = ch;
      if (SYMBOL[ch]) { f = 'S'; c = SYMBOL[ch]; } else if (LATIN[ch]) c = LATIN[ch]; else if (ch.charCodeAt(0) > 255) c = '?';
      const last = out[out.length - 1];
      if (last && last.font === f) last.s += c; else out.push({ font: f, s: c });
    }
    return out;
  }
  const psStr = s => '(' + Array.from(s).map(c => {
    const k = c.charCodeAt(0);
    if (c === '(' || c === ')' || c === '\\') return '\\' + c;
    if (k < 32 || k > 126) return '\\' + k.toString(8).padStart(3, '0');
    return c;
  }).join('') + ')';
  const rgb = hex => {
    const h = hex.replace('#', '');
    return [0, 2, 4].map(i => (parseInt(h.substr(i, 2), 16) / 255).toFixed(3)).join(' ');
  };
  // shared vector program: emits PDF operators or PostScript
  function vectorBody(ops, H, ps) {
    const L = [];
    const f = v => (Math.round(v * 100) / 100).toString();
    const Y = y => f(H - y);
    const col = (hex, stroke) => (ps ? rgb(hex) + ' setrgbcolor' : rgb(hex) + (stroke ? ' RG' : ' rg'));
    for (const o of ops) {
      if (o.op === 'path' || o.op === 'circle') {
        const shape = [];
        if (o.op === 'path') {
          o.pts.forEach(([x, y], k) => shape.push(f(x) + ' ' + Y(y) + (k ? (ps ? ' lineto' : ' l') : (ps ? ' moveto' : ' m'))));
          if (o.close) shape.push(ps ? 'closepath' : 'h');
        } else {
          // four Bezier arcs
          const k = 0.5523 * o.r, x = o.x, y = H - o.y, r = o.r;
          const c = (a) => a.map(f).join(' ');
          shape.push(c([x + r, y]) + (ps ? ' moveto' : ' m'));
          shape.push(c([x + r, y + k, x + k, y + r, x, y + r]) + (ps ? ' curveto' : ' c'));
          shape.push(c([x - k, y + r, x - r, y + k, x - r, y]) + (ps ? ' curveto' : ' c'));
          shape.push(c([x - r, y - k, x - k, y - r, x, y - r]) + (ps ? ' curveto' : ' c'));
          shape.push(c([x + k, y - r, x + r, y - k, x + r, y]) + (ps ? ' curveto' : ' c'));
          shape.push(ps ? 'closepath' : 'h');
        }
        const dash = o.dash ? '[' + o.dash.map(f).join(' ') + '] 0' : '[] 0';
        if (ps) {
          if (o.fill) L.push('newpath', ...shape, col(o.fill), 'fill');
          if (o.stroke) L.push('newpath', ...shape, col(o.stroke), f(o.width) + ' setlinewidth', dash + ' setdash', 'stroke');
        } else {
          L.push(...shape);
          if (o.fill && o.stroke) L.push(col(o.fill, false), col(o.stroke, true), f(o.width) + ' w', dash + ' d', 'B');
          else if (o.fill) L.push(col(o.fill, false), 'f');
          else if (o.stroke) L.push(col(o.stroke, true), f(o.width) + ' w', dash + ' d', 'S');
          else L.push('n');
        }
      } else if (o.op === 'text') {
        const [ax, ay] = anchor(o);
        const th = (o.rot || 0) * Math.PI / 180, c = Math.cos(th), s = Math.sin(th);
        for (const r of o.L.runs) {
          // position of the run origin in screen coordinates
          const lx = ax + r.x, ly = ay + r.dy;
          let px = o.x + lx * c - ly * s, py = o.y + lx * s + ly * c;
          let off = 0;
          for (const fr of fontRuns(r.s)) {
            const qx = px + off * c, qy = py + off * s;
            const font = fr.font === 'S' ? '/FS' : r.bold ? '/FB' : '/FH';
            if (ps) {
              L.push(`gsave ${f(qx)} ${Y(qy)} translate ${f(-o.rot || 0)} rotate ${font} findfont ${f(r.size)} scalefont setfont 0 0 moveto ${col(o.color)} ${psStr(fr.s)} show grestore`);
            } else {
              L.push(`BT ${font} ${f(r.size)} Tf ${f(c)} ${f(-s)} ${f(s)} ${f(c)} ${f(qx)} ${Y(qy)} Tm ${col(o.color, false)} ${psStr(fr.s)} Tj ET`);
            }
            // advance: measured with the screen font (Arial/Helvetica metrics)
            off += measure(fr.font === 'S' ? Array.from(fr.s).map(() => 'ω').join('') : fr.s.replace(/\^/g, ''), r.size, r.bold);
          }
        }
      } else if (o.op === 'clip') {
        const x = f(o.x), y = Y(o.y + o.h), w = f(o.w), h = f(o.h);
        L.push(ps ? `gsave newpath ${x} ${y} moveto ${w} 0 rlineto 0 ${h} rlineto ${-o.w} 0 rlineto closepath clip newpath` : `q ${x} ${y} ${w} ${h} re W n`);
      } else if (o.op === 'unclip') L.push(ps ? 'grestore' : 'Q');
    }
    return L.join('\n');
  }
  function renderPDF(ops, W, H, bg) {
    const body = `${rgb(bg)} rg 0 0 ${W} ${H} re f\n1 j 1 J\n` + vectorBody(ops, H, false);
    const objs = [
      '<< /Type /Catalog /Pages 2 0 R >>',
      '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
      `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${W} ${H}] /Resources << /Font << /FH 5 0 R /FB 6 0 R /FS 7 0 R >> >> /Contents 4 0 R >>`,
      `<< /Length ${body.length} >>\nstream\n${body}\nendstream`,
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>',
      '<< /Type /Font /Subtype /Type1 /BaseFont /Symbol >>',
    ];
    let out = '%PDF-1.4\n%âãÏÓ\n';
    const offs = [];
    objs.forEach((o, i) => { offs.push(out.length); out += `${i + 1} 0 obj\n${o}\nendobj\n`; });
    const xref = out.length;
    out += `xref\n0 ${objs.length + 1}\n0000000000 65535 f \n` + offs.map(o => String(o).padStart(10, '0') + ' 00000 n \n').join('');
    out += `trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
    return latin1Bytes(out);
  }
  function renderEPS(ops, W, H, bg) {
    const head = `%!PS-Adobe-3.0 EPSF-3.0
%%BoundingBox: 0 0 ${Math.ceil(W)} ${Math.ceil(H)}
%%HiResBoundingBox: 0 0 ${W} ${H}
%%Creator: ME3600 control analysis tool
%%EndComments
/reencode { findfont dup length dict begin { 1 index /FID ne { def } { pop pop } ifelse } forall /Encoding ISOLatin1Encoding def currentdict end definefont pop } bind def
/FH /Helvetica reencode
/FB /Helvetica-Bold reencode
/FS /Symbol findfont definefont pop
1 setlinejoin 1 setlinecap
${rgb(bg)} setrgbcolor newpath 0 0 moveto ${W} 0 lineto ${W} ${H} lineto 0 ${H} lineto closepath fill
`;
    return latin1Bytes(head + vectorBody(ops, H, true) + '\nshowpage\n%%EOF\n');
  }
  function latin1Bytes(s) {
    const b = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++) b[i] = s.charCodeAt(i) & 255;
    return b;
  }
  function download(blob, name) {
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = name;
    document.body.appendChild(a);
    a.click();
    setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
  }

  // ------------------------------------------------------------------- axes
  function niceStep(span, n) {
    const raw = span / n, mag = Math.pow(10, Math.floor(Math.log10(raw)));
    return [1, 2, 2.5, 5, 10].map(m => m * mag).find(s => span / s <= n) || 10 * mag;
  }
  function linTicks(lo, hi, n) {
    if (!(hi > lo)) return [lo];
    const st = niceStep(hi - lo, n), out = [];
    for (let v = Math.ceil(lo / st - 1e-9) * st; v <= hi + st * 1e-9; v += st) out.push(Math.abs(v) < st * 1e-9 ? 0 : v);
    return out;
  }
  function tickLabel(v, step) {
    if (v === 0) return '0';
    const a = Math.abs(v);
    if (a >= 1e5 || a < 1e-3) {
      const e = Math.floor(Math.log10(a)), m = v / Math.pow(10, e);
      return (Math.abs(m - 1) < 1e-9 ? '' : M.fmt(m, 3) + '×') + '10^{' + e + '}';
    }
    const dec = Math.max(0, -Math.floor(Math.log10(step) + 1e-9) + (step / Math.pow(10, Math.floor(Math.log10(step))) === 2.5 ? 1 : 0));
    return v.toFixed(Math.min(dec, 8)).replace('-', '−');
  }
  class Axes {
    constructor(o) {
      Object.assign(this, { xlog: false, title: '', xlabel: '', ylabel: '' }, o);
      if (this.equal) this.makeEqual();
    }
    makeEqual() {   // same scale on both axes, keep the center
      const sx = (this.xlim[1] - this.xlim[0]) / this.w, sy = (this.ylim[1] - this.ylim[0]) / this.h, s = Math.max(sx, sy);
      const cx = (this.xlim[0] + this.xlim[1]) / 2, cy = (this.ylim[0] + this.ylim[1]) / 2;
      this.xlim = [cx - s * this.w / 2, cx + s * this.w / 2];
      this.ylim = [cy - s * this.h / 2, cy + s * this.h / 2];
    }
    fx(v) { return this.xlog ? Math.log10(v) : v; }
    X(v) { const a = this.fx(this.xlim[0]), b = this.fx(this.xlim[1]); return this.x + (this.fx(v) - a) / (b - a) * this.w; }
    Y(v) { return this.y + this.h - (v - this.ylim[0]) / (this.ylim[1] - this.ylim[0]) * this.h; }
    ix(px) {
      const a = this.fx(this.xlim[0]), b = this.fx(this.xlim[1]), v = a + (px - this.x) / this.w * (b - a);
      return this.xlog ? Math.pow(10, v) : v;
    }
    iy(py) { return this.ylim[0] + (this.y + this.h - py) / this.h * (this.ylim[1] - this.ylim[0]); }
    contains(px, py) { return px >= this.x && px <= this.x + this.w && py >= this.y && py <= this.y + this.h; }
    drawFrame(P, pal, opts = {}) {
      const { x, y, w, h } = this;
      P.rect(x, y, w, h, { fill: pal.bg });
      if (opts.shadeRight) {   // unstable half plane
        const x0 = Math.max(x, Math.min(x + w, this.X(0)));
        if (x0 < x + w) P.rect(x0, y, x + w - x0, h, { fill: pal.shade });
      }
      const fs = 10.5;
      // x ticks
      if (this.xlog) {
        const a = Math.log10(this.xlim[0]), b = Math.log10(this.xlim[1]);
        const d0 = Math.floor(a), d1 = Math.ceil(b), every = Math.max(1, Math.ceil((d1 - d0) / 8));
        for (let d = d0; d <= d1; d++) {
          for (let k = 2; k <= 9 && every === 1; k++) {
            const v = k * Math.pow(10, d);
            if (v > this.xlim[0] && v < this.xlim[1]) P.line(this.X(v), y, this.X(v), y + h, { stroke: pal.gridMinor, width: 1 });
          }
          const v = Math.pow(10, d);
          if (v >= this.xlim[0] * 0.999 && v <= this.xlim[1] * 1.001 && (d - d0) % every === 0) {
            P.line(this.X(v), y, this.X(v), y + h, { stroke: pal.grid, width: 1 });
            if (!opts.noXLabels) P.text(this.X(v), y + h + 5, '10^{' + d + '}', { size: fs, color: pal.muted, align: 'center', base: 'top' });
          }
        }
      } else {
        const tx = linTicks(this.xlim[0], this.xlim[1], Math.max(3, Math.floor(w / 70)));
        const st = tx.length > 1 ? tx[1] - tx[0] : 1;
        for (const v of tx) {
          P.line(this.X(v), y, this.X(v), y + h, { stroke: pal.grid, width: 1 });
          if (!opts.noXLabels) P.text(this.X(v), y + h + 5, tickLabel(v, st), { size: fs, color: pal.muted, align: 'center', base: 'top' });
        }
      }
      const ty = (opts.yticks) || linTicks(this.ylim[0], this.ylim[1], Math.max(3, Math.floor(h / 40)));
      const sty = ty.length > 1 ? ty[1] - ty[0] : 1;
      for (const v of ty) {
        if (v < this.ylim[0] - 1e-9 || v > this.ylim[1] + 1e-9) continue;
        P.line(x, this.Y(v), x + w, this.Y(v), { stroke: pal.grid, width: 1 });
        P.text(x - 5, this.Y(v), tickLabel(v, sty), { size: fs, color: pal.muted, align: 'right', base: 'middle' });
      }
      if (opts.zeroLines) {
        if (this.xlim[0] < 0 && this.xlim[1] > 0) P.line(this.X(0), y, this.X(0), y + h, { stroke: pal.box, width: 1 });
        if (this.ylim[0] < 0 && this.ylim[1] > 0) P.line(x, this.Y(0), x + w, this.Y(0), { stroke: pal.box, width: 1 });
      }
      if (this.title) P.text(x + w / 2, y - 10, this.title, { size: 12.5, color: pal.fg, align: 'center', base: 'bottom', bold: true });
      if (this.xlabel && !opts.noXLabels) P.text(x + w / 2, y + h + 22, this.xlabel, { size: 11.5, color: pal.fg, align: 'center', base: 'top' });
      if (this.ylabel) P.text(x - (opts.ylabelOffset || 48), y + h / 2, this.ylabel, { size: 11.5, color: pal.fg, align: 'center', base: 'middle', rot: -90 });
    }
    drawBox(P, pal) { P.rect(this.x, this.y, this.w, this.h, { stroke: pal.box, width: 1 }); }
    // zoom about a pixel; which: 'x', 'y' or 'xy'
    zoom(px, py, f, which = 'xy') {
      if (which.includes('x')) {
        const a = this.fx(this.xlim[0]), b = this.fx(this.xlim[1]), c = this.fx(this.ix(px));
        let na = c + (a - c) * f, nb = c + (b - c) * f;
        this.xlim = this.xlog ? [Math.pow(10, na), Math.pow(10, nb)] : [na, nb];
      }
      if (which.includes('y')) {
        const c = this.iy(py);
        this.ylim = [c + (this.ylim[0] - c) * f, c + (this.ylim[1] - c) * f];
      }
    }
    pan(dx, dy, which = 'xy') {
      if (which.includes('x')) {
        const a = this.fx(this.xlim[0]), b = this.fx(this.xlim[1]), d = -dx / this.w * (b - a);
        this.xlim = this.xlog ? [Math.pow(10, a + d), Math.pow(10, b + d)] : [a + d, b + d];
      }
      if (which.includes('y')) {
        const d = dy / this.h * (this.ylim[1] - this.ylim[0]);
        this.ylim = [this.ylim[0] + d, this.ylim[1] + d];
      }
    }
    // polyline in data coordinates, broken at NaN and at huge jumps
    plot(P, xs, ys, o) {
      let seg = [];
      const flush = () => { if (seg.length > 1) P.path(seg, o); seg = []; };
      const lim = 1e5;
      for (let k = 0; k < xs.length; k++) {
        const X = this.X(xs[k]), Y = this.Y(ys[k]);
        if (!Number.isFinite(X) || !Number.isFinite(Y) || Math.abs(X) > lim || Math.abs(Y) > lim) { flush(); continue; }
        seg.push([X, Y]);
      }
      flush();
    }
  }

  // datatip: marker at (px, py) and a box with lines of text, kept inside the axes
  function tip(P, pal, ax, px, py, lines, color) {
    P.circle(px, py, 4, { fill: color || pal.fg, stroke: pal.bg, width: 1.2 });
    const fs = 10.5, lh = 14, pad = 6;
    const w = Math.max(...lines.map(s => layout(s, fs).width)) + 2 * pad, h = lines.length * lh + 2 * pad - 3;
    let bx = px + 10, by = py - h - 10;
    if (bx + w > ax.x + ax.w) bx = px - 10 - w;
    if (by < ax.y) by = py + 10;
    if (by + h > ax.y + ax.h) by = Math.max(ax.y, ax.y + ax.h - h);
    bx = Math.max(ax.x, bx);
    P.rect(bx, by, w, h, { fill: pal.tipBg, stroke: pal.tipLine, width: 0.8 });
    lines.forEach((s, k) => P.text(bx + pad, by + pad + k * lh + 5, s, { size: fs, color: pal.fg, base: 'middle' }));
  }
  function legend(P, pal, ax, items, where = 'ne') {
    const fs = 10.5, lh = 15, pad = 6, sw = 22;
    const w = Math.max(...items.map(i => layout(i.label, fs).width)) + sw + 3 * pad, h = items.length * lh + 2 * pad - 2;
    const bx = where.includes('w') ? ax.x + 8 : ax.x + ax.w - w - 8, by = where.includes('s') ? ax.y + ax.h - h - 8 : ax.y + 8;
    P.rect(bx, by, w, h, { fill: pal.tipBg, stroke: pal.grid, width: 0.8 });
    items.forEach((it, k) => {
      const yy = by + pad + k * lh + 6;
      if (it.marker === 'x') P.xmark(bx + pad + sw / 2, yy, 4, it.color, 1.8);
      else if (it.marker === 'o') P.omark(bx + pad + sw / 2, yy, 4, it.color, 1.6);
      else P.line(bx + pad, yy, bx + pad + sw, yy, { stroke: it.color, width: it.width || 2, dash: it.dash });
      P.text(bx + 2 * pad + sw, yy, it.label, { size: fs, color: pal.fg });
    });
  }

  // ----------------------------------------------------------------- figure
  // spec: { name, height, draw(P, pal, W, H), click?(x, y), wheel?(x, y, f, shift), drag?(dx, dy, x, y), reset?() }
  class Figure {
    constructor(spec) {
      this.spec = spec;
      const el = (t, a = {}, kids = []) => { const e = document.createElement(t); for (const k in a) { if (k === 'text') e.textContent = a[k]; else e.setAttribute(k, a[k]); } kids.forEach(c => e.append(c)); return e; };
      this.canvas = el('canvas', { class: 'an-canvas', tabindex: '0', 'aria-label': spec.name });
      this.canvas.style.height = (spec.height || 340) + 'px';
      const dl = el('select', { class: 'cs-select an-dl', 'aria-label': 'Download figure' });
      dl.append(el('option', { value: '', text: 'Download…' }));
      for (const f of ['PNG', 'JPEG', 'PDF', 'EPS', 'SVG']) dl.append(el('option', { value: f, text: f }));
      dl.addEventListener('change', () => { if (dl.value) this.export(dl.value); dl.value = ''; });
      const reset = el('button', { type: 'button', class: 'cs-btn an-small', text: 'Reset view', title: 'Reset zoom (or double-click the plot)' });
      reset.addEventListener('click', () => { spec.reset && spec.reset(); this.render(); });
      const clear = el('button', { type: 'button', class: 'cs-btn an-small', text: 'Clear marks', title: 'Remove the data tips' });
      clear.addEventListener('click', () => { spec.clear && spec.clear(); this.render(); });
      this.tools = el('div', { class: 'an-tools' });
      this.toolbar = el('div', { class: 'an-toolbar' }, [this.tools, el('div', { class: 'an-tools-right' }, [spec.click ? clear : '', reset, dl].filter(Boolean))]);
      this.info = el('div', { class: 'an-info' });
      this.root = el('section', { class: 'an-card' }, [
        el('header', { class: 'an-card-head' }, [el('h3', { text: spec.name }), this.toolbar]), this.canvas, this.info]);
      this.bind();
      this.ro = new ResizeObserver(() => this.render());
      this.ro.observe(this.canvas);
    }
    size() { return [this.canvas.clientWidth || 600, this.canvas.clientHeight || this.spec.height || 340]; }
    build(pal) {
      const [W, H] = this.size(), P = new Painter(W, H);
      this.spec.draw(P, pal, W, H);
      return P;
    }
    render() {
      if (this.pending) return;
      this.pending = requestAnimationFrame(() => {
        this.pending = 0;
        const [W, H] = this.size();
        if (!W) return;
        const r = window.devicePixelRatio || 1;
        if (this.canvas.width !== Math.round(W * r) || this.canvas.height !== Math.round(H * r)) {
          this.canvas.width = Math.round(W * r); this.canvas.height = Math.round(H * r);
        }
        const pal = screenPalette(), P = this.build(pal), ctx = this.canvas.getContext('2d');
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.fillStyle = pal.bg; ctx.fillRect(0, 0, this.canvas.width, this.canvas.height);
        renderCanvas(ctx, P.ops, r);
      });
    }
    renderNow() { const p = this.pending; if (p) { cancelAnimationFrame(p); this.pending = 0; } this.pending = 0; this.render(); }
    export(fmtName) {
      const [W, H] = this.size(), P = this.build(LIGHT), name = (this.spec.file || 'figure');
      if (fmtName === 'PNG' || fmtName === 'JPEG') {
        const s = 3, cv = document.createElement('canvas');
        cv.width = Math.round(W * s); cv.height = Math.round(H * s);
        const ctx = cv.getContext('2d');
        ctx.fillStyle = '#ffffff'; ctx.fillRect(0, 0, cv.width, cv.height);
        renderCanvas(ctx, P.ops, s);
        const type = fmtName === 'PNG' ? 'image/png' : 'image/jpeg';
        cv.toBlob(b => download(b, name + (fmtName === 'PNG' ? '.png' : '.jpg')), type, 0.95);
      } else if (fmtName === 'SVG') download(new Blob([renderSVG(P.ops, W, H, '#ffffff')], { type: 'image/svg+xml' }), name + '.svg');
      else if (fmtName === 'PDF') download(new Blob([renderPDF(P.ops, W, H, '#ffffff')], { type: 'application/pdf' }), name + '.pdf');
      else if (fmtName === 'EPS') download(new Blob([renderEPS(P.ops, W, H, '#ffffff')], { type: 'application/postscript' }), name + '.eps');
    }
    bind() {
      const cv = this.canvas, sp = this.spec;
      let down = null;
      const pos = e => { const r = cv.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
      cv.addEventListener('pointerdown', e => {
        if (e.button !== 0) return;
        cv.focus({ preventScroll: true });
        const [x, y] = pos(e);
        down = { x, y, lx: x, ly: y, moved: false, id: e.pointerId };
        cv.setPointerCapture(e.pointerId);
      });
      cv.addEventListener('pointermove', e => {
        if (!down) return;
        const [x, y] = pos(e);
        if (!down.moved && Math.hypot(x - down.x, y - down.y) > 4) down.moved = true;
        if (down.moved && sp.drag) { sp.drag(x - down.lx, y - down.ly, down.x, down.y); this.render(); }
        down.lx = x; down.ly = y;
      });
      cv.addEventListener('pointerup', e => {
        if (!down) return;
        const d = down; down = null;
        if (!d.moved && sp.click) { sp.click(d.x, d.y, e.shiftKey); this.render(); }
      });
      cv.addEventListener('pointercancel', () => { down = null; });
      cv.addEventListener('dblclick', () => { sp.reset && sp.reset(); this.render(); });
      cv.addEventListener('wheel', e => {
        if (!sp.wheel || document.activeElement !== cv) return;
        e.preventDefault();
        const [x, y] = pos(e);
        sp.wheel(x, y, e.deltaY > 0 ? 1.15 : 1 / 1.15, e.shiftKey);
        this.render();
      }, { passive: false });
      cv.addEventListener('keydown', e => {
        if (e.key === 'Escape' && sp.clear) { sp.clear(); this.render(); }
      });
    }
  }

  window.LabPlot = { Figure, Axes, Painter, tip, legend, layout, measure, linTicks, LIGHT, DARK, screenPalette,
    renderSVG, renderPDF, renderEPS };
})();
