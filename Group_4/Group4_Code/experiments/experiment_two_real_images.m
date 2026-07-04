function experiment_two_real_images(cfg)
%EXPERIMENT_TWO_REAL_IMAGES Runs the compact reproduction on two real images.

combinedRows = [];
gsiCurves = zeros(numel(cfg.clusterRange), numel(cfg.images));
curveLabels = cell(1, numel(cfg.images));

for i = 1:numel(cfg.images)
    imageSpec = cfg.images(i);
    imagePath = fullfile(cfg.imageDir, imageSpec.file);

    fprintf('Processing %s (%s)\n', imageSpec.name, imagePath);
    data = prepare_image_data(imagePath);

    selection = select_optimum_clusters(data.X, cfg.clusterRange, 'imc1', cfg.maxIterations);
    gsiCurves(:, i) = selection.GSI;
    curveLabels{i} = imageSpec.description;

    methodResults = run_all_methods(data.X, selection.optimumK, cfg.maxIterations);
    save_image_results(cfg, imageSpec.name, data.image, methodResults, selection);

    comparisonTable = method_results_to_table(imageSpec.name, methodResults, selection.optimumK);
    save_results_table(comparisonTable, ...
        fullfile(cfg.tableDir, sprintf('method_comparison_%s.csv', safe_filename(imageSpec.name))));
    if isempty(combinedRows)
        combinedRows = comparisonTable;
    else
        combinedRows = [combinedRows; comparisonTable]; %#ok<AGROW>
    end

    socIndex = find(strcmp(cellfun(@(r) r.method, methodResults, 'UniformOutput', false), 'SOC'), 1);
    if ~isempty(socIndex)
        iterTable = soc_iteration_table(methodResults{socIndex}.optimizationHistory);
        save_results_table(iterTable, ...
            fullfile(cfg.tableDir, sprintf('soc_iteration_%s.csv', safe_filename(imageSpec.name))));
    end
end

plot_gsi_vs_clusters(cfg.clusterRange(:), gsiCurves, ...
    'GSI vs Number of Clusters for Selected Images', ...
    fullfile(cfg.plotDir, 'gsi_vs_clusters_bottle_face.png'), curveLabels);

save_results_table(combinedRows, fullfile(cfg.tableDir, 'method_comparison_bottle_face.csv'));
end
