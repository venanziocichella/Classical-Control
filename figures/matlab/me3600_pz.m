function me3600_pz(ax, p, z, ms, color)
%ME3600_PZ  Mark poles (x) and zeros (o) on an s-plane axis.
if nargin < 3, z = []; end
if nargin < 4 || isempty(ms), ms = 8; end
if nargin < 5 || isempty(color), color = 'k'; end
p = p(:); z = z(:);
if ~isempty(p)
    plot(ax, real(p), imag(p), 'x', 'Color', color, 'MarkerSize', ms, ...
         'LineWidth', 1.4, 'HandleVisibility', 'off');
end
if ~isempty(z)
    plot(ax, real(z), imag(z), 'o', 'Color', color, 'MarkerFaceColor', 'w', ...
         'MarkerSize', ms - 1, 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
end
