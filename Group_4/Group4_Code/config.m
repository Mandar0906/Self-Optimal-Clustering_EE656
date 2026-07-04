function cfg = config(projectRoot)

if nargin < 1 || isempty(projectRoot)
    projectRoot = fileparts(mfilename('fullpath'));
end

cfg.projectRoot = projectRoot;
cfg.imageDir = fullfile(projectRoot, 'data', 'images');
cfg.resultsDir = fullfile(projectRoot, 'results');
cfg.segmentedDir = fullfile(cfg.resultsDir, 'segmented_images');
cfg.plotDir = fullfile(cfg.resultsDir, 'plots');
cfg.tableDir = fullfile(cfg.resultsDir, 'tables');

cfg.maxIterations = 10;          % SOC paper fixes the optimization loop at 10.
cfg.clusterRange = 2:6;
cfg.randomSeed = 7;

% Place your two real images in data/images with these exact names.
cfg.images = struct( ...
    'name', {'bottle', 'face'}, ...
    'file', {'bottle.jpg', 'face.jpg'}, ...
    'description', {'Bottle/object image', 'Partially covered face image'} ...
);

dirs = {cfg.imageDir, cfg.resultsDir, cfg.segmentedDir, cfg.plotDir, cfg.tableDir};
for i = 1:numel(dirs)
    if ~exist(dirs{i}, 'dir')
        mkdir(dirs{i});
    end
end
end
