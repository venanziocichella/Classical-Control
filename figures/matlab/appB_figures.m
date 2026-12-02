%APPB_FIGURES  Appendix B (Laplace supplements) figures.
%   appB_x1, appB_x2     x1 = A e^{-alpha t} u_h(t), x2 = -A e^{-alpha t} u_h(-t)
%   appB_roc1, appB_roc2 regions of convergence Re(s) > -alpha, Re(s) < -alpha
%   (A = 1, alpha = 1)
S = me3600_plotstyle();
A = 1; alpha = 1;
tn = linspace(-1, 0, 200); tp = linspace(0, 1, 200);
X = {'appB_x1', zeros(size(tn)), A*exp(-alpha*tp), '$x_1(t)$', A
     'appB_x2', -A*exp(-alpha*tn), zeros(size(tp)), '$x_2(t)$', -A};
for k = 1:2
    [name, neg, pos, ylab, v0] = X{k, :};
    fig = me3600_figure(2.7, 2.2); ax = axes(fig);
    plot(ax, tn, neg, 'Color', S.blue); plot(ax, tp, pos, 'Color', S.blue);
    plot(ax, [0 0], [neg(end) pos(1)], ':', 'Color', S.blue, 'LineWidth', 0.8);
    if v0 == pos(1), other = neg(end); else, other = pos(1); end
    plot(ax, 0, v0, 'o', 'Color', S.blue, 'MarkerFaceColor', S.blue, 'MarkerSize', 4);   % u_h(0) = 1
    plot(ax, 0, other, 'o', 'Color', S.blue, 'MarkerFaceColor', 'w', 'MarkerSize', 4);
    set(ax, 'XLim', [-1 1], 'YLim', [-3 1.2]);
    xlabel(ax, 'Time (s)'); ylabel(ax, ylab);
    me3600_save(fig, name);
end
tint = 1 - 0.18*(1 - S.blue);
for k = 1:2
    fig = me3600_figure(2.0, 1.8); ax = axes(fig);
    a = -alpha; lo = -2.2; hi = 1.2;
    set(ax, 'XLim', [lo hi], 'YLim', [-1.5 1.5], 'Visible', 'off');
    if k == 1, xs = [a hi]; else, xs = [lo a]; end
    fill(ax, xs([1 2 2 1]), [-1.5 -1.5 1.5 1.5], tint, 'EdgeColor', 'none');
    xline(ax, a, '--', 'Color', S.blue, 'LineWidth', 1);
    me3600_arrow(ax, [lo 0], [hi 0], 'LineWidth', 0.7);
    me3600_arrow(ax, [0 -1.5], [0 1.5], 'LineWidth', 0.7);
    plot(ax, a, 0, 'kx', 'MarkerSize', 6, 'LineWidth', 1.4);
    text(ax, a - 0.1, -0.18, '$-\alpha$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
    text(ax, hi, -0.12, '$\sigma$', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
    text(ax, 0.08, 1.5, '$j\omega$', 'VerticalAlignment', 'top');
    if k == 1, xr = 0.65; else, xr = 0.5*(lo + a); end
    text(ax, xr, 0.95, 'ROC', 'HorizontalAlignment', 'center', 'Color', S.blue);
    me3600_save(fig, sprintf('appB_roc%d', k));
end
