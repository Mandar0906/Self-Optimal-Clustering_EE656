clear; clc; close all;

projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'experiments')));

cfg = config(projectRoot);

fprintf('SOC reproduction project\n');
fprintf('Project root: %s\n', cfg.projectRoot);
fprintf('Results root: %s\n\n', cfg.resultsDir);

run_all_experiments(cfg);

fprintf('\nDone. Results were written under: %s\n', cfg.resultsDir);