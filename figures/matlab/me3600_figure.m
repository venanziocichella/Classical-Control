function fig = me3600_figure(w, h)
%ME3600_FIGURE  New invisible figure of size w x h inches (default 5.5 x 3.4).
if nargin < 1 || isempty(w), w = 5.5; end
if nargin < 2 || isempty(h), h = 3.4; end
fig = figure('Units', 'inches', 'Position', [1 1 w h], 'Visible', 'off', ...
             'Color', 'w', 'PaperPositionMode', 'auto');
end
