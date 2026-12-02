function hits = findAbsolutePaths(folder, root)
%FINDABSOLUTEPATHS Text outputs under a folder that contain machine-specific absolute paths.
%
%   hits = findAbsolutePaths(folder, root) scans every .csv/.json/.xml/.txt/.md/.yaml/.log
%   file below folder (recursively) and returns, as a column cell array of full file
%   names, those that contain root or a user home directory (/Users/<name>/,
%   /home/<name>/, C:\Users\). Binary files (figures) are not scanned.

exts = {'.csv', '.json', '.xml', '.txt', '.md', '.yaml', '.yml', '.log'};
rt   = regexprep(char(root), '[\\/]+$', '');
home = '(/Users/[^/\s"<>]+/|/home/[^/\s"<>]+/|[A-Za-z]:(\\\\|\\)Users(\\\\|\\))';
hits = cell(0, 1);
if ~isfolder(folder), return; end
L = dir(fullfile(folder, '**', '*'));
L = L(~[L.isdir]);
for k = 1:numel(L)
    [~, ~, e] = fileparts(L(k).name);
    if ~any(strcmpi(e, exts)), continue; end
    f = fullfile(L(k).folder, L(k).name);
    txt = fileread(f, 'Encoding', 'UTF-8');
    if contains(txt, rt) || ~isempty(regexp(txt, home, 'once'))
        hits{end + 1, 1} = f; %#ok<AGROW>
    end
end
end
