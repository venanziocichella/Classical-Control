function t = me3600_offtext(ax, xy, off, str, varargin)
%ME3600_OFFTEXT  Text at data point XY shifted by OFF = [dx dy] points.
[fw, bw] = me3600_axmap(ax);
p = bw(fw(xy) + off);
t = text(ax, p(1), p(2), str, varargin{:});
end
