function t = me3600_annotate(ax, str, xy, xytext, varargin)
%ME3600_ANNOTATE  Text at XYTEXT with an arrow (or a plain leader line,
%   'Head','none') pointing to XY (data coordinates). Other name/value
%   pairs are passed to TEXT (e.g. 'Color', 'HorizontalAlignment').
head = 'end';
k = find(strcmpi(varargin(1:2:end), 'Head'));
if ~isempty(k), head = varargin{2*k}; varargin(2*k-1:2*k) = []; end
[fw, bw] = me3600_axmap(ax);
q = fw(xy) - fw(xytext);
if abs(q(1)) >= abs(q(2))
    ha = 'left'; if q(1) > 0, ha = 'right'; end, va = 'middle';
else
    ha = 'center'; va = 'top'; if q(2) < 0, va = 'bottom'; end
end
t = text(ax, xytext(1), xytext(2), str, 'HorizontalAlignment', ha, ...
         'VerticalAlignment', va, varargin{:});
start = bw(fw(xytext) + 2*q/norm(q));
me3600_arrow(ax, start, xy, 'Head', head);
end
