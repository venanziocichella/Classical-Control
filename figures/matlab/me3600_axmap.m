function [fw, bw] = me3600_axmap(ax)
%ME3600_AXMAP  Maps between data coordinates of AX and points on the page.
%   fw([x y]) -> [px py] (points), bw([px py]) -> [x y]. Handles log axes.
drawnow;
u = ax.Units; ax.Units = 'points'; pos = ax.InnerPosition; ax.Units = u;
if strcmp(ax.DataAspectRatioMode, 'manual') || strcmp(ax.PlotBoxAspectRatioMode, 'manual')
    % the plot box is the largest rectangle with the box aspect ratio
    % centred in the inner position
    r = ax.PlotBoxAspectRatio(1) / ax.PlotBoxAspectRatio(2);
    if pos(3)/pos(4) > r
        w = pos(4)*r; pos = [pos(1) + (pos(3) - w)/2, pos(2), w, pos(4)];
    else
        h = pos(3)/r; pos = [pos(1), pos(2) + (pos(4) - h)/2, pos(3), h];
    end
end
xl = ax.XLim; yl = ax.YLim;
lx = strcmp(ax.XScale, 'log'); ly = strcmp(ax.YScale, 'log');
if lx, xl = log10(xl); end
if ly, yl = log10(yl); end
tx = @(x) (fx(x) - xl(1)) / diff(xl) * pos(3);
ty = @(y) (fy(y) - yl(1)) / diff(yl) * pos(4);
fw = @(p) [tx(p(1)) ty(p(2))];
bw = @(q) [gx(q(1)/pos(3)*diff(xl) + xl(1)) gy(q(2)/pos(4)*diff(yl) + yl(1))];
    function v = fx(x), if lx, v = log10(x); else, v = x; end, end
    function v = fy(y), if ly, v = log10(y); else, v = y; end, end
    function v = gx(x), if lx, v = 10.^x; else, v = x; end, end
    function v = gy(y), if ly, v = 10.^y; else, v = y; end, end
end
