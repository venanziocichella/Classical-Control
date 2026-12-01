function h = me3600_rlplot(ax, R, varargin)
%ME3600_RLPLOT  Plot root-locus branches (columns of R), one color each,
%   with arrowheads in the direction of increasing gain.
%   Options: 'Colors' (palette), 'LineWidth' (1.5), 'Arrows' (true),
%   'ArrowFrac' (0.35, may be a vector). Set the axis limits first.
S = me3600_plotstyle();
o = struct('Colors', S.cycle, 'LineWidth', S.lw, 'Arrows', true, 'ArrowFrac', 0.35);
for k = 1:2:numel(varargin), o.(varargin{k}) = varargin{k+1}; end
xl = ax.XLim; yl = ax.YLim;
h = gobjects(1, size(R, 2));
for j = 1:size(R, 2)
    c = o.Colors(mod(j-1, size(o.Colors, 1)) + 1, :);
    h(j) = plot(ax, real(R(:,j)), imag(R(:,j)), 'Color', c, 'LineWidth', o.LineWidth);
end
ax.XLim = xl; ax.YLim = yl;
if o.Arrows
    for j = 1:size(R, 2)
        c = o.Colors(mod(j-1, size(o.Colors, 1)) + 1, :);
        for f = o.ArrowFrac(:).'
            me3600_curvearrow(ax, R(:,j), c, f);
        end
    end
end
end
