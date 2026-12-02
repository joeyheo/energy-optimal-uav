function r = repoRelativePath(p, root)
%REPORELATIVEPATH Path relative to the repository root, with '/' separators.
%
%   r = repoRelativePath(p, root) returns p relative to root (e.g. 'results/exp01'),
%   '.' for root itself, and p unchanged when p is outside root. Generated outputs
%   use it so that they never record machine-specific absolute paths.

p = char(p);
pt = regexprep(p, '[\\/]+$', '');
rt = regexprep(char(root), '[\\/]+$', '');
if strcmp(pt, rt)
    r = '.';
elseif startsWith(pt, [rt filesep])
    r = strrep(pt(numel(rt) + 2:end), filesep, '/');
else
    r = p;
end
end
