function me3600_save(fig, name)
%ME3600_SAVE  Export FIG as the vector PDF Figures/Gen/<name>.pdf and close it.
%   The figure is printed as a vector PDF at its true size (so a 10 pt font
%   is 10 pt on the page) and cropped with pdfcrop (TeX Live). In batch mode
%   EXPORTGRAPHICS shrinks the page, so it is only the fallback used when
%   pdfcrop is not available.
here = fileparts(mfilename('fullpath'));
if ~exist(fullfile(here, '..', '..', 'Figures'), 'dir')
    % Outside the book sources (scripts downloaded from the course web page):
    % show the figure and also save it as figures/<name>.pdf in the current folder.
    if ~exist('figures', 'dir'), mkdir('figures'); end
    exportgraphics(fig, fullfile('figures', [name '.pdf']), 'ContentType', 'vector', 'BackgroundColor', 'white');
    fig.Visible = 'on';
    fprintf('wrote figures/%s.pdf\n', name);
    return
end
out = fullfile(here, '..', '..', 'Figures', 'Gen');
if ~exist(out, 'dir'), mkdir(out); end
file = fullfile(out, [name '.pdf']);
drawnow;
crop = '/Library/TeX/texbin/pdfcrop';
if ~exist(crop, 'file'), [~, crop] = system('command -v pdfcrop'); crop = strtrim(crop); end
if ~isempty(crop) && exist(crop, 'file')
    fig.Units = 'inches'; p = fig.Position;
    set(fig, 'PaperUnits', 'inches', 'PaperSize', p(3:4), 'PaperPosition', [0 0 p(3:4)]);
    tmp = [tempname '.pdf'];
    print(fig, tmp, '-dpdf', '-vector');
    setenv('PATH', ['/usr/local/bin:/opt/homebrew/bin:/Library/TeX/texbin:' getenv('PATH')]);
    [st, msg] = system(sprintf('"%s" --margins 1 "%s" "%s"', crop, tmp, file));
    delete(tmp);
    if st ~= 0, error('pdfcrop failed: %s', msg); end
else
    exportgraphics(fig, file, 'ContentType', 'vector', 'BackgroundColor', 'white');
end
close(fig);
fprintf('wrote Figures/Gen/%s.pdf\n', name);
end
