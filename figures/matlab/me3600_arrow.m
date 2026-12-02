function h = me3600_arrow(ax, p1, p2, varargin)
%ME3600_ARROW  Arrow from P1 to P2 (data coordinates, linear or log axes).
%   Options: 'Color' (k), 'LineWidth' (0.6), 'HeadLength' (5 pt),
%   'HeadWidth' (3.5 pt), 'LineStyle' ('-'), 'Head' ('end'|'both'|'none').
%   Axis limits must be final before calling.
o = struct('Color', 'k', 'LineWidth', 0.6, 'HeadLength', 5, 'HeadWidth', 3.5, ...
           'LineStyle', '-', 'Head', 'end');
for k = 1:2:numel(varargin), o.(varargin{k}) = varargin{k+1}; end
[fw, bw] = me3600_axmap(ax);
q1 = fw(p1); q2 = fw(p2);
d = q2 - q1; L = norm(d);
if L == 0, h = gobjects(0); return; end
d = d / L; n = [-d(2) d(1)];
a = q1; b = q2;
if ~strcmp(o.Head, 'none'), b = q2 - o.HeadLength*d; end
if strcmp(o.Head, 'both'), a = q1 + o.HeadLength*d; end
A = bw(a); B = bw(b);
h = plot(ax, [A(1) B(1)], [A(2) B(2)], 'Color', o.Color, 'LineWidth', o.LineWidth, ...
         'LineStyle', o.LineStyle, 'HandleVisibility', 'off');
if ~strcmp(o.Head, 'none'), head(q2, d); end
if strcmp(o.Head, 'both'), head(q1, -d); end
    function head(tip, dd)
        nn = [-dd(2) dd(1)];
        base = tip - o.HeadLength*dd;
        V = [bw(tip); bw(base + o.HeadWidth/2*nn); bw(base - o.HeadWidth/2*nn)];
        patch(ax, V(:,1), V(:,2), o.Color, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    end
end
