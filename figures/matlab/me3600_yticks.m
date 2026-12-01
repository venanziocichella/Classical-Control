function me3600_yticks(ax, lo, hi, step)
%ME3600_YTICKS  Set y limits [lo hi] with major ticks every STEP.
set(ax, 'YLim', [lo hi], 'YTick', lo:step:hi);
end
