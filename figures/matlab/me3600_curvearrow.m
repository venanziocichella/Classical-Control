function me3600_curvearrow(ax, z, color, frac)
%ME3600_CURVEARROW  Arrowhead along the complex curve z (in order) at
%   fraction FRAC of its first visible arc. Axis limits must be final.
if nargin < 4, frac = 0.35; end
xl = ax.XLim; yl = ax.YLim;
z = z(:);
vis = real(z) >= xl(1) & real(z) <= xl(2) & imag(z) >= yl(1) & imag(z) <= yl(2);
idx = find(vis);
if numel(idx) < 3, return; end
brk = find(diff(idx) > 1, 1);
if ~isempty(brk), idx = idx(1:brk); end
zz = z(idx);
d = abs(diff(real(zz))/diff(xl) + 1i*diff(imag(zz))/diff(yl));
s = [0; cumsum(d)];
if s(end) < 0.03, return; end
i = find(s >= frac*s(end), 1); i = min(max(i, 2), numel(zz) - 1);
j = find(s >= s(i) + 0.02*max(s(end), 0.5), 1);
if isempty(j), j = numel(zz); end
j = min(max(j, i + 1), numel(zz));
[fw, bw] = me3600_axmap(ax);
q1 = fw([real(zz(i)) imag(zz(i))]); q2 = fw([real(zz(j)) imag(zz(j))]);
dd = (q2 - q1) / norm(q2 - q1);
tip = q1 + 4*dd;           % head centred on the curve point
me3600_arrow(ax, bw(tip - 7*dd), bw(tip), 'Color', color, 'LineWidth', 0.01, ...
             'HeadLength', 7, 'HeadWidth', 5.5, 'LineStyle', 'none');
end
