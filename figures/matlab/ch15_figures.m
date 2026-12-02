%CH15_FIGURES  Chapter 15 (duality and minimal realizations) figures.
%   ch15_hidden_y, ch15_hidden_x   unit step response of two realizations of
%       G(s) = 1/(s+1): the minimal one (A = -1, B = C = 1) and the non-minimal
%       A = [0 1; 1 0], B = [0; 1], C = [-1 1] with the unobservable mode s = +1
S = me3600_plotstyle();

t = linspace(0, 4, 801); u = ones(size(t));
sysm = ss(-1, 1, 1, 0);
sysn = ss([0 1; 1 0], [0; 1], [-1 1], 0);
ym = lsim(sysm, u, t);
[yn, ~, xn] = lsim(sysn, u, t);

fig = me3600_figure(2.9, 2.3); ax = axes(fig);
h1 = plot(ax, t, ym, 'Color', S.blue);
h2 = plot(ax, t, yn, '--', 'Color', S.orange);
set(ax, 'XLim', [0 4], 'YLim', [0 1.1]); xlabel(ax, 'Time (s)'); ylabel(ax, 'Output $y(t)$');
legend([h1 h2], {'minimal', 'non-minimal'}, 'Location', 'southeast');
me3600_save(fig, 'ch15_hidden_y');

fig = me3600_figure(2.9, 2.3); ax = axes(fig);
h1 = plot(ax, t, xn(:, 1), 'Color', S.red);
h2 = plot(ax, t, xn(:, 2), 'Color', S.purple);
set(ax, 'XLim', [0 4]); xlabel(ax, 'Time (s)'); ylabel(ax, 'States (non-minimal)');
legend([h1 h2], {'$x_1(t)$', '$x_2(t)$'}, 'Location', 'northwest');
me3600_save(fig, 'ch15_hidden_x');
