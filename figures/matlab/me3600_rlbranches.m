function [K, R] = me3600_rlbranches(num, den, kmax, kmin, n, extra)
%ME3600_RLBRANCHES  Closed-loop roots of den(s) + K num(s) = 0, K in [0,kmax].
%   R(i,j) is branch j at gain K(i); branches are tracked by optimal
%   nearest-neighbour matching so each column is continuous. The gains at
%   breakaway/break-in points are always included.
if nargin < 3 || isempty(kmax), kmax = 1e4; end
if nargin < 4 || isempty(kmin), kmin = 1e-6; end
if nargin < 5 || isempty(n), n = 4000; end
if nargin < 6, extra = []; end
num = num(:).'; den = den(:).';
c = roots(polysub(conv(polyder(num), den), conv(polyder(den), num)));
kb = [];
for r = c(:).'
    k = -polyval(den, r) / polyval(num, r);
    if abs(imag(k)) < 1e-9*max(1, abs(k)) && real(k) > 0, kb(end+1) = real(k); end %#ok<AGROW>
end
K = unique([0, logspace(log10(kmin), log10(kmax), n), extra(:).', kb]);
deg = numel(den) - 1;
pad = [zeros(1, deg + 1 - numel(num)), num];
R = complex(zeros(numel(K), deg));
prev = [];
for i = 1:numel(K)
    r = roots(den + K(i)*pad).';
    if ~isempty(prev)
        M = matchpairs(abs(prev.' - r), 1e12);
        rr = r; rr(M(:,1)) = r(M(:,2)); r = rr;
    end
    R(i,:) = r; prev = r;
end
end

function p = polysub(a, b)
n = max(numel(a), numel(b));
p = [zeros(1, n - numel(a)) a] - [zeros(1, n - numel(b)) b];
end
