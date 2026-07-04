function ensure_dir(pathName)
% Creates a directory if it does not exist.

if ~exist(pathName, 'dir')
    mkdir(pathName);
end
end
