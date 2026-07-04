function name = safe_filename(name)
% Converts a label to a filesystem-safe short name.

name = lower(char(name));
name = regexprep(name, '[^a-z0-9]+', '_');
name = regexprep(name, '^_+|_+$', '');
if isempty(name)
    name = 'result';
end
end
