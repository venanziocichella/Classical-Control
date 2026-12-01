function me3600_patharrow(ax, x, y, frac, color, reverse, sz)
%ME3600_PATHARROW  Arrowhead on the polyline (x, y) at fraction FRAC of its
%   arc length (measured on the page), pointing towards increasing index
%   (or the opposite way if REVERSE). SZ = head length in points (7).
%   Axis limits must be final before calling.
if nargin < 6 || isempty(reverse), reverse = false; end
if nargin < 7 || isempty(sz), sz = 7; end
x = x(:); y = y(:);
ok = isfinite(x) & isfinite(y); x = x(ok); y = y(ok);
if numel(x) < 2, return; end
[fw, bw] = me3600_axmap(ax);
Q = zeros(numel(x), 2);
for k = 1:numel(x), Q(k,:) = fw([x(k) y(k)]); end
d = sqrt(sum(diff(Q).^2, 2)); s = [0; cumsum(d)];
if s(end) == 0, return; end
st = frac*s(end);
[su, iu] = unique(s);
q = [interp1(su, Q(iu,1), st), interp1(su, Q(iu,2), st)];
i = find(s >= st, 1); if isempty(i), i = numel(s); end
j0 = max(i - 1, 1); j1 = min(i + 1, numel(s));
if j1 == j0, return; end
dd = Q(j1,:) - Q(j0,:);
if norm(dd) == 0, return; end
dd = dd/norm(dd); if reverse, dd = -dd; end
tip = q + 0.5*sz*dd;
me3600_arrow(ax, bw(tip - sz*dd), bw(tip), 'Color', color, 'LineStyle', 'none', ...
             'HeadLength', sz, 'HeadWidth', 0.75*sz);
end
