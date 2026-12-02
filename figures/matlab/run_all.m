%RUN_ALL  Regenerate every ME3600 figure (notes and slides) in Figures/Gen/.
%   Run from this folder:  run_all
%   Command line (Apple Silicon with the Intel MATLAB build):
%     arch -x86_64 /Applications/MATLAB_R2024b.app/bin/matlab -maci64 -batch run_all
%   Requires the Control System Toolbox, the Curve Fitting Toolbox (csape,
%   fnval) and pdfcrop from TeX Live (see me3600_save). All figures share
%   the style defined in me3600_plotstyle.m.
scripts = {'ch01_figures', 'ch04_figures', 'ch06_figures', 'ch07_figures', 'ch08_figures', ...
           'ch09_figures', 'ch10_figures', 'ch11_figures', 'ch12_figures', 'ch13_figures', ...
           'ch14_figures', 'ch15_figures', 'ch16_figures', 'ch17_figures', 'ch18_figures', ...
           'ch19_figures', 'ch20_figures', 'ch21_figures', 'ch22_figures', 'ch23_figures', ...
           'ch24_figures', 'appB_figures', 'appH_figures'};
failed = {};
for k = 1:numel(scripts)
    fprintf('== %s\n', scripts{k});
    try
        run(scripts{k});
    catch err
        failed{end+1} = sprintf('%s: %s', scripts{k}, err.message); %#ok<SAGROW>
    end
    close all;
end
if isempty(failed), disp('all figures written'); else, fprintf('failed:\n%s\n', strjoin(failed, newline)); end
