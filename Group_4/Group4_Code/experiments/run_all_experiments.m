function run_all_experiments(cfg)
%RUN_ALL_EXPERIMENTS Runs the compact two-image SOC reproduction.

rng(cfg.randomSeed);

fprintf('Running SOC reproduction on bottle/object and face images...\n');
experiment_two_real_images(cfg);

fprintf('All experiments completed.\n');
end
