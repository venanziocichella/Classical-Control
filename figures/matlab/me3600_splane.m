function me3600_splane(ax, labels)
%ME3600_SPLANE  Style an s-plane axis: thin black real and imaginary axes
%   and (unless LABELS is false) the standard axis labels.
if nargin < 2, labels = true; end
xline(ax, 0, 'k', 'LineWidth', 0.6, 'HandleVisibility', 'off');
yline(ax, 0, 'k', 'LineWidth', 0.6, 'HandleVisibility', 'off');
if labels
    xlabel(ax, 'Real axis $\sigma$');
    ylabel(ax, 'Imaginary axis $j\omega$');
end
end
