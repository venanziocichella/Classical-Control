// Screenshots of the root locus animation (s-plane panel) at a series of gains,
// used as the frame-by-frame figure of the book (Ch. 6, Example 6.1).
// usage: node Web/tools/rl_frames.js <outdir> <N/D> <Kmax> <K1,K2,...> [cx half cy]
// book figure: node Web/tools/rl_frames.js out '1/(s*(s+2))' 10 0,0.5,1,2,5,10 -1 4 0.5
// writes <outdir>/frame1.png ... (3x device scale, light theme, square s-plane).
const path = require('path');
const { chromium } = require('playwright');
const PAGE = 'file://' + path.resolve(__dirname, '..', 'root-locus', 'root-locus-animation.html');
const [out, L, Kmax, Ks, cx, half, cy] = process.argv.slice(2);
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 400, height: 700 }, deviceScaleFactor: 3, colorScheme: 'light' });
  p.on('pageerror', e => console.log('ERR', e.message));
  await p.goto(PAGE + '?L=' + encodeURIComponent(L) + '&Kmax=' + Kmax + '&K=0');
  await p.waitForTimeout(600);
  const cv = await p.$('canvas.rl-plane');
  await p.evaluate(() => { const c = document.querySelector('canvas.rl-plane'); c.style.aspectRatio = '1 / 1'; c.style.height = c.getBoundingClientRect().width + 'px'; window.dispatchEvent(new Event('resize')); });
  await p.waitForTimeout(300);
  let i = 0;
  for (const k of Ks.split(',').map(Number)) {
    await p.evaluate(([k, cx, half, cy]) => { const s = RootLocusDemo.state(); if (half) { s.view.cx = +cx; s.view.cy = +cy; s.view.half = +half; } RootLocusDemo.setK(k); }, [k, cx, half, cy || 0]);
    await p.waitForTimeout(150);
    await cv.screenshot({ path: `${out}/frame${++i}.png` });
    console.log(k, JSON.stringify((await p.evaluate(() => RootLocusDemo.state().clPoles)).map(r => r.map(v => +v.toFixed(3)))));
  }
  await b.close();
})();
