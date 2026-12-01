function me3600_sketchaxes(ax, xl, yl, xlab, ylab, originLabel, ylabRight)
%ME3600_SKETCHAXES  Schematic plane: equal aspect, no box or ticks, and
%   arrowed coordinate axes through the origin with labels.
if nargin < 4 || isempty(xlab), xlab = '$L_x$'; end
if nargin < 5 || isempty(ylab), ylab = '$L_y$'; end
if nargin < 6 || isempty(originLabel), originLabel = true; end
if nargin < 7 || isempty(ylabRight), ylabRight = false; end
set(ax, 'XLim', xl, 'YLim', yl, 'DataAspectRatio', [1 1 1], 'Visible', 'off', 'Clipping', 'off');
me3600_arrow(ax, [xl(1) 0], [xl(2) 0], 'LineWidth', 0.7, 'HeadLength', 5, 'HeadWidth', 3);
me3600_arrow(ax, [0 yl(1)], [0 yl(2)], 'LineWidth', 0.7, 'HeadLength', 5, 'HeadWidth', 3);
w = diff(xl); h = diff(yl);
text(ax, xl(2), -0.03*h, xlab, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
if ylabRight
    text(ax, 0.02*w, yl(2), ylab, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
else
    text(ax, -0.02*w, yl(2), ylab, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
end
if originLabel
    text(ax, -0.015*w, -0.015*h, '0', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
end
end
