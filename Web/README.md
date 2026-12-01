# Browser demos

The MATLAB real-time demos as web pages, for students without MATLAB.
Open `index.html` (double-click works, or serve the folder, e.g. GitHub Pages).

- `routh-hurwitz/`, `root-locus/`: the 13 control examples (the bicycle shares its sim with `nyquist/`). Type C(s) in the page
  (numbers, `s`, `+ - * / ^`, parentheses: the same text works in the MATLAB demos).
- `root-locus/root-locus-animation.html`: type N(s)/D(s) of L(s) = K N(s)/D(s), slide K, and the
  closed-loop poles move along the root locus.
  A link can preset it: `?L=1/(s*(s+2))&Kmax=10&K=0` (`+` may be written as is). The book's
  frame-by-frame figure (Ch. 6) is made from this page by `tools/rl_frames.js` (Playwright).
- `frequency-response/`: servo, spring-damper, mass-spring-damper, the muffled song.
- `nyquist/`: contour mapping (type L(s) the same way as C(s), draw on the s-plane) and
  the rear-steered bicycle (`cfg.param` in `engine.js`: a speed slider that changes G(s)).

The pages are generated: edit `tools/pages_control.py`, `tools/pages_rl.py`,
`tools/pages_fr.py` or `tools/pages_nyq.py`, then run `python3 Web/tools/make_pages.py`. Shared code:
`engine.js` (parser, simulation, panels), `fr.js` (frequency response),
`song.js` (muffled song audio), `nyquist.js` (contour mapping), `rlocus.js` (root locus animation), `sim.css`.

The muffled song filters in an AudioWorklet when the page is served over http(s);
opened from disk it uses the older ScriptProcessor, which also works.
