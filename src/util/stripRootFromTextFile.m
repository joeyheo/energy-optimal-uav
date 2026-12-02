function n = stripRootFromTextFile(file, root)
%STRIPROOTFROMTEXTFILE Rewrite absolute repository paths in a UTF-8 text file as relative ones.
%
%   n = stripRootFromTextFile(file, root) replaces "<root>/x" with "x" and a bare
%   "<root>" with ".", in place, and returns the number of replacements. Used on
%   reports written by MATLAB itself (e.g. the JUnit XML, whose stack traces carry
%   absolute file paths). A path that only shares root as a prefix
%   ("<root>-other/...") is left unchanged.

rt  = regexptranslate('escape', regexprep(char(root), '[\\/]+$', ''));
sep = regexptranslate('escape', filesep);
txt = fileread(file, 'Encoding', 'UTF-8');
withSep = [rt sep];
bare    = [rt '(?![\w.\-])'];
n = numel(regexp(txt, withSep, 'start'));
txt = regexprep(txt, withSep, '');
nBare = numel(regexp(txt, bare, 'start'));   % counted after the first pass: no double count
txt = regexprep(txt, bare, '.');
n = n + nBare;
if n == 0, return; end
fid = fopen(file, 'w', 'n', 'UTF-8');
fprintf(fid, '%s', txt);
fclose(fid);
end
