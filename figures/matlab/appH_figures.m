%APPH_FIGURES  Appendix H (linear algebra background) figures.
%   appH_gaussian   Gaussian densities, mu = 0, sigma = 0.5, 1, 2; area within one sigma shaded
S = me3600_plotstyle();

%% Gaussian densities
x = linspace(-5, 5, 1001);
g = @(x, s) exp(-x.^2/(2*s^2))/(s*sqrt(2*pi));
fig = me3600_figure(4.4, 2.7); ax = axes(fig);
xs = x(abs(x) <= 1);
fill(ax, [xs fliplr(xs)], [g(xs, 1) zeros(size(xs))], S.blue, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
sig = [0.5 1 2]; col = {S.orange, S.blue, S.green}; h = gobjects(1, 3);
for k = 1:3
    h(k) = plot(ax, x, g(x, sig(k)), 'Color', col{k});
end
set(ax, 'XLim', [-5 5], 'YLim', [0 0.85]);
xlabel(ax, '$x$'); ylabel(ax, '$\rho(x)$');
legend(h, {'$\sigma=0.5$', '$\sigma=1$', '$\sigma=2$'}, 'Location', 'northeast');
me3600_save(fig, 'appH_gaussian');
