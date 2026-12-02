function [fig, am, ap] = me3600_bodeaxes(h, w, xlab)
%ME3600_BODEAXES  Figure with stacked magnitude/phase axes sharing a log
%   frequency axis. Returns the figure and the magnitude and phase axes.
if nargin < 1 || isempty(h), h = 4.2; end
if nargin < 2 || isempty(w), w = 5.5; end
if nargin < 3, xlab = 'Frequency $\omega$ (rad/s)'; end
fig = me3600_figure(w, h);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
am = nexttile(tl); ap = nexttile(tl);
for a = [am ap]
    set(a, 'XScale', 'log', 'XMinorGrid', 'on', 'XMinorTick', 'on');
end
linkaxes([am ap], 'x');
am.XTickLabel = [];
ylabel(am, 'Magnitude (dB)');
ylabel(ap, 'Phase (deg)');
xlabel(ap, xlab);
end
