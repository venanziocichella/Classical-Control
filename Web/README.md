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
- `analysis/`: ControlScope, the control analysis tool (hand-written, not generated). Laplace domain:
  open-loop analysis (type G(s): pole-zero map, root locus with click-for-K, Bode with margins and
  asymptotes, Nyquist with the Z = N + P count, impulse/step/ramp/sine responses) and closed-loop
  analysis (five block diagrams from the notes: unity negative/positive feedback, H(s) in the feedback
  path negative/positive, F-C-G loop with input disturbance d and measurement noise n; time plots of
  r, e, u, y). State space domain (Linear Controls notes Ch. 12-21), one model (A, B, C, D, x(0)) with
  book examples and four pages: model and stability (modes, responses, phase portrait, Lyapunov, ZOH),
  controllability and observability (ranks, PBH, Gramians, minimum-energy input, canonical forms),
  state feedback and LQR (Ackermann, LQR, reference gain, symmetric root locus, Nyquist with the
  Kalman disk), observers and Kalman filter (placement or LQE, observer-based control, C_ob(s)).
  Every figure downloads as PNG, JPEG, PDF, EPS or SVG (vector, light colors).
  Code: `math.js` (roots via QR eigenvalues, margins from exact crossover polynomials, root locus,
  exact discretization with expm), `ssmath.js` (state-space numerics: CARE, Lyapunov, Ackermann,
  Gramians), `plot.js` (axes, interaction, PDF/EPS/SVG writers), `figures.js`, `app.js`, `ss.js`.
  A link can preset G: `analysis/index.html?G=1/(s*(s+1)*(s+2))`; `#cl` and `#ss` open the other pages.

The pages are generated: edit `tools/pages_control.py`, `tools/pages_rl.py`,
`tools/pages_fr.py` or `tools/pages_nyq.py`, then run `python3 Web/tools/make_pages.py`. Shared code:
`engine.js` (parser, simulation, panels), `fr.js` (frequency response),
`song.js` (muffled song audio), `nyquist.js` (contour mapping), `rlocus.js` (root locus animation), `sim.css`.

The muffled song filters in an AudioWorklet when the page is served over http(s);
opened from disk it uses the older ScriptProcessor, which also works.
