function [mag, ph] = me3600_fresp(H, w, phase0)
%ME3600_FRESP  Magnitude (dB) and unwrapped phase (deg) of H(jw).
%   H is an LTI model or a function handle of s. If PHASE0 is given, the
%   phase is shifted by a multiple of 360 deg so that its value at the
%   lowest frequency is closest to PHASE0.
w = w(:).';
if isa(H, 'function_handle')
    g = H(1i*w);
    if isscalar(g), g = g*ones(size(w)); end
else
    g = squeeze(freqresp(H, w)).';
end
mag = 20*log10(abs(g));
ph = unwrap(angle(g))*180/pi;
if nargin > 2 && ~isempty(phase0)
    ph = ph + 360*round((phase0 - ph(1))/360);
end
end
